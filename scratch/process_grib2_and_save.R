# Function to process a GRIB2 file, convert to Lambert projection, and save each variable as its own raster
process_grib2_and_save <- function(url, projection = "lambert") {
  # Download and check file size
  download_and_check(url) #custom function I built earlier
  
  # Extract the filename from the URL
  filename <- basename(url)
  
  # Open the GRIB2 file with terra
  grib <- rast(filename)
  
  # Create a folder for each variable if it doesn't exist
  variable_folder <- file.path("output_folder")
  dir.create(variable_folder, showWarnings = FALSE)
  
  
  # URL
  url <- "https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231018/hrrr.t01z.wrfsfcf00.grib2"
  
  # Extract the date and time
  date_info <- substr(url, nchar(url) - 33, nchar(url) - 26)
  time_info <- substr(url, nchar(url) - 18, nchar(url) - 16)
  
  
  

  # List of variables to process (modify as needed)
  variables <- c(
    "Variable1",
    "Variable2",
    "Variable3"
  )
  
  for (variable_name in variables) {
    grib_selected <- crop(select(grib, variable_name), extent(-125, -114, 32, 42))
    
    # Convert to Lambert projection (modify the projection parameters as needed)
    if (projection == "lambert") {
      grib_selected <- project(grib_selected, crs = "+proj=lcc +lat_1=33 +lat_2=45 +lat_0=40 +lon_0=-97")
    }
    
    # Create the filename with date, time, and variable information
    raster_filename <- file.path(variable_folder, 
                                 paste0(variable_name, "_", format(time_info, format = "%Y%m%d_%H%M"), ".tif"))
    
    # Save the selected variable as a raster
    writeRaster(grib_selected, raster_filename, overwrite = TRUE)
    
    cat(paste("Processed", filename, "and saved as", raster_filename, "\n"))
  }
  
  # Delete the original GRIB2 file
  file.remove(filename)
}
