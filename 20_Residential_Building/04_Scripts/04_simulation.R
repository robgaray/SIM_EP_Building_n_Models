# -------------------------------------------------------------
# Script: 04_simulation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Sizes the heating and cooling capacities of the model of each
# run for the climate of its weather file, from its degree-days,
# and for its envelope, from its heat loss coefficient, writes
# them into the model of the run, and simulates it with EnergyPlus
# and the weather file. The runs are independent, so several of
# them run at the same time, as many as parallel_runs. On Windows,
# where R cannot share them out this way, they run one by one. A run that fails
# does not stop the others: its exit status is kept, and the
# treatment of the results reports it at the end.
# -------------------------------------------------------------
# Inputs
#   simulation_runs : data frame, from 03_envelope_variants.R
#   heat_loss_base  : named numeric, from 03_envelope_variants.R
#   paths           : list, from 01_initiation.R
#   parameters      : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   simulation_runs : data frame, with more columns:
#                     - hdd, cdd: the annual heating and cooling
#                       degree-days of the weather file [K.d]
#                     - apt_heating_capacity, ret_heating_capacity,
#                       ret_cooling_capacity: the capacities of the
#                       model simulated [W]: heating of each
#                       apartment zone, heating and cooling of the
#                       retail unit
#                     - run_folder: the folder of the run
#                     - status: the exit status of EnergyPlus, 0
#                       when the run ended well
#   The model of each run, with its capacities, in
#   paths$sized_model_folder.
#   The results of EnergyPlus, one folder per run in
#   20_Residential_Building/90_Output/01_Raw/.
# -------------------------------------------------------------
# Code outline
# 1. Check EnergyPlus and the model
# 2. Size the heating and cooling for each run
# 3. Run the simulations
# -------------------------------------------------------------
# Usage instructions
# Run by 20_Residential_Building/Main.R, after
# 03_envelope_variants.R:
#   source(file.path("20_Residential_Building",
#                    "04_Scripts",
#                    "04_simulation.R"))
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

  simulation_runs$run_folder <- file.path(paths$raw_output_folder,
                                          simulation_runs$name)
}

# -------------------------------------------------------------
# 2. Size the heating and cooling for each run
# The capacities follow the climate of each weather file, so that
# the systems are neither far too small in a cold or hot climate
# nor far too large in a mild one, and the envelope of each run,
# so that an old building gets more heating than a new one. The
# degree-days are computed once per weather file.
# -------------------------------------------------------------
{
  simulation_runs$hdd                  <- NA_real_
  simulation_runs$cdd                  <- NA_real_
  simulation_runs$apt_heating_capacity <- NA_real_
  simulation_runs$ret_heating_capacity <- NA_real_
  simulation_runs$ret_cooling_capacity <- NA_real_

  for (CONT_001 in seq_len(nrow(simulation_runs))) {
    {
      first_run <- which(simulation_runs$weather ==
                         simulation_runs$weather[CONT_001])[1]

      if (first_run < CONT_001) {
        degree_days <- list(hdd = simulation_runs$hdd[first_run],
                            cdd = simulation_runs$cdd[first_run])
      } else {
        # compute_degree_days adds up the annual heating and
        # cooling degree-days from the daily mean temperatures of
        # the weather file.
        degree_days <- compute_degree_days(
          weather_file         = simulation_runs$weather_file[CONT_001],
          hdd_base_temperature = parameters$hvac_sizing$hdd_base_temperature,
          cdd_base_temperature = parameters$hvac_sizing$cdd_base_temperature,
          min_temperature      = parameters$hvac_sizing$min_dry_bulb_temperature,
          max_temperature      = parameters$hvac_sizing$max_dry_bulb_temperature
        )
      }

      # compute_hvac_capacities turns the degree-days and the ratio
      # of the heat loss coefficients of the run to those of the
      # model into the capacity of each system, rounded up.
      capacities <- compute_hvac_capacities(
        hdd     = degree_days$hdd,
        cdd     = degree_days$cdd,
        sizing  = parameters$hvac_sizing,
        h_ratio = c(apt = simulation_runs$H_apt[CONT_001] /
                          heat_loss_base[["H_apt"]],
                    ret = simulation_runs$H_ret[CONT_001] /
                          heat_loss_base[["H_ret"]])
      )

      # set_hvac_capacities writes these capacities into the model
      # of the run, and returns those of the model, which include
      # the ones kept from it.
      model_capacities <- set_hvac_capacities(
        template_file  = simulation_runs$model_file[CONT_001],
        model_file     = simulation_runs$model_file[CONT_001],
        capacities     = capacities,
        retail_pattern = parameters$simulation$retail_pattern
      )

      simulation_runs$hdd[CONT_001]                  <- degree_days$hdd
      simulation_runs$cdd[CONT_001]                  <- degree_days$cdd
      simulation_runs$apt_heating_capacity[CONT_001] <-
        model_capacities[["apt_heating"]]
      simulation_runs$ret_heating_capacity[CONT_001] <-
        model_capacities[["ret_heating"]]
      simulation_runs$ret_cooling_capacity[CONT_001] <-
        model_capacities[["ret_cooling"]]

      message(sprintf(paste0("%s: HDD = %.0f K.d, CDD = %.0f K.d; ",
                             "heating %s W per apartment zone, ",
                             "retail heating %s W, ",
                             "retail cooling %s W"),
                      simulation_runs$name[CONT_001],
                      degree_days$hdd,
                      degree_days$cdd,
                      format(model_capacities[["apt_heating"]]),
                      format(model_capacities[["ret_heating"]]),
                      format(model_capacities[["ret_cooling"]])))
    }
  }

  rm(list = intersect(c("degree_days", "capacities", "model_capacities",
                        "first_run", "CONT_001", "heat_loss_base"),
                      ls()))
}

# -------------------------------------------------------------
# 3. Run the simulations
# run_energyplus simulates the model of one run with its weather
# file, in its own folder, and returns the exit status of
# EnergyPlus.
# -------------------------------------------------------------
{
  if (.Platform$OS.type == "windows") {
    run_cores <- 1
  } else {
    run_cores <- parameters$simulation$parallel_runs
  }

  message("Running ", nrow(simulation_runs), " simulation(s), ",
          run_cores, " at a time")

  run_status <- parallel::mclapply(
    seq_len(nrow(simulation_runs)),
    function(CONT_001) {
      run_energyplus(
        energyplus_path = energyplus_path,
        model_file      = simulation_runs$model_file[CONT_001],
        weather_file    = simulation_runs$weather_file[CONT_001],
        output_folder   = simulation_runs$run_folder[CONT_001]
      )
    },
    mc.cores       = run_cores,
    mc.preschedule = FALSE
  )

  # A run that the parallel worker could not finish returns an
  # error instead of a status, and is counted as failed.
  simulation_runs$status <- vapply(run_status,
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
