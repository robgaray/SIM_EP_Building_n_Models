# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of case 21: the residential building of case 20,
# simulated over consecutive real years (by default 2023 to 2025,
# from first_year to last_year of 10_Simulation.csv), leap days
# included, with weather files of several real years, such as the
# ten-year ERA5 files (2016 to 2025). The weather files are those
# that the user has copied into 11_Weather_Files/02_Multi_Year/
# (the ten-year file of Bilbao is kept there as an example), and
# they are cut to the years of the simulation. It runs the scripts of
# 21_Residential_Building_Multi_Year/04_Scripts/ in order: the
# selection of the weather files, the simulation, with heating and
# cooling capacities sized for the climate of each weather file,
# and the treatment of its results.
# -------------------------------------------------------------
# Inputs
#   21_Residential_Building_Multi_Year/02_Config/: the configuration files of
#     the part
#   The selected weather files, in 11_Weather_Files/02_Multi_Year/
# -------------------------------------------------------------
# Outputs
#   In 21_Residential_Building_Multi_Year/90_Output/:
#   - 02_Series/: the series of each weather file, as CSV and RDS
#   - 03_Summary/: the annual summary of every weather file, and
#     the tables of EnergyPlus
#   - 00_Model/: the model with the years of the simulation, its
#     copy for each weather file, with the heating and cooling
#     capacities sized for its climate, and the weather files cut
#     to the years of the simulation (removed with the files of
#     EnergyPlus)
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
#   source(file.path("21_Residential_Building_Multi_Year", "Main.R"))
# or, from a terminal:
#   Rscript 21_Residential_Building_Multi_Year/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("21_Residential_Building_Multi_Year", "04_Scripts", "01_initiation.R"), echo = TRUE)
}

# -------------------------------------------------------------
# 2. Weather selection
# 02_weather_selection.R lists the weather files that the model is
# simulated with, from the configuration, finds them in the folder
# of multi-year weather files, and cuts them to the years of the
# simulation.
# -------------------------------------------------------------
{
  source(file.path("21_Residential_Building_Multi_Year",
                   "04_Scripts",
                   "02_weather_selection.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 3. Simulation
# 03_simulation.R writes the model with the years of the
# simulation, checks EnergyPlus and the model, sizes the heating
# and cooling capacities for the mean degree-days of each weather
# file, and simulates the model with these capacities once per
# weather file, several at a time.
# -------------------------------------------------------------
{
  source(file.path("21_Residential_Building_Multi_Year",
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
  source(file.path("21_Residential_Building_Multi_Year",
                   "04_Scripts",
                   "04_results.R"),
         echo = TRUE)
}
