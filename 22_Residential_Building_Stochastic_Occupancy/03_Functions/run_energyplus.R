# -------------------------------------------------------------
# Function: run_energyplus.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Runs one simulation of the model with one weather file. The
# folder of the run is emptied first, so that no file of an
# earlier run is taken for a result of this one. The model is
# copied into the folder of the run and simulated from there:
# EnergyPlus writes the files that ask for the CSV results next
# to the model it runs, and removes them at the end, so several
# runs of one model at the same time would remove each other's
# files if they shared it. EnergyPlus is
# asked to write its results as a CSV file too (eplusout.csv),
# at the frequency of the output variables of the model. What
# EnergyPlus writes to the console is kept in energyplus.log, in
# the folder of the run.
# -------------------------------------------------------------
# Inputs
#   energyplus_path : character. The full path of EnergyPlus.
#   model_file      : character. The path of the model (.idf).
#   weather_file    : character. The path of the weather file
#                     (.epw).
#   output_folder   : character. The folder of the run.
# -------------------------------------------------------------
# Outputs
#   An integer: the exit status of EnergyPlus, 0 when the run
#   ended well. The results and the copy of the model, in the
#   folder of the run.
# -------------------------------------------------------------
# Code outline
# 1. Prepare the folder of the run
# 2. Run EnergyPlus
# -------------------------------------------------------------
# Usage instructions
# status <- run_energyplus(
#   energyplus_path = energyplus_path,
#   model_file      = paths$model_file,
#   weather_file    = weather_runs$weather_file[1],
#   output_folder   = file.path(paths$raw_output_folder,
#                               weather_runs$name[1])
# )
# -------------------------------------------------------------
run_energyplus <- function(energyplus_path,
                           model_file,
                           weather_file,
                           output_folder
                           ) {

  # -------------------------------------------------------------
  # 1. Prepare the folder of the run
  # -------------------------------------------------------------
  {
    unlink(output_folder, recursive = TRUE)
    dir.create(output_folder,
               recursive    = TRUE,
               showWarnings = FALSE)

    log_file  <- file.path(output_folder, "energyplus.log")
    run_model <- file.path(output_folder, basename(model_file))

    file.copy(model_file, run_model, overwrite = TRUE)
  }

  # -------------------------------------------------------------
  # 2. Run EnergyPlus
  # --readvars writes eplusout.csv from the results of the run.
  # The paths are quoted, as they may hold spaces.
  # -------------------------------------------------------------
  {
    status <- system2(
      command = energyplus_path,
      args    = c("--weather", shQuote(normalizePath(weather_file)),
                  "--output-directory", shQuote(normalizePath(output_folder)),
                  "--readvars",
                  shQuote(normalizePath(run_model))),
      stdout  = log_file,
      stderr  = log_file
    )

    rm(list = c("log_file", "run_model"))
  }

  return(as.integer(status))
}
