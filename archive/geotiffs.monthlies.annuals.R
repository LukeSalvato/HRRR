#geotiffs.monthlies.annuals.R

#This script takes the CA-domain GeoTIFFs for TROPOMI CH4 and averages across months and years
#to create monthly and annual CA-domain GeoTIFFs.

## load required packages
library(terra)
library(sf)

## set product name
product = 'TROPOMI_CH4'


## GeoTIFF directories:
gtif.dir = paste("K:/data/",product,"/GeoTIFFs/",sep="")

month.dir <- paste(gtif.dir,'monthlies/',sep='')
dir.create(month.dir, showWarnings = FALSE)

year.dir <- paste(gtif.dir,'annuals/',sep='')
dir.create(year.dir, showWarnings = FALSE)



## pull out GeoTIFF files of interest
gtif.files = list.files(gtif.dir)
gtif.files = gtif.files[which(substr(gtif.files,10,16)=='TROPOMI')]

# only grab the ones that are CA domain
filename0 = gtif.files[1]
gtif.files = gtif.files[which(substr(gtif.files,(nchar(filename0)-12),(nchar(filename0)-11))=='CA')]



#####monthlies#####

#figure out which months are of interest
months.int = unique(substr(gtif.files,1,6))


month.done = list.files(month.dir, recursive = T)

## filter out the monthlies that have already been done
if(length(month.done)>0){
  months.done = unique(substr(month.done,6,11))
  months.int = months.int[-match(months.done,months.int)]
}


## make sure the GeoTIFF filenames of interest are only for the months of interest
gtif.files.monthlies = gtif.files[which(substr(gtif.files,1,6) %in% months.int)]


## make sure only full months are used for the calculation
####here we should match the month to the number of days of the month, and account for Feb (and leap year)

## check if first month is complete; if not, exclude
first.day = substr(gtif.files.monthlies[1],1,8)

if(substr(first.day,7,8)!='01'){
  months.int = months.int[2:length(months.int)]
}


## check if last month is complete; if not, exclude
last.day = substr(gtif.files.monthlies[length(gtif.files.monthlies)],7,8)
last.month = substr(gtif.files.monthlies[length(gtif.files.monthlies)],5,6)
last.year = substr(gtif.files.monthlies[length(gtif.files.monthlies)],1,4)

if(last.month == '01' | last.month == '03' | last.month == '05' | last.month == '07' | last.month == '08' | last.month == '10' | last.month == '12'){
  if(last.day!='31'){
    months.int = months.int[1:(length(months.int)-1)]
  }
}else if(last.month == '04' | last.month == '06' | last.month == '09' | last.month == '11'){
  if(last.day!='30'){
    months.int = months.int[1:(length(months.int)-1)]
  }
}else{ #February
  if(as.numeric(last.year)%%4==0){ #leap year
    if(last.day!='29'){
      months.int = months.int[1:(length(months.int)-1)]
    }
  }else{ #not a leap year
    if(last.day!='28'){
      months.int = months.int[1:(length(months.int)-1)]
    }
  }
}


## again make sure the GeoTIFF filenames of interest are only for the months of interest
gtif.files.monthlies = gtif.files.monthlies[which(substr(gtif.files.monthlies,1,6) %in% months.int)]


## create folders for every year of interest
years.int = unique(substr(months.int,1,4))

for(i in 1:length(years.int)){
  month.yrs.dir = paste(month.dir,'/',years.int[i],sep='')
  dir.create(month.yrs.dir, showWarnings = FALSE)
}


## loop through the months of interest and take the average of those files

for(i in 1:length(months.int)){
  #select correct GeoTIFF files for the month
  gtif.files.month = gtif.files.monthlies[which(substr(gtif.files.monthlies,1,6) == months.int[i])]
  
  year = substr(months.int[i],1,4)
  
  #open correct GeoTIFF files as a raster and add them to allrast list
  allrast = list()
  for(j in 1:length(gtif.files.month)){
    f <- paste(gtif.dir,gtif.files.month[j],sep='')
    allrast[[j]] <- rast(f)
  }
  
  #take the average of allrast
  raster.avg <- do.call(mean, c(allrast, list(na.rm = TRUE)))
  
  #save
  dir <- paste(month.dir,year,'/',sep='')
  writeRaster(raster.avg,paste(dir,months.int[i],'_',product,'_monthly_CA.tif',sep=''),overwrite=TRUE)
  
}




#####annuals#####


#figure out which years are of interest
years.int = unique(substr(gtif.files,1,4))


year.done = list.files(year.dir)

## filter out the annuals that have already been done
if(length(year.done)>0){
  years.done = unique(substr(year.done,1,4))
  years.int = years.int[-match(years.done,years.int)]
}


## make sure the GeoTIFF filenames of interest are only for the years of interest
gtif.files.annuals = gtif.files[which(substr(gtif.files,1,4) %in% years.int)]



## make sure only full years are used for the calculation

## check if first year is complete; if not, exclude
first.day = substr(gtif.files.annuals[1],1,8)

if(substr(first.day,5,8)!='0101'){
  
  if(length(years.int)==1){
    years.int = c()
  }else{
    years.int = years.int[2:length(years.int)]
  }
}


## check if last year is complete; if not, exclude
last.day = substr(gtif.files.annuals[length(gtif.files.annuals)],1,8)

if(substr(last.day,5,8)!='1231'){
  if(length(years.int)==0 | length(years.int)==1){
    years.int = c()
  }else{
    years.int = years.int[1:(length(years.int)-1)]
  }
  
}


if(length(years.int)==0){
  #do nothing if there are no years of interest
}else{
  
  ## again make sure the GeoTIFF filenames of interest are only for the years of interest
  gtif.files.annuals = gtif.files.annuals[which(substr(gtif.files.annuals,1,4) %in% years.int)]
  
  
  ## loop through the years of interest and take the average of those files
  
  for(i in 1:length(years.int)){
    #select correct GeoTIFF files for the month
    gtif.files.year = gtif.files.annuals[which(substr(gtif.files.annuals,1,4) == years.int[i])]
    
    
    #open correct GeoTIFF files as a raster and add them to allrast list
    allrast = list()
    for(j in 1:length(gtif.files.year)){
      f <- paste(gtif.dir,gtif.files.year[j],sep='')
      allrast[[j]] <- rast(f)
    }
    
    #take the average of allrast
    raster.avg <- do.call(mean, c(allrast, list(na.rm = TRUE)))
    
    #save
    writeRaster(raster.avg,paste(year.dir,years.int[i],'_',product,'_annual_CA.tif',sep=''),overwrite=TRUE)
    
  }
  
}

