# -------------------------------------------------------------
# Script: 04_simulation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Sizes the heating and cooling capacities of the model of each
# run, writes them into the model of the run, and simulates it
# with EnergyPlus and its weather file. Each system is sized as
# the configuration says:
# - pre_simulation: by a pre-simulation of the model of the run
#   without capacity limit in that system, with the same weather
#   file, just before the simulation of the run
#   (simulate_run()). The capacity is the percentile of the hourly
#   load of its supply air.
# - degree_days: from the degree-days of the weather file, before
#   any simulation starts
# - model: the capacity of the model is kept
# The degree-days of each weather file are computed for every run,
# whatever the sizing, and given in the annual summary. The runs
# are independent, so several of them run at the same time, as
# many as parallel_runs; the pre-simulation and the simulation of
# one run follow each other. On Windows, where R cannot share them
# out this way, the runs go one by one. A run that fails does not
# stop the others: its exit status is kept, and the treatment of
# the results reports it at the end.
# -------------------------------------------------------------
# Inputs
#   simulation_runs : data frame, from 03_envelope_variants.R
#   paths           : list, from 01_initiation.R
#   parameters      : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   simulation_runs : data frame, with more columns:
#                     - hdd, cdd: the annual heating and cooling
#                       degree-days of the weather file [K.d]
#                     - apt_heating_sizing, ret_heating_sizing,
#                       ret_cooling_sizing: the sizing of each
#                       system (pre_simulation, degree_days or
#                       model)
#                     - apt_heating_capacity, ret_heating_capacity,
#                       ret_cooling_capacity: the capacities of the
#                       model simulated [W]: heating of each
#                       apartment zone, heating and cooling of the
#                       retail unit
#                     - run_folder: the folder of the run
#                     - log_folder: the folder of the log of the
#                       last simulation of the run, which is that
#                       of its pre-simulation when it failed
#                     - status: the exit status of EnergyPlus, 0
#                       when the run ended well
#   The model of each run, with its capacities, in
#   paths$sized_model_folder.
#   The results of EnergyPlus, one folder per run in
#   paths$raw_output_folder.
#   The capacities sized by the pre-simulation of each run, in
#   paths$presimulation_folder/<run name>_capacities.csv.
# -------------------------------------------------------------
# Code outline
# 1. Check EnergyPlus and the model
# 2. Size the heating and cooling from the degree-days
# 3. Run the pre-simulations and the simulations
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
# 2. Size the heating and cooling from the degree-days
# The degree-days follow the climate of each weather file, and are
# computed once per weather file. The systems sized from them get
# their capacities here, before any simulation; those sized by
# pre-simulation get theirs in the next block, and those of the
# model keep their own.
# -------------------------------------------------------------
{
  sizing_systems <- c("apt_heating", "ret_heating", "ret_cooling")

  simulation_runs$hdd                  <- NA_real_
  simulation_runs$cdd                  <- NA_real_
  simulation_runs$apt_heating_sizing   <- parameters$hvac_sizing$apt_heating_sizing
  simulation_runs$ret_heating_sizing   <- parameters$hvac_sizing$ret_heating_sizing
  simulation_runs$ret_cooling_sizing   <- parameters$hvac_sizing$ret_cooling_sizing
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

      # compute_hvac_capacities turns the degree-days into the
      # capacity of each system sized from them, rounded up.
      capacities <- compute_hvac_capacities(
        hdd    = degree_days$hdd,
        cdd    = degree_days$cdd,
        sizing = parameters$hvac_sizing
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

      simulation_runs$hdd[CONT_001] <- degree_days$hdd
      simulation_runs$cdd[CONT_001] <- degree_days$cdd

      for (CONT_002 in sizing_systems) {
        {
          simulation_runs[CONT_001, paste0(CONT_002, "_capacity")] <-
            model_capacities[[CONT_002]]
        }
      }

      message(sprintf("%s: HDD = %.0f K.d, CDD = %.0f K.d",
                      simulation_runs$name[CONT_001],
                      degree_days$hdd,
                      degree_days$cdd))
    }
  }

  presimulation_systems <- sizing_systems[
    unlist(parameters$hvac_sizing[paste0(sizing_systems, "_sizing")]) ==
      "pre_simulation"
  ]

  rm(list = intersect(c("degree_days", "capacities", "model_capacities",
                        "first_run", "CONT_001", "CONT_002"),
                      ls()))
}

# -------------------------------------------------------------
# 3. Run the pre-simulations and the simulations
# simulate_run runs the pre-simulation of one run, when some of its
# systems are sized by it, writes their capacities into its model,
# and then simulates it. It returns the exit status of EnergyPlus
# and the capacities of the model simulated.
# -------------------------------------------------------------
{
  if (.Platform$OS.type == "windows") {
    run_cores <- 1
  } else {
    run_cores <- parameters$simulation$parallel_runs
  }

  if (length(presimulation_systems) > 0) {
    dir.create(paths$presimulation_folder,
               recursive    = TRUE,
               showWarnings = FALSE)
    message("Running ", nrow(simulation_runs), " pre-simulation(s) and ",
            "simulation(s), ", run_cores, " run(s) at a time; sized by ",
            "pre-simulation: ", paste(presimulation_systems, collapse = ", "))
  } else {
    message("Running ", nrow(simulation_runs), " simulation(s), ",
            run_cores, " at a time")
  }

  run_results <- parallel::mclapply(
    seq_len(nrow(simulation_runs)),
    function(CONT_003) {
      simulate_run(
        energyplus_path       = energyplus_path,
        run_name              = simulation_runs$name[CONT_003],
        model_file            = simulation_runs$model_file[CONT_003],
        weather_file          = simulation_runs$weather_file[CONT_003],
        output_folder         = simulation_runs$run_folder[CONT_003],
        presimulation_folder  = paths$presimulation_folder,
        presimulation_systems = presimulation_systems,
        sizing                = parameters$hvac_sizing,
        retail_pattern        = parameters$simulation$retail_pattern,
        reference_year        = parameters$simulation$reference_year,
        time_zone             = simulation_runs$time_zone[CONT_003],
        keep_raw_output       = parameters$simulation$keep_raw_output
      )
    },
    mc.cores       = run_cores,
    mc.preschedule = FALSE
  )

  # A run that the parallel worker could not finish returns an
  # error instead of a list, and is counted as failed, with the
  # folder of the run as the place of its log.
  simulation_runs$status     <- NA_integer_
  simulation_runs$log_folder <- simulation_runs$run_folder

  for (CONT_004 in seq_len(nrow(simulation_runs))) {
    {
      run_result <- run_results[[CONT_004]]

      if (!is.list(run_result) || !is.numeric(run_result$status)) {
        message("The run ", simulation_runs$name[CONT_004],
                " stopped with an error: ", as.character(run_result))
        next
      }

      simulation_runs$status[CONT_004]     <- as.integer(run_result$status)
      simulation_runs$log_folder[CONT_004] <- run_result$log_folder

      if (!is.null(run_result$capacities)) {
        for (CONT_005 in sizing_systems) {
          {
            simulation_runs[CONT_004, paste0(CONT_005, "_capacity")] <-
              run_result$capacities[[CONT_005]]
          }
        }
      }

      message(sprintf(paste0("%s: heating %s W per apartment zone, ",
                             "retail heating %s W, ",
                             "retail cooling %s W (%s, %s, %s)"),
                      simulation_runs$name[CONT_004],
                      format(simulation_runs$apt_heating_capacity[CONT_004]),
                      format(simulation_runs$ret_heating_capacity[CONT_004]),
                      format(simulation_runs$ret_cooling_capacity[CONT_004]),
                      simulation_runs$apt_heating_sizing[CONT_004],
                      simulation_runs$ret_heating_sizing[CONT_004],
                      simulation_runs$ret_cooling_sizing[CONT_004]))
    }
  }

  rm(list = intersect(c("energyplus_path", "run_cores", "run_results",
                        "run_result", "presimulation_systems",
                        "sizing_systems", "CONT_004", "CONT_005"),
                      ls()))
}
