# -------------------------------------------------------------
# Script: 02_locations.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Lists the locations of the multi-year weather files: those of
# the catalogue of standard weather files, without the excluded
# locations of the configuration.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   11_Standard_Climate_Files/00_Weather_files.csv: the catalogue
#     of standard weather files
# -------------------------------------------------------------
# Outputs
#   locations : data frame. One row per location, with the columns
#               name, city, country, latitude, longitude,
#               time_zone, elevation and standard_folder.
# -------------------------------------------------------------
# Code outline
# 1. Read the catalogue and select the locations
# -------------------------------------------------------------
# Usage instructions
# Run by 12_Multi_Year_Data/Main.R, after 01_initiation.R:
#   source(file.path("12_Multi_Year_Data",
#                    "04_Scripts",
#                    "02_locations.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Read the catalogue and select the locations
# select_locations leaves out the excluded locations and names
# the multi-year file of each other one.
# -------------------------------------------------------------
{
  standard_catalogue <- read_config_table(
    file = paths$standard_catalogue_file
  )

  locations <- select_locations(
    catalogue  = standard_catalogue,
    excluded   = parameters$excluded_locations,
    first_year = parameters$download$first_year,
    last_year  = parameters$download$last_year
  )

  message(nrow(locations), " locations")

  rm(list = c("standard_catalogue"))
}
