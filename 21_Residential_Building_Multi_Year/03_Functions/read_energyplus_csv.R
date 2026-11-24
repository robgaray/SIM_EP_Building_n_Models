# -------------------------------------------------------------
# Function: read_energyplus_csv.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads the results of one run of several years from
# eplusout.csv, keeps the rows of the run period, and turns the
# Date/Time column of EnergyPlus into the column time, in UTC.
# The rows of the run period
# The model also simulates its design days before the run period,
# and eplusout.csv holds their rows first. Each year of the run
# period starts at a row of 1 January that follows a row of
# another day. The run period starts at the first of the last
# year_count of those starts. It shall hold every day of its
# years, 29 February of the leap years included, in time steps of
# one equal length.
# The time
# EnergyPlus gives the month, the day and the end of each time
# step, without the year, in the local standard time of the
# weather file. The year of each row is first_year plus the number
# of starts of a year before it. The time of each row is the end
# of its time step, moved to UTC with the time zone of the weather
# file.
# -------------------------------------------------------------
# Inputs
#   file       : character. The path of eplusout.csv.
#   first_year : integer [year]. The first year of the run.
#   year_count : integer. The number of years of the run.
#   time_zone  : numeric [h]. The time zone of the weather file,
#                from UTC.
# -------------------------------------------------------------
# Outputs
#   A data frame with the column time (POSIXct, UTC) and one
#   column per output of EnergyPlus, with the names that EnergyPlus
#   gives them (for example ZONE1:Zone Mean Air Temperature
#   [C](TimeStep)).
# -------------------------------------------------------------
# Code outline
# 1. Read the file
# 2. Keep the rows of the run period
# 3. Build the time
# -------------------------------------------------------------
# Usage instructions
# results <- read_energyplus_csv(
#   file       = file.path(run_folder, "eplusout.csv"),
#   first_year = parameters$simulation$first_year,
#   year_count = 3,
#   time_zone  = weather_runs$time_zone[1]
# )
# -------------------------------------------------------------
read_energyplus_csv <- function(file,
                                first_year,
                                year_count,
                                time_zone
                                ) {

  # -------------------------------------------------------------
  # 1. Read the file
  # The names of the columns are kept as EnergyPlus writes them.
  # -------------------------------------------------------------
  {
    if (!file.exists(file)) {
      stop(paste("Results of EnergyPlus not found:", file))
    }

    results <- read.csv(file,
                        check.names      = FALSE,
                        stringsAsFactors = FALSE)

    if (names(results)[1] != "Date/Time") {
      stop(paste("The first column of", file, "is not Date/Time"))
    }
  }

  # -------------------------------------------------------------
  # 2. Keep the rows of the run period
  # The day of each row is its MM/DD.
  # -------------------------------------------------------------
  {
    date_time   <- trimws(results[[1]])
    row_day     <- substr(date_time, 1, 5)
    year_starts <- which(row_day == "01/01" &
                         c(TRUE, head(row_day, -1) != "01/01"))

    if (length(year_starts) < year_count) {
      stop(paste("Fewer than", year_count, "years in", file))
    }

    first_row <- year_starts[length(year_starts) - year_count + 1]
    period    <- seq(first_row, nrow(results))
    results   <- results[period, , drop = FALSE]
    date_time <- date_time[period]
    row_year  <- first_year - 1 +
                 cumsum(period %in% year_starts)

    rm(list = c("row_day", "year_starts", "first_row", "period"))
  }

  # -------------------------------------------------------------
  # 3. Build the time
  # The clock time is split into hours, minutes and seconds, so
  # that 24:00:00 becomes the end of its day. The rows shall cover
  # the whole years of the run period, leap days included, in time
  # steps of one equal length.
  # -------------------------------------------------------------
  {
    day_text   <- substr(date_time, 1, 5)
    clock_text <- trimws(substring(date_time, 6))
    clock      <- do.call(rbind,
                          lapply(strsplit(clock_text, ":", fixed = TRUE),
                                 as.numeric))

    day_start <- as.POSIXct(paste0(row_year, "/", day_text),
                            format = "%Y/%m/%d",
                            tz     = "UTC")

    if (any(is.na(day_start)) || any(is.na(clock))) {
      stop(paste("Date/Time that cannot be read in", file))
    }

    # The local standard time is moved to UTC by taking away the
    # time zone of the weather file.
    results$time <- day_start +
                    clock[, 1] * 3600 + clock[, 2] * 60 + clock[, 3] -
                    time_zone * 3600

    time_steps    <- unique(diff(as.numeric(results$time)))
    period_length <- as.numeric(difftime(
      as.POSIXct(sprintf("%d-01-01", first_year + year_count),
                 tz = "UTC"),
      as.POSIXct(sprintf("%d-01-01", first_year),
                 tz = "UTC"),
      units = "secs"))

    if (length(time_steps) != 1 ||
        nrow(results) * time_steps != period_length) {
      stop(paste("The rows of the run period in", file, "are not",
                 year_count, "whole years, from", first_year,
                 "on, of one equal time step"))
    }

    results <- results[, c("time", setdiff(names(results),
                                           c("time", "Date/Time")))]
    rownames(results) <- NULL

    rm(list = c("date_time", "day_text", "clock_text", "clock",
                "day_start", "time_steps", "period_length", "row_year"))
  }

  return(results)
}
