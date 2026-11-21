# -------------------------------------------------------------
# Script: 04_figures.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the graphs of the comparison:
# - one graph per location, with the monthly median and band of
#   the hourly temperature and of the daily irradiation of the
#   typical year and of each year of the multi-year file
# - four summary graphs, with the differences of all the locations
#   by month, for the median and for the low and high reference
#   percentiles of the temperature, and for the median of the
#   irradiation
# -------------------------------------------------------------
# Inputs
#   weather_pairs : data frame, from 02_weather_files.R
#   percentiles   : data frame, from 03_percentiles.R
#   differences   : data frame, from 03_percentiles.R
#   paths         : list, from 01_initiation.R
#   parameters    : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   In 50_Weather_Analysis/90_Output/02_Figures/:
#   - locations/<name>.jpg: the graph of each location
#   - summary_<variable>_P<percentile>.jpg: the summary graphs
# -------------------------------------------------------------
# Code outline
# 1. Graph of each location
# 2. Summary graphs
# -------------------------------------------------------------
# Usage instructions
# Run by 50_Weather_Analysis/Weather_Analysis.R, after
# 03_percentiles.R:
#   source(file.path("50_Weather_Analysis",
#                    "04_Scripts",
#                    "04_figures.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Graph of each location
# save_jpeg_plot opens each image and always closes it;
# plot_location_percentiles draws the two panels.
# -------------------------------------------------------------
{
  band <- c(parameters$analysis$reference_percentile_low,
            parameters$analysis$reference_percentile_high)

  for (CONT_001 in seq_len(nrow(weather_pairs))) {
    {
      save_jpeg_plot(
        file   = file.path(paths$figures_folder, "locations",
                           paste0(weather_pairs$name[CONT_001], ".",
                                  parameters$plots$file_extension)),
        width  = parameters$plots$width,
        height = parameters$plots$height,
        draw   = function() {
          plot_location_percentiles(
            location_percentiles = percentiles[percentiles$name ==
                                               weather_pairs$name[CONT_001], ],
            band                 = band,
            title                = paste0(weather_pairs$city[CONT_001], " (",
                                          weather_pairs$country[CONT_001],
                                          "): ERA5 years and TMYx"),
            plot_settings        = parameters$plots
          )
        }
      )
    }
  }

  rm(list = c("CONT_001"))
}

# -------------------------------------------------------------
# 2. Summary graphs
# plot_difference_summary draws one box per month with the
# differences of all the locations.
# -------------------------------------------------------------
{
  summary_graphs <- data.frame(
    variable   = c("temperature", "temperature", "temperature",
                   "irradiation"),
    percentile = c(50, band[1], band[2], 50),
    half_range = c(rep(parameters$plots$difference_temperature, 3),
                   parameters$plots$difference_radiation),
    y_label    = c(rep("ERA5 - TMYx [degC]", 3), "ERA5 - TMYx [kWh/m2]"),
    title      = c(paste0("Hourly temperature, P", c(50, band[1], band[2])),
                   "Daily irradiation, P50"),
    stringsAsFactors = FALSE
  )

  for (CONT_002 in seq_len(nrow(summary_graphs))) {
    {
      save_jpeg_plot(
        file   = file.path(paths$figures_folder,
                           paste0("summary_", summary_graphs$variable[CONT_002],
                                  "_P", summary_graphs$percentile[CONT_002],
                                  ".", parameters$plots$file_extension)),
        width  = parameters$plots$width,
        height = parameters$plots$height,
        draw   = function() {
          plot_difference_summary(
            differences   = differences,
            variable      = summary_graphs$variable[CONT_002],
            percentile    = summary_graphs$percentile[CONT_002],
            half_range    = summary_graphs$half_range[CONT_002],
            y_label       = summary_graphs$y_label[CONT_002],
            title         = paste0(summary_graphs$title[CONT_002],
                                   ": all ERA5 years minus TMYx, ",
                                   length(unique(differences$name)),
                                   " locations"),
            plot_settings = parameters$plots
          )
        }
      )
    }
  }

  rm(list = c("band", "summary_graphs", "CONT_002"))
}
