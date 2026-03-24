
# Define the function
build_urls <- function(date_hours, base_url) {
  # Apply the URL creation logic to each date_hour
  urls <- sapply(date_hours, function(date_hour) {
    # Split the string by "_"
    split_info <- strsplit(date_hour, "_")[[1]]
    
    # Extract the date and hour
    date_info <- split_info[1]
    hour_info <- split_info[2]
    
    # Ensure hour_info is properly formatted as two digits
    hour_info <- sprintf("%02d", as.numeric(hour_info))
    
    # Create the URL
    paste0(base_url, date_info, "/conus/hrrr.t", hour_info, "z.wrfsfcf00.grib2")
  }, USE.NAMES = FALSE) # Disable names in the resulting vector
  
  return(urls)
}

# Example usage
# date_hours <- c("20180102_14", "20180102_15", "20180103_02", "20180103_13", 
#                 "20180105_09", "20180105_11", "20180107_00", "20180108_05", 
#                 "20180108_12", "20180109_13")
# base_url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr."
# urls <- build_urls(date_hours, base_url)
# 
# # Print the result
# print(urls)
