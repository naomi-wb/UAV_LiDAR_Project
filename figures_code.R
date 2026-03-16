library(tiff)
library(ggplot2)

img <- readTIFF("data/image/chm_279.tif")


df <- as.data.frame(as.table(img))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_279_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/label/label_279.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_279_2.png", width=6, height=6, dpi=300)


img <- readTIFF("data/image/chm_396.tif")
df <- as.data.frame(as.table(img))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_396_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/label/label_396.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_396_2.png", width=6, height=6, dpi=300)


img <- readTIFF("data/val_image/chm_119.tif")
df <- as.data.frame(as.table(img))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_val_119_2.png", width=6, height=6, dpi=300)

img <- readTIFF("data/val_label/label_119.tif")
df <- as.data.frame(as.table(img))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_val_119_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_predictions/old/chm_119_pred.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/label_pred_119_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_predictions/old/chm_119_inst.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_inst_119_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_predictions/chm_119_embmag.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_embmag_119.png", width=6, height=6, dpi=300)


img2 <- readTIFF("data/tiles/tile_431500_5303900_chm.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_431500_5303900.png", width=6, height=6, dpi=300)
img2 <- readTIFF("data/tiles/tile_431500_5303900_label.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_embmag_119.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_label/label_404.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/label_404_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_image/chm_404.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_404_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_predictions/chm_404_inst.tif")

df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_404_inst2.png", width = 6, height = 6, dpi = 300)

img2 <- readTIFF("data/val_predictions/chm_404_embmag.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

ggplot(df, aes(x, y, fill=value)) +
  geom_raster() +
  scale_fill_viridis_c() +
  coord_equal() +
  theme_void()

ggsave("figures/chm_404_embmag.png", width=6, height=6, dpi=300)


img2 <- readTIFF("data/val_predictions/chm_119_inst2.tif")

df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_119_inst3.png", width = 6, height = 6, dpi = 300)

img2 <- readTIFF("data/val_predictions/chm_119_embmag2.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

ggplot(df, aes(x, y, fill=value)) +
  geom_raster() +
  scale_fill_viridis_c() +
  coord_equal() +
  theme_void()

ggsave("figures/chm_119_embmag3.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_predictions/chm_404_inst2.tif")

df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_404_inst3.png", width = 6, height = 6, dpi = 300)

img2 <- readTIFF("data/val_predictions/chm_404_embmag2.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

ggplot(df, aes(x, y, fill=value)) +
  geom_raster() +
  scale_fill_viridis_c() +
  coord_equal() +
  theme_void()

ggsave("figures/chm_404_embmag3.png", width=6, height=6, dpi=300)


img2 <- readTIFF("data/val_predictions/prediction_chm_119.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

ggplot(df, aes(x, y, fill=value)) +
  geom_raster() +
  scale_fill_viridis_c() +
  coord_equal() +
  theme_void()

ggsave("figures/chm_119_prediction_semantic.png", width=6, height=6, dpi=300)


img2 <- readTIFF("data/image/chm_150.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_150_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/label/label_150.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/label_150_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/image/chm_105.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()

ggsave("figures/chm_105_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/label/label_105.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/label_105_2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/val_predictions_new/chm_119_inst2.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_instance_segmentation_result.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions/chm_119_inst_best2.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_instance_watershed_segmentation_result2.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions/chm_119_inst_best3.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

# Make 0 values blank
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_instance_watershed_segmentation_result3.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions/chm_404_validation_pred.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_404_semantic_result.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions/chm_119_inst_final.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_instance_final.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions/chm_119_peakscore_final.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_peakscore_final.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions/chm_119_surface_final.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_surface_final.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions_val/pred_chm_119.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_119_final_inference.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions_test/pred_chm_404.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_404_final_inference.png", width=6, height=6, dpi=300)

img2 <- readTIFF("data/predictions_test/pred_chm_396.tif")
df <- as.data.frame(as.table(img2))
colnames(df) <- c("x","y","value")
df$value[df$value == 0] <- NA

ggplot(df, aes(x, y, fill = value)) +
  geom_raster() +
  scale_fill_viridis_c(na.value = NA) +
  coord_equal() +
  theme_void()
ggsave("figures/chm_396_final_inference.png", width=6, height=6, dpi=300)

