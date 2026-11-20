# -------------------------------------------------------------
# Script: 05_weather_selection.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list of weather files that the model is simulated
# with: those of the weather selection with run = 1, with the
# path of their .epw file and their time zone, taken from the
# catalogue of weather files shared by every model.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   11_Standard_Climate_Files/00_Weather_files.csv: the catalogue of
#     weather files
# -------------------------------------------------------------
# Outputs
#   weather_runs : data frame. One row per weather file simulated,
#                  with the columns:
#                  - name: the name of the folder of the file
#                  - city: the city it stands for
#                  - weather_file: the path of its .epw file
#                  - time_zone: the time zone of the station [h]
# -------------------------------------------------------------
# Code outline
# 1. Read the catalogue of weather files
# 2. Select the weather files
# -------------------------------------------------------------
# Usage instructions
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R,
# after 04_occupancy_figures.R:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "04_Scripts",
#                    "05_weather_selection.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Read the catalogue of weather files
# The catalogue has the layout of a configuration table, with a
# row of units under its header.
# -------------------------------------------------------------
{
  weather_catalogue <- read_config_table(
    file = paths$weather_catalogue_file
  )
}

# -------------------------------------------------------------
# 2. Select the weather files
# select_weather_runs keeps the weather files with run = 1, and
# stops the execution if the selection names a file that is not
# in the catalogue or on disk.
# -------------------------------------------------------------
{
  weather_runs <- select_weather_runs(
    selection      = parameters$weather_selection,
    catalogue      = weather_catalogue,
    weather_folder = paths$weather_folder
  )

  message(nrow(weather_runs), " weather file(s) selected: ",
          paste(weather_runs$name, collapse = ", "))

  rm(list = c("weather_catalogue"))
}
