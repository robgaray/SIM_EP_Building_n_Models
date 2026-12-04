# -------------------------------------------------------------
# Script: 06_simulation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Sizes the heating and cooling capacities of the model for the
# climate of each selected weather file, from its degree-days,
# writes a copy of the model with them, and simulates that copy
# with EnergyPlus and the weather file. The runs are independent,
# so several of them run at the same time, as many as
# parallel_runs. On Windows, where R cannot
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
#   weather_runs : data frame, with more columns:
#                  - hdd, cdd: the annual heating and cooling
#                    degree-days of the weather file [K.d]
#                  - apt_heating_capacity, ret_heating_capacity,
#                    ret_cooling_capacity: the capacities of the
#                    model simulated [W]: heating of each apartment
#                    zone, heating and cooling of the retail unit
#                  - model_file: the path of the model simulated
#                  - run_folder: the folder of the run
#                  - status: the exit status of EnergyPlus, 0 when
#                    the run ended well
#   The model of each weather file, in paths$sized_model_folder.
#   The results of EnergyPlus, one folder per weather file in
#   22_Residential_Building_Stochastic_Occupancy/90_Output/01_Raw/.
# -------------------------------------------------------------
# Code outline
# 1. Check EnergyPlus and the model
# 2. Size the heating and cooling for each weather file
# 3. Run the simulations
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
# 2. Size the heating and cooling for each weather file
# The capacities follow the climate of each weather file, so that
# the systems are neither far too small in a cold or hot climate
# nor far too large in a mild one. Each weather file gets its own
# copy of the model, named after it.
# -------------------------------------------------------------
{
  weather_runs$hdd                  <- NA_real_
  weather_runs$cdd                  <- NA_real_
  weather_runs$apt_heating_capacity <- NA_real_
  weather_runs$ret_heating_capacity <- NA_real_
  weather_runs$ret_cooling_capacity <- NA_real_
  weather_runs$model_file           <- file.path(
    paths$sized_model_folder,
    paste0(weather_runs$name, ".idf")
  )

  for (CONT_001 in seq_len(nrow(weather_runs))) {
    {
      # compute_degree_days adds up the annual heating and cooling
      # degree-days from the daily mean temperatures of the file.
      degree_days <- compute_degree_days(
        weather_file         = weather_runs$weather_file[CONT_001],
        hdd_base_temperature = parameters$hvac_sizing$hdd_base_temperature,
        cdd_base_temperature = parameters$hvac_sizing$cdd_base_temperature,
        min_temperature      = parameters$hvac_sizing$min_dry_bulb_temperature,
        max_temperature      = parameters$hvac_sizing$max_dry_bulb_temperature
      )

      # compute_hvac_capacities turns the degree-days into the
      # capacity of each system sized from them, rounded up.
      capacities <- compute_hvac_capacities(
        hdd    = degree_days$hdd,
        cdd    = degree_days$cdd,
        sizing = parameters$hvac_sizing
      )

      # set_hvac_capacities writes the copy of the model with these
      # capacities, and returns those of the copy, which include
      # the ones kept from the model.
      model_capacities <- set_hvac_capacities(
        template_file  = paths$model_file,
        model_file     = weather_runs$model_file[CONT_001],
        capacities     = capacities,
        retail_pattern = parameters$simulation$retail_pattern
      )

      weather_runs$hdd[CONT_001]                  <- degree_days$hdd
      weather_runs$cdd[CONT_001]                  <- degree_days$cdd
      weather_runs$apt_heating_capacity[CONT_001] <- model_capacities[["apt_heating"]]
      weather_runs$ret_heating_capacity[CONT_001] <- model_capacities[["ret_heating"]]
      weather_runs$ret_cooling_capacity[CONT_001] <- model_capacities[["ret_cooling"]]

      message(sprintf(paste0("%s: HDD = %.0f K.d, CDD = %.0f K.d; ",
                             "heating %s W per apartment zone, ",
                             "retail heating %s W, ",
                             "retail cooling %s W"),
                      weather_runs$name[CONT_001],
                      degree_days$hdd,
                      degree_days$cdd,
                      format(model_capacities[["apt_heating"]]),
                      format(model_capacities[["ret_heating"]]),
                      format(model_capacities[["ret_cooling"]])))
    }
  }

  rm(list = intersect(c("degree_days", "capacities", "model_capacities",
                        "CONT_001"), ls()))
}

# -------------------------------------------------------------
# 3. Run the simulations
# run_energyplus simulates the model of one weather file with it,
# in its own folder, and returns the exit status of EnergyPlus.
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
        model_file      = weather_runs$model_file[CONT_001],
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
