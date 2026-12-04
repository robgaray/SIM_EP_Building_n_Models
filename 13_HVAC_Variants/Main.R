# -------------------------------------------------------------
# Script: Main.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Entry point of 13_HVAC_Variants: it writes HVAC variants of the
# EnergyPlus model of the residential building, one per row of
# 13_HVAC_Variants/02_Config/11_Variants.csv. For the apartments
# and for the retail unit, each variant says whether there is
# heating and cooling, and whether each capacity is unlimited,
# set by hand or sized automatically by EnergyPlus.
# -------------------------------------------------------------
# Inputs
#   13_HVAC_Variants/02_Config/: the configuration of the variants
#   20_Residential_Building/05_Models/Residential_Building.idf:
#     the base model
# -------------------------------------------------------------
# Outputs
#   13_HVAC_Variants/90_Output/<variant>.idf: one model per variant
# -------------------------------------------------------------
# Code outline
# 1. Initiation
# 2. Variants
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, which is the working
# directory when the RStudio project of the repository is open:
#   source(file.path("13_HVAC_Variants", "Main.R"))
# or, from a terminal:
#   Rscript 13_HVAC_Variants/Main.R
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Initiation
# 01_initiation.R builds the paths, loads the functions, reads and
# validates the configuration, and loads the libraries.
# -------------------------------------------------------------
{
  source(file.path("13_HVAC_Variants", "04_Scripts", "01_initiation.R"), echo = TRUE)
}

# -------------------------------------------------------------
# 2. Variants
# 02_variants.R writes one model per variant.
# -------------------------------------------------------------
{
  source(file.path("13_HVAC_Variants",
                   "04_Scripts",
                   "02_variants.R"),
         echo = TRUE)
}
