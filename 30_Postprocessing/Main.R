# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of the postprocessing part. It runs the scripts of
# 30_Postprocessing/04_Scripts/ in order. The scripts that read
# the results of 20_Simulation/ are not written yet.
# -------------------------------------------------------------
# Inputs
#   30_Postprocessing/02_Config/: the configuration files of the part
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
#   source(file.path("30_Postprocessing", "Main.R"))
# or, from a terminal:
#   Rscript 30_Postprocessing/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("30_Postprocessing", "04_Scripts", "01_initiation.R"), echo = TRUE)
}
