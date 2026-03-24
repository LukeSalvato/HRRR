library(terra)
library(doParallel)
library(foreach)

# Variables to process
variables <- c(
  "Temp", "RelHum", "UWind", "VWind", "WSpeed",
  "PrecipRate", "PrecipTotal", "PBLHeight", "PWater",
  "CloudCover", "DewPointTemp", "PotentialTemp"
)

for (var in variables) {
  
  cat("Processing variable:", var, "\n")
  
  hourly_folder <- paste0("K:/data/HRRR/", var)
  daily_folder  <- paste0(hourly_folder, "/daily")
  
  if (!dir.exists(daily_folder)) {
    dir.create(daily_folder, recursive = TRUE)
  }
  
  # Get all hourly tif files
  hourly_tiffs <- list.files(hourly_folder, pattern = "\\.tif$", full.names = TRUE)
  
  # Remove any files in the daily folder
  hourly_tiffs <- hourly_tiffs[!grepl("/daily/", hourly_tiffs, fixed = TRUE)]
  
  # Extract dates from hourly files
  hourly_dates <- unique(substr(basename(hourly_tiffs), 1, 8))
  
  # Get already processed daily files
  daily_tiffs <- list.files(daily_folder, pattern = "\\.tif$", full.names = TRUE)
  daily_dates <- unique(substr(basename(daily_tiffs), 1, 8))
  
  # Only process dates not already done
  unprocessed_dates <- setdiff(hourly_dates, daily_dates)
  
  cat("Number of unprocessed dates:", length(unprocessed_dates), "\n")
  
  # Set up parallel processing
  num_cores <- detectCores() - 3
  cl <- makeCluster(num_cores)
  registerDoParallel(cl)
  
  foreach(date = unprocessed_dates, .packages = "terra") %dopar% {
    
    files_for_date <- list.files(
      hourly_folder,
      pattern = paste0("^", date, ".*\\.tif$"),
      full.names = TRUE
    )
    
    if (length(files_for_date) == 0) {
      return(NULL)
    }
    
    rasters <- rast(files_for_date)
    
    if (var == "PrecipTotal") {
      
      daily_raster <- app(rasters, sum, na.rm = TRUE)
      out_file <- paste0(daily_folder, "/", date, "_", var, "_sum.tif")
      
    } else {
      
      daily_raster <- app(rasters, mean, na.rm = TRUE)
      out_file <- paste0(daily_folder, "/", date, "_", var, "_mean.tif")
    }
    
    writeRaster(daily_raster, out_file, overwrite = TRUE)
    
    rm(rasters, daily_raster)
    gc()
  }
  
  stopCluster(cl)
}