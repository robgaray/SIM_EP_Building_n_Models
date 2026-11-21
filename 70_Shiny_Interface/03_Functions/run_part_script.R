# -------------------------------------------------------------
# Function: run_part_script.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Starts the main script of one part of the repository in a new R
# process, in the background, from the root of the repository, so
# that the interface stays responsive while it runs. Everything
# the script writes goes to its log file. When the script ends,
# the last line of the log is "EXIT <status>", 0 when it ended
# well, which tells the interface that it has finished. The
# process is started through R itself, so that it works on every
# system.
# -------------------------------------------------------------
# Inputs
#   root_folder : character. The root of the repository.
#   script      : character. The path of the script, from the
#                 root.
#   log_file    : character. The path of the log file.
# -------------------------------------------------------------
# Outputs
#   Nothing. The script runs in the background and writes its log.
# -------------------------------------------------------------
# Code outline
# 1. Start the script
# -------------------------------------------------------------
# Usage instructions
# run_part_script(
#   root_folder = ".",
#   script      = "13_HVAC_Variants/Main.R",
#   log_file    = "70_Shiny_Interface/90_Output/13_HVAC_Variants.log"
# )
# -------------------------------------------------------------
run_part_script <- function(root_folder,
                            script,
                            log_file
                            ) {

  # -------------------------------------------------------------
  # 1. Start the script
  # The outer R process waits for the script and writes its exit
  # status at the end of the log; the interface does not wait for
  # the outer process.
  # -------------------------------------------------------------
  {
    dir.create(dirname(log_file),
               recursive    = TRUE,
               showWarnings = FALSE)
    writeLines(paste("Started", format(Sys.time()), script), log_file)

    rscript <- file.path(R.home("bin"), "Rscript")
    log_abs <- normalizePath(log_file, winslash = "/")

    runner <- paste0(
      "setwd(", deparse(normalizePath(root_folder, winslash = "/")), ");",
      "status <- system2(", deparse(rscript), ", ", deparse(script), ",",
      " stdout = ", deparse(log_abs), ", stderr = ", deparse(log_abs), ");",
      "cat('\\nEXIT', status, '\\n', file = ", deparse(log_abs),
      ", append = TRUE)")

    system2(rscript,
            c("-e", shQuote(runner)),
            wait   = FALSE,
            stdout = FALSE,
            stderr = FALSE)

    rm(list = c("rscript", "log_abs", "runner"))
  }

  return(invisible(NULL))
}
