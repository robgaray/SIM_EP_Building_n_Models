# -------------------------------------------------------------
# Script: Weather_Analysis.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of the analysis of the weather files: it compares,
# for every location, the multi-year weather files of
# 12_Multi_Year_Data/ (ERA5, each year and all years together)
# with the typical year (TMYx) of the same station in
# 11_Standard_Climate_Files/, month by month, through the
# percentiles of the hourly dry bulb temperature and of the daily
# global horizontal irradiation. The multi-year files shall be
# built first, with 12_Multi_Year_Data/Main.R.
# -------------------------------------------------------------
# Inputs
#   50_Weather_Analysis/02_Config/: the configuration of the
#     analysis
#   11_Standard_Climate_Files/ and
#   12_Multi_Year_Data/90_Output/02_Weather/: the weather files
#     and their catalogues
# -------------------------------------------------------------
# Outputs
#   In 50_Weather_Analysis/90_Output/:
#   - 01_Tables/: the percentiles, the differences and their
#     summary by month
#   - 02_Figures/: the graph of each location and the summary
#     graphs
# -------------------------------------------------------------
# Code outline
# 1. Initiation
# 2. Weather files
# 3. Percentiles
# 4. Figures
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository:
#   Rscript 50_Weather_Analysis/Weather_Analysis.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("50_Weather_Analysis",
                   "04_Scripts",
                   "01_initiation.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 2. Weather files
# 02_weather_files.R pairs each multi-year file with the TMYx
# file of its station.
# -------------------------------------------------------------
{
  source(file.path("50_Weather_Analysis",
                   "04_Scripts",
                   "02_weather_files.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 3. Percentiles
# 03_percentiles.R computes the monthly percentiles, their
# differences with the typical year and their summary.
# -------------------------------------------------------------
{
  source(file.path("50_Weather_Analysis",
                   "04_Scripts",
                   "03_percentiles.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 4. Figures
# 04_figures.R draws the graph of each location and the summary
# graphs.
# -------------------------------------------------------------
{
  source(file.path("50_Weather_Analysis",
                   "04_Scripts",
                   "04_figures.R"),
         echo = TRUE)
}
