# -------------------------------------------------------------
# Script: 03_percentiles.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes, for every pair of weather files, the monthly
# percentiles of the hourly temperature and of the daily
# irradiation of the typical year, of each year of the multi-year
# file and of all its years together, and their differences with
# the typical year. It then summarises the differences of all the
# locations by month.
# -------------------------------------------------------------
# Inputs
#   weather_pairs : data frame, from 02_weather_files.R
#   paths         : list, from 01_initiation.R
#   parameters    : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   percentiles : data frame. The percentiles, one row per
#                 location, variable, source, month and percentile.
#   differences : data frame. The difference of each source of the
#                 multi-year file with the typical year (source -
#                 TMYx), in the same layout, with the column
#                 difference.
#   In 50_Weather_Analysis/90_Output/01_Tables/:
#   - monthly_percentiles.csv: percentiles
#   - monthly_differences.csv: differences
#   - summary_by_month.csv: for each variable, source, month and
#     percentile, the mean, the median, the minimum and the maximum
#     of the differences of the locations
# -------------------------------------------------------------
# Code outline
# 1. Percentiles of each location
# 2. Differences with the typical year
# 3. Summary by month
# 4. Save the tables
# -------------------------------------------------------------
# Usage instructions
# Run by 50_Weather_Analysis/Weather_Analysis.R, after
# 02_weather_files.R:
#   source(file.path("50_Weather_Analysis",
#                    "04_Scripts",
#                    "03_percentiles.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Percentiles of each location
# read_epw_weather reads and checks each weather file, and
# monthly_percentiles computes its percentiles.
# -------------------------------------------------------------
{
  location_tables <- list()

  for (CONT_001 in seq_len(nrow(weather_pairs))) {
    {
      location_table <- monthly_percentiles(
        typical     = read_epw_weather(
          file              = weather_pairs$typical_file[CONT_001],
          temperature_range = c(parameters$analysis$valid_temperature_low,
                                parameters$analysis$valid_temperature_high),
          radiation_high    = parameters$analysis$valid_radiation_high
        ),
        multi_year  = read_epw_weather(
          file              = weather_pairs$multi_year_file[CONT_001],
          temperature_range = c(parameters$analysis$valid_temperature_low,
                                parameters$analysis$valid_temperature_high),
          radiation_high    = parameters$analysis$valid_radiation_high
        ),
        percentiles = parameters$analysis$percentile_values
      )

      location_tables[[CONT_001]] <- cbind(
        data.frame(name    = weather_pairs$name[CONT_001],
                   city    = weather_pairs$city[CONT_001],
                   country = weather_pairs$country[CONT_001],
                   stringsAsFactors = FALSE),
        location_table
      )
    }
  }

  percentiles <- do.call(rbind, location_tables)
  rownames(percentiles) <- NULL

  rm(list = c("location_tables", "location_table", "CONT_001"))
}

# -------------------------------------------------------------
# 2. Differences with the typical year
# Each value of a multi-year source is compared with the value of
# the typical year of the same location, variable, month and
# percentile.
# -------------------------------------------------------------
{
  key <- function(table) {
    paste(table$name, table$variable, table$month, table$percentile)
  }

  typical_rows <- percentiles[percentiles$source == "TMYx", ]
  differences  <- percentiles[percentiles$source != "TMYx", ]

  differences$typical    <- typical_rows$value[match(key(differences),
                                                     key(typical_rows))]
  differences$difference <- differences$value - differences$typical

  rm(list = c("key", "typical_rows"))
}

# -------------------------------------------------------------
# 3. Summary by month
# -------------------------------------------------------------
{
  summary_groups <- interaction(differences$variable, differences$source,
                                differences$month, differences$percentile,
                                drop = TRUE, sep = "|")

  summary_table <- do.call(rbind, lapply(
    split(differences, summary_groups),
    function(group) {
      data.frame(variable   = group$variable[1],
                 source     = group$source[1],
                 month      = group$month[1],
                 percentile = group$percentile[1],
                 locations  = nrow(group),
                 mean       = mean(group$difference),
                 median     = median(group$difference),
                 minimum    = min(group$difference),
                 maximum    = max(group$difference),
                 stringsAsFactors = FALSE)
    }))

  summary_table <- summary_table[order(summary_table$variable,
                                       summary_table$source,
                                       summary_table$month,
                                       summary_table$percentile), ]
  rownames(summary_table) <- NULL

  rm(list = c("summary_groups"))
}

# -------------------------------------------------------------
# 4. Save the tables
# The values are rounded to 3 decimals.
# -------------------------------------------------------------
{
  dir.create(dirname(paths$percentiles_file),
             recursive    = TRUE,
             showWarnings = FALSE)

  round_table <- function(table) {
    numeric_columns <- vapply(table, is.double, logical(1))
    table[numeric_columns] <- lapply(table[numeric_columns], round, 3)
    table
  }

  write.csv(round_table(percentiles),
            file      = paths$percentiles_file,
            row.names = FALSE)
  write.csv(round_table(differences),
            file      = paths$differences_file,
            row.names = FALSE)
  write.csv(round_table(summary_table),
            file      = paths$summary_file,
            row.names = FALSE)

  rm(list = c("round_table", "summary_table"))
}
