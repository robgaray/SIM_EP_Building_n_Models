# -------------------------------------------------------------
# Script: 02_occupancy_profiles.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the stochastic occupancy of the building for the calendar
# year: the households and their occupants, their vacations, the
# type of each day for each occupant, the state of each occupant
# at each time step (away, public zone, private zone) as a Markov
# chain, and the occupancy of the retail unit, also as a Markov
# chain. It saves the households, the occupants, the vacations
# and one occupancy schedule per zone.
# The random draws start from random_seed, so the same
# configuration gives the same occupancy.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   calendar       : data frame. The days of the calendar year.
#   building       : list. The households and the occupants.
#   vacations      : logical matrix. The vacation days of each
#                    household.
#   day_types      : character matrix. The type of each day for
#                    each occupant.
#   states         : integer matrix. The state of each occupant at
#                    each time step.
#   zone_schedules : data frame. The occupied fraction of each zone
#                    at each time step.
#   lighting_schedules : data frame. The lighting fraction of each
#                    zone at each time step.
#   In 22_Residential_Building_Stochastic_Occupancy/90_Output/
#   00_Occupancy/:
#   - households.csv: one row per apartment, with its occupants
#   - occupants.csv: one row per occupant, with its profile
#   - vacations.csv: the vacation days of each apartment
#   - occupancy_schedules.csv: one column per zone, one row per
#     time step, which the model reads
#   - lighting_schedules.csv: the same for the lighting
#   - occupancy.rds: all the objects above, for later analysis
# -------------------------------------------------------------
# Code outline
# 1. Calendar
# 2. Households and occupants
# 3. Vacations and types of day
# 4. Markov chains
# 5. Zone schedules and lighting
# 6. Save the occupancy
# -------------------------------------------------------------
# Usage instructions
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R,
# after 01_initiation.R:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "04_Scripts",
#                    "02_occupancy_profiles.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Calendar
# build_calendar gives each day of the year its day of the week
# and the periods of the calendar it belongs to.
# -------------------------------------------------------------
{
  set.seed(parameters$occupancy$random_seed)

  calendar <- build_calendar(
    calendar_year  = parameters$occupancy$calendar_year,
    calendar_table = parameters$calendar
  )
}

# -------------------------------------------------------------
# 2. Households and occupants
# draw_households leaves a share of the apartments empty, and
# draws the size of each other household and the profile of each
# occupant.
# -------------------------------------------------------------
{
  building <- draw_households(
    apartments        = parameters$apartment_zones$apartment,
    household_size    = parameters$household_size,
    profiles          = parameters$occupant_profiles,
    empty_fraction    = parameters$occupancy$empty_fraction,
    telework_fraction = parameters$occupancy$telework_fraction
  )

  message(sum(!building$households$empty), " occupied apartments, ",
          nrow(building$occupants), " occupants")
}

# -------------------------------------------------------------
# 3. Vacations and types of day
# draw_vacations draws the vacation days of each household, and
# draw_day_types the type of each day for each occupant.
# -------------------------------------------------------------
{
  vacations <- draw_vacations(
    households = building$households,
    calendar   = calendar,
    settings   = parameters$occupancy
  )

  day_types <- draw_day_types(
    occupants              = building$occupants,
    calendar               = calendar,
    vacations              = vacations,
    telework_days_per_week = parameters$occupancy$telework_days_per_week
  )
}

# -------------------------------------------------------------
# 4. Markov chains
# simulate_occupant_states draws the state of every occupant at
# every time step, and simulate_retail_occupancy the occupancy of
# the retail unit.
# -------------------------------------------------------------
{
  states <- simulate_occupant_states(
    day_types         = day_types,
    profiles          = building$occupants$profile,
    presence_targets  = parameters$presence_targets,
    time_step_minutes = parameters$occupancy$time_step_minutes,
    persistence       = c(parameters$occupancy$persistence_away_minutes,
                          parameters$occupancy$persistence_public_minutes,
                          parameters$occupancy$persistence_private_minutes)
  )

  retail_occupancy <- simulate_retail_occupancy(
    calendar       = calendar,
    retail_targets = parameters$retail_targets,
    settings       = parameters$occupancy
  )
}

# -------------------------------------------------------------
# 5. Zone schedules and lighting
# build_zone_schedules turns the states into the occupied fraction
# of each zone, and build_lighting_schedules into the lighting of
# each zone.
# -------------------------------------------------------------
{
  zone_schedules <- build_zone_schedules(
    states          = states,
    occupants       = building$occupants,
    households      = building$households,
    apartment_zones = parameters$apartment_zones,
    retail_fraction = retail_occupancy$fraction,
    retail_zone     = parameters$occupancy$retail_zone
  )

  # build_lighting_schedules lights each zone only while it is
  # occupied (the retail unit, while it is open).
  lighting_schedules <- build_lighting_schedules(
    zone_schedules    = zone_schedules,
    apartment_zones   = parameters$apartment_zones,
    retail_zone       = parameters$occupancy$retail_zone,
    retail_open       = retail_occupancy$open,
    lighting          = parameters$lighting,
    time_step_minutes = parameters$occupancy$time_step_minutes
  )

  rm(list = c("retail_occupancy"))
}

# -------------------------------------------------------------
# 6. Save the occupancy
# The schedules are written with 4 decimals, enough for a share of
# up to 5 occupants or 100 retail levels.
# -------------------------------------------------------------
{
  dir.create(paths$occupancy_folder,
             recursive    = TRUE,
             showWarnings = FALSE)

  write.csv(building$households,
            file      = paths$households_file,
            row.names = FALSE)
  write.csv(building$occupants,
            file      = paths$occupants_file,
            row.names = FALSE)

  vacation_cells <- which(vacations, arr.ind = TRUE)
  write.csv(data.frame(apartment = colnames(vacations)[vacation_cells[, 2]],
                       date      = format(calendar$date[vacation_cells[, 1]])),
            file      = paths$vacations_file,
            row.names = FALSE)

  write.csv(round(zone_schedules, 4),
            file      = paths$schedules_file,
            row.names = FALSE)
  write.csv(round(lighting_schedules, 4),
            file      = paths$lighting_schedules_file,
            row.names = FALSE)

  saveRDS(list(calendar       = calendar,
               building       = building,
               vacations      = vacations,
               day_types      = day_types,
               states         = states,
               zone_schedules = zone_schedules),
          file = paths$occupancy_rds_file)

  rm(list = c("vacation_cells"))
}
