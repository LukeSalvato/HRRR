############################################################################################################################
#########################################    Build URLS for HRRR data downloads    #########################################
############################################################################################################################
# download urls are built from this site: https://home.chpc.utah.edu/~u0553130/Brian_Blaylock/cgi-bin/hrrr_download.cgi
# downloading files for every hour of each day, the model initialization run.
# hover curser over links to see URL in bottom left of Chrome browser

##########################################################################################
######################################## function ########################################
##########################################################################################


generate_urls <- function(base_url, start_date, end_date) {
  # Function to generate a list of dates between start and end dates
  
  
  generate_date_list <- function(start_date, end_date) {
    # Convert input strings to Date objects
    start_date <- as.Date(start_date, format = "%Y%m%d")
    end_date <- as.Date(end_date, format = "%Y%m%d")
    
    # Initialize an empty vector to store the dates
    date_list <- vector("character")
    
    # Loop through dates and generate the list
    current_date <- start_date
    while (current_date <= end_date) {
      # Append current date to the list
      date_list <- c(date_list, format(current_date, "%Y%m%d"))
      
      # Move to the next day
      current_date <- current_date + 1
    }
    
    return(date_list)
  }
  
  
  # Function to generate URLs using base URL and date list
  generate_urls <- function(base_url, date_list) {
    urls <- paste0(base_url, date_list)
    return(urls)
  }
  
  # Generate the date list
  date_list <- generate_date_list(start_date, end_date)
  
  # Generate URLs using base URL and date list
  date_urls <- generate_urls(base_url, date_list)
  
  # Function to generate hourly URLs
  generate_hourly_urls_list <- function(date_urls) {
    hourly_urls <- vector("character")
    for (url in date_urls) {
      for (i in 0:23) {
        hourly_urls <- c(hourly_urls, paste0(url, "/hrrr.t", sprintf("%02d", i), "z.wrfsfcf00.grib2"))
      }
    }
    return(hourly_urls)
  }
  
  # Generate hourly URLs for each date URL
  hourly_urls <- generate_hourly_urls_list(date_urls)
  
  return(hourly_urls)
}


