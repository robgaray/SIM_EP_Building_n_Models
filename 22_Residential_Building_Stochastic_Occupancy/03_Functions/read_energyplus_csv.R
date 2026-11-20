# -------------------------------------------------------------
# Function: read_energyplus_csv.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads the results of one run from eplusout.csv, keeps the rows
# of the annual run period, and turns the Date/Time column of
# EnergyPlus into the column time, in UTC.
# The rows of the run period
# The model also simulates its design days before the year, and
# eplusout.csv holds their rows first. The year is the part of the
# file that starts at the last row of 1 January that follows a row
# of another day, or at the first row when the file starts on 1
# January. It shall hold 365 days of equal time steps.
# The time
# EnergyPlus gives the month, the day and the end of each time
# step, in the local standard time of the weather file, from
# 00:10:00 to 24:00:00 for a time step of 10 minutes. The time of
# each row is the end of its time step, in the reference year,
# moved to UTC with the time zone of the weather file.
# -------------------------------------------------------------
# Inputs
#   file           : character. The path of eplusout.csv.
#   reference_year : integer [year]. The year given to the typical
#                    year of the weather file. Not a leap year.
#   time_zone      : numeric [h]. The time zone of the weather file,
#                    from UTC.
# -------------------------------------------------------------
# Outputs
#   A data frame with the column time (POSIXct, UTC) and one
#   column per output of EnergyPlus, with the names that EnergyPlus
#   gives them (for example ZONE1:Zone Mean Air Temperature
#   [C](TimeStep)).
# -------------------------------------------------------------
# Code outline
# 1. Read the file
# 2. Keep the rows of the year
# 3. Build the time
# -------------------------------------------------------------
# Usage instructions
# results <- read_energyplus_csv(
#   file           = file.path(run_folder, "eplusout.csv"),
#   reference_year = parameters$simulation$reference_year,
#   time_zone      = weather_runs$time_zone[1]
# )
# -------------------------------------------------------------
read_energyplus_csv <- function(file,
                                reference_year,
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
  # 2. Keep the rows of the year
  # The day of each row is its MM/DD. The year starts at the last
  # change of day into 01/01.
  # -------------------------------------------------------------
  {
    date_time  <- trimws(results[[1]])
    row_day    <- substr(date_time, 1, 5)
    year_start <- which(row_day == "01/01" &
                        c(TRUE, head(row_day, -1) != "01/01"))

    if (length(year_start) == 0) {
      stop(paste("No row of 1 January in", file))
    }

    year_rows <- seq(max(year_start), nrow(results))
    results   <- results[year_rows, , drop = FALSE]
    date_time <- date_time[year_rows]

    rm(list = c("row_day", "year_start", "year_rows"))
  }

  # -------------------------------------------------------------
  # 3. Build the time
  # The clock time is split into hours, minutes and seconds, so
  # that 24:00:00 becomes the end of its day. The rows shall be
  # 365 days of one equal time step.
  # -------------------------------------------------------------
  {
    day_text   <- substr(date_time, 1, 5)
    clock_text <- trimws(substring(date_time, 6))
    clock      <- do.call(rbind,
                          lapply(strsplit(clock_text, ":", fixed = TRUE),
                                 as.numeric))

    day_start <- as.POSIXct(paste0(reference_year, "/", day_text),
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

    time_steps <- unique(diff(as.numeric(results$time)))

    if (length(time_steps) != 1 ||
        nrow(results) * time_steps != 365 * 86400) {
      stop(paste("The rows of the year in", file,
                 "are not 365 days of one equal time step"))
    }

    results <- results[, c("time", setdiff(names(results),
                                           c("time", "Date/Time")))]
    rownames(results) <- NULL

    rm(list = c("date_time", "day_text", "clock_text", "clock",
                "day_start", "time_steps"))
  }

  return(results)
}
