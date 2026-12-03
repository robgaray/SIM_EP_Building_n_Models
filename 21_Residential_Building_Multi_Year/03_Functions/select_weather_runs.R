# -------------------------------------------------------------
# Function: select_weather_runs.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list of weather files that the model is simulated
# with, from the selection of the configuration and the weather
# files that the user has copied into the folder of weather files.
# It checks that every folder of the selection is written once,
# that run is 0 or 1, that at least one file has run = 1, that
# every file with run = 1 is on disk, and that its time zone is a
# number between -12 and 14 h. Every failure is listed, and the
# execution stops with all of them in one message.
# Each selected file is looked for first in a folder of its own,
# <folder>/<folder><extension>, as the repository
# SIM_Reference_Climate writes it, and then directly in the folder
# of weather files, <folder><extension>. The extensions are tried
# in the order given, and the first file found is taken.
# The city and the time zone of each file are read from its
# LOCATION line.
# -------------------------------------------------------------
# Inputs
#   selection      : data frame. The weather selection, with the
#                    columns folder (the name of the weather file,
#                    without extension) and run.
#   weather_folder : character. The folder of weather files.
#   extensions     : character vector. The extensions a weather
#                    file may have (for example .epw), in order of
#                    preference.
# -------------------------------------------------------------
# Outputs
#   A data frame with one row per weather file with run = 1, and
#   the columns:
#   - name: the name of the weather file, without extension
#   - city: the city of the weather file
#   - time_zone: the time zone of the weather file [h]
#   - weather_file: the path of the weather file on disk
# -------------------------------------------------------------
# Code outline
# 1. Check the selection
# 2. Find the selected weather files
# 3. Read the location of each weather file
# 4. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# weather_runs <- select_weather_runs(
#   selection      = parameters$weather_selection,
#   weather_folder = paths$typical_weather_folder,
#   extensions     = strsplit(parameters$simulation$weather_extensions,
#                             " ", fixed = TRUE)[[1]]
# )
# -------------------------------------------------------------
select_weather_runs <- function(selection,
                                weather_folder,
                                extensions
                                ) {

  # -------------------------------------------------------------
  # 1. Check the selection
  # -------------------------------------------------------------
  {
    failures <- character(0)

    repeated <- unique(selection$folder[duplicated(selection$folder)])
    failures <- c(failures,
                  sprintf("folder written twice in the selection: %s",
                          repeated))

    bad_run  <- !selection$run %in% c(0, 1)
    failures <- c(failures,
                  sprintf("run of %s is not 0 or 1",
                          selection$folder[bad_run]))

    selected_names <- unique(selection$folder[selection$run %in% 1])

    if (length(selected_names) == 0) {
      failures <- c(failures, "no weather file has run = 1")
    }

    rm(list = c("repeated", "bad_run"))
  }

  # -------------------------------------------------------------
  # 2. Find the selected weather files
  # A file that is not on disk is reported with what the user must
  # copy, and where.
  # -------------------------------------------------------------
  {
    weather_files <- rep(NA_character_, length(selected_names))

    for (CONT_001 in seq_along(selected_names)) {
      {
        file_name  <- paste0(selected_names[CONT_001], extensions)
        candidates <- c(file.path(weather_folder,
                                  selected_names[CONT_001],
                                  file_name),
                        file.path(weather_folder, file_name))
        found      <- candidates[file.exists(candidates)]

        if (length(found) > 0) {
          weather_files[CONT_001] <- found[1]
        } else {
          failures <- c(failures,
                        paste0("weather file not found: ",
                               selected_names[CONT_001], ". Copy ",
                               selected_names[CONT_001], " (",
                               paste(file_name, collapse = " or "),
                               ") into ", weather_folder,
                               "; it can be obtained with the ",
                               "repository SIM_Reference_Climate"))
        }
      }
    }

    rm(list = intersect(c("CONT_001", "file_name", "candidates",
                          "found"), ls()))
  }

  # -------------------------------------------------------------
  # 3. Read the location of each weather file
  # read_epw_location reads the city and the time zone of each
  # file found from its LOCATION line, so that the results name
  # their city and are given in UTC.
  # -------------------------------------------------------------
  {
    found_rows   <- !is.na(weather_files)
    weather_runs <- data.frame(
      name             = selected_names[found_rows],
      city             = character(sum(found_rows)),
      time_zone        = numeric(sum(found_rows)),
      weather_file     = weather_files[found_rows],
      stringsAsFactors = FALSE
    )

    for (CONT_002 in seq_len(nrow(weather_runs))) {
      {
        location <- read_epw_location(
          epw_file = weather_runs$weather_file[CONT_002]
        )

        weather_runs$city[CONT_002]      <- location$city
        weather_runs$time_zone[CONT_002] <- location$time_zone
      }
    }

    bad_zone <- is.na(weather_runs$time_zone) |
                weather_runs$time_zone < -12 |
                weather_runs$time_zone > 14
    failures <- c(failures,
                  sprintf("time zone of %s is not between -12 and 14 h",
                          weather_runs$name[bad_zone]))

    rm(list = intersect(c("selected_names", "weather_files",
                          "found_rows", "CONT_002", "location",
                          "bad_zone"), ls()))
  }

  # -------------------------------------------------------------
  # 4. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the weather selection failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(weather_runs)
}
