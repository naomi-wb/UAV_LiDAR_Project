
# UAV - LiDAR Project
## Naomi Wiseman-Beese
### University of Freiburg
###  Modern methods of forest and environmental 
### surveying using terrestrial laser scanning and UAVs

## Loading in the point clouds
library(CspStandSegmentation)
library(lidR)
library(terra)

# 1.1 Read LAS
las <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_279/data/segmentation/3dtree_279_2932_segmentation.laz")
las2 <- lidR::readDAPLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_119/data/segmentation/3dtree_119_50_segmentation.laz")
las3 <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_396/data/segmentation/3dtree_396_3586_segmentation.laz")
las4 <- lidR::readDAPLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_105/data/segmentation/3dtree_105_58_segmentation.laz")
las5 <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_252/data/segmentation/3dtree_252_2876_segmentation.laz")# need to look at this one, there are multiple segmentation laz files
las6 <- lidR::readDAPLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_150/data/segmentation/3dtree_150_80_segmentation.laz")
length(unique(las3@data$PredInstance))


# 1.2 Ground classification and normalization
las <- las |>
  classify_ground(csf())
dtm <- las |> rasterize_terrain(res = 0.1, algorithm = tin())
las_norm <- las - dtm

# 1.3 Keep only tree points (PredInstance != 0)
las_trees <- filter_poi(las_norm, PredInstance != 0)

# 1.4 Build CHM
chm <- rasterize_canopy(
  las_trees,
  res = 0.1,
  algorithm = p2r()
)

# 1.5 Build label raster from PredInstance crowns
crowns_pred <- crown_metrics(
  las_trees,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

crowns_pred_vect <- terra::vect(crowns_pred)

# Template aligned to CHM
lab_template <- terra::rast(chm)

label_raster <- terra::rasterize(
  crowns_pred_vect,
  lab_template,
  field = "PredInstance",
  background = 0
)

# 1.6 (Optional) convert to binary mask: crown vs background
label_bin <- label_raster
label_bin[!is.na(label_bin) & label_bin > 0] <- 1
label_bin[is.na(label_bin)] <- 0

terra::plot(label_raster)
terra::plot(label_bin)

# 1.7 Export CHM and label as GeoTIFF
terra::writeRaster(chm,
            "data/image/chm_279.tif",
            overwrite = TRUE)
terra::writeRaster(label_raster,
            "data/label/label_279.tif",
            overwrite = TRUE)


# 1.5 Build label raster from PredInstance crowns
crowns_pred2 <- crown_metrics(
  las_trees2,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

crowns_pred_vect2 <- terra::vect(crowns_pred2)

# Template aligned to CHM
lab_template2 <- terra::rast(chm2)

label_raster2 <- terra::rasterize(
  crowns_pred_vect2,
  lab_template2,
  field = "PredInstance",
  background = 0
)

# 1.6 (Optional) convert to binary mask: crown vs background
label_bin2 <- label_raster2
label_bin2[!is.na(label_bin2) & label_bin2 > 0] <- 1
label_bin2[is.na(label_bin2)] <- 0

terra::plot(label_raster2)
terra::plot(label_bin2)

# 1.7 Export CHM and label as GeoTIFF
terra::writeRaster(chm2,
                   "data/image/chm_119.tif",
                   overwrite = TRUE)
terra::writeRaster(label_raster2,
                   "data/label/label_119.tif",
                   overwrite = TRUE)







# las3
# 1.2 Ground classification and normalization
las3 <- las3 |>
  classify_ground(csf())
dtm3 <- las3 |> rasterize_terrain(res = 0.1, algorithm = tin())
las_norm3 <- las3 - dtm3

# 1.3 Keep only tree points (PredInstance != 0)
las_trees3 <- filter_poi(las_norm3, PredInstance != 0)

# 1.4 Build CHM
chm3 <- rasterize_canopy(
  las_trees3,
  res = 0.1,
  algorithm = p2r()
)

# 1.5 Build label raster from PredInstance crowns
crowns_pred3 <- crown_metrics(
  las_trees3,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

crowns_pred_vect3 <- terra::vect(crowns_pred3)

# Template aligned to CHM
lab_template3 <- terra::rast(chm3)

label_raster3 <- terra::rasterize(
  crowns_pred_vect3,
  lab_template3,
  field = "PredInstance",
  background = 0
)

terra::plot(label_raster3)

# 1.7 Export CHM and label as GeoTIFF
terra::writeRaster(chm3,
                   "data/image/chm_396.tif",
                   overwrite = TRUE)
terra::writeRaster(label_raster3,
                   "data/label/label_396.tif",
                   overwrite = TRUE)


# las 4
# 1.2 Ground classification and normalization
las4 <- las4 |>
  classify_ground(csf())
dtm4 <- las4 |> rasterize_terrain(res = 0.1, algorithm = tin())
las_norm4 <- las4 - dtm4

# 1.3 Keep only tree points (PredInstance != 0)
las_trees4 <- filter_poi(las_norm4, PredInstance != 0)

# 1.4 Build CHM
chm4 <- rasterize_canopy(
  las_trees4,
  res = 0.1,
  algorithm = p2r()
)

# 1.5 Build label raster from PredInstance crowns
crowns_pred4 <- crown_metrics(
  las_trees4,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

crowns_pred_vect4 <- terra::vect(crowns_pred4)

# Template aligned to CHM
lab_template4 <- terra::rast(chm4)

label_raster4 <- terra::rasterize(
  crowns_pred_vect4,
  lab_template4,
  field = "PredInstance",
  background = 0
)

terra::plot(label_raster4)

# 1.7 Export CHM and label as GeoTIFF
terra::writeRaster(chm4,
                   "data/image/chm_105.tif",
                   overwrite = TRUE)
terra::writeRaster(label_raster4,
                   "data/label/label_105.tif",
                   overwrite = TRUE)

#las5
# 1.2 Ground classification and normalization
las5 <- las5 |>
  classify_ground(csf())
dtm5 <- las5 |> rasterize_terrain(res = 0.1, algorithm = tin())
las_norm5 <- las5 - dtm5

# 1.3 Keep only tree points (PredInstance != 0)
las_trees5 <- filter_poi(las_norm5, PredInstance != 0)

# 1.4 Build CHM
chm5 <- rasterize_canopy(
  las_trees5,
  res = 0.1,
  algorithm = p2r()
)

# 1.5 Build label raster from PredInstance crowns
crowns_pred5 <- crown_metrics(
  las_trees5,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

crowns_pred_vect5 <- terra::vect(crowns_pred5)

# Template aligned to CHM
lab_template5 <- terra::rast(chm5)

label_raster5 <- terra::rasterize(
  crowns_pred_vect5,
  lab_template5,
  field = "PredInstance",
  background = 0
)

terra::plot(label_raster5)

# 1.7 Export CHM and label as GeoTIFF
terra::writeRaster(chm5,
                   "data/image/chm_252.tif",
                   overwrite = TRUE)
terra::writeRaster(label_raster5,
                   "data/label/label_252.tif",
                   overwrite = TRUE)

#las6
# 1.2 Ground classification and normalization
las6 <- las6 |>
  classify_ground(csf())
dtm6 <- las6 |> rasterize_terrain(res = 0.1, algorithm = tin())
las_norm6 <- las6 - dtm6

# 1.3 Keep only tree points (PredInstance != 0)
las_trees6 <- filter_poi(las_norm6, PredInstance != 0)

# 1.4 Build CHM
chm6 <- rasterize_canopy(
  las_trees6,
  res = 0.1,
  algorithm = p2r()
)

# 1.5 Build label raster from PredInstance crowns
crowns_pred6 <- crown_metrics(
  las_trees6,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

crowns_pred_vect6 <- terra::vect(crowns_pred6)

# Template aligned to CHM
lab_template6 <- terra::rast(chm6)

label_raster6 <- terra::rasterize(
  crowns_pred_vect6,
  lab_template6,
  field = "PredInstance",
  background = 0
)

terra::plot(label_raster6)

# 1.7 Export CHM and label as GeoTIFF
terra::writeRaster(chm6,
                   "data/image/chm_150.tif",
                   overwrite = TRUE)
terra::writeRaster(label_raster6,
                   "data/label/label_150.tif",
                   overwrite = TRUE)



lidR::plot(las6)






library(terra)
library(lidR)
ctg <- lidR::readLAScatalog("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_404/data/segmentation/3dtree_404_3596_segmentation.laz")
ctg
sf::st_crs(ctg) <- 32632


opt_chunk_size(ctg) <- 200      # 20 m tiles
opt_chunk_buffer(ctg) <- 2     # 1 m overlap
opt_progress(ctg) <- TRUE
opt_output_files(ctg) <- "tiles/{ID}"


process_tile <- function(cluster){
  
  las <- lidR::readLAS(cluster)
  
  if (is.null(las) || lidR::is.empty(las)) return(NULL)
  
  las <- classify_ground(las, csf())
  
  dtm <- rasterize_terrain(las, res = 0.1, algorithm = tin())
  
  las_norm <- las - dtm
  
  las_trees <- filter_poi(las_norm, PredInstance != 0)
  
  chm <- rasterize_canopy(
    las_trees,
    res = 0.1,
    algorithm = p2r()
  )
  
  crowns_pred <- crown_metrics(
    las_trees,
    ~list(zmax = max(Z)),
    attribute = "PredInstance",
    geom = "concave"
  )
  
  crowns_pred_vect <- terra::vect(crowns_pred)
  
  lab_template <- terra::rast(chm)
  
  label_raster <- terra::rasterize(
    crowns_pred_vect,
    lab_template,
    field = "PredInstance",
    background = 0
  )
  
  bbox <- lidR::st_bbox(cluster)
  id <- paste0(round(bbox$xmin), "_", round(bbox$ymin))
  
  terra::writeRaster(
    chm,
    paste0("data/tiles/tile_", id, "_chm.tif"),
    overwrite = TRUE
  )
  
  terra::writeRaster(
    label_raster,
    paste0("data/tiles/tile_", id, "_label.tif"),
    overwrite = TRUE
  )
  
  return(NULL)
}


catalog_apply(ctg, process_tile)


library(terra)

chm_files <- list.files("data/tiles", pattern = "_chm.tif$", full.names = TRUE)

chm_list <- lapply(chm_files, rast)

chm_mosaic <- do.call(mosaic, c(chm_list, fun="max"))

writeRaster(
  chm_mosaic,
  "data/val_image/chm_404.tif",
  overwrite = TRUE
)

label_files <- list.files("data/tiles", pattern = "_label.tif$", full.names = TRUE)

label_list <- lapply(label_files, rast)

label_mosaic <- do.call(mosaic, c(label_list, fun="max"))

writeRaster(
  label_mosaic,
  "data/val_label/label_404.tif",
  overwrite = TRUE
)




#las <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_404/data/segmentation/3dtree_404_3596_segmentation.laz")
#las <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV/Backup3.laz")
las <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_279/data/segmentation/3dtree_279_2932_segmentation.laz")
las2 <- lidR::readDAPLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_119/data/segmentation/3dtree_119_50_segmentation.laz")
#las3 <- lidR::readDAPLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_119/data/segmentation/3dtree_119_50_segmentation.laz")

#las@data
#unique(las$PredInstance)
#table(las$PredInstance)
# las_raw <- lidR::readLAS("C:/Users/Naomi/Documents/Freiburg/Semester_3/UAV/UAV_LiDAR_Project/3dt_279/data/raw/3dtree_279_2932_raw.laz")
# las_raw@data

# Split the trees into individual trees
#trees <- split(las@data, las$PredInstance)

# Normalize
las <- las |> 
  lidR::classify_ground(lidR::csf())
dtm <- las |> lidR::rasterize_terrain(res = 0.1, algorithm = lidR::tin())
las_norm <- las - dtm

las2 <- las2 |> 
  lidR::classify_ground(lidR::csf())
dtm2 <- las2 |> lidR::rasterize_terrain(res = 0.1, algorithm = lidR::tin())
las_norm2 <- las2 - dtm2

#las3 <- las3 |> 
#  lidR::classify_ground(lidR::csf())
#dtm3 <- las3 |> lidR::rasterize_terrain(res = 0.1, algorithm = lidR::tin())
#las_norm3 <- las3 - dtm3


# removes all points which are ground points
las_trees <- lidR::filter_poi(las_norm, PredInstance != 0)
las_trees2 <- lidR::filter_poi(las_norm2, PredInstance != 0)
#las_trees3 <- lidR::filter_poi(las_norm3, PredInstance != 0)


# Rasterize PredInstance
pred_raster <- lidR::pixel_metrics(
  las_trees, 
  PredInstance[which.max(Z)],  # assign highest Z's tree ID
  res = 0.1
)

pred_raster2 <- lidR::pixel_metrics(
  las_trees2, 
  PredInstance[which.max(Z)],  # assign highest Z's tree ID
  res = 0.1
)

#pred_raster3 <- lidR::pixel_metrics(
#  las_trees3, 
#  PredInstance[which.max(Z)],  # assign highest Z's tree ID
#  res = 0.1
#)

# creates crowns from the highest point in PredInstance
crowns <- lidR::crown_metrics(
  las_trees,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)

# convert the crowns to raster
crowns_vect <- terra::vect(crowns)
r <- terra::rast(terra::ext(crowns_vect), resolution = 0.1, crs = terra::crs(crowns_vect))

# Rasterize using the zmax attribute
crown_raster <- terra::rasterize(
  crowns_vect,  # polygons
  r,            # raster template
  field = "PredInstance",
  fun = mean    # for overlapping crowns
)

# Plot the result
plot(crown_raster)


crowns2 <- lidR::crown_metrics(
  las_trees2,
  ~list(zmax = max(Z)),
  attribute = "PredInstance",
  geom = "concave"
)
crowns_vect2 <- terra::vect(crowns2)
r2 <- terra::rast(terra::ext(crowns_vect2), resolution = 0.1, crs = terra::crs(crowns_vect2))

# Rasterize using the zmax attribute
crown_raster2 <- terra::rasterize(
  crowns_vect2,  # polygons
  r2,            # raster template
  field = "PredInstance",
  fun = mean    # for overlapping crowns
)

# Plot the result
plot(crown_raster2)


#crowns3 <- lidR::crown_metrics(
#  las_trees3,
#  ~list(zmax = max(Z)),
#  attribute = "PredInstance",
#  geom = "concave"
#)

# view the two
#terra::plot(pred_raster)
#terra::plot(crowns, add=TRUE, border="red")

#terra::plot(pred_raster2)
#terra::plot(crowns2, add=TRUE, border="red")

#terra::plot(pred_raster3)
#terra::plot(crowns3, add=TRUE, border="red")

# Create canopy height model
chm <- lidR::rasterize_canopy(
  las_trees,
  res = 0.1,
  algorithm = lidR::p2r()
)

chm_smooth <- terra::focal(
  chm,
  w = matrix(1, 3, 3),
  fun = mean,
  na.policy = "omit",
  pad = TRUE
)

terra::plot(chm_smooth, main = "Smoothed CHM")



chm2 <- lidR::rasterize_canopy(
  las_trees2,
  res = 0.1,
  algorithm = lidR::p2r()
)

#chm3 <- lidR::rasterize_canopy(
#  las_trees3,
#  res = 0.1,
#  algorithm = lidR::pitfree()
#)


# view the CHM
#terra::plot(chm)
#terra::plot(crowns, add = TRUE, col = NA, border = "red", lwd = 2)
#terra::plot(crowns, add = TRUE, border = "red", lwd = 2)

#terra::plot(chm2)
#terra::plot(crowns2, add = TRUE, col = NA, border = "red", lwd = 2)
#terra::plot(crowns2, add = TRUE, border = "red", lwd = 2)

#terra::plot(chm3)
#terra::plot(crowns3, add = TRUE, col = NA, border = "red", lwd = 2)
#terra::plot(crowns3, add = TRUE, border = "red", lwd = 2)


# rasterize crowns to CHM grid
mask <- terra::rasterize(crowns, chm, field = "PredInstance")
mask2 <- terra::rasterize(crowns2, chm2, field = "PredInstance")
#mask3 <- terra::rasterize(crowns3, chm3, field = "PredInstance")


# semantic segmentation convert to binary crown / not crown
mask_binary <- mask
mask_binary[!is.na(mask_binary)] <- 1
mask_binary[is.na(mask_binary)] <- 0

mask_binary2 <- mask2
mask_binary2[!is.na(mask_binary2)] <- 1
mask_binary2[is.na(mask_binary2)] <- 0

mask_binary3 <- mask3
mask_binary3[!is.na(mask_binary3)] <- 1
mask_binary3[is.na(mask_binary3)] <- 0

# tile the data
tiles_chm <- terra::makeTiles(
  chm,
  256,
  filename = "tiles/chm_tile.tif",
  overwrite = TRUE
)
tiles_mask <- terra::makeTiles(
  mask_binary,
  256,
  filename = "tiles/mask_tile.tif",
  overwrite = TRUE
)

tiles_chm2 <- terra::makeTiles(
  chm2,
  256,
  filename = "tiles/chm2_tile.tif",
  overwrite = TRUE
)
tiles_mask2 <- terra::makeTiles(
  mask_binary2,
  256,
  filename = "tiles/mask2_tile.tif",
  overwrite = TRUE
)









# Another dataset for the training
## 500 trees - 1000 
## use the FOR dataset raw for the labelling --> they are all 

# sort all the points by z-scale
## which pred instance it is associated with it
## draw the polygons from the predinstance
## polygonize --> see about using pixel_metrics(las, func, res = 20, start = c(0, 0), ...)
#### The resolution should be the same as the CHM
#### Within each pixel --> identify which points belong to which tree based on the z-coordinate
#### Then do it by pixel to identify which 




## last catalogue function
### hand over single file --> reads only the header
# cataogue in tiles or buffer (set the size ex: 20-20m with buffer of 1m)
## catalogue apply function --> works the same as the pixel metrics
#### lidR --> within it is an example of how to do this
### csp stand segmentation is also an explanation on GitHub


## Show that the methodology only looks at the top canopy and not all trees
### show an example from a small plot of all trees with segmentation and 
### then of only those in the top canopy
#### look at papers by Adrian Straker



yaml_text <- "
train: dataset/images/train
val: dataset/images/val

nc: 1
names: [\"tree\"]
"

writeLines(yaml_text, "dataset.yaml")
