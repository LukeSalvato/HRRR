download_with_retries <- function(url, dest_file, max_retries = 20, min_file_size_kb = 1000) {
  # Set options for download method and additional curl parameters
  options(download.file.method = "curl", download.file.extra = "-k -L")
  
  attempt <- 0
  file_size_kb <- 0
  
  repeat {
    # Increment the attempt counter
    attempt <- attempt + 1
    
    # Download the file
    download.file(url, destfile = dest_file, mode = "wb")
    
    # Get file information
    file_info <- file.info(dest_file)
    
    # Check if the file exists and calculate its size (in KB)
    if (!is.na(file_info$size)) {
      file_size_kb <- file_info$size / 1024
    } else {
      file_size_kb <- 0
    }
    
    # Break the loop if the file size is sufficient or max retries are reached
    if (file_size_kb >= min_file_size_kb || attempt >= max_retries) {
      break
    }
    
    # Print retry message
    #message(sprintf("Attempt %d: File size %d KB is less than %d KB. Retrying...", 
     #               attempt, round(file_size_kb), min_file_size_kb))
  }
  
  if (file_size_kb < min_file_size_kb) {
    # Print failure message
    #message("Download failed after maximum retries with insufficient file size.")
    
    # Remove the destination file if it exists
    if (file.exists(dest_file)) {
      file.remove(dest_file)
    #  message(sprintf("Removed incomplete file: %s", dest_file))
    }
    
    # Return NULL to indicate failure
    return(NULL)
  } else {
   # message("Download succeeded.")
    # Return file information
    return(dest_file)
  }
}

## EXAMPLE USAGE
#url that should fail
# url <- "https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20180101/hrrr.t14z.wrfsfcf00.grib2"
# dest_file <- "C:/Users/lsalvato/Desktop/HRRR/20180101_14"
# Call the function
#file_info <- download_with_retries(url, dest_file)


# # Handle success or failure
# if (is.null(file_info)) {
#   message("Download failed. No file was saved.")
# } else {
#   print(file_info)
# }

