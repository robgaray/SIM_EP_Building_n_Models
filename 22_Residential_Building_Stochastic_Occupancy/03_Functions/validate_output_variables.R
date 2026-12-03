# -------------------------------------------------------------
# Function: validate_output_variables.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks the table of output variables: every name is filled and
# written once, the limits are numbers with lim_low below
# lim_high, the summary of each variable is energy, time or none,
# with energy only for a rate in W and time only for a time in hr,
# and add_to_model is 0 or 1. Every failure is listed, and the
# execution stops with all of them in one message.
# -------------------------------------------------------------
# Inputs
#   variables : data frame. The table of output variables, with the
#               columns energyplus_name, short_name, unit, lim_low,
#               lim_high, summary and add_to_model.
# -------------------------------------------------------------
# Outputs
#   Nothing. The execution stops with a message on any failure.
# -------------------------------------------------------------
# Code outline
# 1. Check the names
# 2. Check the limits
# 3. Check the summary
# 4. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_output_variables(
#   variables = parameters$output_variables
# )
# -------------------------------------------------------------
validate_output_variables <- function(variables
                                      ) {

  # -------------------------------------------------------------
  # 1. Check the names
  # The short names name the columns of the series, so each one is
  # written once and holds no character that would break a column
  # name.
  # -------------------------------------------------------------
  {
    failures <- character(0)

    for (CONT_001 in c("energyplus_name", "short_name", "unit")) {
      {
        empty_rows <- which(is.na(variables[[CONT_001]]) |
                            trimws(variables[[CONT_001]]) == "")
        failures   <- c(failures,
                        sprintf("row %d has no %s", empty_rows, CONT_001))
      }
    }

    for (CONT_002 in c("energyplus_name", "short_name")) {
      {
        repeated <- unique(variables[[CONT_002]][
          duplicated(variables[[CONT_002]])])
        failures <- c(failures,
                      sprintf("%s written twice: %s", CONT_002, repeated))
      }
    }

    bad_short_names <- variables$short_name[
      !grepl("^[A-Za-z][A-Za-z0-9_]*$", variables$short_name)]
    failures        <- c(failures,
                         sprintf("short_name with characters other than letters, digits and _: %s",
                                 bad_short_names))

    rm(list = c("empty_rows", "repeated", "bad_short_names",
                "CONT_001", "CONT_002"))
  }

  # -------------------------------------------------------------
  # 2. Check the limits
  # -------------------------------------------------------------
  {
    lim_low  <- suppressWarnings(as.numeric(variables$lim_low))
    lim_high <- suppressWarnings(as.numeric(variables$lim_high))

    failures <- c(failures,
                  sprintf("lim_low of %s is not a number",
                          variables$short_name[is.na(lim_low)]),
                  sprintf("lim_high of %s is not a number",
                          variables$short_name[is.na(lim_high)]))

    wrong_order <- !is.na(lim_low) & !is.na(lim_high) & lim_low >= lim_high
    failures    <- c(failures,
                     sprintf("lim_low of %s is not below lim_high",
                             variables$short_name[wrong_order]))

    rm(list = c("lim_low", "lim_high", "wrong_order"))
  }

  # -------------------------------------------------------------
  # 3. Check the summary
  # An energy is added up from a rate in W, and a time from a time
  # in hr, so any other unit would give a wrong total.
  # -------------------------------------------------------------
  {
    bad_summary <- !variables$summary %in% c("energy", "time", "none")
    failures    <- c(failures,
                     sprintf("summary of %s is not energy, time or none",
                             variables$short_name[bad_summary]))

    bad_energy <- variables$summary == "energy" & variables$unit != "W"
    bad_time   <- variables$summary == "time" & variables$unit != "hr"
    failures   <- c(failures,
                    sprintf("%s has summary energy but its unit is not W",
                            variables$short_name[bad_energy]),
                    sprintf("%s has summary time but its unit is not hr",
                            variables$short_name[bad_time]))

    bad_add  <- !variables$add_to_model %in% c(0, 1)
    failures <- c(failures,
                  sprintf("add_to_model of %s is not 0 or 1",
                          variables$short_name[bad_add]))

    rm(list = c("bad_summary", "bad_energy", "bad_time", "bad_add"))
  }

  # -------------------------------------------------------------
  # 4. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the output variables failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(invisible(NULL))
}
