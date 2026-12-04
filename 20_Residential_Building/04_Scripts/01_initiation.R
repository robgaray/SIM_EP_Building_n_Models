# -------------------------------------------------------------
# Script: 01_initiation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Prepares the session for the part 20_Residential_Building: the
# paths of the files it reads and writes, the functions, the configuration
# and the R libraries. It is the first script that
# 20_Residential_Building/Main.R runs.
# The paths come from the table of paths of
# 20_Residential_Building/02_Config/, and the ones that must exist are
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
#   20_Residential_Building/02_Config/05_File_paths.csv:
#     the table of paths
#   20_Residential_Building/03_Functions/ and 05_Models/: the functions of
#     the part. 05_Models/ also holds the EnergyPlus model
#     (.idf), which is not sourced.
#   The configuration files that the table of paths names:
#   - 00_Libraries.txt: the R libraries
#   - 06_Computing.csv: the installation of the libraries
#   - 08_Parameter_ranges.csv: the range of each parameter
#   - 10_Simulation.csv: the simulation with EnergyPlus
#   - 11_Weather_selection.csv: the weather files simulated
#   - 12_Output_variables.csv: the output variables kept
#   - 13_HVAC_Sizing.csv: the sizing of the heating and cooling
#     capacities
#   - 14_Envelope_variants.csv to 26_Envelope_country_retrofits.csv:
#     the envelope variants and the tables they are built from
#   - 27_Envelope_field_ranges.csv: the type and range of the
#     fields of those tables and of the weather selection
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
#                - hvac_sizing: list, the sizing of the heating and
#                  cooling capacities
#                - envelope: list, the envelope tables, with the
#                  elements variants, general (a list), materials,
#                  layers, windows, levels, retrofit_requirements,
#                  countries, country_materials,
#                  country_constructions, country_layers,
#                  country_levels, country_retrofits and
#                  field_ranges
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
# Run by 20_Residential_Building/Main.R, from the root of the
# repository:
#   source(file.path("20_Residential_Building",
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
  source(file.path("20_Residential_Building", "03_Functions", "read_config_table.R"))
  source(file.path("20_Residential_Building", "03_Functions", "build_paths.R"))

  paths <- build_paths(
    paths_table = read_config_table(
      file = file.path("20_Residential_Building", "02_Config", "05_File_paths.csv")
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
    hvac_sizing       = read_config_parameters(file = paths$hvac_sizing_file),
    envelope          = list(
      variants              = read_config_table(
        file = paths$envelope_variants_file),
      general               = read_config_parameters(
        file = paths$envelope_general_file),
      materials             = read_config_table(
        file = paths$envelope_materials_file),
      layers                = read_config_table(
        file = paths$envelope_layers_file),
      windows               = read_config_table(
        file = paths$envelope_windows_file),
      levels                = read_config_table(
        file = paths$envelope_levels_file),
      retrofit_requirements = read_config_table(
        file = paths$envelope_retrofit_requirements_file),
      countries             = read_config_table(
        file = paths$envelope_countries_file),
      country_materials     = read_config_table(
        file = paths$envelope_country_materials_file),
      country_constructions = read_config_table(
        file = paths$envelope_country_constructions_file),
      country_layers        = read_config_table(
        file = paths$envelope_country_layers_file),
      country_levels        = read_config_table(
        file = paths$envelope_country_levels_file),
      country_retrofits     = read_config_table(
        file = paths$envelope_country_retrofits_file),
      field_ranges          = read_config_table(
        file = paths$envelope_field_ranges_file)
    )
  )
}

# -------------------------------------------------------------
# 4. Validation of the configuration
# validate_parameters checks the type and the range of every value
# of each parameter file against the table of parameter ranges,
# and validate_config_table those of every table against the
# table of field ranges. Both stop the execution with a message
# that lists every failure. The weather files are looked for when
# they are selected, in 02_weather_selection.R.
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

  validate_parameters(
    values   = parameters$hvac_sizing,
    ranges   = parameters$parameter_ranges,
    file_key = "hvac_sizing_file"
  )

  validate_parameters(
    values   = parameters$envelope$general,
    ranges   = parameters$parameter_ranges,
    file_key = "envelope_general_file"
  )

  # Each table is checked against the field ranges of its file,
  # given by its key in the table of paths.
  table_keys <- c(
    variants              = "envelope_variants_file",
    materials             = "envelope_materials_file",
    layers                = "envelope_layers_file",
    windows               = "envelope_windows_file",
    levels                = "envelope_levels_file",
    retrofit_requirements = "envelope_retrofit_requirements_file",
    countries             = "envelope_countries_file",
    country_materials     = "envelope_country_materials_file",
    country_constructions = "envelope_country_constructions_file",
    country_layers        = "envelope_country_layers_file",
    country_levels        = "envelope_country_levels_file",
    country_retrofits     = "envelope_country_retrofits_file"
  )

  for (CONT_003 in names(table_keys)) {
    {
      validate_config_table(
        table    = parameters$envelope[[CONT_003]],
        ranges   = parameters$envelope$field_ranges,
        file_key = table_keys[[CONT_003]]
      )
    }
  }

  validate_config_table(
    table    = parameters$weather_selection,
    ranges   = parameters$envelope$field_ranges,
    file_key = "weather_selection_file"
  )

  # validate_envelope_tables checks that the names that refer to
  # another table are in it, and that the keys are not repeated.
  validate_envelope_tables(
    envelope          = parameters$envelope,
    weather_selection = parameters$weather_selection
  )

  rm(list = c("table_keys", "CONT_003"))

  # The capacity of each system is sized by a pre-simulation, from
  # the degree-days, or kept as the model gives it; no other sizing
  # exists.
  sizing_modes <- unlist(parameters$hvac_sizing[c("apt_heating_sizing",
                                                  "ret_heating_sizing",
                                                  "ret_cooling_sizing")])
  wrong_modes  <- sizing_modes[!sizing_modes %in% c("pre_simulation",
                                                    "degree_days",
                                                    "model")]

  if (length(wrong_modes) > 0) {
    stop(paste0("The sizing of a system shall be pre_simulation, ",
                "degree_days or model: ",
                paste(names(wrong_modes), "=", wrong_modes,
                      collapse = ", ")))
  }

  # The pre-simulation reports its loads at one of the frequencies
  # of EnergyPlus whose rates are means over the period.
  if (!tolower(parameters$hvac_sizing$presimulation_frequency) %in%
      c("timestep", "hourly")) {
    stop(paste("presimulation_frequency shall be Timestep or Hourly:",
               parameters$hvac_sizing$presimulation_frequency))
  }

  rm(list = c("sizing_modes", "wrong_modes"))

  # The weather files hold 365 days, so the reference year that
  # dates them shall not be a leap year.
  reference_year <- parameters$simulation$reference_year

  if ((reference_year %% 4 == 0 && reference_year %% 100 != 0) ||
      reference_year %% 400 == 0) {
    stop(paste("reference_year shall not be a leap year:",
               reference_year))
  }

  # The 1 January of the reference year shall fall on the day of
  # the week that the RunPeriod of the model starts on.
  model_lines <- trimws(sub("!.*$", "", readLines(paths$model_file,
                                                  warn = FALSE)))
  run_period  <- which(tolower(model_lines) == "runperiod,")[1]
  start_day   <- sub("[,;]$", "", model_lines[run_period + 8])
  year_day    <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday",
                   "Saturday", "Sunday")[as.integer(format(
                     as.Date(paste0(reference_year, "-01-01")), "%u"))]

  if (tolower(start_day) != tolower(year_day)) {
    stop(paste0("reference_year starts on ", year_day,
                ", and the RunPeriod of the model on ", start_day))
  }

  rm(list = c("reference_year", "model_lines", "run_period",
              "start_day", "year_day"))

  # validate_output_variables checks the names, the limits and the
  # summary of every output variable.
  validate_output_variables(
    variables = parameters$output_variables
  )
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
