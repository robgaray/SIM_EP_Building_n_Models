# -------------------------------------------------------------
# Script: 02_weather_selection.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list of weather files that the model is simulated
# with: those of the weather selection with run = 1, with the
# path of their weather file and their city and time zone, read
# from the file itself.
# The weather files hold several real years (ten, 2016 to 2025,
# for the ERA5 files of the repository SIM_Reference_Climate).
# The user copies them into the folder of multi-year weather files
# of the repository, paths$multi_year_weather_folder, each one in
# a folder of its own (<name>/<name>.epw.gz) or directly in that
# folder, compressed with gzip (.epw.gz) or not (.epw). Nothing is
# downloaded. The execution stops, naming every selected file that
# is missing, when one of them is not there.
# Each weather file is read as it is and cut to the years of the
# simulation, from first_year to last_year, and the cut file, not
# compressed, is the one that the model is simulated with.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   The selected weather files, in paths$multi_year_weather_folder
# -------------------------------------------------------------
# Outputs
#   weather_runs : data frame. One row per weather file simulated,
#                  with the columns:
#                  - name: the name of the weather file
#                  - city: the city of the weather file
#                  - time_zone: the time zone of the weather file
#                    [h]
#                  - weather_file: the path of its .epw file cut
#                    to the years of the simulation
#                  - source_weather_file: the path of the weather
#                    file of several years, as the user copied it
#   The cut weather files, in paths$cut_weather_folder.
# -------------------------------------------------------------
# Code outline
# 1. Select the weather files
# 2. Cut the weather files to the years of the simulation
# -------------------------------------------------------------
# Usage instructions
# Run by 21_Residential_Building_Multi_Year/Main.R, after
# 01_initiation.R:
#   source(file.path("21_Residential_Building_Multi_Year",
#                    "04_Scripts",
#                    "02_weather_selection.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Select the weather files
# select_weather_runs keeps the weather files with run = 1, finds
# each one in the folder of multi-year weather files, reads its
# city and time zone, and stops the execution if the selection is
# wrong or names a file that is not there.
# -------------------------------------------------------------
{
  weather_runs <- select_weather_runs(
    selection      = parameters$weather_selection,
    weather_folder = paths$multi_year_weather_folder,
    extensions     = strsplit(parameters$simulation$weather_extensions,
                              " ", fixed = TRUE)[[1]]
  )

  message(nrow(weather_runs), " weather file(s) selected: ",
          paste(weather_runs$name, collapse = ", "))
}

# -------------------------------------------------------------
# 2. Cut the weather files to the years of the simulation
# cut_epw_years keeps the rows of the years of the simulation,
# leap days included, updates the header to them, and stops the
# execution if the weather file does not hold every day of them.
# The path of each weather file is then that of its cut file, and
# the path of the file of several years is kept, as the sizing of
# the heating and cooling reads all its years.
# -------------------------------------------------------------
{
  weather_runs$source_weather_file <- weather_runs$weather_file

  for (CONT_001 in seq_len(nrow(weather_runs))) {
    {
      cut_file <- file.path(paths$cut_weather_folder,
                            paste0(weather_runs$name[CONT_001], "_",
                                   parameters$simulation$first_year, "-",
                                   parameters$simulation$last_year,
                                   ".epw"))

      cut_epw_years(
        source_file = weather_runs$weather_file[CONT_001],
        target_file = cut_file,
        first_year  = parameters$simulation$first_year,
        last_year   = parameters$simulation$last_year
      )

      weather_runs$weather_file[CONT_001] <- cut_file
    }
  }

  rm(list = intersect(c("CONT_001", "cut_file"), ls()))
}
