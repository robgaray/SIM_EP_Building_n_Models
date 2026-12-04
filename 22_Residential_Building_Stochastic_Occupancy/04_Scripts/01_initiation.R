# -------------------------------------------------------------
# Script: 01_initiation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Prepares the session for the part
# 22_Residential_Building_Stochastic_Occupancy: the paths of the files it
# reads and writes, the functions, the configuration and the R
# libraries. It is the first script that Main.R runs.
# The paths come from the table of paths of 02_Config/, and the
# ones that must exist are checked before anything else is done.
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
#   22_Residential_Building_Stochastic_Occupancy/02_Config/05_File_paths.csv:
#     the table of paths
#   22_Residential_Building_Stochastic_Occupancy/03_Functions/
#     and 05_Models/: the functions of
#     the part. 05_Models/ also holds the EnergyPlus model
#     (.idf), which is not sourced.
#   The configuration files that the table of paths names:
#   - 00_Libraries.txt: the R libraries
#   - 06_Computing.csv: the installation of the libraries
#   - 08_Parameter_ranges.csv: the range of each parameter
#   - 10_Simulation.csv: the simulation with EnergyPlus
#   - 11_Weather_selection.csv: the weather files simulated
#   - 12_Output_variables.csv: the output variables kept
#   - 13_Occupancy.csv to 19_Retail_targets.csv: the stochastic
#     occupancy
#   - 20_Plots.csv: the graphs of the occupancy
#   - 21_Lighting.csv: the lighting tied to the occupancy
#   - 22_HVAC_Sizing.csv: the sizing of the heating and cooling
#     capacities
#   The base model, for the names of its zones.
# -------------------------------------------------------------
# Outputs
#   paths      : list. The paths of the files and folders.
#   parameters : list. The configuration, with the elements:
#                - computing: list, the installation of libraries
#                - parameter_ranges: data frame, the range of each
#                  parameter
#                - simulation: list, the simulation with EnergyPlus
#                - weather_selection: data frame, the weather files
#                  and whether each one is simulated
#                - output_variables: data frame, the output
#                  variables kept, with their ranges
#                - occupancy: list, the stochastic occupancy
#                - calendar, household_size, occupant_profiles,
#                  presence_targets, apartment_zones,
#                  retail_targets: data frames, its tables
#                - plots: list, the graphs of the occupancy
#                - lighting: data frame, the lighting of each type
#                  of zone
#                - hvac_sizing: list, the sizing of the heating and
#                  cooling capacities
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
# Run by 22_Residential_Building_Stochastic_Occupancy/Main.R,
# from the root of the repository:
#   source(file.path("22_Residential_Building_Stochastic_Occupancy",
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
  source(file.path("22_Residential_Building_Stochastic_Occupancy", "03_Functions", "read_config_table.R"))
  source(file.path("22_Residential_Building_Stochastic_Occupancy", "03_Functions", "build_paths.R"))

  paths <- build_paths(
    paths_table = read_config_table(
      file = file.path("22_Residential_Building_Stochastic_Occupancy", "02_Config", "05_File_paths.csv")
    )
  )
}

# -------------------------------------------------------------
# 2. Functions
# Every .R file of the folder of functions, of the folder of
# models, and of their subfolders defines one function of the part,
# which is loaded in the global environment.
# -------------------------------------------------------------
{
  function_files <- list.files(c(paths$functions_folder,
                                 paths$models_folder),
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
    computing         = read_config_parameters(file = paths$computing_file),
    parameter_ranges  = read_config_table(file = paths$parameter_ranges_file),
    simulation        = read_config_parameters(file = paths$simulation_file),
    weather_selection = read_config_table(file = paths$weather_selection_file),
    output_variables  = read_config_table(file = paths$output_variables_file),
    occupancy         = read_config_parameters(file = paths$occupancy_file),
    calendar          = read_config_table(file = paths$calendar_file),
    household_size    = read_config_table(file = paths$household_size_file),
    occupant_profiles = read_config_table(file = paths$occupant_profiles_file),
    presence_targets  = read_config_table(file = paths$presence_targets_file),
    apartment_zones   = read_config_table(file = paths$apartment_zones_file),
    retail_targets    = read_config_table(file = paths$retail_targets_file),
    plots             = read_config_parameters(file = paths$plots_file),
    lighting          = read_config_table(file = paths$lighting_file),
    hvac_sizing       = read_config_parameters(file = paths$hvac_sizing_file)
  )
}

# -------------------------------------------------------------
# 4. Validation of the configuration
# validate_parameters checks the type and the range of every value
# of each parameter file against the table of parameter ranges,
# and stops the execution with a message that lists every failure.
# The weather selection is checked, and its files looked for,
# when it is read, in 05_weather_selection.R.
# -------------------------------------------------------------
{
  validate_parameters(
    values   = parameters$computing,
    ranges   = parameters$parameter_ranges,
    file_key = "computing_file"
  )

  validate_parameters(
    values   = parameters$simulation,
    ranges   = parameters$parameter_ranges,
    file_key = "simulation_file"
  )

  # The weather files hold 365 days, so the reference year that
  # dates them shall not be a leap year.
  reference_year <- parameters$simulation$reference_year

  if ((reference_year %% 4 == 0 && reference_year %% 100 != 0) ||
      reference_year %% 400 == 0) {
    stop(paste("reference_year shall not be a leap year:",
               reference_year))
  }

  rm(list = c("reference_year"))

  # validate_output_variables checks the names, the limits and the
  # summary of every output variable.
  validate_output_variables(
    variables = parameters$output_variables
  )

  validate_parameters(
    values   = parameters$occupancy,
    ranges   = parameters$parameter_ranges,
    file_key = "occupancy_file"
  )

  validate_parameters(
    values   = parameters$plots,
    ranges   = parameters$parameter_ranges,
    file_key = "plots_file"
  )

  validate_parameters(
    values   = parameters$hvac_sizing,
    ranges   = parameters$parameter_ranges,
    file_key = "hvac_sizing_file"
  )

  # The capacity of each system is sized from the degree-days or
  # kept as the model gives it; no other sizing exists.
  sizing_modes <- unlist(parameters$hvac_sizing[c("apt_heating_sizing",
                                                  "ret_heating_sizing",
                                                  "ret_cooling_sizing")])
  wrong_modes  <- sizing_modes[!sizing_modes %in% c("degree_days",
                                                    "model")]

  if (length(wrong_modes) > 0) {
    stop(paste0("The sizing of a system shall be degree_days or ",
                "model: ", paste(names(wrong_modes), "=", wrong_modes,
                                 collapse = ", ")))
  }

  rm(list = c("sizing_modes", "wrong_modes"))

  # The profiles are written at the time step of the model, so both
  # shall agree. The Timestep object gives the time steps per hour.
  model_lines    <- readLines(paths$base_model_file, warn = FALSE)
  timestep_line  <- grep("^\\s*Timestep\\s*,", model_lines)[1]
  model_timestep <- 60 / as.numeric(sub("[;,].*$", "",
                                        trimws(model_lines[timestep_line + 1])))

  if (is.na(model_timestep) ||
      model_timestep != parameters$occupancy$time_step_minutes) {
    stop(paste("time_step_minutes is not the time step of the base model:",
               model_timestep, "min"))
  }

  # validate_occupancy_tables checks the tables of the occupancy,
  # and that every zone of the apartments is a zone of the model.
  validate_occupancy_tables(
    household_size   = parameters$household_size,
    profiles         = parameters$occupant_profiles,
    presence_targets = parameters$presence_targets,
    retail_targets   = parameters$retail_targets,
    apartment_zones  = parameters$apartment_zones,
    model_zones      = find_idf_objects(
      model_lines = model_lines,
      object_type = "Zone"
    )$name
  )

  rm(list = c("model_lines", "timestep_line", "model_timestep"))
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
