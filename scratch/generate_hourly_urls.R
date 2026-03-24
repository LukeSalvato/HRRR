# Function to generate hourly URLs
generate_hourly_urls_list <- function(date_urls) {
  hourly_urls <- vector("character")
  for (url in date_urls) {
    for (i in 0:23) {
      hourly_urls <- c(hourly_urls, paste0(url, "/conus/hrrr.t", sprintf("%02d", i), "z.wrfsfcf00.grib2"))
    }
  }
  return(hourly_urls)
}
