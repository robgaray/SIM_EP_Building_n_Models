# -------------------------------------------------------------
# Function: read_config_table.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads a configuration file that holds a table, written as a
# header, a row of units and the rows of values, and returns the
# table as a data frame.
# Comment lines (starting with #) and blank lines are skipped, and
# so is the row of units. Columns whose values are all numbers are
# returned as numbers; the others, as text.
# A file that is missing, a table with no rows or a row with a
# number of fields other than the header stop the execution with
# a message.
# -------------------------------------------------------------
# Inputs
#   file : character. Path of the configuration file.
# -------------------------------------------------------------
# Outputs
#   A data frame, with one row per row of the table and the names
#   of the header as column names.
# -------------------------------------------------------------
# Code outline
# 1. Read the lines of the file
# 2. Build the table
# -------------------------------------------------------------
# Usage instructions
# variables_table <- read_config_table(
#   file = file.path("22_Residential_Building_Stochastic_Occupancy",
#                    "02_Config",
#                    "01_Variables.csv")
# )
# -------------------------------------------------------------
read_config_table <- function(file
                              ) {

  # -------------------------------------------------------------
  # 1. Read the lines of the file
  # Comment lines and blank lines are dropped. The first line left
  # is the header and the second one the row of units, which is
  # dropped.
  # -------------------------------------------------------------
  {
    if (!file.exists(file)) {
      stop(paste("Configuration file not found:", file))
    }

    config_lines <- trimws(readLines(file, warn = FALSE))
    config_lines <- config_lines[config_lines != ""]
    config_lines <- config_lines[!startsWith(config_lines, "#")]

    if (length(config_lines) < 3) {
      stop(paste("The table of", file, "has no rows"))
    }

    table_header <- strsplit(config_lines[1], ",", fixed = TRUE)[[1]]
    table_rows   <- config_lines[-c(1, 2)]
  }

  # -------------------------------------------------------------
  # 2. Build the table
  # Every row shall have as many fields as the header. The type of
  # each column is then taken from its values.
  # -------------------------------------------------------------
  {
    row_fields <- strsplit(table_rows, ",", fixed = TRUE)

    for (CONT_001 in seq_along(row_fields)) {
      {
        if (length(row_fields[[CONT_001]]) != length(table_header)) {
          stop(paste("Row with a wrong number of fields in", file, ":",
                     table_rows[CONT_001]))
        }
      }
    }

    config_table <- as.data.frame(
      do.call(rbind, row_fields),
      stringsAsFactors = FALSE
    )
    names(config_table) <- table_header
    config_table[]      <- lapply(config_table,
                                  type.convert,
                                  as.is = TRUE)

    rm(list = c("config_lines", "table_header", "table_rows", "row_fields"))
  }

  return(config_table)
}
