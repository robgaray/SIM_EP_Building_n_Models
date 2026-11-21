# -------------------------------------------------------------
# Script: 02_weather_files.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Pairs each multi-year weather file of 12_Multi_Year_Data/ with
# the typical-year (TMYx) weather file of the same station in
# 11_Standard_Climate_Files/.
# -------------------------------------------------------------
# Inputs
#   paths : list, from 01_initiation.R
#   The catalogues of 11_Standard_Climate_Files/ and of
#   12_Multi_Year_Data/90_Output/02_Weather/.
# -------------------------------------------------------------
# Outputs
#   weather_pairs : data frame. One row per multi-year file, with
#                   the columns name, city, country, typical_file
#                   and multi_year_file.
# -------------------------------------------------------------
# Code outline
# 1. Read the catalogues and pair the files
# -------------------------------------------------------------
# Usage instructions
# Run by 50_Weather_Analysis/Weather_Analysis.R, after
# 01_initiation.R:
#   source(file.path("50_Weather_Analysis",
#                    "04_Scripts",
#                    "02_weather_files.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Read the catalogues and pair the files
# match_weather_files finds the TMYx file of the station of each
# multi-year file.
# -------------------------------------------------------------
{
  weather_pairs <- match_weather_files(
    standard_catalogue   = read_config_table(
      file = paths$standard_catalogue_file
    ),
    multi_year_catalogue = read_config_table(
      file = paths$multi_year_catalogue_file
    )
  )

  message(nrow(weather_pairs), " pairs of weather files")
}
