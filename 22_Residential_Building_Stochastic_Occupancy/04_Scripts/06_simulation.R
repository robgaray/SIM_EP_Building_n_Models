# -------------------------------------------------------------
# Script: 06_simulation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Simulates the model with EnergyPlus once per selected weather
# file. The runs are independent, so several of them run at the
# same time, as many as parallel_runs. On Windows, where R cannot
# share them out this way, they run one by one. A run that fails
# does not stop the others: its exit status is kept, and the
# treatment of the results reports it at the end.
# -------------------------------------------------------------
# Inputs
#   weather_runs : data frame, from 05_weather_selection.R
#   paths        : list, from 01_initiation.R
#   parameters   : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   weather_runs : data frame, with two more columns:
#                  - run_folder: the folder of the run
#                  - status: the exit status of EnergyPlus, 0 when
#                    the run ended well
#   The results of EnergyPlus, one folder per weather file in
#   22_Residential_Building_Stochastic_Occupancy/90_Output/01_Raw/.
# -------------------------------------------------------------
# Code outline
# 1. Check EnergyPlus and the model
# 2. Run the simulations
# -------------------------------------------------------------
# Usage instructions
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R, after
# 05_weather_selection.R:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "04_Scripts",
#                    "06_simulation.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Check EnergyPlus and the model
# check_energyplus finds the program and stops the execution if
# the model is not written for the version of the configuration,
# before any run starts.
# -------------------------------------------------------------
{
  energyplus_path <- check_energyplus(
    executable = parameters$simulation$energyplus_executable,
    version    = parameters$simulation$energyplus_version,
    model_file = paths$model_file
  )

  weather_runs$run_folder <- file.path(paths$raw_output_folder,
                                       weather_runs$name)
}

# -------------------------------------------------------------
# 2. Run the simulations
# run_energyplus simulates the model with one weather file in its
# own folder, and returns the exit status of EnergyPlus.
# -------------------------------------------------------------
{
  if (.Platform$OS.type == "windows") {
    run_cores <- 1
  } else {
    run_cores <- parameters$simulation$parallel_runs
  }

  message("Running ", nrow(weather_runs), " simulation(s), ",
          run_cores, " at a time")

  run_status <- parallel::mclapply(
    seq_len(nrow(weather_runs)),
    function(CONT_001) {
      run_energyplus(
        energyplus_path = energyplus_path,
        model_file      = paths$model_file,
        weather_file    = weather_runs$weather_file[CONT_001],
        output_folder   = weather_runs$run_folder[CONT_001]
      )
    },
    mc.cores       = run_cores,
    mc.preschedule = FALSE
  )

  # A run that the parallel worker could not finish returns an
  # error instead of a status, and is counted as failed.
  weather_runs$status <- vapply(run_status,
                                function(status) {
                                  if (is.numeric(status)) {
                                    as.integer(status)
                                  } else {
                                    NA_integer_
                                  }
                                },
                                integer(1))

  rm(list = c("energyplus_path", "run_cores", "run_status"))
}
