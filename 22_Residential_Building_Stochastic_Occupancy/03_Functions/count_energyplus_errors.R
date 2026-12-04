# -------------------------------------------------------------
# Function: count_energyplus_errors.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Counts the warnings, the severe errors and the fatal errors
# that EnergyPlus wrote to the error file of one run
# (eplusout.err), so that the annual summary shows them for each
# run. A run may end well and still hold a severe error (for
# example, a warmup that does not converge), which nothing else
# in the results would show.
# EnergyPlus ends the error file with a line that gives the total
# of warnings and severe errors of the run, which is read when it
# is there. When it is not (a run cut short), the messages are
# counted one by one, by the mark at the start of each one. The
# fatal errors are always counted by their mark.
# -------------------------------------------------------------
# Inputs
#   error_file : character. The path of the error file of the run
#                (eplusout.err).
# -------------------------------------------------------------
# Outputs
#   A data frame of one row, with the integer columns:
#   - warnings: the number of warnings
#   - severe_errors: the number of severe errors
#   - fatal_errors: the number of fatal errors
# -------------------------------------------------------------
# Code outline
# 1. Read the error file
# 2. Count the messages
# -------------------------------------------------------------
# Usage instructions
# run_errors <- count_energyplus_errors(
#   error_file = file.path(run_folder, "eplusout.err")
# )
# -------------------------------------------------------------
count_energyplus_errors <- function(error_file
                                    ) {

  # -------------------------------------------------------------
  # 1. Read the error file
  # A run without error file cannot be checked, so the execution
  # stops.
  # -------------------------------------------------------------
  {
    if (!file.exists(error_file)) {
      stop(paste0("The error file of EnergyPlus is missing: ",
                  error_file))
    }

    error_lines <- readLines(error_file,
                             warn = FALSE)
  }

  # -------------------------------------------------------------
  # 2. Count the messages
  # The final line of EnergyPlus reads, for example,
  # "EnergyPlus Completed Successfully-- 62 Warning; 0 Severe
  # Errors", or "EnergyPlus Terminated--Fatal Error Detected. ..."
  # with the same totals.
  # -------------------------------------------------------------
  {
    final_pattern <- paste0("EnergyPlus (Completed Successfully|",
                            "Terminated).*?([0-9]+) Warning; ",
                            "([0-9]+) Severe Errors")
    final_lines   <- grep(final_pattern, error_lines,
                          perl  = TRUE,
                          value = TRUE)

    fatal_errors <- sum(grepl("^\\s*\\*\\*  Fatal  \\*\\*", error_lines))

    if (length(final_lines) > 0) {
      final_line    <- final_lines[length(final_lines)]
      warnings      <- as.integer(sub(paste0(".*", final_pattern, ".*"),
                                      "\\2", final_line,
                                      perl = TRUE))
      severe_errors <- as.integer(sub(paste0(".*", final_pattern, ".*"),
                                      "\\3", final_line,
                                      perl = TRUE))
      rm(list = c("final_line"))
    } else {
      warnings      <- sum(grepl("^\\s*\\*\\* Warning \\*\\*",
                                 error_lines))
      severe_errors <- sum(grepl("^\\s*\\*\\* Severe  \\*\\*",
                                 error_lines))
    }

    run_errors <- data.frame(warnings      = as.integer(warnings),
                             severe_errors = as.integer(severe_errors),
                             fatal_errors  = as.integer(fatal_errors))

    rm(list = c("error_lines", "final_pattern", "final_lines",
                "warnings", "severe_errors", "fatal_errors"))
  }

  return(run_errors)
}
