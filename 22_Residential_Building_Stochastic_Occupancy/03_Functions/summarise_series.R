# -------------------------------------------------------------
# Function: summarise_series.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the annual summary of one run: one total per variable of
# the configuration whose summary is energy or time, adding every
# key and every time step.
# - energy: a rate in W, added up as energy in kWh. Each value is
#   the mean rate over its time step, so it is multiplied by the
#   length of the time step.
# - time: a time in hr per time step, added up in hours. With one
#   key per zone, the total is in zone-hours.
# -------------------------------------------------------------
# Inputs
#   series    : data frame. The series of one run, with the column
#               time (POSIXct) and the columns <short_name>__<KEY>.
#   variables : data frame. The table of output variables, with the
#               columns short_name and summary.
# -------------------------------------------------------------
# Outputs
#   A data frame of one row, with one column per summarised
#   variable, named <short_name>_kWh for an energy and
#   <short_name>_h for a time.
# -------------------------------------------------------------
# Code outline
# 1. Find the length of the time step
# 2. Add up each variable
# -------------------------------------------------------------
# Usage instructions
# run_summary <- summarise_series(
#   series    = series,
#   variables = parameters$output_variables
# )
# -------------------------------------------------------------
summarise_series <- function(series,
                             variables
                             ) {

  # -------------------------------------------------------------
  # 1. Find the length of the time step
  # The series has one equal time step, checked when it was read.
  # -------------------------------------------------------------
  {
    time_step <- as.numeric(series$time[2]) - as.numeric(series$time[1])
  }

  # -------------------------------------------------------------
  # 2. Add up each variable
  # 3.6e6 turns J into kWh.
  # -------------------------------------------------------------
  {
    run_summary <- list()
    summarised  <- variables[variables$summary %in% c("energy", "time"), ]

    for (CONT_001 in seq_len(nrow(summarised))) {
      {
        prefix  <- paste0(summarised$short_name[CONT_001], "__")
        columns <- names(series)[startsWith(names(series), prefix)]
        total   <- sum(as.matrix(series[columns]))

        if (summarised$summary[CONT_001] == "energy") {
          run_summary[[paste0(summarised$short_name[CONT_001], "_kWh")]] <-
            total * time_step / 3.6e6
        } else {
          run_summary[[paste0(summarised$short_name[CONT_001], "_h")]] <-
            total
        }
      }
    }

    run_summary <- as.data.frame(run_summary)

    rm(list = c("time_step", "summarised"))
  }

  return(run_summary)
}
