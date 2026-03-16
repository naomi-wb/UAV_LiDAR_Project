import os
import glob
import random
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import Dataset, DataLoader
import rasterio
from rasterio.windows import Window
from scipy import ndimage as ndi
from skimage.feature import peak_local_max
from skimage.segmentation import watershed
import pickle

# ---------------------------------------------------------
# 1. Basic U-Net blocks
# ---------------------------------------------------------

class DoubleConv(nn.Module):
    def __init__(self, in_ch, out_ch):
        super().__init__()
        self.net = nn.Sequential(
            nn.Conv2d(in_ch, out_ch, 3, padding=1),
            nn.BatchNorm2d(out_ch),
            nn.ReLU(inplace=True),
            nn.Conv2d(out_ch, out_ch, 3, padding=1),
            nn.BatchNorm2d(out_ch),
            nn.ReLU(inplace=True),
        )

    def forward(self, x):
        return self.net(x)


class UNetEmbedding(nn.Module):

    def __init__(self, n_channels=1, embedding_dim=8):
        super().__init__()

        self.inc = DoubleConv(n_channels, 64)
        self.down1 = nn.Sequential(nn.MaxPool2d(2), DoubleConv(64, 128))
        self.down2 = nn.Sequential(nn.MaxPool2d(2), DoubleConv(128, 256))
        self.down3 = nn.Sequential(nn.MaxPool2d(2), DoubleConv(256, 512))
        self.down4 = nn.Sequential(nn.MaxPool2d(2), DoubleConv(512, 512))

        self.up1 = nn.ConvTranspose2d(512, 512, 2, stride=2)
        self.conv1 = DoubleConv(512 + 512, 512)

        self.up2 = nn.ConvTranspose2d(512, 256, 2, stride=2)
        self.conv2 = DoubleConv(256 + 256, 256)

        self.up3 = nn.ConvTranspose2d(256, 128, 2, stride=2)
        self.conv3 = DoubleConv(128 + 128, 128)

        self.up4 = nn.ConvTranspose2d(128, 64, 2, stride=2)
        self.conv4 = DoubleConv(64 + 64, 64)

        self.outc = nn.Conv2d(64, embedding_dim, 1)


    def match_tensor_size(self, a, b):
        """
        Crops tensors a and b so they have identical spatial size
        """
        Ha, Wa = a.shape[2:]
        Hb, Wb = b.shape[2:]

        H = min(Ha, Hb)
        W = min(Wa, Wb)

        a = a[:, :, :H, :W]
        b = b[:, :, :H, :W]

        return a, b


    def forward(self, x):

        x1 = self.inc(x)
        x2 = self.down1(x1)
        x3 = self.down2(x2)
        x4 = self.down3(x3)
        x5 = self.down4(x4)

        x = self.up1(x5)
        x4, x = self.match_tensor_size(x4, x)
        x = torch.cat([x, x4], dim=1)
        x = self.conv1(x)

        x = self.up2(x)
        x3, x = self.match_tensor_size(x3, x)
        x = torch.cat([x, x3], dim=1)
        x = self.conv2(x)

        x = self.up3(x)
        x2, x = self.match_tensor_size(x2, x)
        x = torch.cat([x, x2], dim=1)
        x = self.conv3(x)

        x = self.up4(x)
        x1, x = self.match_tensor_size(x1, x)
        x = torch.cat([x, x1], dim=1)
        x = self.conv4(x)

        return self.outc(x)

# ---------------------------------------------------------
# 2. Dataset using instance labels (PredInstance)
# ---------------------------------------------------------

class CHMInstanceDataset(Dataset):
    def __init__(self, chm_paths, label_paths,
                 tile_size=256, stride=256, augment=False, normalize=True):
        self.samples = []
        self.tile_size = tile_size
        self.stride = stride
        self.augment = augment
        self.normalize = normalize

        for chm_path, lab_path in zip(chm_paths, label_paths):
            with rasterio.open(chm_path) as src:
                width = src.width
                height = src.height

            for y in range(0, height - tile_size + 1, stride):
                for x in range(0, width - tile_size + 1, stride):
                    self.samples.append({
                        "chm_path": chm_path,
                        "lab_path": lab_path,
                        "x": x,
                        "y": y
                    })

    def __len__(self):
        return len(self.samples)

    def __getitem__(self, idx):
        s = self.samples[idx]
        x, y = s["x"], s["y"]
        ts = self.tile_size

        with rasterio.open(s["chm_path"]) as src:
            chm = src.read(1, window=Window(x, y, ts, ts))
        with rasterio.open(s["lab_path"]) as src:
            lab = src.read(1, window=Window(x, y, ts, ts))

        chm = np.nan_to_num(chm, nan=0.0)
        lab = lab.astype(np.int32)  # 0 = background, 1..N = instances

        if self.normalize:
            m = chm.mean()
            sdev = chm.std()
            if sdev > 0:
                chm = (chm - m) / (sdev + 1e-6)

        if self.augment:
            if random.random() < 0.5:
                chm = np.flipud(chm).copy()
                lab = np.flipud(lab).copy()
            if random.random() < 0.5:
                chm = np.fliplr(chm).copy()
                lab = np.fliplr(lab).copy()

        chm_t = torch.from_numpy(chm).unsqueeze(0).float()  # [1, H, W]
        lab_t = torch.from_numpy(lab).long()                # [H, W]

        return chm_t, lab_t


# ---------------------------------------------------------
# 3. Discriminative instance loss
# ---------------------------------------------------------

def discriminative_loss(embeddings, instance_labels,
                        delta_var=0.5, delta_dist=1.5,
                        alpha=1.0, beta=1.0, gamma=0.001):
    """
    embeddings: [B, C, H, W]
    instance_labels: [B, H, W] with 0 = background, 1..K = instances
    """
    B, C, H, W = embeddings.shape
    embeddings = embeddings.permute(0, 2, 3, 1)  # [B, H, W, C]

    total_loss = 0.0
    for b in range(B):
        emb = embeddings[b]          # [H, W, C]
        labels = instance_labels[b]  # [H, W]

        ids = labels.unique()
        ids = ids[ids != 0]  # ignore background

        if len(ids) == 0:
            continue

        centroids = []
        var_loss = 0.0

        # -------------------------
        # Compute centroids + var
        # -------------------------
        for inst_id in ids:
            mask = (labels == inst_id)
            if mask.sum() == 0:
                continue

            emb_i = emb[mask]  # [Ni, C]
            mu_i = emb_i.mean(dim=0)
            centroids.append(mu_i)

            dist = torch.norm(emb_i - mu_i, dim=1)
            var_i = torch.clamp(dist - delta_var, min=0.0) ** 2
            var_loss += var_i.mean()

        var_loss = var_loss / len(ids)

        # Convert list → tensor BEFORE using .norm or cdist
        centroids = torch.stack(centroids)  # [K, C]

        # -------------------------
        # Distance loss
        # -------------------------
        if centroids.shape[0] > 1:
            dist_matrix = torch.cdist(centroids, centroids)
            eye = torch.eye(len(centroids), device=dist_matrix.device)
            dist_matrix = dist_matrix + eye * 1e6  # mask diagonal
            dist = torch.clamp(2 * delta_dist - dist_matrix, min=0.0) ** 2
            dist_loss = dist.mean()
        else:
            dist_loss = torch.tensor(0.0, device=embeddings.device)

        # -------------------------
        # Regularization loss
        # -------------------------
        reg_loss = centroids.norm(dim=1).mean()

        # -------------------------
        # Total loss
        # -------------------------
        loss = alpha * var_loss + beta * dist_loss + gamma * reg_loss
        total_loss += loss

    return total_loss / B



# ---------------------------------------------------------
# 4. Training loop for instance U-Net
# ---------------------------------------------------------

def train_unet_instance(data_dir="data",
                        epochs=100,
                        batch_size=4,
                        tile_size=256,
                        stride=256,
                        embedding_dim=8):
    train_loss_history = []
    val_loss_history = []

    train_chm = sorted(glob.glob(os.path.join(data_dir, "image/chm_*.tif")))
    train_lab = sorted(glob.glob(os.path.join(data_dir, "label/label_*.tif")))

    val_chm = sorted(glob.glob(os.path.join(data_dir, "val_image/chm_*.tif")))
    val_lab = sorted(glob.glob(os.path.join(data_dir, "val_label/label_*.tif")))

    train_ds = CHMInstanceDataset(train_chm, train_lab,
                                  tile_size=tile_size,
                                  stride=stride,
                                  augment=True,
                                  normalize=True)
    val_ds = CHMInstanceDataset(val_chm, val_lab,
                                tile_size=tile_size,
                                stride=stride,
                                augment=False,
                                normalize=True)

    train_dl = DataLoader(train_ds, batch_size=batch_size, shuffle=True)
    val_dl = DataLoader(val_ds, batch_size=batch_size, shuffle=False)

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = UNetEmbedding(n_channels=1, embedding_dim=embedding_dim).to(device)

    optimizer = torch.optim.Adam(model.parameters(), lr=1e-4)
    scheduler = torch.optim.lr_scheduler.ReduceLROnPlateau(optimizer, patience=3)

    best_val = float("inf")
    patience = 5
    patience_counter = 0

    for epoch in range(epochs):
        model.train()
        train_loss = 0.0

        for chm, lab in train_dl:
            chm, lab = chm.to(device), lab.to(device)

            optimizer.zero_grad()
            emb = model(chm)  # [B, C, H, W]
            loss = discriminative_loss(emb, lab)
            loss.backward()
            optimizer.step()

            train_loss += loss.item()

        model.eval()
        val_loss = 0.0
        with torch.no_grad():
            for chm, lab in val_dl:
                chm, lab = chm.to(device), lab.to(device)
                emb = model(chm)
                loss = discriminative_loss(emb, lab)
                val_loss += loss.item()

        train_loss /= max(1, len(train_dl))
        val_loss /= max(1, len(val_dl))
        scheduler.step(val_loss)

        print(f"Epoch {epoch+1}: train={train_loss:.4f}, val={val_loss:.4f}")
        train_loss_history.append(train_loss)
        val_loss_history.append(val_loss)

        if val_loss < best_val:
            best_val = val_loss
            patience_counter = 0
            os.makedirs("data/models", exist_ok=True)
            torch.save(model.state_dict(), "data/models/unet_instance_best_updated.pth")
        else:
            patience_counter += 1
            if patience_counter >= patience:
                print("Early stopping.")
                break
    
    history = {
        "train_loss": train_loss_history,
        "val_loss": val_loss_history
    }

    with open("training_history_updated_final.pkl", "wb") as f:
        pickle.dump(history, f)
    

    return model


# ---------------------------------------------------------
# 5. Inference: predict embeddings for a CHM tile
# ---------------------------------------------------------

def load_instance_model(path="data/models/unet_instance_best_updated.pth",
                        embedding_dim=8,
                        device=None):
    if device is None:
        device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = UNetEmbedding(n_channels=1, embedding_dim=embedding_dim).to(device)
    state = torch.load(path, map_location=device)
    model.load_state_dict(state)
    model.eval()
    return model


def predict_embeddings(model, chm_array):
    device = next(model.parameters()).device
    x = torch.from_numpy(chm_array).unsqueeze(0).unsqueeze(0).float().to(device)
    with torch.no_grad():
        emb = model(x).cpu().numpy()[0]  # [C, H, W]
    emb = np.transpose(emb, (1, 2, 0))  # [H, W, C]
    return emb


# ---------------------------------------------------------
# 6. Cluster embeddings into instance crowns
# ---------------------------------------------------------

from scipy import ndimage as ndi
from skimage.feature import peak_local_max
from skimage.segmentation import watershed

def cluster_embeddings_watershed(emb, fg_mask, min_distance=5):
    """
    emb: [H, W, C] embedding map
    fg_mask: [H, W] boolean mask for canopy
    """
    # 1. Embedding magnitude
    mag = np.linalg.norm(emb, axis=2)

    # 2. Smooth
    mag_smooth = ndi.gaussian_filter(mag, sigma=2)

    # 3. Local maxima (tree centers)
    coords = peak_local_max(
        mag_smooth,
        min_distance=min_distance,
        labels=fg_mask
    )

    # 4. Markers
    markers = np.zeros_like(mag, dtype=np.int32)
    for i, (y, x) in enumerate(coords, start=1):
        markers[y, x] = i

    # 5. Watershed
    labels = watershed(-mag_smooth, markers, mask=fg_mask)

    return labels

# ---------------------------------------------------------
# 7. Run
# ---------------------------------------------------------

#if __name__ == "__main__":
#
#    os.makedirs("data/models", exist_ok=True)
#
#    print("Starting training...")
#    model= train_unet_instance(
#        data_dir="data",
#        epochs=100,
#        batch_size=4,
#        tile_size=256,
#        stride=256,
#        embedding_dim=8
#    )
#    print("Training complete. Model saved to data/models/unet_instance_best_updated_final.pth")