# -------------------------------------------------------------
# Function: write_epw.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes an EnergyPlus weather file (EPW) of several years: the
# eight header lines and the hourly data rows. The design
# conditions, typical and extreme periods and ground temperatures
# are left empty, and there are no holidays or daylight saving.
# The data period covers the whole file, from 1 January of its
# first year to 31 December of its last, with the day of the week
# of its first day, so that EnergyPlus reads it as consecutive
# actual years.
# -------------------------------------------------------------
# Inputs
#   file      : character. The path of the EPW file.
#   epw_rows  : data frame, from convert_era5_to_epw().
#   location  : list with the elements city, country, latitude
#               [deg], longitude [deg], time_zone [h] and elevation
#               [m].
#   comment_1 : character. The first comment line (source).
#   comment_2 : character. The second comment line.
# -------------------------------------------------------------
# Outputs
#   Nothing. The weather file, in file.
# -------------------------------------------------------------
# Code outline
# 1. Build the header
# 2. Write the file
# -------------------------------------------------------------
# Usage instructions
# write_epw(
#   file      = "ESP_PV_Bilbao.AP.080250_ERA5.2021-2023.epw",
#   epw_rows  = epw_rows,
#   location  = list(city = "Bilbao", country = "ESP",
#                    latitude = 43.25, longitude = -3,
#                    time_zone = 1, elevation = 39),
#   comment_1 = "ERA5 reanalysis, Copernicus Climate Data Store",
#   comment_2 = "Hours of 2021 to 2023"
# )
# -------------------------------------------------------------
write_epw <- function(file,
                      epw_rows,
                      location,
                      comment_1,
                      comment_2
                      ) {

  # -------------------------------------------------------------
  # 1. Build the header
  # Commas are taken out of the texts, as they separate fields.
  # -------------------------------------------------------------
  {
    clean <- function(text) {
      gsub(",", ";", text)
    }

    first_day <- as.Date(sprintf("%04d-%02d-%02d", epw_rows$year[1],
                                 epw_rows$month[1], epw_rows$day[1]))
    last_row  <- nrow(epw_rows)
    weekday   <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday",
                   "Saturday", "Sunday")[as.integer(format(first_day, "%u"))]

    header <- c(
      paste("LOCATION", clean(location$city), "-", location$country,
            "ERA5", "-", sprintf("%.2f", location$latitude),
            sprintf("%.2f", location$longitude),
            sprintf("%.1f", location$time_zone),
            sprintf("%.1f", location$elevation), sep = ","),
      "DESIGN CONDITIONS,0",
      "TYPICAL/EXTREME PERIODS,0",
      "GROUND TEMPERATURES,0",
      "HOLIDAYS/DAYLIGHT SAVINGS,No,0,0,0",
      paste0("COMMENTS 1,", clean(comment_1)),
      paste0("COMMENTS 2,", clean(comment_2)),
      paste("DATA PERIODS", 1, 1, "Data", weekday,
            sprintf("%d/%d/%d", epw_rows$month[1], epw_rows$day[1],
                    epw_rows$year[1]),
            sprintf("%d/%d/%d", epw_rows$month[last_row],
                    epw_rows$day[last_row], epw_rows$year[last_row]),
            sep = ",")
    )

    rm(list = c("clean", "first_day", "last_row", "weekday"))
  }

  # -------------------------------------------------------------
  # 2. Write the file
  # -------------------------------------------------------------
  {
    dir.create(dirname(file),
               recursive    = TRUE,
               showWarnings = FALSE)

    data_lines <- do.call(paste, c(unname(as.list(epw_rows)), sep = ","))
    writeLines(c(header, data_lines), file)

    rm(list = c("header", "data_lines"))
  }

  return(invisible(NULL))
}
