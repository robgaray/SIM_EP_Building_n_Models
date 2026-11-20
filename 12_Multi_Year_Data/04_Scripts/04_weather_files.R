# -------------------------------------------------------------
# Script: 04_weather_files.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the multi-year EnergyPlus weather file of every location
# from its ERA5 series, and writes the catalogue of the files.
# Each file is a folder with the .epw file of the years of the
# configuration, and the .ddy and .stat files of the standard
# weather file of the same location, for its design days and its
# climate summary. The EPW file takes the coordinates of the ERA5
# cell, which ERA5 gives with each series, so that the position of
# the sun agrees with the radiation.
# -------------------------------------------------------------
# Inputs
#   locations  : data frame, from 03_download.R
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   The ERA5 series, in 12_Multi_Year_Data/90_Output/01_ERA5/.
# -------------------------------------------------------------
# Outputs
#   catalogue : data frame. The catalogue of the multi-year files.
#   In 12_Multi_Year_Data/90_Output/02_Weather/:
#   - one folder per location, with its .epw, .ddy and .stat
#     files
#   - 00_Weather_files.csv: the catalogue, with the same columns
#     as the catalogue of the standard weather files
# -------------------------------------------------------------
# Code outline
# 1. Build the weather file of each location
# 2. Write the catalogue
# -------------------------------------------------------------
# Usage instructions
# Run by 12_Multi_Year_Data/Main.R, after 03_download.R:
#   source(file.path("12_Multi_Year_Data",
#                    "04_Scripts",
#                    "04_weather_files.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Build the weather file of each location
# convert_era5_to_epw turns the series into the hourly rows of the
# EPW format, and write_epw writes the file.
# -------------------------------------------------------------
{
  catalogue_rows <- list()
  years_label    <- paste0(parameters$download$first_year, "-",
                           parameters$download$last_year)

  for (CONT_001 in seq_len(nrow(locations))) {
    {
      era5 <- read.csv(locations$era5_file[CONT_001],
                       stringsAsFactors = FALSE)

      cell_latitude  <- era5$latitude[1]
      cell_longitude <- era5$longitude[1]

      epw_rows <- convert_era5_to_epw(
        era5              = era5,
        time_zone         = locations$time_zone[CONT_001],
        latitude          = cell_latitude,
        longitude         = cell_longitude,
        first_year        = parameters$download$first_year,
        last_year         = parameters$download$last_year,
        min_sun_elevation = parameters$download$min_sun_elevation
      )

      weather_folder <- file.path(paths$weather_folder,
                                  locations$name[CONT_001])
      file_stem      <- file.path(weather_folder, locations$name[CONT_001])

      write_epw(
        file      = paste0(file_stem, ".epw"),
        epw_rows  = epw_rows,
        location  = list(city      = locations$city[CONT_001],
                         country   = locations$country[CONT_001],
                         latitude  = cell_latitude,
                         longitude = cell_longitude,
                         time_zone = locations$time_zone[CONT_001],
                         elevation = locations$elevation[CONT_001]),
        comment_1 = paste0("ERA5 hourly reanalysis (Copernicus Climate ",
                           "Data Store; dataset ",
                           parameters$download$dataset, ")"),
        comment_2 = paste("Years", years_label, "for",
                          locations$city[CONT_001],
                          "; ERA5 cell nearest to the station of",
                          basename(locations$standard_folder[CONT_001]))
      )

      for (CONT_002 in c(".ddy", ".stat")) {
        {
          standard_file <- file.path(
            locations$standard_folder[CONT_001],
            paste0(basename(locations$standard_folder[CONT_001]), CONT_002))
          file.copy(standard_file, paste0(file_stem, CONT_002),
                    overwrite = TRUE)
        }
      }

      catalogue_rows[[CONT_001]] <- data.frame(
        city       = locations$city[CONT_001],
        country    = locations$country[CONT_001],
        station    = paste0("ERA5 cell of ",
                            basename(locations$standard_folder[CONT_001])),
        wmo        = "-",
        data_set   = paste("ERA5", years_label),
        latitude   = cell_latitude,
        longitude  = cell_longitude,
        time_zone  = locations$time_zone[CONT_001],
        elevation  = locations$elevation[CONT_001],
        folder     = paste0(paths$weather_folder, "/",
                            locations$name[CONT_001]),
        source_url = paste0("https://cds.climate.copernicus.eu/datasets/",
                            parameters$download$dataset),
        stringsAsFactors = FALSE
      )

      message("Weather file of ", locations$name[CONT_001])

      rm(list = c("era5", "epw_rows", "weather_folder", "file_stem",
                  "standard_file", "cell_latitude", "cell_longitude",
                  "CONT_002"))
    }
  }

  catalogue <- do.call(rbind, catalogue_rows)

  rm(list = c("catalogue_rows", "years_label", "CONT_001"))
}

# -------------------------------------------------------------
# 2. Write the catalogue
# It has the layout of the catalogue of the standard weather
# files, so that the cases read both in the same way.
# -------------------------------------------------------------
{
  catalogue_lines <- c(
    "# 00_Weather_files.csv",
    "# Data file: catalogue of the multi-year weather files",
    "# -------------------------------------------------------------",
    "# One row per weather file of 12_Multi_Year_Data/90_Output/02_Weather/,",
    "# built by 12_Multi_Year_Data/Main.R from the ERA5 reanalysis.",
    "# The columns are those of 11_Standard_Climate_Files/00_Weather_files.csv.",
    "# latitude and longitude are those of the ERA5 cell.",
    "# -------------------------------------------------------------",
    paste(names(catalogue), collapse = ","),
    "-(text),-(text),-(text),-(text),-(text),deg,deg,h,m,-(text),-(text)",
    do.call(paste, c(unname(as.list(catalogue)), sep = ","))
  )

  writeLines(catalogue_lines, paths$catalogue_file)

  rm(list = c("catalogue_lines"))
}
