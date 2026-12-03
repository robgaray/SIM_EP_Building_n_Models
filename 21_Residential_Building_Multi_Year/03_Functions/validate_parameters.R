# -------------------------------------------------------------
# Function: validate_parameters.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks the values of a parameter file against the table of
# parameter ranges: every parameter of the file has a row in the
# table, every row of the table for the file has a parameter, each
# value has the type of its row, and each number is inside its
# range. A limit may be a number, the name of another parameter of
# the same file (whose value is then the limit), or - for none.
# Every failure is listed, and the execution stops with all of
# them in one message.
# -------------------------------------------------------------
# Inputs
#   values   : named list. The values of the parameter file, as
#              read_config_parameters() returns them.
#   ranges   : data frame. The table of parameter ranges, with the
#              columns file, parameter, type, lim_low and lim_high.
#   file_key : character. The key of the file in the table of
#              paths, which names its rows in the table of ranges.
# -------------------------------------------------------------
# Outputs
#   Nothing. The execution stops with a message on any failure.
# -------------------------------------------------------------
# Code outline
# 1. Compare the parameters of the file with the table
# 2. Check the type and the range of each value
# 3. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_parameters(
#   values   = parameters$preprocessing,
#   ranges   = parameters$parameter_ranges,
#   file_key = "preprocessing_file"
# )
# -------------------------------------------------------------
validate_parameters <- function(values,
                                ranges,
                                file_key
                                ) {

  # -------------------------------------------------------------
  # 1. Compare the parameters of the file with the table
  # A parameter without a row cannot be validated, and a row
  # without a parameter is a parameter missing from the file.
  # -------------------------------------------------------------
  {
    file_ranges <- ranges[ranges$file == file_key, ]
    failures    <- character(0)

    without_row   <- setdiff(names(values), file_ranges$parameter)
    without_value <- setdiff(file_ranges$parameter, names(values))

    failures <- c(failures,
                  sprintf("%s has no row in the parameter ranges",
                          without_row),
                  sprintf("%s is missing from the file",
                          without_value))
  }

  # -------------------------------------------------------------
  # 2. Check the type and the range of each value
  # A limit that is not a number is the name of another parameter
  # of the same file, or - for no limit.
  # -------------------------------------------------------------
  {
    resolve_limit <- function(limit) {
      if (limit == "-") {
        return(NA)
      }
      if (!is.na(suppressWarnings(as.numeric(limit)))) {
        return(as.numeric(limit))
      }
      return(as.numeric(values[[limit]]))
    }

    for (CONT_001 in seq_len(nrow(file_ranges))) {
      {
        parameter_name <- file_ranges$parameter[CONT_001]
        parameter_type <- file_ranges$type[CONT_001]
        value          <- values[[parameter_name]]

        if (is.null(value)) {
          next
        }

        # A text value has no range, but it must still be text, so
        # that a number written where a text is expected is caught.
        if (parameter_type == "text") {
          if (!is.character(value)) {
            failures <- c(failures,
                          paste(parameter_name, "is not of type text"))
          }
          next
        }

        if (!is.numeric(value) ||
            (parameter_type == "integer" && value != round(value))) {
          failures <- c(failures,
                        paste(parameter_name, "is not of type", parameter_type))
          next
        }

        lim_low  <- resolve_limit(as.character(file_ranges$lim_low[CONT_001]))
        lim_high <- resolve_limit(as.character(file_ranges$lim_high[CONT_001]))

        if ((!is.na(lim_low) && value < lim_low) ||
            (!is.na(lim_high) && value > lim_high)) {
          failures <- c(failures,
                        paste0(parameter_name, " = ", value,
                               " is outside its range [",
                               file_ranges$lim_low[CONT_001], ", ",
                               file_ranges$lim_high[CONT_001], "]"))
        }
      }
    }
  }

  # -------------------------------------------------------------
  # 3. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of ", file_key, " failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(invisible(NULL))
}
