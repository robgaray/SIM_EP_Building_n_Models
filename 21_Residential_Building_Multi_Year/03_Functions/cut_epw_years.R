# -------------------------------------------------------------
# Function: cut_epw_years.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes an EnergyPlus weather file (EPW) that holds only some
# consecutive whole years of a weather file of several years, so
# that the model is simulated over those years only. The weather
# file of several years may be compressed with gzip (.epw.gz) or
# not; it is read as it is, and only the cut file is written.
# The data rows whose year (first field) is between first_year and
# last_year are kept, 29 February included. The header is kept,
# with two changes:
# - The line HOLIDAYS/DAYLIGHT SAVINGS says Yes when the rows kept
#   hold a 29 February, and No when they do not, so that
#   EnergyPlus reads the leap days of the file.
# - The line DATA PERIODS gives the first and the last day of the
#   rows kept, and the day of the week of the first one.
# The execution stops when the file does not hold every day of the
# years asked for, with the same number of rows each day.
# -------------------------------------------------------------
# Inputs
#   source_file : character. The path of the EPW file of several
#                 years, compressed with gzip (.epw.gz) or not.
#   target_file : character. The path of the EPW file to write.
#   first_year  : integer [year]. The first year kept.
#   last_year   : integer [year]. The last year kept.
# -------------------------------------------------------------
# Outputs
#   Nothing. The weather file of the years kept, in target_file.
# -------------------------------------------------------------
# Code outline
# 1. Read the file and keep the rows of the years
# 2. Check that every day of the years is there
# 3. Update the header and write the file
# -------------------------------------------------------------
# Usage instructions
# cut_epw_years(
#   source_file = weather_runs$weather_file[1],
#   target_file = file.path(paths$cut_weather_folder,
#                           paste0(weather_runs$name[1], ".epw")),
#   first_year  = parameters$simulation$first_year,
#   last_year   = parameters$simulation$last_year
# )
# -------------------------------------------------------------
cut_epw_years <- function(source_file,
                          target_file,
                          first_year,
                          last_year
                          ) {

  # -------------------------------------------------------------
  # 1. Read the file and keep the rows of the years
  # A gzfile connection reads a compressed file and a file that is
  # not compressed alike. An EPW file has eight header lines before
  # its data rows. The first three fields of a data row are its
  # year, month and day.
  # -------------------------------------------------------------
  {
    source_connection <- gzfile(source_file, open = "rt")
    epw_lines         <- readLines(source_connection, warn = FALSE)
    close(source_connection)

    header    <- epw_lines[1:8]
    data_rows <- epw_lines[-(1:8)]

    row_fields <- do.call(rbind,
                          lapply(strsplit(substr(data_rows, 1, 20), ",",
                                          fixed = TRUE),
                                 function(fields) {
                                   as.integer(fields[1:3])
                                 }))
    kept       <- row_fields[, 1] >= first_year &
                  row_fields[, 1] <= last_year
    data_rows  <- data_rows[kept]
    row_fields <- row_fields[kept, , drop = FALSE]

    rm(list = c("source_connection", "epw_lines", "kept"))
  }

  # -------------------------------------------------------------
  # 2. Check that every day of the years is there
  # Each day of the calendar, from 1 January of first_year to 31
  # December of last_year, shall hold the same number of rows.
  # -------------------------------------------------------------
  {
    calendar  <- seq(as.Date(sprintf("%d-01-01", first_year)),
                     as.Date(sprintf("%d-12-31", last_year)),
                     by = "day")
    row_dates <- as.Date(sprintf("%04d-%02d-%02d", row_fields[, 1],
                                 row_fields[, 2], row_fields[, 3]))
    day_rows  <- table(factor(as.character(row_dates),
                              levels = as.character(calendar)))

    if (any(is.na(row_dates)) ||
        length(unique(as.integer(day_rows))) != 1 ||
        day_rows[1] == 0) {
      stop(paste0("The weather file ", source_file, " does not hold ",
                  "every day from ", first_year, " to ", last_year,
                  " with the same number of rows each day"))
    }

    rm(list = c("row_dates", "day_rows"))
  }

  # -------------------------------------------------------------
  # 3. Update the header and write the file
  # The names of the days of the week are written in English, as
  # EnergyPlus reads them, whatever the language of the session.
  # -------------------------------------------------------------
  {
    has_leap_day <- any(row_fields[, 2] == 2 & row_fields[, 3] == 29)
    weekday      <- c("Monday", "Tuesday", "Wednesday", "Thursday",
                      "Friday", "Saturday", "Sunday")[
                      as.integer(format(calendar[1], "%u"))]

    holiday_line <- grep("^HOLIDAYS/DAYLIGHT SAVINGS,", header)
    period_line  <- grep("^DATA PERIODS,", header)

    if (length(holiday_line) != 1 || length(period_line) != 1) {
      stop(paste("The header of", source_file, "has no line",
                 "HOLIDAYS/DAYLIGHT SAVINGS or DATA PERIODS"))
    }

    holiday_fields    <- strsplit(header[holiday_line], ",",
                                  fixed = TRUE)[[1]]
    holiday_fields[2] <- ifelse(has_leap_day, "Yes", "No")
    header[holiday_line] <- paste(holiday_fields, collapse = ",")

    # After its name, the fields of DATA PERIODS are the number of
    # periods, the rows per hour, the name of the period, the day of
    # the week of its first day, its first day and its last day.
    period_fields      <- strsplit(header[period_line], ",",
                                   fixed = TRUE)[[1]]
    period_fields[5:7] <- c(weekday,
                            sprintf("1/1/%d", first_year),
                            sprintf("12/31/%d", last_year))
    header[period_line] <- paste(period_fields[1:7], collapse = ",")

    dir.create(dirname(target_file),
               recursive    = TRUE,
               showWarnings = FALSE)
    writeLines(c(header, data_rows), target_file)

    rm(list = c("header", "data_rows", "row_fields", "calendar",
                "has_leap_day", "weekday", "holiday_line", "period_line",
                "holiday_fields", "period_fields"))
  }

  return(invisible(NULL))
}
