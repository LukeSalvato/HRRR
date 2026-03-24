######################################################################

#library(lubridate)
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
source("K:/scripts/HRRR/build.hrrr.urls.R")
#source("K:/scripts/HRRR/make.extent.hrrr.R")
source("K:/scripts/HRRR/download.grib2.from.urls_AWS.R")
source("K:/scripts/HRRR/process.grib2.and.save_AWS.R")


#################################################################################################################################
#################################################################################################################################
# download urls are built from this site:
  # https://home.chpc.utah.edu/~u0553130/Brian_Blaylock/cgi-bin/hrrr_download.cgi


# Base URL
#base_url <- "https://pando-rgw01.chpc.utah.edu/hrrr/sfc/"
base_url <- "https://storage.googleapis.com/high-resolution-rapid-refresh/hrrr."

# Input start date and end date
start_date <- "20230101"  # Replace this with your desired start date YYYYMMDD
end_date <- "20241031"    # Replace this with your desired end date YYYYMMDD

# Generate urls using custom function
  # note that there are 24 urls per day (one per hour)
all_urls <- generate_urls(base_url, start_date, end_date)

# Display the generated list of hourly URLs, if you wish
print(all_urls)




#Load CA Shape file which is used for clipping in the process_grib2_and_save() function
CAbound = read_sf('K:/shapefiles/california-air-resources-board-air-basin-boundaries/CaAirBasin.shp')

#crop to CA boundary, this object is specified in MAIN.HRRR.R
CAbound = st_transform(CAbound, "+proj=lcc +lat_1=30 +lat_2=60 +lat_0=37 +lon_0=-120.5 +ellps=GRS80") #Lambert

# Add a 20 km buffer to CAbound
CAbound <- st_buffer(CAbound, dist = 20000) # Distance is in meters


##################################################################################################################################
##################################################################################################################################
# Iterate through the list of URLs - downloading and processing for each link

### print number of cores available for parallel processing
detectCores()
########### select number of cores to use for parallel processing
registerDoParallel(4)
#url = all_urls[1]

foreach(url = all_urls,
        .packages=c("raster", "ncdf4", "terra", "tidyverse", "sf"),
        .noexport = c("datetime_file", "dest_file", "path","grib","grib.masked","long_var_names","short_var_names","extraced_variable")) %dopar%{
                        
                         # cat("Processing URL:", url, "\n")
                          
                          downloaded_file <- download_and_check(url)
                          
                          if (!is.null(downloaded_file)) {
                            process_grib2_and_save(downloaded_file, CAbound)
                          } else {
                          #  cat("Skipping processing due to download failure.\n")
                            # Move to the next URL or perform other actions as needed
                          }
                        }

                        

##################################################################################
#Here is a regular for loop (easier to trouble shoot than the parallel loop)                        
for (url in all_urls) {
  cat("Processing URL:", url, "\n")
  
  downloaded_file <- download_and_check(url)
  
  if (!is.null(downloaded_file)) {
    process_grib2_and_save(downloaded_file, CAbound)
  } else {
    cat("Skipping processing due to download failure.\n")
    # Move to the next URL or perform other actions as needed
  }
}


### Removing Storage. The loop above will sometimes fail if storage is full. This is typically in temporary storage.
#A couple ways to deal with this:
  # gc() # this function will clear unused R memory
  #If necessary, go to "D:\Users\lsalvato\AppData\Local\Temp" drive
  #and manually delete anything that starts with Rtmp
