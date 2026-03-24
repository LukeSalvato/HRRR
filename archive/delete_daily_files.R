folder_path <- "K:/data/HRRR/raster/PrecipTotal/daily"

# List all files in the folder
files <- list.files(folder_path, full.names = TRUE)

# Filter files with '_mean.tif' in the filename
files_to_delete <- files[grep("_mean\\.tif$", files)]

# Check if there are files to delete
if (length(files_to_delete) > 0) {
  # Delete files
  file.remove(files_to_delete)
  cat("Files with '_mean.tif' in the filename have been deleted.\n")
} else {
  cat("No files with '_mean.tif' in the filename found.\n")
}
