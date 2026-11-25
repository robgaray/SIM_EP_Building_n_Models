# -------------------------------------------------------------
# Function: compute_degree_days.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes the annual heating degree-days (HDD) and cooling
# degree-days (CDD) of a typical-year weather file (EPW), which
# size the heating and cooling capacities of the model for the
# climate of the file.
# The daily mean of the dry-bulb temperature is the mean of the
# rows of each day of the file. The degree-days add up, over the
# days of the year:
# - HDD: max(0, hdd_base_temperature - daily mean)
# - CDD: max(0, daily mean - cdd_base_temperature)
# A typical year mixes months of several years, so the days are
# told apart by their month and day only.
# The weather file may be compressed with gzip (.epw.gz) or not.
# A dry-bulb temperature that is missing or outside its range
# stops the execution.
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
#   - hdd: numeric [K.d]. The annual heating degree-days.
#   - cdd: numeric [K.d]. The annual cooling degree-days.
# -------------------------------------------------------------
# Code outline
# 1. Read the dry-bulb temperatures
# 2. Add up the degree-days
# -------------------------------------------------------------
# Usage instructions
# degree_days <- compute_degree_days(
#   weather_file         = weather_runs$weather_file[1],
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
  # its data rows. The fields of a data row used here are its
  # month (2), its day (3) and its dry-bulb temperature (7).
  # -------------------------------------------------------------
  {
    epw_connection <- gzfile(weather_file, open = "rt")
    epw_lines      <- readLines(epw_connection, warn = FALSE)
    close(epw_connection)

    data_rows  <- epw_lines[-(1:8)]
    data_rows  <- data_rows[trimws(data_rows) != ""]
    row_fields <- strsplit(data_rows, ",", fixed = TRUE)

    row_day  <- vapply(row_fields,
                       function(fields) {
                         paste(fields[2], fields[3])
                       },
                       character(1))
    dry_bulb <- suppressWarnings(as.numeric(vapply(row_fields,
                                                   function(fields) {
                                                     fields[7]
                                                   },
                                                   character(1))))

    wrong_rows <- which(is.na(dry_bulb) |
                        dry_bulb < min_temperature |
                        dry_bulb > max_temperature)

    if (length(data_rows) == 0 || length(wrong_rows) > 0) {
      stop(paste0("The weather file ", weather_file, " has ",
                  length(wrong_rows), " dry-bulb temperature(s) ",
                  "missing or outside [", min_temperature, ", ",
                  max_temperature, "] degC, or no data rows"))
    }

    rm(list = c("epw_connection", "epw_lines", "data_rows", "row_fields",
                "wrong_rows"))
  }

  # -------------------------------------------------------------
  # 2. Add up the degree-days
  # -------------------------------------------------------------
  {
    daily_mean <- tapply(dry_bulb, row_day, mean)

    degree_days <- list(
      hdd = sum(pmax(hdd_base_temperature - daily_mean, 0)),
      cdd = sum(pmax(daily_mean - cdd_base_temperature, 0))
    )

    rm(list = c("row_day", "dry_bulb", "daily_mean"))
  }

  return(degree_days)
}
