url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180102/conus/hrrr.t14z.wrfsfcf00.grib2"

download_and_check <- function(url, retry = 10) {
  
  # Extract the date and time info from URL
  date_info <- substr(url, 67, 74)
  time_info <- substr(url, 88, 89)
  
  # Combine date and time
  datetime_file <- paste(date_info, time_info, sep = "_")
  
  # Set the folder path
  path <- "C:/Users/lsalvato/Desktop/HRRR/"
  
  # Define the destination file path
  dest_file <- paste0(path, datetime_file)
  
  
  # First attempt to download the original URL
  result <- try_download(url, dest_file, retry)
  
  if (is.null(result)) {
    # If original URL fails after retries, generate a backup URL
    backup_url <- generate_backup_url(backup_base_url, date_info, time_info)  # Assume this function generates the backup URL
    # Attempt to download from the backup URL
    result <- try_download(backup_url, dest_file, retry)
  }
  
  # Return the final result
  if (!is.null(result)) {
    return(result)
  } else {
    # Indicate that all download attempts failed
    return(NULL)
  }
}