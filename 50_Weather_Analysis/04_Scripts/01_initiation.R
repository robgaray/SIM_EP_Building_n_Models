# -------------------------------------------------------------
# Script: 01_initiation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Prepares the session for the analysis 50_Weather_Analysis: the
# paths of the files it reads and writes, the functions, the
# configuration and the R libraries. It is the first script that
# 50_Weather_Analysis/Weather_Analysis.R runs.
# The paths come from the table of paths of
# 50_Weather_Analysis/02_Config/, and the ones that must exist are
# checked before anything else is done.
# The functions are loaded in the global environment, which is the
# handiest for an interactive analysis. If the code grows much,
# they should move to an environment of their own, so that they do
# not mix with the objects of the user.
# The libraries that are missing are installed from the CRAN
# mirror of the configuration, in the main library directory or,
# if the configuration names one, in a library folder of the user
# (for example on a supercomputer).
# -------------------------------------------------------------
# Inputs
#   50_Weather_Analysis/02_Config/05_File_paths.csv:
#     the table of paths
#   50_Weather_Analysis/03_Functions/: the functions of the part
#   The configuration files that the table of paths names:
#   - 00_Libraries.txt: the R libraries
#   - 06_Computing.csv: the installation of the libraries
#   - 08_Parameter_ranges.csv: the range of each parameter
#   - 10_Analysis.csv: the comparison of the weather files
#   - 11_Plots.csv: the graphs
# -------------------------------------------------------------
# Outputs
#   paths      : list. The paths of the files and folders.
#   parameters : list. The configuration, with the elements:
#                - computing: list, the installation of libraries
#                - parameter_ranges: data frame, the range of each
#                  parameter
#                - analysis: list, the comparison, with the element
#                  percentile_values, the percentiles as numbers
#                - plots: list, the graphs
#   The functions and the libraries, loaded in the session.
# -------------------------------------------------------------
# Code outline
# 1. Paths
# 2. Functions
# 3. Configuration
# 4. Validation of the configuration
# 5. Libraries
# -------------------------------------------------------------
# Usage instructions
# Run by 50_Weather_Analysis/Weather_Analysis.R, from the root of
# the repository:
#   source(file.path("50_Weather_Analysis",
#                    "04_Scripts",
#                    "01_initiation.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Paths
# The table of paths and the two functions that read it are the
# only paths written in the code. read_config_table reads the
# table, and build_paths turns it into the list paths and stops if
# a file or folder that must exist is missing.
# -------------------------------------------------------------
{
  source(file.path("50_Weather_Analysis", "03_Functions", "read_config_table.R"))
  source(file.path("50_Weather_Analysis", "03_Functions", "build_paths.R"))

  paths <- build_paths(
    paths_table = read_config_table(
      file = file.path("50_Weather_Analysis", "02_Config", "05_File_paths.csv")
    )
  )
}

# -------------------------------------------------------------
# 2. Functions
# Every .R file of the folder of functions and of its subfolders
# defines one function of the part,
# which is loaded in the global environment.
# -------------------------------------------------------------
{
  function_files <- list.files(paths$functions_folder,
                               pattern    = "\\.R$",
                               recursive  = TRUE,
                               full.names = TRUE)

  for (CONT_001 in seq_along(function_files)) {
    {
      source(function_files[CONT_001])
    }
  }

  rm(list = c("function_files", "CONT_001"))
}

# -------------------------------------------------------------
# 3. Configuration
# read_config_table and read_config_parameters read the
# configuration files, check their format and that their values
# are numbers where they must be, and return them to be kept
# together in the list parameters.
# -------------------------------------------------------------
{
  parameters <- list(
    computing          = read_config_parameters(file = paths$computing_file),
    parameter_ranges   = read_config_table(file = paths$parameter_ranges_file),
    analysis           = read_config_parameters(file = paths$analysis_file),
    plots              = read_config_parameters(file = paths$plots_file)
  )
}

# -------------------------------------------------------------
# 4. Validation of the configuration
# validate_parameters checks the type and the range of every value
# of each parameter file against the table of parameter ranges,
# and stops the execution with a message that lists every failure.
# -------------------------------------------------------------
{
  validate_parameters(
    values   = parameters$computing,
    ranges   = parameters$parameter_ranges,
    file_key = "computing_file"
  )

  validate_parameters(
    values   = parameters$analysis,
    ranges   = parameters$parameter_ranges,
    file_key = "analysis_file"
  )

  validate_parameters(
    values   = parameters$plots,
    ranges   = parameters$parameter_ranges,
    file_key = "plots_file"
  )

  # The percentiles are given as text, separated by ;. They shall be
  # numbers from 0 to 100, and hold the two percentiles of the band
  # of the typical year.
  percentile_values <- suppressWarnings(as.numeric(
    strsplit(parameters$analysis$percentiles, ";", fixed = TRUE)[[1]]))

  if (any(is.na(percentile_values)) ||
      any(percentile_values < 0 | percentile_values > 100) ||
      !all(c(parameters$analysis$reference_percentile_low,
             parameters$analysis$reference_percentile_high) %in%
           percentile_values)) {
    stop(paste("percentiles shall be numbers from 0 to 100 that hold",
               "reference_percentile_low and reference_percentile_high"))
  }

  parameters$analysis$percentile_values <- sort(unique(percentile_values))

  rm(list = c("percentile_values"))
}

# -------------------------------------------------------------
# 5. Libraries
# The libraries of 00_Libraries.txt that are not installed are
# installed, and then all of them are loaded.
# When the configuration names a library folder of the user, it is
# created if needed and put first in the library paths, so that
# the libraries are installed there and loaded from there.
# -------------------------------------------------------------
{
  library_folder <- parameters$computing$library_folder

  if (library_folder != "") {
    dir.create(library_folder,
               recursive    = TRUE,
               showWarnings = FALSE)
    .libPaths(c(library_folder, .libPaths()))
  }

  library_lines      <- trimws(readLines(paths$libraries_file, warn = FALSE))
  required_libraries <- library_lines[library_lines != "" &
                                      !startsWith(library_lines, "#")]

  for (CONT_002 in seq_along(required_libraries)) {
    {
      if (!requireNamespace(required_libraries[CONT_002], quietly = TRUE)) {
        install.packages(required_libraries[CONT_002],
                         dependencies = TRUE,
                         repos        = parameters$computing$cran_repository)
      }

      library(required_libraries[CONT_002], character.only = TRUE)
    }
  }

  rm(list = c("library_folder", "library_lines", "required_libraries",
              "CONT_002"))
}
