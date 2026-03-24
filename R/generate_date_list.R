############################################################################################################################
#########################################    Build URLS for HRRR data downloads    #########################################
############################################################################################################################
# download urls are built from this site: https://home.chpc.utah.edu/~u0553130/Brian_Blaylock/cgi-bin/hrrr_download.cgi
# downloading files for every hour of each day, the model initialization run.
# hover curser over links to see URL in bottom left of Chrome browser

##########################################################################################
######################################## function ########################################
##########################################################################################

#start_date <- "20180101"
#end_date <- "20180102"   
#base_url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr."
#folder_path <- "K:/data/HRRR/Temp" 

#example complete url: "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t00z.wrfsfcf00.grib2"
generate_date_list <- function(start_date, end_date, folder_path){
# Generate a sequence of dates
dates <- seq.Date(as.Date(start_date, "%Y%m%d"), as.Date(end_date, "%Y%m%d"), by = "day")

# Generate hours for each date
hours <- sprintf("%02d", 0:23)  # Create a list of hours from 00 to 23

# Create a list with dates and hours
date_hour_list <- unlist(lapply(dates, function(date) {
  paste0(format(date, "%Y%m%d"), "_", hours)
}))

# Get a list of files in the folder
file_list <- list.files(path = folder_path, pattern = "\\.tif$", full.names = FALSE)

# Extract date and hour from file names (e.g., "20180212_09_Temp.tif" -> "20180212_09")
file_dates_hours <- sub("_Temp\\.tif$", "", file_list)

# Find missing files
missing_date_hours <- setdiff(date_hour_list, file_dates_hours)

return(missing_date_hours)
}

# Print the result
#missing_files_utc



#########################################
