# -------------------------------------------------------------
# Function: validate_config_table.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks the type and the range of every value of a configuration
# table against the table of field ranges, and stops the execution
# with a message that lists every failure.
# - Every column of the table shall have a row in the field ranges
#   of its file, and every row a column.
# - A number or an integer shall be within lim_low and lim_high
#   (- for no limit). It may be - only when missing is 1.
# - A text shall be one of the values of its row, when the row
#   lists them.
# The names that refer to another table are not checked here.
# -------------------------------------------------------------
# Inputs
#   table    : data frame. The table, as read_config_table()
#              returns it.
#   ranges   : data frame. The field ranges, with the columns
#              file, field, type, lim_low, lim_high, missing and
#              values.
#   file_key : character. The key of the file of the table in the
#              table of paths, as the column file of ranges gives
#              it.
# -------------------------------------------------------------
# Outputs
#   None. The execution stops if a value fails.
# -------------------------------------------------------------
# Code outline
# 1. Compare the columns of the table with the field ranges
# 2. Check the type and the range of each column
# 3. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_config_table(
#   table    = parameters$envelope$levels,
#   ranges   = parameters$envelope$field_ranges,
#   file_key = "envelope_levels_file"
# )
# -------------------------------------------------------------
validate_config_table <- function(table,
                                  ranges,
                                  file_key
                                  ) {

  # -------------------------------------------------------------
  # 1. Compare the columns of the table with the field ranges
  # -------------------------------------------------------------
  {
    file_ranges <- ranges[ranges$file == file_key, ]
    failures    <- c(
      sprintf("column %s has no row in the field ranges",
              setdiff(names(table), file_ranges$field)),
      sprintf("column %s is missing from the table",
              setdiff(file_ranges$field, names(table)))
    )
  }

  # -------------------------------------------------------------
  # 2. Check the type and the range of each column
  # Every value is compared as text first, so that a - is found in
  # a column of numbers.
  # -------------------------------------------------------------
  {
    for (CONT_001 in seq_len(nrow(file_ranges))) {
      {
        field_name <- file_ranges$field[CONT_001]

        if (!field_name %in% names(table)) {
          next
        }

        field_text <- trimws(as.character(table[[field_name]]))
        field_type <- file_ranges$type[CONT_001]

        if (field_type == "text") {
          allowed <- strsplit(as.character(file_ranges$values[CONT_001]),
                              " ", fixed = TRUE)[[1]]
          wrong   <- !(identical(allowed, "-") | field_text %in% allowed)
          failures <- c(failures,
                        sprintf("%s = %s is not one of: %s",
                                field_name, field_text[wrong],
                                file_ranges$values[CONT_001]))
          next
        }

        not_given <- field_text == "-"
        failures  <- c(failures,
                       sprintf("%s is - in row %d, and shall be given",
                               field_name,
                               which(not_given &
                                     file_ranges$missing[CONT_001] != 1)))

        field_value <- suppressWarnings(as.numeric(field_text[!not_given]))
        lim_low     <- suppressWarnings(
          as.numeric(as.character(file_ranges$lim_low[CONT_001])))
        lim_high    <- suppressWarnings(
          as.numeric(as.character(file_ranges$lim_high[CONT_001])))

        wrong <- is.na(field_value) |
                 (field_type == "integer" &
                  !is.na(field_value) & field_value != round(field_value))
        failures <- c(failures,
                      sprintf("%s = %s is not of type %s", field_name,
                              field_text[!not_given][wrong], field_type))

        outside <- !wrong &
                   ((!is.na(lim_low) & field_value < lim_low) |
                    (!is.na(lim_high) & field_value > lim_high))
        failures <- c(failures,
                      sprintf("%s = %s is outside its range [%s, %s]",
                              field_name,
                              field_text[!not_given][outside],
                              file_ranges$lim_low[CONT_001],
                              file_ranges$lim_high[CONT_001]))
      }
    }

    rm(list = intersect(c("CONT_001", "field_name", "field_text",
                          "field_type", "allowed", "wrong", "not_given",
                          "field_value", "lim_low", "lim_high",
                          "outside", "file_ranges"), ls()))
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
