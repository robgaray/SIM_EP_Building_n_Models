# -------------------------------------------------------------
# Function: build_calendar.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the calendar of the occupancy: one row per day of the
# calendar year, with its day of the week and the periods of the
# calendar table it belongs to. A working day is a day from Monday
# to Friday that is not a holiday. It checks that the year is not
# a leap year, that every date of the table can be read and falls
# in the year, and that each period ends after it starts.
# -------------------------------------------------------------
# Inputs
#   calendar_year  : integer [year]. The year of the calendar.
#   calendar_table : data frame. The periods of the calendar, with
#                    the columns type (holiday, festive, summer or
#                    school_break), date_from and date_to
#                    (YYYY-MM-DD) and name.
# -------------------------------------------------------------
# Outputs
#   A data frame with one row per day and the columns:
#   - date: Date
#   - day_of_year: integer, from 1
#   - weekday: integer, 1 (Monday) to 7 (Sunday)
#   - holiday, festive, summer, school_break: logical, whether the
#     day belongs to a period of that type
#   - working_day: logical, Monday to Friday and not a holiday
# -------------------------------------------------------------
# Code outline
# 1. Check the year and the table
# 2. Build the days
# 3. Mark the periods
# -------------------------------------------------------------
# Usage instructions
# calendar <- build_calendar(
#   calendar_year  = parameters$occupancy$calendar_year,
#   calendar_table = parameters$calendar
# )
# -------------------------------------------------------------
build_calendar <- function(calendar_year,
                           calendar_table
                           ) {

  # -------------------------------------------------------------
  # 1. Check the year and the table
  # The profiles have 365 days, as the weather files.
  # -------------------------------------------------------------
  {
    if ((calendar_year %% 4 == 0 && calendar_year %% 100 != 0) ||
        calendar_year %% 400 == 0) {
      stop(paste("calendar_year shall not be a leap year:", calendar_year))
    }

    period_types <- c("holiday", "festive", "summer", "school_break")
    date_from    <- as.Date(calendar_table$date_from, format = "%Y-%m-%d")
    date_to      <- as.Date(calendar_table$date_to, format = "%Y-%m-%d")
    failures     <- character(0)

    failures <- c(failures,
                  sprintf("unknown type of period: %s",
                          setdiff(calendar_table$type, period_types)),
                  sprintf("date that cannot be read in the period %s",
                          calendar_table$name[is.na(date_from) |
                                              is.na(date_to)]))

    readable <- !is.na(date_from) & !is.na(date_to)
    failures <- c(failures,
                  sprintf("period %s is not in %d",
                          calendar_table$name[readable &
                            (format(date_from, "%Y") != calendar_year |
                             format(date_to, "%Y") != calendar_year)],
                          calendar_year),
                  sprintf("period %s ends before it starts",
                          calendar_table$name[readable &
                                              date_to < date_from]))

    if (length(failures) > 0) {
      stop(paste0("Validation of the calendar failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }

    rm(list = c("failures", "readable"))
  }

  # -------------------------------------------------------------
  # 2. Build the days
  # format %u gives the day of the week, 1 for Monday.
  # -------------------------------------------------------------
  {
    days <- seq(as.Date(paste0(calendar_year, "-01-01")),
                as.Date(paste0(calendar_year, "-12-31")),
                by = "day")

    calendar <- data.frame(
      date        = days,
      day_of_year = seq_along(days),
      weekday     = as.integer(format(days, "%u"))
    )
  }

  # -------------------------------------------------------------
  # 3. Mark the periods
  # -------------------------------------------------------------
  {
    for (CONT_001 in period_types) {
      {
        calendar[[CONT_001]] <- FALSE
      }
    }

    for (CONT_002 in seq_len(nrow(calendar_table))) {
      {
        in_period <- calendar$date >= date_from[CONT_002] &
                     calendar$date <= date_to[CONT_002]
        calendar[[calendar_table$type[CONT_002]]][in_period] <- TRUE
      }
    }

    calendar$working_day <- calendar$weekday <= 5 & !calendar$holiday

    rm(list = c("period_types", "date_from", "date_to", "days",
                "in_period", "CONT_001", "CONT_002"))
  }

  return(calendar)
}
