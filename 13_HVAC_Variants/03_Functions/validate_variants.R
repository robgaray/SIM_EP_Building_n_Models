# -------------------------------------------------------------
# Function: validate_variants.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks the table of HVAC variants: every variant has a name
# made of letters, digits, _ and -, written once; for each of the
# four systems (heating and cooling of the apartments and of the
# retail unit), the on/off column is 0 or 1, a system that is on
# has the sizing unlimited, manual or autosize, and a manual
# capacity is a number above 0 W. Every failure is listed, and
# the execution stops with all of them in one message.
# -------------------------------------------------------------
# Inputs
#   variants : data frame. The table of variants, with the columns
#              variant, description, and for each system <system>,
#              <system>_sizing and <system>_capacity [W], the
#              systems being apt_heating, apt_cooling, ret_heating
#              and ret_cooling.
# -------------------------------------------------------------
# Outputs
#   Nothing. The execution stops with a message on any failure.
# -------------------------------------------------------------
# Code outline
# 1. Check the names
# 2. Check each system
# 3. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_variants(
#   variants = parameters$variants
# )
# -------------------------------------------------------------
validate_variants <- function(variants
                              ) {

  # -------------------------------------------------------------
  # 1. Check the names
  # -------------------------------------------------------------
  {
    failures <- character(0)

    bad_names <- variants$variant[!grepl("^[A-Za-z0-9_-]+$",
                                         variants$variant)]
    failures  <- c(failures,
                   sprintf("variant name with other characters than letters, digits, _ and -: %s",
                           bad_names),
                   sprintf("variant written twice: %s",
                           unique(variants$variant[
                             duplicated(variants$variant)])))
  }

  # -------------------------------------------------------------
  # 2. Check each system
  # -------------------------------------------------------------
  {
    systems <- c("apt_heating", "apt_cooling", "ret_heating", "ret_cooling")

    for (CONT_001 in systems) {
      {
        state    <- variants[[CONT_001]]
        sizing   <- variants[[paste0(CONT_001, "_sizing")]]
        capacity <- suppressWarnings(as.numeric(
          variants[[paste0(CONT_001, "_capacity")]]))

        if (is.null(state) || is.null(sizing) || is.null(capacity)) {
          failures <- c(failures, paste("columns of", CONT_001, "missing"))
          next
        }

        failures <- c(failures,
                      sprintf("%s of %s is not 0 or 1", CONT_001,
                              variants$variant[!state %in% c(0, 1)]),
                      sprintf("%s of %s is on but its sizing is not unlimited, manual or autosize",
                              CONT_001,
                              variants$variant[state == 1 &
                                !sizing %in% c("unlimited", "manual",
                                               "autosize")]),
                      sprintf("%s of %s is manual but its capacity is not a number above 0",
                              CONT_001,
                              variants$variant[state == 1 &
                                sizing == "manual" &
                                (is.na(capacity) | capacity <= 0)]))
      }
    }

    rm(list = c("systems", "state", "sizing", "capacity", "CONT_001"))
  }

  # -------------------------------------------------------------
  # 3. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the HVAC variants failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(invisible(NULL))
}
