# Function to process a GRIB2 file, convert to Lambert projection, and save each variable as its own raster
process_grib2_and_save <- function(downloaded_file, CAbound, projection = "lambert") {
  
  #example url for practice
  #url <- "https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231017/hrrr.t01z.wrfsfcf00.grib2"
  
  # Download and check file size
  #downloaded_file <- download_and_check(url) #custom function I built earlier
  
  # Extract the date and time info from URL
  date_info <- substr(downloaded_file, 32, 39)
  time_info <- substr(downloaded_file, 41, 43)
  
  # Combine date and time
  datetime_file <- paste(date_info, time_info, sep = "_")
  
  #Set the folder path
  path <- "D:/Users/lsalvato/Desktop/HRRR/"
  
  # Establish Grib2 filename/path
  dest_file <- paste0(path, datetime_file)
  
  # Extract the filename from the URL
  
  # Open the GRIB2 file with terra, change projection to Lambert
  grib <- terra::rast(dest_file)
  
 # grib <- grib %>% 
  #          terra::project("+proj=lcc +lat_1=30 +lat_2=60 +lat_0=37 +lon_0=-120.5 +ellps=GRS80")
  
  
 #grib
  
  #Set CRS of raster object
  crs(grib) <- "+proj=lcc +lat_1=30 +lat_2=60 +lat_0=37 +lon_0=-120.5 +ellps=GRS80"
  #plot(grib,1)
  
  #crop
  grib.masked = mask(crop(grib, CAbound), CAbound)
  #plot(grib.masked,2)

  
  # Combine date and time
  datetime_str <- paste(date_info, time_info, sep = "")
  
  # Convert to datetime format in UTC
  datetime_utc <- as.POSIXct(datetime_str, format = "%Y%m%d%H", tz = "UTC")
  
  # Convert to Pacific time (modify timezone as needed)
  datetime_pacific <- format(datetime_utc, format = "%Y%m%d_%H", tz = "America/Los_Angeles")

  
  # Sample variable names
  
  #names(grib.masked)
  
  long_var_names <- c(
    "2[m] HTGL=Specified height level above ground; Temperature [C]",
    "2[m] HTGL=Specified height level above ground; Relative humidity [%]",
    "10[m] HTGL=Specified height level above ground; u-component of wind [m/s]",
    "10[m] HTGL=Specified height level above ground; v-component of wind [m/s]",
    "10[m] HTGL=Specified height level above ground; Wind speed [m/s]",
    "SFC=Ground or water surface; Precipitation rate [kg/(m^2 s)]",
    "SFC=Ground or water surface; Total precipitation [kg/(m^2)]",
    "SFC=Ground or water surface; Planetary boundary layer height [m]",
    "EATM=Entire atmosphere (considered as a single layer); Precipitable water [kg/(m^2)]",
    "EATM=Entire Atmosphere; Total cloud cover [%]",
    "2[m] HTGL=Specified height level above ground; Dew point temperature [C]",
    "2[m] HTGL=Specified height level above ground; Potential temperature [C]"
  )
  
  
  # Create a list of shorter variable names (replace with your own names)
  short_var_names <- c("Temp", 
                       "RelHum", 
                       "UWind", 
                       "VWind", 
                       "WSpeed",
                       "PrecipRate",
                       "PrecipTotal",
                       "PBLHeight",
                       "PWater",
                       "CloudCover",
                       "DewPointTemp",
                       "PotentialTemp"
                       )
  
  # Output directory where you want to save the rasters
  output_dir <- "K:/data/HRRR"
  
  # Open the raster dataset
  #raster_dataset <- terra::rast(filename)
  
  #i = 1
  # Create new raster files with shorter variable names and save them in separate folders
  for (i in 1:length(long_var_names)) {
    long_name <- long_var_names[i]
    short_name <- short_var_names[i]
    
    # Extract the variable by name
    extracted_variable <- grib.masked[[long_name]]
    #plot(extracted_variable)   
                                      
         # Create a folder for the short variable name if it doesn't exist
          var_output_dir <- file.path(output_dir, short_name)
                    
         # Create a new raster file with the shorter variable name in the folder
          output_filename <- file.path(var_output_dir, paste0(datetime_pacific, "_" , short_name, ".tif"))
          
          #this may help prevent writing the aux file, but it currently these are not working
          #rgdal::setCPLConfigOption("GDAL_PAM_ENABLED", "FALSE")
          #setGDALconfig("GDAL_PAM_ENABLED", "FALSE")
          
          writeRaster(extracted_variable, filename = output_filename, overwrite = TRUE)
          #for some reason this is still writing the aux file as well as the tif file
          #consider adding a line here that removes the .aux file?
          # Check for and remove .tif.aux.json files
          aux_files <- list.files(path = var_output_dir, pattern = "\\.tif\\.aux\\.json$")
          for (aux_file in aux_files) {
            file.remove(file.path(var_output_dir, aux_file))
          }
          
          # Print a message to indicate the progress
          #cat("Saved variable:", short_name, "in folder:", var_output_dir, "\n")
          
  }
  
  # Close the original raster data set
  rm(grib)
  rm(grib.masked)
  unlink(dest_file)
  
}
