
#example date info
#date_info <-  "20220828"
#example of what this url should look like:
#https://pando-rgw01.chpc.utah.edu/hrrr/sfc/20220828/hrrr.t00z.wrfsfcf00.grib2



generate_backup_url <- function(backup_base_url, date_info, time_info) {
  # Function to generate a list of dates between start and end dates

  backup_url <- paste0(backup_base_url, date_info, "/hrrr.t", time_info, "z.wrfsfcf00.grib2")
  
  return(backup_url)
  }
  