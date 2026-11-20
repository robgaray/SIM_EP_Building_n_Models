# -------------------------------------------------------------
# Function: select_weather_runs.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list of weather files that the model is simulated
# with, from the selection of the configuration and the catalogue
# of weather files. It checks that every folder of the selection
# is written once, that every folder with run = 1 is in the
# catalogue (a folder with run = 0 may be missing from it, when
# its multi-year file has not been built), that run is 0 or 1,
# that the time zone of each selected file is a number between
# -12 and 14 h, and that its .epw file exists. Every failure is
# listed, and the execution stops with all of them in one message.
# -------------------------------------------------------------
# Inputs
#   selection      : data frame. The weather selection, with the
#                    columns folder and run.
#   catalogue      : data frame. The catalogue of weather files,
#                    with the columns city, folder and time_zone
#                    [h], among others.
#   weather_folder : character. The folder of the weather files.
# -------------------------------------------------------------
# Outputs
#   A data frame with one row per weather file with run = 1, and
#   the columns:
#   - name: the name of the folder of the weather file
#   - city: the city that the weather file stands for
#   - weather_file: the path of its .epw file
#   - time_zone: the time zone of the station [h]
# -------------------------------------------------------------
# Code outline
# 1. Check the selection
# 2. Join the selection and the catalogue
# 3. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# weather_runs <- select_weather_runs(
#   selection      = parameters$weather_selection,
#   catalogue      = weather_catalogue,
#   weather_folder = paths$weather_folder
# )
# -------------------------------------------------------------
select_weather_runs <- function(selection,
                                catalogue,
                                weather_folder
                                ) {

  # -------------------------------------------------------------
  # 1. Check the selection
  # The folders of the catalogue carry the path from the root, and
  # the selection only their last name, so both are compared by
  # that name.
  # -------------------------------------------------------------
  {
    failures         <- character(0)
    catalogue_names  <- basename(catalogue$folder)

    repeated <- unique(selection$folder[duplicated(selection$folder)])
    failures <- c(failures,
                  sprintf("folder written twice in the selection: %s",
                          repeated))

    unknown  <- setdiff(selection$folder[selection$run == 1],
                        catalogue_names)
    failures <- c(failures,
                  sprintf("selected folder not in the weather catalogue: %s",
                          unknown))

    bad_run  <- !selection$run %in% c(0, 1)
    failures <- c(failures,
                  sprintf("run of %s is not 0 or 1",
                          selection$folder[bad_run]))

    rm(list = c("repeated", "unknown", "bad_run"))
  }

  # -------------------------------------------------------------
  # 2. Join the selection and the catalogue
  # -------------------------------------------------------------
  {
    selected_names <- selection$folder[selection$run == 1 &
                                       selection$folder %in% catalogue_names]
    catalogue_rows <- match(selected_names, catalogue_names)

    weather_runs <- data.frame(
      name         = selected_names,
      city         = catalogue$city[catalogue_rows],
      weather_file = file.path(weather_folder,
                               selected_names,
                               paste0(selected_names, ".epw")),
      time_zone    = suppressWarnings(
        as.numeric(catalogue$time_zone[catalogue_rows])),
      stringsAsFactors = FALSE
    )

    if (nrow(weather_runs) == 0) {
      failures <- c(failures, "no weather file has run = 1")
    }

    bad_zone <- is.na(weather_runs$time_zone) |
                weather_runs$time_zone < -12 |
                weather_runs$time_zone > 14
    failures <- c(failures,
                  sprintf("time_zone of %s is not between -12 and 14 h",
                          weather_runs$name[bad_zone]))

    missing_files <- weather_runs$weather_file[
      !file.exists(weather_runs$weather_file)]
    failures      <- c(failures,
                       sprintf("weather file not found: %s",
                               missing_files))

    rm(list = c("catalogue_names", "selected_names", "catalogue_rows",
                "bad_zone", "missing_files"))
  }

  # -------------------------------------------------------------
  # 3. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the weather selection failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(weather_runs)
}
