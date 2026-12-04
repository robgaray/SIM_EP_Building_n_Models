# -------------------------------------------------------------
# Script: 04_occupancy_figures.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the graphs of the occupancy drawn for the year:
# - presence_profiles: the share of occupants at home and in the
#   private zone by hour, for each profile, on working and free
#   days
# - example_apartment: the occupants of the two zones of one
#   apartment over some days
# - vacation_calendar: the vacation days of every household
# - retail_occupancy: the occupancy of the retail unit over some
#   days
# -------------------------------------------------------------
# Inputs
#   calendar, building, vacations, day_types, states,
#   zone_schedules : from 02_occupancy_profiles.R
#   paths          : list, from 01_initiation.R
#   parameters     : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   The graphs, in
#   22_Residential_Building_Stochastic_Occupancy/90_Output/
#   04_Figures/.
# -------------------------------------------------------------
# Code outline
# 1. Presence profiles
# 2. Example apartment
# 3. Vacation calendar
# 4. Retail unit
# -------------------------------------------------------------
# Usage instructions
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R,
# after 03_stochastic_model.R:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "04_Scripts",
#                    "04_occupancy_figures.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Presence profiles
# save_jpeg_plot opens the image and always closes it;
# plot_presence_profiles averages the states by hour.
# -------------------------------------------------------------
{
  figure_file <- function(name) {
    file.path(paths$figures_folder,
              paste0(name, ".", parameters$plots$file_extension))
  }

  save_jpeg_plot(
    file   = figure_file("presence_profiles"),
    width  = parameters$plots$width,
    height = parameters$plots$height,
    draw   = function() {
      plot_presence_profiles(
        states            = states,
        day_types         = day_types,
        profiles          = building$occupants$profile,
        time_step_minutes = parameters$occupancy$time_step_minutes,
        plot_settings     = parameters$plots
      )
    }
  )
}

# -------------------------------------------------------------
# 2. Example apartment
# The fractions of its zones are multiplied by the size of the
# household, to show occupants.
# -------------------------------------------------------------
{
  example_row  <- match(parameters$plots$example_apartment,
                        parameters$apartment_zones$apartment)
  example_size <- building$households$occupants[
    building$households$apartment == parameters$plots$example_apartment]

  if (is.na(example_row)) {
    stop(paste("example_apartment is not an apartment:",
               parameters$plots$example_apartment))
  }

  save_jpeg_plot(
    file   = figure_file("example_apartment"),
    width  = parameters$plots$width,
    height = parameters$plots$height,
    draw   = function() {
      plot_zone_occupancy(
        zone_schedules    = zone_schedules,
        zones             = c(parameters$apartment_zones$public_zone[example_row],
                              parameters$apartment_zones$private_zone[example_row]),
        scale             = max(example_size, 1),
        first_day         = parameters$plots$example_start_day,
        day_count         = parameters$plots$example_days,
        time_step_minutes = parameters$occupancy$time_step_minutes,
        y_label           = "Occupants [-]",
        title             = paste0("Apartment ",
                                   parameters$plots$example_apartment, ", ",
                                   example_size, " occupant(s): public and ",
                                   "private zones"),
        plot_settings     = parameters$plots
      )
    }
  )

  rm(list = c("example_row", "example_size"))
}

# -------------------------------------------------------------
# 3. Vacation calendar
# -------------------------------------------------------------
{
  save_jpeg_plot(
    file   = figure_file("vacation_calendar"),
    width  = parameters$plots$width,
    height = parameters$plots$height,
    draw   = function() {
      plot_vacation_calendar(
        vacations     = vacations,
        calendar      = calendar,
        plot_settings = parameters$plots
      )
    }
  )
}

# -------------------------------------------------------------
# 4. Retail unit
# -------------------------------------------------------------
{
  save_jpeg_plot(
    file   = figure_file("retail_occupancy"),
    width  = parameters$plots$width,
    height = parameters$plots$height,
    draw   = function() {
      plot_zone_occupancy(
        zone_schedules    = zone_schedules,
        zones             = parameters$occupancy$retail_zone,
        scale             = 1,
        first_day         = parameters$plots$example_start_day,
        day_count         = parameters$plots$example_days,
        time_step_minutes = parameters$occupancy$time_step_minutes,
        y_label           = "Occupied fraction [-]",
        title             = "Retail unit",
        plot_settings     = parameters$plots
      )
    }
  )

  rm(list = c("figure_file"))
}
