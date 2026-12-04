# -------------------------------------------------------------
# Function: read_run_status.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads the status of the last run of a part from its log file:
# not run yet (no log), running (a log without its final EXIT
# line), ended well (EXIT 0) or failed (any other EXIT status).
# It also gives the last lines of the log.
# -------------------------------------------------------------
# Inputs
#   log_file  : character. The path of the log file.
#   log_lines : integer. The number of last lines returned.
# -------------------------------------------------------------
# Outputs
#   A list with:
#   - status: "not run", "running", "finished" or "failed"
#   - tail: character, the last lines of the log
# -------------------------------------------------------------
# Code outline
# 1. Read the log
# -------------------------------------------------------------
# Usage instructions
# run_status <- read_run_status(
#   log_file  = "70_Shiny_Interface/90_Output/13_HVAC_Variants.log",
#   log_lines = 40
# )
# -------------------------------------------------------------
read_run_status <- function(log_file,
                            log_lines
                            ) {

  # -------------------------------------------------------------
  # 1. Read the log
  # -------------------------------------------------------------
  {
    if (!file.exists(log_file)) {
      return(list(status = "not run",
                  tail   = character(0)))
    }

    lines     <- readLines(log_file, warn = FALSE)
    exit_line <- tail(grep("^EXIT ", trimws(lines), value = TRUE), 1)

    if (length(exit_line) == 0) {
      status <- "running"
    } else if (trimws(sub("^EXIT", "", trimws(exit_line))) == "0") {
      status <- "finished"
    } else {
      status <- "failed"
    }

    run_status <- list(status = status,
                       tail   = tail(lines, log_lines))

    rm(list = c("lines", "exit_line", "status"))
  }

  return(run_status)
}
