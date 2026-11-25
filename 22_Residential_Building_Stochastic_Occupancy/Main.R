# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of case 22: the residential building of case 20,
# with a stochastic occupancy of every apartment and of the
# retail unit. It runs the scripts of
# 22_Residential_Building_Stochastic_Occupancy/04_Scripts/ in
# order: it draws the occupancy, writes the model with it, draws
# its graphs, simulates the model with the selected typical-year
# weather files, with heating and cooling capacities sized for the
# climate of each one, and treats the results. The weather files are
# those that the user has copied into
# 11_Weather_Files/01_Typical_Years/.
# -------------------------------------------------------------
# Inputs
#   22_Residential_Building_Stochastic_Occupancy/02_Config/:
#     the configuration files of the part
#   The selected weather files, in
#   11_Weather_Files/01_Typical_Years/
# -------------------------------------------------------------
# Outputs
#   In 22_Residential_Building_Stochastic_Occupancy/90_Output/:
#   - 00_Occupancy/: the households, occupants, vacations and
#     occupancy schedules, and the model of the case
#   - 00_Model/: the model of the case for each weather file, with
#     the heating and cooling capacities sized for its climate
#   - 04_Figures/: the graphs of the occupancy
#   - 02_Series/: the series of each weather file, as CSV and RDS
#   - 03_Summary/: the annual summary of every weather file, and
#     the tables of EnergyPlus
#   - 01_Raw/: the files of EnergyPlus, when keep_raw_output is 1
#     or when a run failed
# -------------------------------------------------------------
# Code outline
# 1. Initiation
# 2. Occupancy profiles
# 3. Stochastic model
# 4. Occupancy figures
# 5. Weather selection
# 6. Simulation
# 7. Results
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, which is the working
# directory when the RStudio project of the repository is open:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy", "Main.R"))
# or, from a terminal:
#   Rscript 22_Residential_Building_Stochastic_Occupancy/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy", "04_Scripts", "01_initiation.R"), echo = TRUE)
}

# -------------------------------------------------------------
# 2. Occupancy profiles
# 02_occupancy_profiles.R draws the households, their vacations
# and the Markov chains of the occupants and of the retail unit,
# and saves one occupancy schedule per zone.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy",
                   "04_Scripts",
                   "02_occupancy_profiles.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 3. Stochastic model
# 03_stochastic_model.R writes the model of the case, with the
# occupancy schedules as Schedule:File objects.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy",
                   "04_Scripts",
                   "03_stochastic_model.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 4. Occupancy figures
# 04_occupancy_figures.R draws the graphs of the occupancy.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy",
                   "04_Scripts",
                   "04_occupancy_figures.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 5. Weather selection
# 05_weather_selection.R lists the weather files that the model is
# simulated with, from the configuration, and finds them in the
# folder of typical-year weather files.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy",
                   "04_Scripts",
                   "05_weather_selection.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 6. Simulation
# 06_simulation.R checks EnergyPlus and the model, sizes the
# heating and cooling capacities for the degree-days of each
# weather file, and simulates the model with these capacities once
# per weather file, several at a time.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy",
                   "04_Scripts",
                   "06_simulation.R"),
         echo = TRUE)
}

# -------------------------------------------------------------
# 7. Results
# 07_results.R keeps the output variables of each run, checks
# their ranges, and saves the series and the annual summary.
# -------------------------------------------------------------
{
  source(file.path("22_Residential_Building_Stochastic_Occupancy",
                   "04_Scripts",
                   "07_results.R"),
         echo = TRUE)
}
