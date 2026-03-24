######################################################################

library(lubridate)
library(raster)
#library(rgdal)
library(foreach)
library(doParallel)
library(jsonlite)
library(ncdf4)
library(sf)
library(terra)
library(tidyverse)


##################################################################################################################################
#source("K:/scripts/HRRR/build.hrrr.urls.R")
source("K:/scripts/HRRR/generate_date_list.R")
source("K:/scripts/HRRR/convert_to_UTC.R")
source("K:/scripts/HRRR/build_urls.R")
#source("K:/scripts/HRRR/generate_daily_urls.R")
#source("K:/scripts/HRRR/generate_hourly_urls.R")
source("K:/scripts/HRRR/generate_backup_url.R")
source("K:/scripts/HRRR/download_urls.R")
source("K:/scripts/HRRR/try_download.R")
#source("K:/scripts/HRRR/download_and_check.R")
source("K:/scripts/HRRR/process.grib2.and.save.R")


#################################################################################################################################
#################################################################################################################################



#Load CA Shape file which is used for clipping in the process_grib2_and_save() function
CAbound = read_sf('K:/shapefiles/california-air-resources-board-air-basin-boundaries/CaAirBasin.shp')

#crop to CA boundary, this object is specified in MAIN.HRRR.R
CAbound = st_transform(CAbound, "+proj=lcc +lat_1=30 +lat_2=60 +lat_0=37 +lon_0=-120.5 +ellps=GRS80") #Lambert

# Add a 20 km buffer to CAbound
CAbound <- st_buffer(CAbound, dist = 20000) # Distance is in meters


##########################################################################

# Base URL
base_url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr."
backup_base_url <- "https://pando-rgw01.chpc.utah.edu/hrrr/sfc/"

# Input start date and end date
start_date <- "20180101"  # Replace this with your desired start date YYYYMMDD
end_date <- "20251231"    # Replace this with your desired end date YYYYMMDD

folder_path <- "K:/data/HRRR/Temp" #include a folder path, any variable is fine
#to check what day_hours have already been processed, 
#so don't have to process those dates again
#This gets used in the generate_date_list() function

# Generate the date list
#this makes a list of dates to process, excluding the dates that are in folder_path, which are dates that are already processed
unprocessed_date_hours <- generate_date_list(start_date, end_date, folder_path)
#unprocessed_date_hours <- unprocessed_date_hours[1:30]

# Apply conversion to UTC to all unprocessed files (utc is 8 hours ahead of PT)
unprocessed_date_hours_utc <- convert_to_utc(unprocessed_date_hours)
#unprocessed_date_hours_utc <- unprocessed_date_hours_utc[1:10]
print(unprocessed_date_hours_utc)

# Generate partial URLs using base URL and date list
#these will form the base for building the hourly urls, which will be used for the download
urls <- build_urls(unprocessed_date_hours_utc, base_url)
print(urls)


#### Set up temporary folder in the desktop for processing HRRR files ###

# Function to detect the desktop path
home_dir <- Sys.getenv("USERPROFILE") # Works for Windows systems
desktop_path <- file.path(home_dir, "Desktop")

# Create a new folder on the desktop
HRRR_temp_path <- file.path(desktop_path, "HRRR_temp")

# Check if the folder already exists; if not, create it
if (!dir.exists(HRRR_temp_path)) {
  dir.create(HRRR_temp_path)
  message("Folder 'HRRR_temp' has been created on your desktop.")
} else {
  message("Folder 'HRRR_temp' already exists on your desktop.")
}


##################################################################################################################################
##################################################################################################################################
# Iterate through the list of URLs - downloading and processing for each link

#first get the length of urls
length(urls)


#do a quick time check:
#this suggests about 1 file in 15.7 seconds
#(reading it, subsetting layers, projecting, croping/masking, writing 12 rasters)
system.time({
  downloaded_file <- download_and_check(urls[500], HRRR_temp_path)
  process_grib2_and_save(downloaded_file, HRRR_temp_path, CAbound)
})


#example url 
#url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr.20180101/conus/hrrr.t00z.wrfsfcf00.grib2"

#######################################################
#100 file batch test
#################################
test_urls <- urls[5000:5100]

### print number of cores available for parallel processing
num_cores <- detectCores() - 3  # Use three less than the total cores to leave one free
cl <- makeCluster(num_cores)
registerDoParallel(cl)

system.time({
  results <- foreach(
    i = seq_along(test_urls),
    .packages = c("raster","ncdf4","terra","tidyverse","lubridate","sf")
  ) %dopar% {
    
    url <- test_urls[i]
    
    tryCatch({
      downloaded_file <- download_and_check(url, HRRR_temp_path)
      if (!is.null(downloaded_file)) {
        process_grib2_and_save(downloaded_file, HRRR_temp_path, CAbound)
      }
      paste("done", i)
    }, error = function(e) {
      paste("error", i, conditionMessage(e))
    })
  }
})
# Stop the cluster
stopCluster(cl)
table(sub(" .*", "", results))

### RESULTS ###
#Test indicates 101 files in 398.43 seconds
#Thats 3.94 seconds per file, 15.2 files per minute, 913 files per hour
length(urls)
#is 17754
17754/913 = 19.4 hours total time

##################################
## Full Loop ##
#########################################################################
### print number of cores available for parallel processing
num_cores <- detectCores() - 3  # Use three less than the total cores to leave one free
cl <- makeCluster(num_cores)
registerDoParallel(cl)

foreach(
  url = urls,
  .packages = c("raster", "ncdf4", "terra", "tidyverse", "lubridate", "sf")
) %dopar% {
  
  tryCatch({
    downloaded_file <- download_and_check(url, HRRR_temp_path)
    
    if (!is.null(downloaded_file)) {
      process_grib2_and_save(downloaded_file, HRRR_temp_path, CAbound)
    }
    
    gc(verbose = FALSE)
    NULL
    
  }, error = function(e) {
    message("Failed for URL: ", url, " | ", conditionMessage(e))
    gc(verbose = FALSE)
    NULL
  })
}
                        
# Stop the cluster
stopCluster(cl)




##################################################################################
#Here is a regular for loop (easier to trouble shoot than the parallel loop)                        
################################################################################

# Initialize the list to store failed URLs
failed_urls <- list()
url <- urls[1]

# Loop through URLs

for (url in urls) {
  cat("Processing URL:", url, "\n")
  
  downloaded_file <- download_and_check(url, HRRR_temp_path)
  
  if (!is.null(downloaded_file)) {
    # Process the file if download succeeds
    process_grib2_and_save(downloaded_file, HRRR_temp_path, CAbound)
  } else {
    # Log the failed URL to the list
    cat("Skipping processing due to download failure. Logging failed URL.\n")
    failed_urls <- append(failed_urls, url)
  }
}

# Print the failed URLs for reference
if (length(failed_urls) > 0) {
  cat("The following URLs failed to download:\n")
  print(failed_urls)
} else {
  cat("All downloads succeeded.\n")
}



### Removing Storage. The loop above will sometimes fail if storage is full. This is typically in temporary storage.
#A couple ways to deal with this:
  # gc() # this function will clear unused R memory
  #If necessary, go to "D:\Users\lsalvato\AppData\Local\Temp" drive
  #and manually delete anything that starts with Rtmp
