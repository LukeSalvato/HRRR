############################################################################################################################
#########################################    Build URLS for HRRR data downloads    #########################################
############################################################################################################################
# download urls are built from this site: https://home.chpc.utah.edu/~u0553130/Brian_Blaylock/cgi-bin/hrrr_download.cgi
# downloading files for every hour of each day, the model initialization run.
# hover curser over links to see URL in bottom left of Chrome browser

##########################################################################################
######################################## function ########################################
##########################################################################################

start_date <- "20180101"
end_date <- "20180102"   
base_url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr."

#example url: "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t00z.wrfsfcf00.grib2"
folder_path <- "K:/data/HRRR/old/Temp/daily" 

generate_urls <- function(base_url, start_date, end_date, folder_path) {
  # Function to generate a list of dates between start and end dates
  
  
  generate_date_list <- function(start_date, end_date, folder_path) {
    # Convert input strings to Date objects
    start_date <- as.Date(start_date, format = "%Y%m%d")
    end_date <- as.Date(end_date, format = "%Y%m%d")
    
    # Generate the sequence of all dates between start_date and end_date
    all_dates <- seq.Date(from = start_date, to = end_date, by = "day")
    
    # List all files in the folder
    file_names <- list.files(folder_path)
    
    # Extract the dates from file names (assuming the format is YYYYMMDD_Temp_mean)
    file_dates <- as.Date(substr(file_names, 1, 8), format = "%Y%m%d") %>% unique()
    
    # Identify missing dates
    missing_dates <- setdiff(all_dates, file_dates)
    
    # Convert `missing_dates` explicitly to Date objects (if not empty) before formatting
    if (length(missing_dates) > 0) {
      missing_dates <- as.Date(missing_dates, origin = "1970-01-01")
      missing_dates_formatted <- format(missing_dates, "%Y%m%d")
      return(missing_dates_formatted)
    } else {
      # If no missing dates, return an empty character vector
      return(character(0))
    }
  }
  

  
  # Generate the date list
  date_list <- generate_date_list(start_date, end_date, folder_path)
  
  # Generate URLs using base URL and date list
  date_urls <- generate_urls(base_url, date_list)
  
  
  # Generate hourly URLs for each date URL
  hourly_urls <- generate_hourly_urls_list(date_urls)
  
  return(hourly_urls)
}


