library(terra)

download.file("https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231017/hrrr.t00z.wrfsfcf06.grib2", 
              destfile = "C:/Users/lsalvato/Documents/HRRR/grib2_files/test00", 
              mode="wb")


https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20200101/hrrr.t07z.wrfsfcf00.grib2


stack <- terra::rast("~/test")
names(stack)



## get temp at 2m height
temp <- terra::rast("~/test")[[71]]
#pbl <- terra::rast("~/test")[[153]] #"SFC=Ground or water surface; Planetary boundary layer height [m]"                                                                                         
#I think use this approach below to ensure we get the correct variables:
pbl <- terra::rast("~/test")[[which(names(stack)=="SFC=Ground or water surface; Planetary boundary layer height [m]")]]


plot(pbl)
plot(temp)

###############################################

download.file("https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231012/hrrr.t00z.wrfsfcf00.grib2", 
              destfile = "C:/Users/lsalvato/Documents/HRRR/grib2_files/test1", 
              mode="wb")

download.file("https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231012/hrrr.t01z.wrfsfcf00.grib2", 
              destfile = "C:/Users/lsalvato/Documents/HRRR/grib2_files/test2", 
              mode="wb")

download.file("https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231012/hrrr.t05z.wrfsfcf00.grib2", 
              destfile = "C:/Users/lsalvato/Documents/HRRR/grib2_files/test3", 
              mode="wb")

download.file("https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20231012/hrrr.t12z.wrfsfcf00.grib2", 
              destfile = "C:/Users/lsalvato/Documents/HRRR/grib2_files/test4", 
              mode="wb")


library(terra)

# Load your raster objects (replace with your own raster objects)
#raster00 <- rast("C:/Users/lsalvato/Documents/HRRR/grib2_files/test00")
raster1 <- rast("C:/Users/lsalvato/Documents/HRRR/grib2_files/test1")
raster2 <- rast("C:/Users/lsalvato/Documents/HRRR/grib2_files/test2")
raster3 <- rast("C:/Users/lsalvato/Documents/HRRR/grib2_files/test3")
raster4 <- rast("C:/Users/lsalvato/Documents/HRRR/grib2_files/test4")

# Get the variable names from each raster object
#names_raster00 <- names(raster00)
names_raster1 <- names(raster1)
names_raster2 <- names(raster2)
names_raster3 <- names(raster3)
names_raster4 <- names(raster4)

# Combine the variable names into a single list
all_names <- c(names_raster1, names_raster2, names_raster3)

# Find the unique variable names
unique_names <- unique(all_names)

# Find the variable names that are not common across all raster objects
names_not_common <- unique_names[!unique_names %in% names_raster1 | !unique_names %in% names_raster2 | !unique_names %in% names_raster3]

# Print the variable names that are not common
cat("Variable names not common across all raster objects:\n")
cat(names_not_common, sep = "\n")


#raster00[["SFC=Ground or water surface; 01 hr Total precipitation [kg/(m^2)]"]]
raster1[["SFC=Ground or water surface; 01 hr Total precipitation [kg/(m^2)]"]]
raster2[["SFC=Ground or water surface; 01 hr Total precipitation [kg/(m^2)]"]]
raster3[["SFC=Ground or water surface; 01 hr Total precipitation [kg/(m^2)]"]]
raster4[["SFC=Ground or water surface; 01 hr Total precipitation [kg/(m^2)]"]]



raster1[["2[m] HTGL=Specified height level above ground; Relative humidity [%]"]]
raster2[["2[m] HTGL=Specified height level above ground; Relative humidity [%]"]] 
raster3[["2[m] HTGL=Specified height level above ground; Relative humidity [%]"]] 
raster4[["2[m] HTGL=Specified height level above ground; Relative humidity [%]"]] 




# Define a function to check for variable names containing "precip"
check_precip_variable <- function(raster) {
  # Get the variable names from the raster
  variable_names <- names(raster)
  
  # Check if any variable name contains "precip"
  has_precip <- grepl("precip", variable_names, ignore.case = TRUE)
  
  if (any(has_precip)) {
    cat("Raster contains variable names with 'precip':\n")
    cat(variable_names[has_precip], sep = "\n")
  } else {
    cat("Raster does not contain variable names with 'precip'.\n")
  }
}

# Check each raster for variable names containing "precip"
cat("Checking raster 1:\n")
check_precip_variable(raster1)

cat("\nChecking raster 2:\n")
check_precip_variable(raster2)

cat("\nChecking raster 3:\n")
check_precip_variable(raster3)

cat("\nChecking raster 4:\n")
check_precip_variable(raster4)
