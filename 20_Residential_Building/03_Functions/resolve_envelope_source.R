# -------------------------------------------------------------
# Function: resolve_envelope_source.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Finds which envelope values a weather file takes:
# - envelope_source, when it is not -, names the typology of the
#   file (for example ITA_D for Rome).
# - Otherwise the country of the file, the first three letters of
#   its name, gives it: ESP for Spain, or the source of the country
#   in the table of countries.
# - The source ESP takes the Spanish levels of the winter zone of
#   the CTE: the letter of cte_zone (alpha, A to E), without its
#   summer number.
# A file whose source cannot be found, or whose source is ESP and
# that has no cte_zone, gets NA, so that its model can only be
# simulated with the variant MODEL.
# -------------------------------------------------------------
# Inputs
#   weather_name    : character. The name of the weather file.
#   cte_zone        : character. Its zone of the CTE, or -.
#   envelope_source : character. Its typology, or -.
#   countries       : data frame. The table of countries, with the
#                     columns country and source.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - source: character, ESP or a typology of the other countries;
#     NA when it cannot be found
#   - zone: character, the winter zone of the CTE when the source
#     is ESP; NA otherwise
# -------------------------------------------------------------
# Code outline
# 1. Find the source
# 2. Find the winter zone
# -------------------------------------------------------------
# Usage instructions
# envelope_source <- resolve_envelope_source(
#   weather_name    = "ESP_Bilbao.08250_SWEC",
#   cte_zone        = "C1",
#   envelope_source = "-",
#   countries       = parameters$envelope$countries
# )
# -------------------------------------------------------------
resolve_envelope_source <- function(weather_name,
                                    cte_zone,
                                    envelope_source,
                                    countries
                                    ) {

  # -------------------------------------------------------------
  # 1. Find the source
  # -------------------------------------------------------------
  {
    country <- substr(weather_name, 1, 3)
    source  <- NA_character_

    if (envelope_source != "-") {
      source <- envelope_source
    } else if (country == "ESP") {
      source <- "ESP"
    } else if (country %in% countries$country) {
      source <- countries$source[match(country, countries$country)]
    }
  }

  # -------------------------------------------------------------
  # 2. Find the winter zone
  # -------------------------------------------------------------
  {
    zone <- NA_character_

    if (!is.na(source) && source == "ESP") {
      if (cte_zone == "-") {
        source <- NA_character_
      } else {
        zone <- sub("[0-9]$", "", cte_zone)
      }
    }

    rm(list = c("country"))
  }

  return(list(source = source,
              zone   = zone))
}
