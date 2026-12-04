# -------------------------------------------------------------
# Function: read_epw_location.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads the location of an EnergyPlus weather file (EPW) from its
# first line, LOCATION, so that the results of a run can name the
# city of their weather file and be given in UTC. The fields of
# that line are:
# - LOCATION
# - city
# - state or province
# - country
# - source of the data
# - WMO code of the station
# - latitude [deg]
# - longitude [deg]
# - time zone [h], the offset of the standard time from UTC
# - elevation [m]
# The file may be compressed with gzip (.epw.gz) or not.
# The execution stops when the first line is not a LOCATION line
# with all its fields. A time zone that is not a number is given
# as NA, for the caller to report.
# -------------------------------------------------------------
# Inputs
#   epw_file : character. The path of the weather file, .epw or
#              .epw.gz.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - city: character, the city of the weather file
#   - time_zone: numeric [h], the time zone of the weather file,
#     or NA when it is not a number
# -------------------------------------------------------------
# Code outline
# 1. Read the first line
# 2. Take the city and the time zone
# -------------------------------------------------------------
# Usage instructions
# location <- read_epw_location(
#   epw_file = weather_runs$weather_file[1]
# )
# -------------------------------------------------------------
read_epw_location <- function(epw_file
                              ) {

  # -------------------------------------------------------------
  # 1. Read the first line
  # A gzfile connection reads a compressed file and a file that is
  # not compressed alike.
  # -------------------------------------------------------------
  {
    epw_connection <- gzfile(epw_file, open = "rt")
    first_line     <- readLines(epw_connection, n = 1, warn = FALSE)
    close(epw_connection)

    location_fields <- trimws(strsplit(first_line, ",", fixed = TRUE)[[1]])

    if (length(location_fields) < 10 ||
        toupper(location_fields[1]) != "LOCATION") {
      stop(paste0("The first line of the weather file ", epw_file,
                  " is not a LOCATION line with ten fields: ",
                  first_line))
    }

    rm(list = c("epw_connection", "first_line"))
  }

  # -------------------------------------------------------------
  # 2. Take the city and the time zone
  # -------------------------------------------------------------
  {
    location <- list(
      city      = location_fields[2],
      time_zone = suppressWarnings(as.numeric(location_fields[9]))
    )

    rm(list = c("location_fields"))
  }

  return(location)
}
