process_grib2_and_save <- function(downloaded_file, HRRR_temp_path, CAbound) {
  
  grib <- NULL
  grib.masked <- NULL
  
  date_info <- sub(".*/(\\d{8})_.*", "\\1", downloaded_file)
  time_info <- sub(".*/\\d{8}_(\\d{2}).*", "\\1", downloaded_file)
  datetime_file <- paste(date_info, time_info, sep = "_")
  dest_file <- file.path(HRRR_temp_path, datetime_file)
  
  on.exit({
    rm(grib, grib.masked, envir = environment())
    if (file.exists(dest_file)) unlink(dest_file)
    gc(verbose = FALSE)
  }, add = TRUE)
  
  grib <- terra::rast(dest_file)
  
  desired_layers <- c(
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
  
  grib <- grib[[desired_layers]]
  grib <- terra::project(grib, "+proj=lcc +lat_1=30 +lat_2=60 +lat_0=37 +lon_0=-120.5 +ellps=GRS80")
  grib.masked <- terra::mask(terra::crop(grib, CAbound), CAbound)
  
  rm(grib)
  gc(verbose = FALSE)
  
  datetime_str <- paste(date_info, time_info, sep = "")
  datetime_utc <- as.POSIXct(datetime_str, format = "%Y%m%d%H", tz = "UTC")
  datetime_pacific <- format(datetime_utc, format = "%Y%m%d_%H", tz = "America/Los_Angeles")
  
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
  
  short_var_names <- c(
    "Temp", "RelHum", "UWind", "VWind", "WSpeed",
    "PrecipRate", "PrecipTotal", "PBLHeight", "PWater",
    "CloudCover", "DewPointTemp", "PotentialTemp"
  )
  
  output_dir <- "K:/data/HRRR"
  
  for (i in seq_along(long_var_names)) {
    long_name <- long_var_names[i]
    short_name <- short_var_names[i]
    
    var_output_dir <- file.path(output_dir, short_name)
    if (!dir.exists(var_output_dir)) dir.create(var_output_dir, recursive = TRUE)
    
    output_filename <- file.path(var_output_dir, paste0(datetime_pacific, "_", short_name, ".tif"))
    
    extracted_variable <- grib.masked[[long_name]]
    terra::writeRaster(extracted_variable, filename = output_filename, overwrite = TRUE)
    
    rm(extracted_variable)
  }
  
  rm(grib.masked)
  gc(verbose = FALSE)
}