# -------------------------------------------------------------
# Function: select_output_variables.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Keeps, from the results of one run, the columns of the output
# variables of the configuration, and names each one after the
# short name of its variable and its key. EnergyPlus names a
# column KEY:Variable Name [unit](Frequency); the column becomes
# <short_name>__<KEY>. The unit of each column shall be the unit
# of its variable in the configuration, as the series keep the
# units of EnergyPlus. EnergyPlus writes a variable without unit
# with empty brackets [], which the configuration writes as -. A
# variable without any column, or a column with another unit,
# stops the execution.
# -------------------------------------------------------------
# Inputs
#   results   : data frame. The results of one run, with the column
#               time and the columns of EnergyPlus, as
#               read_energyplus_csv() returns them.
#   variables : data frame. The table of output variables, with the
#               columns energyplus_name, short_name and unit.
# -------------------------------------------------------------
# Outputs
#   A data frame with the column time and one column per variable
#   and key, named <short_name>__<KEY>, in the order of the table
#   of output variables.
# -------------------------------------------------------------
# Code outline
# 1. Split the names of the columns of EnergyPlus
# 2. Keep and rename the columns of each variable
# 3. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# series <- select_output_variables(
#   results   = results,
#   variables = parameters$output_variables
# )
# -------------------------------------------------------------
select_output_variables <- function(results,
                                    variables
                                    ) {

  # -------------------------------------------------------------
  # 1. Split the names of the columns of EnergyPlus
  # The key ends at the first colon, the variable name at the
  # opening bracket of the unit, and the unit at its closing one.
  # Columns without that form (for example meters) are left out.
  # -------------------------------------------------------------
  {
    column_names <- setdiff(names(results), "time")
    column_form  <- "^([^:]*):(.*) \\[([^]]*)\\]\\(.*\\)$"
    has_form     <- grepl(column_form, column_names)
    column_names <- column_names[has_form]

    column_parts <- data.frame(
      column   = column_names,
      key      = sub(column_form, "\\1", column_names),
      variable = sub(column_form, "\\2", column_names),
      unit     = sub(column_form, "\\3", column_names),
      stringsAsFactors = FALSE
    )

    column_parts$unit[column_parts$unit == ""] <- "-"

    rm(list = c("column_names", "has_form"))
  }

  # -------------------------------------------------------------
  # 2. Keep and rename the columns of each variable
  # EnergyPlus writes the names of the variables as the model gives
  # them, so they are compared without regard to case.
  # -------------------------------------------------------------
  {
    failures     <- character(0)
    series       <- data.frame(time = results$time)

    for (CONT_001 in seq_len(nrow(variables))) {
      {
        variable_rows <- which(tolower(column_parts$variable) ==
                               tolower(variables$energyplus_name[CONT_001]))

        if (length(variable_rows) == 0) {
          failures <- c(failures,
                        paste("no column of",
                              variables$energyplus_name[CONT_001]))
          next
        }

        wrong_unit <- column_parts$unit[variable_rows] !=
                      variables$unit[CONT_001]

        if (any(wrong_unit)) {
          failures <- c(failures,
                        paste0(variables$energyplus_name[CONT_001],
                               " is in ",
                               paste(unique(column_parts$unit[
                                 variable_rows[wrong_unit]]),
                                 collapse = ", "),
                               ", not in ", variables$unit[CONT_001]))
          next
        }

        new_names <- paste0(variables$short_name[CONT_001], "__",
                            column_parts$key[variable_rows])
        series[new_names] <- results[column_parts$column[variable_rows]]
      }
    }

    rm(list = c("column_form", "column_parts"))
  }

  # -------------------------------------------------------------
  # 3. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Selection of the output variables failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(series)
}
