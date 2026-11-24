# -------------------------------------------------------------
# Script: 02_weather_selection.R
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
# files of the model; and else it is downloaded from GitHub into
# that cache. Only the catalogue and the selected weather files
# are downloaded.
# The weather files hold ten years (2016 to 2025) and are
# compressed with gzip (.epw.gz). Each one is read compressed and
# cut to the years of the simulation, from first_year to
# last_year, and the cut file, not compressed, is the one that the
# model is simulated with.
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
#                  - weather_source: the path of its .epw.gz
#                    file inside the weather repository
#                  - time_zone: the time zone of the station [h]
#                  - weather_file: the path of its .epw file cut
#                    to the years of the simulation
#   The downloaded files, in the cache of weather files of the
#   model, paths$weather_cache_folder.
#   The cut weather files, in paths$cut_weather_folder.
# -------------------------------------------------------------
# Code outline
# 1. Read the catalogue of weather files
# 2. Select the weather files
# 3. Find the weather files on disk
# 4. Cut the weather files to the years of the simulation
# -------------------------------------------------------------
# Usage instructions
# Run by 21_Residential_Building_Multi_Year/Main.R, after
# 01_initiation.R:
#   source(file.path("21_Residential_Building_Multi_Year",
#                    "04_Scripts",
#                    "02_weather_selection.R"))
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
# get_climate_file finds each selected .epw.gz file in the local
# copy of the weather repository or in the cache, or downloads it
# from GitHub, and stops the execution, naming the address, when
# it cannot. The file stays compressed.
# -------------------------------------------------------------
{
  weather_runs$weather_file <- character(nrow(weather_runs))

  for (CONT_001 in seq_len(nrow(weather_runs))) {
    {
      weather_runs$weather_file[CONT_001] <- get_climate_file(
        relative_path    = weather_runs$weather_source[CONT_001],
        climate_folder   = paths$climate_repository_folder,
        cache_folder     = paths$weather_cache_folder,
        download_url     = paste0(
          parameters$simulation$climate_raw_url,
          utils::URLencode(weather_runs$weather_source[CONT_001])
        ),
        download_timeout = parameters$simulation$download_timeout
      )
    }
  }

  rm(list = intersect(c("CONT_001"), ls()))
}

# -------------------------------------------------------------
# 4. Cut the weather files to the years of the simulation
# cut_epw_years keeps the rows of the years of the simulation,
# leap days included, updates the header to them, and stops the
# execution if the weather file does not hold every day of them.
# The path of each weather file is then that of its cut file.
# -------------------------------------------------------------
{
  for (CONT_002 in seq_len(nrow(weather_runs))) {
    {
      cut_file <- file.path(paths$cut_weather_folder,
                            paste0(weather_runs$name[CONT_002], "_",
                                   parameters$simulation$first_year, "-",
                                   parameters$simulation$last_year,
                                   ".epw"))

      cut_epw_years(
        source_file = weather_runs$weather_file[CONT_002],
        target_file = cut_file,
        first_year  = parameters$simulation$first_year,
        last_year   = parameters$simulation$last_year
      )

      weather_runs$weather_file[CONT_002] <- cut_file
    }
  }

  rm(list = intersect(c("CONT_002", "cut_file"), ls()))
}
