# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of the simulation part. It runs the scripts of
# 20_Simulation/04_Scripts/ in order. The scripts that run
# EnergyPlus for each combination of building model and weather
# file are not written yet.
# -------------------------------------------------------------
# Inputs
#   20_Simulation/02_Config/: the configuration files of the part
# -------------------------------------------------------------
# Outputs
#   The outputs of the scripts it runs.
# -------------------------------------------------------------
# Code outline
# 1. Initiation
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, which is the working
# directory when the RStudio project of the repository is open:
#   source(file.path("20_Simulation", "Main.R"))
# or, from a terminal:
#   Rscript 20_Simulation/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("20_Simulation", "04_Scripts", "01_initiation.R"), echo = TRUE)
}
