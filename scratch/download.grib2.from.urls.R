# Function to download a file from a URL and check the file size

#Example usage here with an example URL
#url <- "https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20200101/hrrr.t00z.wrfsfcf00.grib2"

#From Google:
#base_url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr."

#example url: 
url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t00z.wrfsfcf00.grib2"

#function available here for testing:
#download_and_check(url)

download_and_check <- function(url, retry = 100) {
  
  #start w attempt 0
  attempt <- 0
  
  # Extract the date and time info from URL
  date_info <- substr(url, 67, 74)
  time_info <- substr(url, 88, 89)
  
  # Combine date and time
  datetime_file <- paste(date_info, time_info, sep = "_")
  
  #Set the folder path (this is the temporary folder path where the downloads will be stored and then deleted, ie on desktop is fine)
  path <- "C:/Users/lsalvato/Desktop/HRRR/"
  #C:\Users\lsalvato\Documents\HRRR
  
  
  # Extract the filename from the URL
  dest_file <- paste0(path, datetime_file)
  
  
  while (attempt < retry) {
    attempt <- attempt + 1
    
    
   # cat(paste("Attempt", attempt, "downloading", datetime_file, "\n"))
    
    # Use try() to handle errors and retries
    result <- try({
      # Download the file
      #tmpfile <- tempfile(fileext = ".grib2")
      
      #To get the download.file to ignore SSL issues, set download method to curl
      # -k means don't verify cert, -L means follow redirects (important for some servers)
      options(download.file.method="curl", download.file.extra="-k -L")
      download.file(url, destfile = dest_file, mode = "wb")
      
      # Check the file size
      file_info <- file.info(dest_file)
      file_size <- file_info$size
      
      if (file_size > 1000) {
      #  cat(paste("Downloaded", url, "with file size", file_size, "bytes\n"))
        return(dest_file)
      } else {
       # cat(paste("File size is < 1 KB, file may not exist\n"))
      }
    }, silent = TRUE)
    
    # Check if the download was successful
    if (!inherits(result, "try-error")) {
      return(result)
    } else {
      #cat("Download failed.\n")
    }
    
    # Check if reached maximum attempts
    if (attempt == retry) {
      #cat("Reached maximum attempts. Moving to the next URL.\n")
      return(NULL)  # Or proceed to the next URL
    }
  }
  
  #cat("Failed to download after", retry, "attempts\n")
  return(NULL)
}
