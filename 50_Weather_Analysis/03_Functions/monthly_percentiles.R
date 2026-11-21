# -------------------------------------------------------------
# Function: monthly_percentiles.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes, for one location, the percentiles of the hourly
# temperature and of the daily irradiation of each month, for the
# typical year and for each year of the multi-year file, and for
# all the years of the multi-year file together. The year of a
# typical year is not used, as each of its months may come from a
# different year.
# -------------------------------------------------------------
# Inputs
#   typical     : list, from read_epw_weather() for the typical
#                 year.
#   multi_year  : list, from read_epw_weather() for the
#                 multi-year file.
#   percentiles : numeric [%]. The percentiles.
# -------------------------------------------------------------
# Outputs
#   A data frame with the columns:
#   - variable: temperature [C] or irradiation [kWh/m2/day]
#   - source: TMYx, the year (for example 2021) or all_years
#   - month: 1 to 12
#   - percentile: the percentile [%]
#   - value: its value
# -------------------------------------------------------------
# Code outline
# 1. Gather the samples of each source
# 2. Compute the percentiles
# -------------------------------------------------------------
# Usage instructions
# location_percentiles <- monthly_percentiles(
#   typical     = read_epw_weather(file = weather_pairs$typical_file[1]),
#   multi_year  = read_epw_weather(file = weather_pairs$multi_year_file[1]),
#   percentiles = c(5, 50, 95)
# )
# -------------------------------------------------------------
monthly_percentiles <- function(typical,
                                multi_year,
                                percentiles
                                ) {

  # -------------------------------------------------------------
  # 1. Gather the samples of each source
  # Each source is a pair of tables (hourly, daily) with the
  # source label.
  # -------------------------------------------------------------
  {
    years   <- sort(unique(multi_year$hourly$year))
    sources <- list(TMYx = typical, all_years = multi_year)

    for (CONT_001 in years) {
      {
        sources[[as.character(CONT_001)]] <- list(
          hourly = multi_year$hourly[multi_year$hourly$year == CONT_001, ],
          daily  = multi_year$daily[multi_year$daily$year == CONT_001, ]
        )
      }
    }

    sources <- sources[c("TMYx", as.character(years), "all_years")]

    rm(list = c("years", "CONT_001"))
  }

  # -------------------------------------------------------------
  # 2. Compute the percentiles
  # quantile type 7 is the default of R: linear interpolation
  # between the ordered values.
  # -------------------------------------------------------------
  {
    result_rows <- list()

    for (CONT_002 in names(sources)) {
      {
        for (CONT_003 in 1:12) {
          {
            temperature <- sources[[CONT_002]]$hourly$temperature[
              sources[[CONT_002]]$hourly$month == CONT_003]
            irradiation <- sources[[CONT_002]]$daily$irradiation[
              sources[[CONT_002]]$daily$month == CONT_003]

            result_rows[[length(result_rows) + 1]] <- data.frame(
              variable   = rep(c("temperature", "irradiation"),
                               each = length(percentiles)),
              source     = CONT_002,
              month      = CONT_003,
              percentile = rep(percentiles, times = 2),
              value      = c(quantile(temperature, percentiles / 100,
                                      names = FALSE),
                             quantile(irradiation, percentiles / 100,
                                      names = FALSE)),
              stringsAsFactors = FALSE
            )
          }
        }
      }
    }

    location_percentiles <- do.call(rbind, result_rows)

    rm(list = c("sources", "result_rows", "temperature", "irradiation",
                "CONT_002", "CONT_003"))
  }

  return(location_percentiles)
}
