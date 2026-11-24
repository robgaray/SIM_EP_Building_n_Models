# -------------------------------------------------------------
# Script: 04_results.R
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
# summary of all the runs. When keep_raw_output is 0, the folder
# of the run and its cut weather file are then removed. At the
# end, the execution stops if any run failed, naming its log.
# -------------------------------------------------------------
# Inputs
#   weather_runs : data frame, from 03_simulation.R
#   paths        : list, from 01_initiation.R
#   parameters   : list, from 01_initiation.R
#   The results of EnergyPlus, in the folder of each run.
# -------------------------------------------------------------
# Outputs
#   annual_summary : data frame. One row per run that ended well
#                    and year, with the columns name, city and
#                    year, and the totals of the year.
#   In 21_Residential_Building_Multi_Year/90_Output/:
#   - 02_Series/<name>.csv and <name>.rds: the series of each run,
#     with the column time (UTC) and the columns
#     <short_name>__<KEY>, in the units of EnergyPlus
#   - 03_Summary/<name>_eplustbl.htm: the tables of EnergyPlus
#   - 03_Summary/annual_summary.csv: the annual summary
# -------------------------------------------------------------
# Code outline
# 1. Treat each run
# 2. Save the annual summary
# 3. Report the failed runs
# -------------------------------------------------------------
# Usage instructions
# Run by 21_Residential_Building_Multi_Year/Main.R, after 03_simulation.R:
#   source(file.path("21_Residential_Building_Multi_Year",
#                    "04_Scripts",
#                    "04_results.R"))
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

  run_ok          <- !is.na(weather_runs$status) & weather_runs$status == 0
  summary_rows    <- list()

  for (CONT_001 in which(run_ok)) {
    {
      run_name   <- weather_runs$name[CONT_001]
      run_folder <- weather_runs$run_folder[CONT_001]

      message("Treating the results of ", run_name)

      # read_energyplus_csv keeps the rows of the year and builds
      # the time in UTC.
      results <- read_energyplus_csv(
        file           = file.path(run_folder, "eplusout.csv"),
        first_year     = parameters$simulation$first_year,
        year_count     = parameters$simulation$last_year -
                         parameters$simulation$first_year + 1,
        time_zone      = weather_runs$time_zone[CONT_001]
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
      # annual summary.
      summary_rows[[run_name]] <- cbind(
        data.frame(name             = run_name,
                   city             = weather_runs$city[CONT_001],
                   stringsAsFactors = FALSE),
        summarise_series(
          series    = series,
          variables = parameters$output_variables,
          time_zone = weather_runs$time_zone[CONT_001],
          retail_pattern = parameters$simulation$retail_pattern
        )
      )

      file.copy(file.path(run_folder, "eplustbl.htm"),
                file.path(paths$summary_folder,
                          paste0(run_name, "_eplustbl.htm")),
                overwrite = TRUE)

      # The cut weather file of the run goes with the files of
      # EnergyPlus, as it can be cut again from the weather file.
      if (parameters$simulation$keep_raw_output == 0) {
        unlink(run_folder, recursive = TRUE)
        unlink(weather_runs$weather_file[CONT_001])
      }

      rm(list = c("run_name", "run_folder", "series", "series_csv"))
    }
  }

  rm(list = intersect(c("CONT_001"), ls()))
}

# -------------------------------------------------------------
# 2. Save the annual summary
# The rows of earlier executions for other weather files are
# kept, and those of the weather files of this execution are
# replaced, so that the file gathers every weather file simulated.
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
    annual_summary <- annual_summary[order(annual_summary$name,
                                           annual_summary$year), ]
    rownames(annual_summary) <- NULL

    write.csv(annual_summary,
              file      = paths$annual_summary_file,
              row.names = FALSE)
  }

  rm(list = c("summary_rows"))
}

# -------------------------------------------------------------
# 3. Report the failed runs
# The folder of a failed run is kept, with energyplus.log and the
# error file of EnergyPlus (eplusout.err), to find the cause.
# -------------------------------------------------------------
{
  if (any(!run_ok)) {
    stop(paste0("EnergyPlus failed for ", sum(!run_ok), " weather ",
                "file(s). See energyplus.log and eplusout.err in:\n  ",
                paste(weather_runs$run_folder[!run_ok],
                      collapse = "\n  ")))
  }

  rm(list = c("run_ok"))
}
