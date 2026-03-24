make.extent <- function(extent){
  
  coordinates(extent) <- ~lon.bounds+lat.bounds
  crs(extent) <- "+proj=longlat +datum=WGS84"
  extent <- project.to.lambert(extent)
  
  return(extent)
  
}


