# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of the part of the residential building of Bilbao.
# It runs the scripts of 20_Residential_Building/04_Scripts/ in
# order: the simulation of the EnergyPlus model of the part with
# the selected typical-year weather files, with heating and
# cooling capacities sized for the climate of each one, and the
# treatment of its results. The weather files are those that the user has
# copied into 11_Weather_Files/01_Typical_Years/.
# -------------------------------------------------------------
# Inputs
#   20_Residential_Building/02_Config/: the configuration files of
#     the part
#   The selected weather files, in
#   11_Weather_Files/01_Typical_Years/
# -------------------------------------------------------------
# Outputs
#   In 20_Residential_Building/90_Output/:
#   - 00_Model/: the model of each weather file, with the heating
#     and cooling capacities sized for its climate
#   - 02_Series/: the series of each weather file, as CSV and RDS
#   - 03_Summary/: the annual summary of every weather file, and
#     the tables of EnergyPlus
#   - 01_Raw/: the files of EnergyPlus, when keep_raw_output is 1
#     or when a run failed
# -------------------------------------------------------------
# Code outline
# 1. Initiation
# 2. Weather selection
# 3. Simulation
# 4. Results
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, which is the working
# directory when the RStudio project of the repository is open:
#   source(file.path("20_Residential_Building", "Main.R"))
# or, from a terminal:
#   Rscript 20_Residential_Building/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("20_Residential_Building", "04_Scripts", "01_initiation.R"), echo = TRUE)
}

# -------------------------------------------------------------
# 2. Weather selection
# 02_weather_selection.R lists the weather files that the model is
# simulated with, from the configuration, and finds them in the
# folder of typical-year weather files.
# -------------------------------------------------------------
{
  source(file.path("20_Residential_Building",
                   "04_Scripts",
                   "02_weather_selection.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 3. Simulation
# 03_simulation.R checks EnergyPlus and the model, sizes the
# heating and cooling capacities for the degree-days of each
# weather file, and simulates the model with these capacities once
# per weather file, several at a time.
# -------------------------------------------------------------
{
  source(file.path("20_Residential_Building",
                   "04_Scripts",
                   "03_simulation.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 4. Results
# 04_results.R keeps the output variables of each run, checks
# their ranges, and saves the series and the annual summary.
# -------------------------------------------------------------
{
  source(file.path("20_Residential_Building",
                   "04_Scripts",
                   "04_results.R"),
         echo = TRUE)
}
