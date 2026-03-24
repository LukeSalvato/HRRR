# Define the base directory and folder names
base_directory <- "K:/data/HRRR/raster/v2"

folders <- c("Temp", 
             "RelHum", 
             "UWind", 
             "VWind", 
             "WSpeed",
             "PrecipRate",
             "PrecipTotal",
             "PBLHeight",
             "PWater",
             "CloudCover",
             "DewPointTemp",
             "PotentialTemp")

# Create each folder if it doesn't already exist
for (folder in folders) {
  dir.create(file.path(base_directory, folder), showWarnings = FALSE)
}


