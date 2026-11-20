# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of 12_Multi_Year_Data: it builds the multi-year
# EnergyPlus weather files of the locations of the standard
# weather files, from the hourly ERA5 reanalysis of the Climate
# Data Store of Copernicus. It runs the scripts of
# 12_Multi_Year_Data/04_Scripts/ in order.
# It needs the environment variables CDSAPI_URL and CDSAPI_KEY,
# with the address of the CDS API and a personal access token
# whose account has accepted the licence of ERA5.
# -------------------------------------------------------------
# Inputs
#   12_Multi_Year_Data/02_Config/: the configuration files of the
#     part
#   11_Standard_Climate_Files/: the catalogue of the standard
#     weather files, and their .ddy and .stat files
# -------------------------------------------------------------
# Outputs
#   In 12_Multi_Year_Data/90_Output/:
#   - 01_ERA5/: the ERA5 series of each location
#   - 02_Weather/: the multi-year weather files and their
#     catalogue
# -------------------------------------------------------------
# Code outline
# 1. Initiation
# 2. Locations
# 3. Download
# 4. Weather files
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, which is the working
# directory when the RStudio project of the repository is open:
#   source(file.path("12_Multi_Year_Data", "Main.R"))
# or, from a terminal:
#   Rscript 12_Multi_Year_Data/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("12_Multi_Year_Data", "04_Scripts", "01_initiation.R"), echo = TRUE)
}

# -------------------------------------------------------------
# 2. Locations
# 02_locations.R lists the locations of the standard weather
# files, without the excluded ones.
# -------------------------------------------------------------
{
  source(file.path("12_Multi_Year_Data",
                   "04_Scripts",
                   "02_locations.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 3. Download
# 03_download.R downloads the ERA5 series of every location that
# is not downloaded yet.
# -------------------------------------------------------------
{
  source(file.path("12_Multi_Year_Data",
                   "04_Scripts",
                   "03_download.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 4. Weather files
# 04_weather_files.R builds the multi-year weather file of every
# location and writes their catalogue.
# -------------------------------------------------------------
{
  source(file.path("12_Multi_Year_Data",
                   "04_Scripts",
                   "04_weather_files.R"),
         echo = TRUE)
}
