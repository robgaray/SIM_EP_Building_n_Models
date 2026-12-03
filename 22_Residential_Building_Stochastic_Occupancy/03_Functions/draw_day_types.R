# -------------------------------------------------------------
# Function: draw_day_types.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Gives each occupant a type of day for every day of the year:
# - vacation: a vacation day of the household; the occupant is
#   away all day
# - free: a weekend or holiday, and for a student a school break
# - telework: for a teleworker, telework_days_per_week working
#   days of each week (Monday to Sunday), drawn at random among
#   the working days of that week
# - workday: any other working day
# -------------------------------------------------------------
# Inputs
#   occupants              : data frame. Columns apartment,
#                            profile and teleworker.
#   calendar               : data frame, from build_calendar().
#   vacations              : logical matrix, from draw_vacations().
#   telework_days_per_week : integer. Telework days per week.
# -------------------------------------------------------------
# Outputs
#   A character matrix, one row per day and one column per
#   occupant, with the type of each day.
# -------------------------------------------------------------
# Code outline
# 1. Days common to every occupant
# 2. Telework days
# 3. Vacation days
# -------------------------------------------------------------
# Usage instructions
# day_types <- draw_day_types(
#   occupants              = building$occupants,
#   calendar               = calendar,
#   vacations              = vacations,
#   telework_days_per_week = parameters$occupancy$telework_days_per_week
# )
# -------------------------------------------------------------
draw_day_types <- function(occupants,
                           calendar,
                           vacations,
                           telework_days_per_week
                           ) {

  # -------------------------------------------------------------
  # 1. Days common to every occupant
  # Students also have free days on the working days of the
  # school breaks.
  # -------------------------------------------------------------
  {
    day_types <- matrix("workday",
                        nrow = nrow(calendar),
                        ncol = nrow(occupants))

    day_types[!calendar$working_day, ] <- "free"

    student_columns <- which(occupants$profile == "student")
    day_types[calendar$school_break, student_columns] <- "free"
  }

  # -------------------------------------------------------------
  # 2. Telework days
  # The weeks are counted from the first Monday; the days before
  # it form a short first week.
  # -------------------------------------------------------------
  {
    week_number <- cumsum(calendar$weekday == 1 |
                          calendar$day_of_year == 1)

    for (CONT_001 in which(occupants$teleworker)) {
      {
        for (CONT_002 in unique(week_number)) {
          {
            week_working_days <- which(week_number == CONT_002 &
                                       calendar$working_day)
            telework_count    <- min(telework_days_per_week,
                                     length(week_working_days))

            if (telework_count > 0) {
              day_types[week_working_days[
                sample.int(length(week_working_days), telework_count)],
                CONT_001] <- "telework"
            }
          }
        }
      }
    }

    rm(list = c("week_number", "student_columns"))
  }

  # -------------------------------------------------------------
  # 3. Vacation days
  # They override every other type of day.
  # -------------------------------------------------------------
  {
    occupant_vacations <- vacations[, occupants$apartment, drop = FALSE]
    day_types[occupant_vacations] <- "vacation"

    rm(list = c("occupant_vacations"))
  }

  return(day_types)
}
