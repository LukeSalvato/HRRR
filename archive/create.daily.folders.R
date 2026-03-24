# Set the base directory where you have multiple subfolders
base_directory <- "K:/data/HRRR"

# List all subdirectories in the base directory
subdirectories <- list.dirs(path = base_directory, full.names = TRUE, recursive = FALSE)

# Create 'daily' folder in each subdirectory
for (subdir in subdirectories) {
  daily_folder <- file.path(subdir, "daily")
  
  # Check if 'daily' folder already exists, and create if not
  if (!file.exists(daily_folder)) {
    dir.create(daily_folder)
    cat("Created 'daily' folder in:", subdir, "\n")
  } else {
    cat("'daily' folder already exists in:", subdir, "\n")
  }
}
