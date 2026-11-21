# -------------------------------------------------------------
# Function: match_weather_files.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Pairs each multi-year weather file with the typical-year (TMYx)
# weather file of the same station. The name of a multi-year file
# is the name of its station followed by _ERA5 and its years (for
# example ESP_PV_Bilbao.AP.080250_ERA5.2021-2023), and the folder
# of a typical-year file is the name of its station followed by
# _TMYx and its years. A multi-year file whose station has no TMYx
# file, or more than one, stops the execution.
# -------------------------------------------------------------
# Inputs
#   standard_catalogue   : data frame. The catalogue of the
#                          typical-year files, with the columns city,
#                          country and folder.
#   multi_year_catalogue : data frame. The catalogue of the
#                          multi-year files, with the column folder.
# -------------------------------------------------------------
# Outputs
#   A data frame with one row per multi-year file and the columns:
#   - name: the name of the multi-year file
#   - city, country: of the station
#   - typical_file: the path of the .epw file of the typical year
#   - multi_year_file: the path of the .epw file of the years
# -------------------------------------------------------------
# Code outline
# 1. Find the typical year of each multi-year file
# -------------------------------------------------------------
# Usage instructions
# weather_pairs <- match_weather_files(
#   standard_catalogue   = standard_catalogue,
#   multi_year_catalogue = multi_year_catalogue
# )
# -------------------------------------------------------------
match_weather_files <- function(standard_catalogue,
                                multi_year_catalogue
                                ) {

  # -------------------------------------------------------------
  # 1. Find the typical year of each multi-year file
  # -------------------------------------------------------------
  {
    multi_names    <- basename(multi_year_catalogue$folder)
    standard_names <- basename(standard_catalogue$folder)
    stations       <- sub("_ERA5.*$", "", multi_names)

    typical_rows <- vapply(
      stations,
      function(station) {
        rows <- which(startsWith(standard_names, paste0(station, "_TMYx")))
        if (length(rows) != 1) {
          return(NA_integer_)
        }
        return(rows)
      },
      integer(1))

    if (any(is.na(typical_rows))) {
      stop(paste("No single TMYx file for the stations:",
                 paste(stations[is.na(typical_rows)], collapse = ", ")))
    }

    weather_pairs <- data.frame(
      name            = multi_names,
      city            = standard_catalogue$city[typical_rows],
      country         = standard_catalogue$country[typical_rows],
      typical_file    = file.path(standard_catalogue$folder[typical_rows],
                                  paste0(standard_names[typical_rows],
                                         ".epw")),
      multi_year_file = file.path(multi_year_catalogue$folder,
                                  paste0(multi_names, ".epw")),
      stringsAsFactors = FALSE
    )

    rownames(weather_pairs) <- NULL

    rm(list = c("multi_names", "standard_names", "stations",
                "typical_rows"))
  }

  return(weather_pairs)
}
