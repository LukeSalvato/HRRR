#date_hour <- "20180102_06"


convert_to_utc <- function(date_hour_list) {
  # Load required package
  #library(lubridate)
  
  # Convert each date_hour to UTC
  date_hour_utc_list <- unname(sapply(date_hour_list, function(date_hour) {
    # Extract the date (YYYYMMDD) and hour (HH)
    date <- substr(date_hour, 1, 8)
    hour <- substr(date_hour, 10, 11)
    
    # Create a POSIXct object in Pacific Time
    datetime_pacific <- as.POSIXct(paste0(date, " ", hour, ":00:00"), format = "%Y%m%d %H:%M:%S", tz = "America/Los_Angeles")
    
    # Convert to UTC
    datetime_utc <- with_tz(datetime_pacific, tzone = "UTC")
    
    # Return the formatted UTC date and hour
    paste0(format(datetime_utc, "%Y%m%d"), "_", format(datetime_utc, "%H"))
  }))
  
  return(date_hour_utc_list)
}
