# -------------------------------------------------------------
# Function: compute_degree_days.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes the mean annual heating degree-days (HDD) and cooling
# degree-days (CDD) of a weather file (EPW) of several real years,
# which size the heating and cooling capacities of the model for
# the climate of the file.
# The daily mean of the dry-bulb temperature is the mean of the
# rows of each day of the file. The degree-days of a year add up,
# over its days:
# - HDD: max(0, hdd_base_temperature - daily mean)
# - CDD: max(0, daily mean - cdd_base_temperature)
# The result is the mean of the degree-days of every complete year
# of the file (one that holds every day of its calendar, 29
# February included in a leap year), whatever the years that are
# simulated, so that the capacities do not change with the period
# of the simulation. A year that is not complete is left out.
# The weather file may be compressed with gzip (.epw.gz) or not.
# A dry-bulb temperature that is missing or outside its range, or
# a file without a complete year, stops the execution.
# -------------------------------------------------------------
# Inputs
#   weather_file         : character. The path of the EPW file.
#   hdd_base_temperature : numeric [degC]. The base of the HDD.
#   cdd_base_temperature : numeric [degC]. The base of the CDD.
#   min_temperature      : numeric [degC]. The lowest dry-bulb
#                          temperature accepted.
#   max_temperature      : numeric [degC]. The highest dry-bulb
#                          temperature accepted.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - hdd: numeric [K.d]. The mean annual heating degree-days.
#   - cdd: numeric [K.d]. The mean annual cooling degree-days.
#   - years: integer. The complete years they are the mean of.
# -------------------------------------------------------------
# Code outline
# 1. Read the dry-bulb temperatures
# 2. Keep the complete years
# 3. Add up the degree-days
# -------------------------------------------------------------
# Usage instructions
# degree_days <- compute_degree_days(
#   weather_file         = weather_runs$source_weather_file[1],
#   hdd_base_temperature = parameters$hvac_sizing$hdd_base_temperature,
#   cdd_base_temperature = parameters$hvac_sizing$cdd_base_temperature,
#   min_temperature      = parameters$hvac_sizing$min_dry_bulb_temperature,
#   max_temperature      = parameters$hvac_sizing$max_dry_bulb_temperature
# )
# -------------------------------------------------------------
compute_degree_days <- function(weather_file,
                                hdd_base_temperature,
                                cdd_base_temperature,
                                min_temperature,
                                max_temperature
                                ) {

  # -------------------------------------------------------------
  # 1. Read the dry-bulb temperatures
  # A gzfile connection reads a compressed file and a file that is
  # not compressed alike. An EPW file has eight header lines before
  # its data rows. The fields of a data row used here are its year
  # (1), month (2), day (3) and dry-bulb temperature (7).
  # -------------------------------------------------------------
  {
    epw_connection <- gzfile(weather_file, open = "rt")
    epw_lines      <- readLines(epw_connection, warn = FALSE)
    close(epw_connection)

    data_rows  <- epw_lines[-(1:8)]
    data_rows  <- data_rows[trimws(data_rows) != ""]
    row_fields <- strsplit(data_rows, ",", fixed = TRUE)

    row_date <- as.Date(vapply(row_fields,
                               function(fields) {
                                 sprintf("%s-%s-%s", fields[1],
                                         fields[2], fields[3])
                               },
                               character(1)))
    dry_bulb <- suppressWarnings(as.numeric(vapply(row_fields,
                                                   function(fields) {
                                                     fields[7]
                                                   },
                                                   character(1))))

    wrong_rows <- which(is.na(row_date) |
                        is.na(dry_bulb) |
                        dry_bulb < min_temperature |
                        dry_bulb > max_temperature)

    if (length(data_rows) == 0 || length(wrong_rows) > 0) {
      stop(paste0("The weather file ", weather_file, " has ",
                  length(wrong_rows), " row(s) with a wrong date or ",
                  "a dry-bulb temperature missing or outside [",
                  min_temperature, ", ", max_temperature,
                  "] degC, or no data rows"))
    }

    rm(list = c("epw_connection", "epw_lines", "data_rows", "row_fields",
                "wrong_rows"))
  }

  # -------------------------------------------------------------
  # 2. Keep the complete years
  # A year is complete when it holds every day of its calendar.
  # -------------------------------------------------------------
  {
    daily_mean <- tapply(dry_bulb, as.character(row_date), mean)
    day_dates  <- as.Date(names(daily_mean))
    day_years  <- as.integer(format(day_dates, "%Y"))

    calendar_days <- vapply(sort(unique(day_years)),
                            function(year) {
                              length(seq(as.Date(sprintf("%d-01-01", year)),
                                         as.Date(sprintf("%d-12-31", year)),
                                         by = "day"))
                            },
                            integer(1))
    file_days     <- as.integer(table(day_years))
    full_years    <- sort(unique(day_years))[file_days == calendar_days]

    if (length(full_years) == 0) {
      stop(paste("The weather file", weather_file, "holds no",
                 "complete year"))
    }

    rm(list = c("row_date", "dry_bulb", "day_dates", "calendar_days",
                "file_days"))
  }

  # -------------------------------------------------------------
  # 3. Add up the degree-days
  # The degree-days of each complete year are added up, and their
  # mean over the years is kept.
  # -------------------------------------------------------------
  {
    kept_days <- day_years %in% full_years

    year_hdd <- tapply(pmax(hdd_base_temperature - daily_mean[kept_days], 0),
                       day_years[kept_days], sum)
    year_cdd <- tapply(pmax(daily_mean[kept_days] - cdd_base_temperature, 0),
                       day_years[kept_days], sum)

    degree_days <- list(
      hdd   = mean(year_hdd),
      cdd   = mean(year_cdd),
      years = length(full_years)
    )

    rm(list = c("daily_mean", "day_years", "full_years", "kept_days",
                "year_hdd", "year_cdd"))
  }

  return(degree_days)
}
