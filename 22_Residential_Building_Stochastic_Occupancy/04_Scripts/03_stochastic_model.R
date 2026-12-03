# -------------------------------------------------------------
# Script: 03_stochastic_model.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes the EnergyPlus model of the case: the base model, with
# the occupancy schedules of every apartment zone and of the
# retail zone read from the file of occupancy schedules, the size
# of each household as the number of people of its zones, the
# weekday of 1 January of the calendar year as the first day of
# the run, and the output variables that the base model lacks.
# -------------------------------------------------------------
# Inputs
#   building       : list, from 02_occupancy_profiles.R
#   zone_schedules : data frame, from 02_occupancy_profiles.R
#   calendar       : data frame, from 02_occupancy_profiles.R
#   paths          : list, from 01_initiation.R
#   parameters     : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   The model of the case, in paths$model_file
#   (90_Output/00_Occupancy/Residential_Building_Stochastic.idf).
# -------------------------------------------------------------
# Code outline
# 1. Number of people of each apartment zone
# 2. Write the model
# -------------------------------------------------------------
# Usage instructions
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R,
# after 02_occupancy_profiles.R:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "04_Scripts",
#                    "03_stochastic_model.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Number of people of each apartment zone
# Both zones of an apartment take the size of its household. An
# empty apartment takes 1, as its schedules are always 0.
# -------------------------------------------------------------
{
  zone_apartments <- c(parameters$apartment_zones$apartment,
                       parameters$apartment_zones$apartment)
  zone_names      <- c(parameters$apartment_zones$public_zone,
                       parameters$apartment_zones$private_zone)
  household_sizes <- building$households$occupants[
    match(zone_apartments, building$households$apartment)]

  people_numbers <- setNames(pmax(household_sizes, 1), zone_names)

  rm(list = c("zone_apartments", "zone_names", "household_sizes"))
}

# -------------------------------------------------------------
# 2. Write the model
# write_stochastic_model changes the People objects and the
# RunPeriod of the base model, and adds the Schedule:File objects
# and the output variables.
# -------------------------------------------------------------
{
  write_stochastic_model(
    base_model_file   = paths$base_model_file,
    model_file        = paths$model_file,
    schedules_file    = paths$schedules_file,
    zone_names        = names(zone_schedules),
    people_numbers    = people_numbers,
    start_weekday     = weekdays(calendar$date[1]),
    time_step_minutes = parameters$occupancy$time_step_minutes,
    lighting_file     = paths$lighting_schedules_file,
    added_variables   = parameters$output_variables$energyplus_name[
      parameters$output_variables$add_to_model == 1]
  )

  rm(list = c("people_numbers"))
}
