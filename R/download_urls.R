download_and_check <- function(url, HRRR_temp_path, max_attempts = 20) {
  
  #example url
  #url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t00z.wrfsfcf00.grib2"
  
  #example url that maybe doesnt work
  #url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t14z.wrfsfcf00.grib2"
  #url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t08z.wrfsfcf00.grib2"
  
  # Extract the date and time info from URL
  date_info <- substr(url, 67, 74)
  time_info <- substr(url, 88, 89)
  
  # Combine date and time
  datetime_file <- paste(date_info, time_info, sep = "_")
  
  
  # Define the destination file path
  dest_file <- paste0(HRRR_temp_path, "/", datetime_file)
  
  
  # First attempt to download the original URL
  result <- download_with_retries(url, dest_file)
  
  if (is.null(result)) {
    # If original URL fails after retries, generate a backup URL
    backup_url <- generate_backup_url(backup_base_url, date_info, time_info)  # Assume this function generates the backup URL
    # Attempt to download from the backup URL
    result <- download_with_retries(backup_url, dest_file)
  }
  
  # Return the final result
  if (!is.null(result)) {
    return(result)
  } else {
    # Indicate that all download attempts failed
    return(NULL)
  }
}
