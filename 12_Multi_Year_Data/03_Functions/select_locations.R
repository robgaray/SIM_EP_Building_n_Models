# -------------------------------------------------------------
# Function: select_locations.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Lists the locations of the multi-year weather files: those of
# the catalogue of standard weather files, without the excluded
# ones. Each location keeps the city, the country, the coordinates,
# the time zone and the elevation of its standard weather file,
# and gets the name of its multi-year file: the name of the
# standard file without its data set, followed by ERA5 and the
# years (for example ESP_PV_Bilbao.AP.080250_ERA5.2021-2023).
# Every excluded folder shall be in the catalogue, and the
# coordinates and time zones shall be numbers in their ranges.
# -------------------------------------------------------------
# Inputs
#   catalogue  : data frame. The catalogue of standard weather
#                files, with the columns city, country, latitude
#                [deg], longitude [deg], time_zone [h], elevation
#                [m] and folder.
#   excluded   : data frame. The excluded locations, with the
#                column folder.
#   first_year : integer [year]. The first year of the files.
#   last_year  : integer [year]. The last year of the files.
# -------------------------------------------------------------
# Outputs
#   A data frame with one row per location and the columns name,
#   city, country, latitude, longitude, time_zone, elevation and
#   standard_folder (the folder of its standard weather file).
# -------------------------------------------------------------
# Code outline
# 1. Check the exclusions
# 2. Build the list of locations
# -------------------------------------------------------------
# Usage instructions
# locations <- select_locations(
#   catalogue  = standard_catalogue,
#   excluded   = parameters$excluded_locations,
#   first_year = parameters$download$first_year,
#   last_year  = parameters$download$last_year
# )
# -------------------------------------------------------------
select_locations <- function(catalogue,
                             excluded,
                             first_year,
                             last_year
                             ) {

  # -------------------------------------------------------------
  # 1. Check the exclusions
  # -------------------------------------------------------------
  {
    folder_names <- basename(catalogue$folder)
    unknown      <- setdiff(excluded$folder, folder_names)

    if (length(unknown) > 0) {
      stop(paste("Excluded folders not in the catalogue:",
                 paste(unknown, collapse = ", ")))
    }
  }

  # -------------------------------------------------------------
  # 2. Build the list of locations
  # The data set of a standard file starts at _TMYx or _SWEC.
  # -------------------------------------------------------------
  {
    kept <- !folder_names %in% excluded$folder

    locations <- data.frame(
      name            = paste0(sub("_(TMYx|SWEC).*$", "", folder_names[kept]),
                               "_ERA5.", first_year, "-", last_year),
      city            = catalogue$city[kept],
      country         = catalogue$country[kept],
      latitude        = as.numeric(catalogue$latitude[kept]),
      longitude       = as.numeric(catalogue$longitude[kept]),
      time_zone       = as.numeric(catalogue$time_zone[kept]),
      elevation       = as.numeric(catalogue$elevation[kept]),
      standard_folder = catalogue$folder[kept],
      stringsAsFactors = FALSE
    )

    if (any(is.na(locations$latitude) | abs(locations$latitude) > 90 |
            is.na(locations$longitude) | abs(locations$longitude) > 180 |
            is.na(locations$time_zone) | abs(locations$time_zone) > 14)) {
      stop("Coordinates or time zones of the catalogue out of range")
    }

    if (any(duplicated(locations$name))) {
      stop(paste("Multi-year file names written twice:",
                 paste(unique(locations$name[duplicated(locations$name)]),
                       collapse = ", ")))
    }

    rm(list = c("folder_names", "unknown", "kept"))
  }

  return(locations)
}
