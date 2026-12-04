# -------------------------------------------------------------
# Script: 05_results.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Treats the results of every run that ended well. For each one,
# it keeps the output variables of the configuration, at the time
# step that EnergyPlus reports them, checks their ranges, and
# saves them as a CSV file and as an RDS file. It also saves the
# tables of EnergyPlus (eplustbl.htm) and adds a row to the annual
# summary of all the runs, with the weather file, the envelope
# variant and its heat loss coefficients, the degree-days of the
# weather file, and the sizing and the heating and cooling
# capacities of the model simulated. The summary also gives the
# number of warnings, severe errors and fatal errors of the error
# file of the run (eplusout.err), which is read before the folder
# of the run may be removed, and each run with severe errors is
# named in the console. When keep_raw_output is 0, the folder of
# the run is then removed. At the end, the execution stops if any
# run failed, naming the folder of its log.
# -------------------------------------------------------------
# Inputs
#   simulation_runs : data frame, from 04_simulation.R
#   paths           : list, from 01_initiation.R
#   parameters      : list, from 01_initiation.R
#   The results of EnergyPlus, in the folder of each run.
# -------------------------------------------------------------
# Outputs
#   annual_summary : data frame. One row per run that ended well,
#                    with the columns:
#                    - name: the name of the run
#                    - weather and city: its weather file and city
#                    - envelope_variant: its envelope variant
#                    - cte_zone: the zone of the CTE of the weather
#                      file, as in the weather selection
#                    - envelope_source: ESP or the typology whose
#                      envelope values the variant takes; - for
#                      MODEL
#                    - H_apt_W_K and H_ret_W_K: the heat loss
#                      coefficient of an apartment zone and of the
#                      retail unit [W/K]
#                    - hdd and cdd: the annual heating and cooling
#                      degree-days of the weather file [K.d]
#                    - apt_heating_sizing, ret_heating_sizing and
#                      ret_cooling_sizing: how the capacity of each
#                      system was sized (pre_simulation,
#                      degree_days or model)
#                    - apt_heating_capacity_W,
#                      ret_heating_capacity_W and
#                      ret_cooling_capacity_W: the capacities of
#                      the model simulated [W]
#                    - the totals of the annual summary
#                    - warnings, severe_errors and fatal_errors,
#                      the counts of the run
#   In 20_Residential_Building/90_Output/:
#   - 02_Series/<name>.csv and <name>.rds: the series of each run,
#     with the column time (UTC) and the columns
#     <short_name>__<KEY>, in the units of EnergyPlus
#   - 03_Summary/<name>_eplustbl.htm: the tables of EnergyPlus
#   - 03_Summary/annual_summary.csv: the annual summary
# -------------------------------------------------------------
# Code outline
# 1. Treat each run
# 2. Save the annual summary
# 3. Report the failed runs and the runs with severe errors
# -------------------------------------------------------------
# Usage instructions
# Run by 20_Residential_Building/Main.R, after 04_simulation.R:
#   source(file.path("20_Residential_Building",
#                    "04_Scripts",
#                    "05_results.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Treat each run
# The runs are treated one by one, as the results of one run
# already take several hundred MB of memory.
# -------------------------------------------------------------
{
  dir.create(paths$series_folder,
             recursive    = TRUE,
             showWarnings = FALSE)
  dir.create(paths$summary_folder,
             recursive    = TRUE,
             showWarnings = FALSE)

  run_ok          <- !is.na(simulation_runs$status) & simulation_runs$status == 0
  summary_rows    <- list()

  for (CONT_001 in which(run_ok)) {
    {
      run_name   <- simulation_runs$name[CONT_001]
      run_folder <- simulation_runs$run_folder[CONT_001]

      message("Treating the results of ", run_name)

      # count_energyplus_errors reads the error file of the run now,
      # while the folder of the run is still there.
      run_errors <- count_energyplus_errors(
        error_file = file.path(run_folder, "eplusout.err")
      )

      # read_energyplus_csv keeps the rows of the year and builds
      # the time in UTC.
      results <- read_energyplus_csv(
        file           = file.path(run_folder, "eplusout.csv"),
        reference_year = parameters$simulation$reference_year,
        time_zone      = simulation_runs$time_zone[CONT_001]
      )

      # select_output_variables keeps the columns of the variables
      # of the configuration, renamed <short_name>__<KEY>.
      series <- select_output_variables(
        results   = results,
        variables = parameters$output_variables
      )

      rm(list = c("results"))

      # validate_series stops the execution if a value is missing
      # or outside the range of its variable.
      validate_series(
        series    = series,
        variables = parameters$output_variables,
        run_name  = run_name
      )

      # The time is written in ISO 8601 with Z, so that the CSV file
      # says it is in UTC.
      series_csv      <- series
      series_csv$time <- format(series$time,
                                format = "%Y-%m-%dT%H:%M:%SZ",
                                tz     = "UTC")

      write.csv(series_csv,
                file      = file.path(paths$series_folder,
                                      paste0(run_name, ".csv")),
                row.names = FALSE)
      saveRDS(series,
              file = file.path(paths$series_folder,
                               paste0(run_name, ".rds")))

      # summarise_series adds up the energies and times of the
      # annual summary, after the degree-days, the sizing and the
      # capacities of the run.
      summary_rows[[run_name]] <- cbind(
        data.frame(name                   = run_name,
                   weather                = simulation_runs$weather[CONT_001],
                   city                   = simulation_runs$city[CONT_001],
                   envelope_variant       = simulation_runs$envelope_variant[CONT_001],
                   cte_zone               = simulation_runs$cte_zone[CONT_001],
                   envelope_source        = simulation_runs$envelope_source[CONT_001],
                   H_apt_W_K              = simulation_runs$H_apt[CONT_001],
                   H_ret_W_K              = simulation_runs$H_ret[CONT_001],
                   hdd                    = simulation_runs$hdd[CONT_001],
                   cdd                    = simulation_runs$cdd[CONT_001],
                   apt_heating_sizing     = simulation_runs$apt_heating_sizing[CONT_001],
                   ret_heating_sizing     = simulation_runs$ret_heating_sizing[CONT_001],
                   ret_cooling_sizing     = simulation_runs$ret_cooling_sizing[CONT_001],
                   apt_heating_capacity_W = simulation_runs$apt_heating_capacity[CONT_001],
                   ret_heating_capacity_W = simulation_runs$ret_heating_capacity[CONT_001],
                   ret_cooling_capacity_W = simulation_runs$ret_cooling_capacity[CONT_001],
                   stringsAsFactors       = FALSE),
        summarise_series(
          series    = series,
          variables      = parameters$output_variables,
          retail_pattern = parameters$simulation$retail_pattern
        ),
        run_errors
      )

      file.copy(file.path(run_folder, "eplustbl.htm"),
                file.path(paths$summary_folder,
                          paste0(run_name, "_eplustbl.htm")),
                overwrite = TRUE)

      if (parameters$simulation$keep_raw_output == 0) {
        unlink(run_folder, recursive = TRUE)
      }

      rm(list = c("run_name", "run_folder", "series", "series_csv",
                  "run_errors"))
    }
  }

  rm(list = intersect(c("CONT_001"), ls()))
}

# -------------------------------------------------------------
# 2. Save the annual summary
# The rows of earlier executions for other runs are kept, and
# those of the runs of this execution are replaced, so that the
# file gathers every run simulated, as long as its columns have
# not changed.
# -------------------------------------------------------------
{
  annual_summary <- do.call(rbind, summary_rows)

  if (!is.null(annual_summary) && file.exists(paths$annual_summary_file)) {
    earlier_summary <- read.csv(paths$annual_summary_file,
                                stringsAsFactors = FALSE)

    if (identical(names(earlier_summary), names(annual_summary))) {
      annual_summary <- rbind(
        earlier_summary[!earlier_summary$name %in% annual_summary$name, ],
        annual_summary
      )
    }

    rm(list = c("earlier_summary"))
  }

  if (!is.null(annual_summary)) {
    annual_summary <- annual_summary[order(annual_summary$name), ]
    rownames(annual_summary) <- NULL

    write.csv(annual_summary,
              file      = paths$annual_summary_file,
              row.names = FALSE)
  }

  rm(list = c("summary_rows"))
}

# -------------------------------------------------------------
# 3. Report the failed runs and the runs with severe errors
# A run that ended well may still hold severe errors, which may
# make its results doubtful, so each one is named in the console.
# The folder of a failed run is kept, with energyplus.log and the
# error file of EnergyPlus (eplusout.err), to find the cause. When
# the pre-simulation of a run failed, that folder is the one of
# its pre-simulation.
# -------------------------------------------------------------
{
  if (!is.null(annual_summary)) {
    severe_runs <- unique(annual_summary[
      annual_summary$name %in% simulation_runs$name[run_ok] &
        annual_summary$severe_errors > 0,
      c("name", "severe_errors")
    ])

    for (CONT_002 in seq_len(nrow(severe_runs))) {
      {
        message("Run ", severe_runs$name[CONT_002], " ended with ",
                severe_runs$severe_errors[CONT_002], " severe ",
                "error(s) of EnergyPlus. They are described in the ",
                "file eplusout.err of the run, which is kept when ",
                "keep_raw_output is 1.")
      }
    }

    rm(list = intersect(c("severe_runs", "CONT_002"), ls()))
  }

  if (any(!run_ok)) {
    stop(paste0("EnergyPlus failed for ", sum(!run_ok), " run(s). ",
                " See energyplus.log and eplusout.err in:\n  ",
                paste(simulation_runs$log_folder[!run_ok],
                      collapse = "\n  ")))
  }

  rm(list = c("run_ok"))
}
