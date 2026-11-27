# -------------------------------------------------------------
# Script: 02_weather_selection.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list of weather files that the model is simulated
# with: those of the weather selection with run = 1, with the
# path of their .epw file, their city and time zone, read from
# the file itself, and their zone of the CTE and envelope source,
# which set the values of the envelope variants.
# The weather files are typical years that the user copies into
# the folder of typical-year weather files of the repository,
# paths$typical_weather_folder, each one in a folder of its own
# (<name>/<name>.epw) or directly as <name>.epw. Nothing is
# downloaded. The execution stops, naming every selected file that
# is missing, when one of them is not there.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   The selected weather files, in paths$typical_weather_folder
# -------------------------------------------------------------
# Outputs
#   weather_runs : data frame. One row per weather file simulated,
#                  with the columns:
#                  - name: the name of the weather file
#                  - city: the city of the weather file
#                  - time_zone: the time zone of the weather file
#                    [h]
#                  - weather_file: the path of its .epw file
#                  - cte_zone, envelope_source: as in the weather
#                    selection, for the envelope variants
# -------------------------------------------------------------
# Code outline
# 1. Select the weather files
# -------------------------------------------------------------
# Usage instructions
# Run by 20_Residential_Building/Main.R, after 01_initiation.R:
#   source(file.path("20_Residential_Building",
#                    "04_Scripts",
#                    "02_weather_selection.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Select the weather files
# select_weather_runs keeps the weather files with run = 1, finds
# each one in the folder of typical-year weather files, reads its
# city and time zone, and stops the execution if the selection is
# wrong or names a file that is not there.
# -------------------------------------------------------------
{
  weather_runs <- select_weather_runs(
    selection      = parameters$weather_selection,
    weather_folder = paths$typical_weather_folder,
    extensions     = strsplit(parameters$simulation$weather_extensions,
                              " ", fixed = TRUE)[[1]]
  )

  selection_rows               <- match(weather_runs$name,
                                        parameters$weather_selection$folder)
  weather_runs$cte_zone        <- as.character(
    parameters$weather_selection$cte_zone[selection_rows])
  weather_runs$envelope_source <- as.character(
    parameters$weather_selection$envelope_source[selection_rows])

  rm(list = c("selection_rows"))

  message(nrow(weather_runs), " weather file(s) selected: ",
          paste(weather_runs$name, collapse = ", "))
}
