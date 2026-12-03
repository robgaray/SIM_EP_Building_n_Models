# -------------------------------------------------------------
# Function: build_paths.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the list paths, with every file and folder that the
# analysis reads and writes, from the table of paths of
# 22_Residential_Building_Stochastic_Occupancy/02_Config/
# 05_File_paths.csv. Each path of
# the table is split at its / and rebuilt with file.path(), so
# that it suits the system the code runs on.
# The paths marked to be checked must exist before the run starts.
# If any of them is missing, the execution stops with a message
# that lists all the missing ones, so that a moved file is found
# at once and not halfway through the analysis.
# -------------------------------------------------------------
# Inputs
#   paths_table : data frame. The table of paths, with the columns:
#                 - key: the name of the path in the list
#                 - path: the path, relative to the root of the
#                   repository, with / between folders
#                 - check: 1 when the path must already exist
# -------------------------------------------------------------
# Outputs
#   A named list, with one path per key of the table.
# -------------------------------------------------------------
# Code outline
# 1. Build the list of paths
# 2. Check the paths that must exist
# -------------------------------------------------------------
# Usage instructions
# paths <- build_paths(
#   paths_table = read_config_table(
#     file = file.path("22_Residential_Building_Stochastic_Occupancy",
#                      "02_Config",
#                      "05_File_paths.csv")
#   )
# )
# -------------------------------------------------------------
build_paths <- function(paths_table
                        ) {

  # -------------------------------------------------------------
  # 1. Build the list of paths
  # A key written twice stops the execution, as it would hide one
  # of the two paths.
  # -------------------------------------------------------------
  {
    if (any(duplicated(paths_table$key))) {
      stop(paste("Keys written twice in the table of paths:",
                 paste(unique(paths_table$key[duplicated(paths_table$key)]),
                       collapse = ", ")))
    }

    paths <- list()

    for (CONT_001 in seq_len(nrow(paths_table))) {
      {
        path_parts <- strsplit(paths_table$path[CONT_001], "/",
                               fixed = TRUE)[[1]]
        paths[[paths_table$key[CONT_001]]] <- do.call(file.path,
                                                      as.list(path_parts))
      }
    }
  }

  # -------------------------------------------------------------
  # 2. Check the paths that must exist
  # All the missing paths are listed together.
  # -------------------------------------------------------------
  {
    checked_keys  <- paths_table$key[paths_table$check == 1]
    missing_paths <- unlist(paths[checked_keys])[
      !file.exists(unlist(paths[checked_keys]))]

    if (length(missing_paths) > 0) {
      stop(paste0("Files or folders of 05_File_paths.csv not found:\n",
                  paste(missing_paths, collapse = "\n")))
    }

    rm(list = c("checked_keys", "missing_paths"))
  }

  return(paths)
}
