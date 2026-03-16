import numpy as np
import matplotlib.pyplot as plt
from shapely.geometry import shape
from rasterio.features import shapes
import rasterio

# ============================================================
# 1. LOSS CURVES
# ============================================================

def plot_losses(train_losses, val_losses):
    plt.figure(figsize=(8,5))
    plt.plot(train_losses, label="Train Loss")
    plt.plot(val_losses, label="Validation Loss")
    plt.xlabel("Epoch")
    plt.ylabel("Loss")
    plt.title("Training vs Validation Loss")
    plt.legend()
    plt.tight_layout()
    plt.show()

# ============================================================
# 2. TILE-LEVEL VISUALIZATION
# ============================================================

def visualize_prediction(chm, label, pred, threshold=0.5):
    pred_mask = (pred > threshold).astype(np.float32)

    fig, axs = plt.subplots(1, 4, figsize=(16,4))
    axs[0].imshow(chm, cmap="gray")
    axs[0].set_title("CHM")

    axs[1].imshow(label, cmap="gray")
    axs[1].set_title("Ground Truth")

    axs[2].imshow(pred, cmap="viridis")
    axs[2].set_title("Prediction (probability)")

    axs[3].imshow(pred_mask, cmap="gray")
    axs[3].set_title("Prediction (mask)")

    for ax in axs:
        ax.axis("off")

    plt.tight_layout()
    plt.show()

# ============================================================
# 3. OVERLAY VISUALIZATION
# ============================================================

def overlay_prediction(chm, label, pred_mask):
    plt.figure(figsize=(6,6))
    plt.imshow(chm, cmap="gray")
    plt.imshow(label, cmap="Reds", alpha=0.4)
    plt.imshow(pred_mask, cmap="Greens", alpha=0.4)
    plt.title("Overlay: Red = GT, Green = Prediction")
    plt.axis("off")
    plt.tight_layout()
    plt.show()

# ============================================================
# 4. PIXEL-LEVEL METRICS
# ============================================================

def compute_metrics(pred_mask, label):
    pred = pred_mask.astype(bool)
    gt = label.astype(bool)

    tp = np.logical_and(pred, gt).sum()
    fp = np.logical_and(pred, ~gt).sum()
    fn = np.logical_and(~pred, gt).sum()

    iou = tp / (tp + fp + fn + 1e-6)
    dice = 2*tp / (2*tp + fp + fn + 1e-6)
    precision = tp / (tp + fp + 1e-6)
    recall = tp / (tp + fn + 1e-6)
    f1 = 2 * precision * recall / (precision + recall + 1e-6)

    return {
        "IoU": iou,
        "Dice": dice,
        "Precision": precision,
        "Recall": recall,
        "F1": f1
    }

# ============================================================
# 5. THRESHOLD SWEEP
# ============================================================

def threshold_sweep(pred, label):
    thresholds = np.linspace(0.1, 0.9, 17)
    ious = []

    for t in thresholds:
        pred_mask = (pred > t).astype(np.float32)
        iou = compute_metrics(pred_mask, label)["IoU"]
        ious.append(iou)

    plt.figure(figsize=(7,4))
    plt.plot(thresholds, ious, marker="o")
    plt.xlabel("Threshold")
    plt.ylabel("IoU")
    plt.title("Threshold Sweep")
    plt.tight_layout()
    plt.show()

    best_t = thresholds[np.argmax(ious)]
    print("Best threshold:", best_t)
    return best_t

# ============================================================
# 6. POLYGON CONVERSION
# ============================================================

def raster_to_polygons(mask, transform):
    polygons = []
    for geom, val in shapes(mask.astype(np.uint8), mask=mask.astype(bool), transform=transform):
        polygons.append(shape(geom))
    return polygons

# ============================================================
# 7. POLYGON-LEVEL IoU MATCHING
# ============================================================

def polygon_iou(poly1, poly2):
    inter = poly1.intersection(poly2).area
    union = poly1.union(poly2).area
    return inter / (union + 1e-6)

def match_crowns(pred_polys, gt_polys):
    matches = []
    for p in pred_polys:
        best_iou = 0
        for g in gt_polys:
            iou = polygon_iou(p, g)
            if iou > best_iou:
                best_iou = iou
        matches.append(best_iou)
    return matches

# ============================================================
# 8. CROWN SIZE DISTRIBUTIONS
# ============================================================

def plot_crown_sizes(pred_polys, gt_polys):
    pred_sizes = [p.area for p in pred_polys]
    gt_sizes = [g.area for g in gt_polys]

    plt.figure(figsize=(8,5))
    plt.hist(pred_sizes, bins=30, alpha=0.5, label="Predicted")
    plt.hist(gt_sizes, bins=30, alpha=0.5, label="Ground Truth")
    plt.xlabel("Crown Area (m²)")
    plt.ylabel("Count")
    plt.legend()
    plt.title("Crown Size Distribution")
    plt.tight_layout()
    plt.show()

# ============================================================
# 9. CENTROID DISTANCE METRICS
# ============================================================

def centroid_distances(pred_polys, gt_polys):
    dists = []
    for g in gt_polys:
        gx, gy = g.centroid.xy
        gx, gy = gx[0], gy[0]

        best = 9999
        for p in pred_polys:
            px, py = p.centroid.xy
            px, py = px[0], py[0]
            d = np.sqrt((gx - px)**2 + (gy - py)**2)
            best = min(best, d)
        dists.append(best)

    plt.figure(figsize=(7,4))
    plt.hist(dists, bins=30)
    plt.xlabel("Distance (m)")
    plt.ylabel("Count")
    plt.title("Centroid Distance to Nearest Predicted Crown")
    plt.tight_layout()
    plt.show()

    return dists

# ============================================================
# 10. FULL-TILE VISUALIZATION
# ============================================================

def plot_full_tile(chm, pred, pred_mask):
    fig, axs = plt.subplots(1, 3, figsize=(18,6))

    axs[0].imshow(chm, cmap="gray")
    axs[0].set_title("CHM")

    axs[1].imshow(pred, cmap="viridis")
    axs[1].set_title("Prediction (probability)")

    axs[2].imshow(pred_mask, cmap="gray")
    axs[2].set_title("Prediction (mask)")

    for ax in axs:
        ax.axis("off")

    plt.tight_layout()
    plt.show()
