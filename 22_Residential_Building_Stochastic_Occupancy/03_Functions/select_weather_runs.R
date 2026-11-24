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
# is written once and is in the catalogue, that run is 0 or 1,
# and that the time zone of each selected file is a number between
# -12 and 14 h. Every failure is listed, and the execution stops
# with all of them in one message.
# The folders of the catalogue are paths inside the weather
# repository SIM_Reference_Climate, so the path of each .epw file
# is given inside that repository too. Whether the file is on disk
# is checked when it is fetched, by get_climate_file(). The
# address of the .zip file that holds each .epw file, or - when
# there is none, is taken from the column source_url.
# -------------------------------------------------------------
# Inputs
#   selection      : data frame. The weather selection, with the
#                    columns folder and run.
#   catalogue      : data frame. The catalogue of weather files,
#                    with the columns city, folder (inside the
#                    weather repository), time_zone [h] and
#                    source_url, among others.
# -------------------------------------------------------------
# Outputs
#   A data frame with one row per weather file with run = 1, and
#   the columns:
#   - name: the name of the folder of the weather file
#   - city: the city that the weather file stands for
#   - weather_source: the path of its .epw file inside the
#     weather repository, with / between folders
#   - time_zone: the time zone of the station [h]
#   - download_url: the address of the .zip file that holds its
#     .epw file, or - when there is none
# -------------------------------------------------------------
# Code outline
# 1. Check the selection
# 2. Join the selection and the catalogue
# 3. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# weather_runs <- select_weather_runs(
#   selection      = parameters$weather_selection,
#   catalogue      = weather_catalogue
# )
# -------------------------------------------------------------
select_weather_runs <- function(selection,
                                catalogue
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

    unknown  <- setdiff(selection$folder, catalogue_names)
    failures <- c(failures,
                  sprintf("folder not in the weather catalogue: %s",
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
      name           = selected_names,
      city           = catalogue$city[catalogue_rows],
      weather_source = paste0(catalogue$folder[catalogue_rows], "/",
                              selected_names, ".epw"),
      time_zone      = suppressWarnings(
        as.numeric(catalogue$time_zone[catalogue_rows])),
      download_url   = catalogue$source_url[catalogue_rows],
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

    rm(list = c("catalogue_names", "selected_names", "catalogue_rows",
                "bad_zone"))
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
