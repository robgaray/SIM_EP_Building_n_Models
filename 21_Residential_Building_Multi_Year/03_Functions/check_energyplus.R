# -------------------------------------------------------------
# Function: check_energyplus.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks, before any simulation starts, that the EnergyPlus
# program can be found and that the model is written for the
# version of the configuration. The version is read from the
# Version object of the model, the first field after the word
# Version. A mismatch stops the execution, because EnergyPlus
# would otherwise stop each run with an error, or simulate a model
# that was not checked for that version.
# -------------------------------------------------------------
# Inputs
#   executable : character. The EnergyPlus program: a name looked
#                for in the PATH, or a full path.
#   version    : character. The version of EnergyPlus that the
#                model is written for (for example 26.1).
#   model_file : character. The path of the model (.idf).
# -------------------------------------------------------------
# Outputs
#   A character: the full path of the EnergyPlus program.
# -------------------------------------------------------------
# Code outline
# 1. Find the program
# 2. Read the version of the model
# 3. Compare the versions
# -------------------------------------------------------------
# Usage instructions
# energyplus_path <- check_energyplus(
#   executable = parameters$simulation$energyplus_executable,
#   version    = parameters$simulation$energyplus_version,
#   model_file = paths$model_file
# )
# -------------------------------------------------------------
check_energyplus <- function(executable,
                             version,
                             model_file
                             ) {

  # -------------------------------------------------------------
  # 1. Find the program
  # A name alone is looked for in the PATH; a path is used as it
  # is.
  # -------------------------------------------------------------
  {
    if (file.exists(executable)) {
      energyplus_path <- normalizePath(executable)
    } else {
      energyplus_path <- unname(Sys.which(executable))
    }

    if (energyplus_path == "") {
      stop(paste("EnergyPlus not found:", executable,
                 "- install EnergyPlus", version,
                 "or set energyplus_executable in the configuration"))
    }
  }

  # -------------------------------------------------------------
  # 2. Read the version of the model
  # The Version object may be written on one line or on two, and
  # its comments start with !. It is the object whose name is the
  # whole word Version, at the start of the file or after a ;.
  # -------------------------------------------------------------
  {
    model_lines <- readLines(model_file, warn = FALSE)
    model_text  <- paste(sub("!.*$", "", model_lines), collapse = " ")
    version_hit <- regmatches(
      model_text,
      regexpr("(?i)(^|;)\\s*Version\\s*,\\s*[^;]+;", model_text,
              perl = TRUE)
    )

    if (length(version_hit) == 0) {
      stop(paste("No Version object in the model:", model_file))
    }

    model_version <- trimws(sub("(?i)^;?\\s*Version\\s*,\\s*([^;]+);$", "\\1",
                                version_hit, perl = TRUE))

    rm(list = c("model_lines", "model_text", "version_hit"))
  }

  # -------------------------------------------------------------
  # 3. Compare the versions
  # The model may give more digits than the configuration (26.1.0
  # for 26.1), but it shall start with them.
  # -------------------------------------------------------------
  {
    if (!(model_version == version ||
          startsWith(model_version, paste0(version, ".")))) {
      stop(paste0("The model is written for EnergyPlus ", model_version,
                  ", and the configuration asks for ", version, ": ",
                  model_file))
    }
  }

  return(energyplus_path)
}
