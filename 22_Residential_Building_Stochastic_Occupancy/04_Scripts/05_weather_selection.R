# -------------------------------------------------------------
# Script: 05_weather_selection.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list of weather files that the model is simulated
# with: those of the weather selection with run = 1, with the
# path of their .epw file and their time zone, taken from the
# catalogue of weather files.
# The catalogue and the weather files belong to the weather
# repository SIM_Reference_Climate. Each one is taken from the
# local copy of that repository, a folder next to the root of
# this repository; when it is not there, from the cache of weather
# files of the model. Else, the catalogue is downloaded from GitHub
# into that cache, and each selected .epw file is taken out of
# the .zip file of climate.onebuilding.org that the catalogue
# gives for it, downloaded into that cache. Only the catalogue and
# the selected .epw files are downloaded.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   The catalogue of weather files of the weather repository, at
#   the path of parameters$simulation$weather_catalogue
# -------------------------------------------------------------
# Outputs
#   weather_runs : data frame. One row per weather file simulated,
#                  with the columns:
#                  - name: the name of the folder of the file
#                  - city: the city it stands for
#                  - weather_source: the path of its .epw file
#                    inside the weather repository
#                  - time_zone: the time zone of the station [h]
#                  - download_url: the address of the .zip file
#                    that holds its .epw file, or -
#                  - weather_file: the path of its .epw file on
#                    disk
#   The downloaded files, in the cache of weather files of the
#   model, paths$weather_cache_folder.
# -------------------------------------------------------------
# Code outline
# 1. Read the catalogue of weather files
# 2. Select the weather files
# 3. Find the weather files on disk
# -------------------------------------------------------------
# Usage instructions
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R,
# after 04_occupancy_figures.R:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "04_Scripts",
#                    "05_weather_selection.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Read the catalogue of weather files
# get_climate_file finds the catalogue in the local copy of the
# weather repository or in the cache, or downloads it. The
# catalogue has the layout of a configuration table, with a row of
# units under its header.
# -------------------------------------------------------------
{
  weather_catalogue <- read_config_table(
    file = get_climate_file(
      relative_path    = parameters$simulation$weather_catalogue,
      climate_folder   = paths$climate_repository_folder,
      cache_folder     = paths$weather_cache_folder,
      download_url     = paste0(
        parameters$simulation$climate_raw_url,
        utils::URLencode(parameters$simulation$weather_catalogue)
      ),
      download_timeout = parameters$simulation$download_timeout
    )
  )
}

# -------------------------------------------------------------
# 2. Select the weather files
# select_weather_runs keeps the weather files with run = 1, and
# stops the execution if the selection names a file that is not
# in the catalogue.
# -------------------------------------------------------------
{
  weather_runs <- select_weather_runs(
    selection = parameters$weather_selection,
    catalogue = weather_catalogue
  )

  message(nrow(weather_runs), " weather file(s) selected: ",
          paste(weather_runs$name, collapse = ", "))

  rm(list = c("weather_catalogue"))
}

# -------------------------------------------------------------
# 3. Find the weather files on disk
# get_climate_file finds each selected .epw file in the local copy
# of the weather repository or in the cache, or else downloads the
# .zip file of its source_url and takes the .epw file out of it.
# It stops the execution, naming the address, when it cannot, and,
# for a file with no address (-), asks the user to get it with the
# weather repository.
# -------------------------------------------------------------
{
  weather_runs$weather_file <- character(nrow(weather_runs))

  for (CONT_001 in seq_len(nrow(weather_runs))) {
    {
      weather_runs$weather_file[CONT_001] <- get_climate_file(
        relative_path    = weather_runs$weather_source[CONT_001],
        climate_folder   = paths$climate_repository_folder,
        cache_folder     = paths$weather_cache_folder,
        download_url     = weather_runs$download_url[CONT_001],
        download_timeout = parameters$simulation$download_timeout
      )
    }
  }

  rm(list = intersect(c("CONT_001"), ls()))
}
