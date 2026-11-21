# -------------------------------------------------------------
# Function: read_epw_weather.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads the hourly dry bulb temperature and global horizontal
# radiation of an EnergyPlus weather file (EPW), and adds them up
# into the daily global horizontal irradiation. The eight header
# lines of the file are skipped. In the data rows, field 1 is the
# year, 2 the month, 3 the day, 7 the dry bulb temperature [C] and
# 14 the global horizontal radiation [Wh/m2]. Missing values of the
# EPW format (99.9 for the temperature, 9999 for the radiation),
# and values out of their valid range, stop the execution.
# -------------------------------------------------------------
# Inputs
#   file              : character. The path of the EPW file.
#   temperature_range : numeric [C], length 2. The valid range of
#                       the dry bulb temperature.
#   radiation_high    : numeric [Wh/m2]. The highest valid hourly
#                       global horizontal radiation.
# -------------------------------------------------------------
# Outputs
#   A list with:
#   - hourly: data frame, one row per hour, with the columns year,
#     month and temperature [C]
#   - daily: data frame, one row per day, with the columns year,
#     month and irradiation [kWh/m2]
# -------------------------------------------------------------
# Code outline
# 1. Read the data rows
# 2. Check the values
# 3. Build the hourly and daily tables
# -------------------------------------------------------------
# Usage instructions
# weather <- read_epw_weather(
#   file              = "11_Standard_Climate_Files/<folder>/<folder>.epw",
#   temperature_range = c(-70, 70),
#   radiation_high    = 1500
# )
# -------------------------------------------------------------
read_epw_weather <- function(file,
                             temperature_range,
                             radiation_high
                             ) {

  # -------------------------------------------------------------
  # 1. Read the data rows
  # -------------------------------------------------------------
  {
    if (!file.exists(file)) {
      stop(paste("Weather file not found:", file))
    }

    rows <- read.csv(file,
                     header           = FALSE,
                     skip             = 8,
                     stringsAsFactors = FALSE)

    if (ncol(rows) < 14) {
      stop(paste("Not an EPW file:", file))
    }
  }

  # -------------------------------------------------------------
  # 2. Check the values
  # -------------------------------------------------------------
  {
    temperature <- rows[[7]]
    radiation   <- rows[[14]]

    if (!is.numeric(temperature) || any(is.na(temperature)) ||
        any(temperature < temperature_range[1] |
            temperature > temperature_range[2])) {
      stop(paste("Dry bulb temperatures missing or out of range in", file))
    }

    if (!is.numeric(radiation) || any(is.na(radiation)) ||
        any(radiation < 0 | radiation > radiation_high)) {
      stop(paste("Global horizontal radiation missing or out of range in",
                 file))
    }
  }

  # -------------------------------------------------------------
  # 3. Build the hourly and daily tables
  # The daily irradiation is the sum of the radiation of the hours
  # of each day, from Wh/m2 to kWh/m2.
  # -------------------------------------------------------------
  {
    hourly <- data.frame(year        = rows[[1]],
                         month       = rows[[2]],
                         temperature = temperature)

    day_key <- paste(rows[[1]], rows[[2]], rows[[3]])
    daily   <- data.frame(
      year        = tapply(rows[[1]], day_key, `[`, 1),
      month       = tapply(rows[[2]], day_key, `[`, 1),
      irradiation = tapply(radiation, day_key, sum) / 1000
    )
    rownames(daily) <- NULL

    rm(list = c("rows", "temperature", "radiation", "day_key"))
  }

  return(list(hourly = hourly,
              daily  = daily))
}
