# -------------------------------------------------------------
# Function: validate_series.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks that every column of the series of one run is numeric,
# has no missing value, and stays inside the range of its
# variable. A value out of range means a wrong model or a wrong
# run, so every failure is listed, and the execution stops with
# all of them in one message.
# -------------------------------------------------------------
# Inputs
#   series    : data frame. The series of one run, with the column
#               time and the columns <short_name>__<KEY>, as
#               select_output_variables() returns them.
#   variables : data frame. The table of output variables, with the
#               columns short_name, unit, lim_low and lim_high.
#   run_name  : character. The name of the run, for the messages.
# -------------------------------------------------------------
# Outputs
#   Nothing. The execution stops with a message on any failure.
# -------------------------------------------------------------
# Code outline
# 1. Check each variable
# 2. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_series(
#   series    = series,
#   variables = parameters$output_variables,
#   run_name  = weather_runs$name[1]
# )
# -------------------------------------------------------------
validate_series <- function(series,
                            variables,
                            run_name
                            ) {

  # -------------------------------------------------------------
  # 1. Check each variable
  # The columns of a variable are those whose name starts with its
  # short name and two underscores.
  # -------------------------------------------------------------
  {
    failures <- character(0)

    for (CONT_001 in seq_len(nrow(variables))) {
      {
        prefix   <- paste0(variables$short_name[CONT_001], "__")
        columns  <- names(series)[startsWith(names(series), prefix)]
        lim_low  <- as.numeric(variables$lim_low[CONT_001])
        lim_high <- as.numeric(variables$lim_high[CONT_001])

        for (CONT_002 in seq_along(columns)) {
          {
            values <- series[[columns[CONT_002]]]

            if (!is.numeric(values)) {
              failures <- c(failures,
                            paste(columns[CONT_002], "is not numeric"))
              next
            }

            if (any(is.na(values))) {
              failures <- c(failures,
                            paste(columns[CONT_002],
                                  "has missing values"))
              next
            }

            if (min(values) < lim_low || max(values) > lim_high) {
              failures <- c(failures,
                            paste0(columns[CONT_002], " goes from ",
                                   signif(min(values), 4), " to ",
                                   signif(max(values), 4), " ",
                                   variables$unit[CONT_001],
                                   ", outside [", lim_low, ", ",
                                   lim_high, "]"))
            }
          }
        }
      }
    }
  }

  # -------------------------------------------------------------
  # 2. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the series of ", run_name,
                  " failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(invisible(NULL))
}
