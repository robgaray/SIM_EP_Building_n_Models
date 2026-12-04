# -------------------------------------------------------------
# Function: read_config_parameters.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads a configuration file of parameters, written as
# "parameter,value,unit", and returns its values as a named list.
# Comment lines (starting with #) and blank lines are skipped, and
# so is the unit of each parameter.
# A parameter whose unit is -(text) keeps its value as text, which
# may be empty. Every other value shall be a number. A file that is
# missing, a header that is not "parameter,value,unit", a line with
# a number of fields other than three, a value that is not a number
# or a parameter written twice stop the execution with a message.
# -------------------------------------------------------------
# Inputs
#   file : character. Path of the configuration file.
# -------------------------------------------------------------
# Outputs
#   A named list, with one value per parameter: a number, or a
#   text for the parameters of unit -(text).
# -------------------------------------------------------------
# Code outline
# 1. Read the lines of the file
# 2. Build the list of values
# -------------------------------------------------------------
# Usage instructions
# preprocessing_parameters <- read_config_parameters(
#   file = file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "02_Config",
#                    "02_Preprocessing.csv")
# )
# -------------------------------------------------------------
read_config_parameters <- function(file
                                   ) {

  # -------------------------------------------------------------
  # 1. Read the lines of the file
  # Comment lines and blank lines are dropped. The first line left
  # is the header, which is checked and then dropped too.
  # -------------------------------------------------------------
  {
    if (!file.exists(file)) {
      stop(paste("Configuration file not found:", file))
    }

    config_lines <- trimws(readLines(file, warn = FALSE))
    config_lines <- config_lines[config_lines != ""]
    config_lines <- config_lines[!startsWith(config_lines, "#")]

    if (length(config_lines) == 0 ||
        config_lines[1] != "parameter,value,unit") {
      stop(paste("The header of", file, "is not parameter,value,unit"))
    }

    config_lines <- config_lines[-1]
  }

  # -------------------------------------------------------------
  # 2. Build the list of values
  # Each line gives one parameter. Its unit only tells whether the
  # value is a text; any other value shall be a number.
  # -------------------------------------------------------------
  {
    config_values <- list()

    for (CONT_001 in seq_along(config_lines)) {
      {
        line_fields <- strsplit(config_lines[CONT_001], ",", fixed = TRUE)[[1]]

        if (length(line_fields) != 3) {
          stop(paste("Line without three fields in", file, ":",
                     config_lines[CONT_001]))
        }

        parameter_name <- trimws(line_fields[1])
        parameter_text <- trimws(line_fields[2])
        parameter_unit <- trimws(line_fields[3])

        if (parameter_unit == "-(text)") {
          parameter_value <- parameter_text
        } else {
          parameter_value <- suppressWarnings(as.numeric(parameter_text))
        }

        if (is.na(parameter_value)) {
          stop(paste("Value of", parameter_name, "in", file,
                     "is not a number:", line_fields[2]))
        }

        if (parameter_name %in% names(config_values)) {
          stop(paste("Parameter", parameter_name, "written twice in", file))
        }

        config_values[[parameter_name]] <- parameter_value
      }
    }

    rm(list = c("config_lines"))
  }

  return(config_values)
}
