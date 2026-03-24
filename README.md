# HRRR Processing Workflow

This repository contains scripts for downloading, processing, and aggregating **HRRR (High-Resolution Rapid Refresh)** meteorological data into analysis-ready raster products.

---

## 📁 Repository Structure

```
HRRR/
├─ main/         # Primary scripts to run the workflow
├─ R/            # Helper functions used by the main script
├─ scratch/      # Experimental / testing scripts
├─ archive/      # Older or unused scripts (for reference)
├─ config/       # Configuration files (e.g., credentials)
├─ README.md
```

---

## 🚀 Workflow Overview

The workflow consists of two main steps:

### 1. Download and Process HRRR Data

Navigate to:

```
main/run_hrrr.R
```

This script:

- Generates date lists  
- Builds download URLs  
- Downloads HRRR GRIB2 files  
- Processes and converts them to GeoTIFF format  
- Clips data to California boundary  
- Writes hourly raster outputs  

---

### 2. Aggregate Hourly Data to Daily

Navigate to:

```
main/hrrr_hourly_to_daily.R
```

This script:

- Reads hourly GeoTIFF files  
- Aggregates data to daily resolution  

Aggregation rules:
- `PrecipTotal` → daily **sum**  
- all other variables → daily **mean**

---

## 🧩 Functions

All helper functions used in the workflow are located in:

```
R/
```

These include functions for:

- generating date lists  
- converting timestamps to UTC  
- building HRRR URLs  
- downloading data  
- processing GRIB2 files  

---

## 🔐 Notes

- Data is stored outside this repository (e.g., `K:/data/HRRR`)  
- Large raster files are excluded via `.gitignore`  
- Scripts in `scratch/` and `archive/` are not part of the active workflow  

---

## ⚙️ Requirements

R packages used include:

- `terra`
- `sf`
- `ncdf4`
- `tidyverse`
- `lubridate`
- `foreach`
- `doParallel`

---

## 📌 Future Improvements (optional)

- Integrate daily aggregation into the main workflow  
- Add logging and error handling  
- Standardize configuration into a single config file  