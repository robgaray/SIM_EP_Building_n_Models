# -------------------------------------------------------------
# Script: Shiny_Interface.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Starts the Shiny interface of the repository: a web page with
# one tab per part (12, 13, 20, 21, 22 and 50), from which the user
# edits the configuration of each part, runs its main script in
# the background, follows its log, and looks at its outputs. The
# tab of 13_HVAC_Variants also asks the user, for a new HVAC
# variant, whether the apartments and the retail unit have heating
# and cooling, and how each capacity is sized.
# The interface only runs the main scripts of the parts, as they
# would be run from a terminal; it holds no calculation of its own.
# -------------------------------------------------------------
# Inputs
#   70_Shiny_Interface/02_Config/:
#   - 00_Libraries.txt: the R libraries of the interface
#   - 10_Interface.csv: address, port and refresh of the interface
#   - 11_Parts.csv: the parts shown
# -------------------------------------------------------------
# Outputs
#   The interface, at http://<host>:<port>.
#   70_Shiny_Interface/90_Output/<part>.log: the log of the last
#   run of each part.
# -------------------------------------------------------------
# Code outline
# 1. Paths and functions
# 2. Configuration
# 3. Libraries
# 4. Start the interface
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository:
#   Rscript 70_Shiny_Interface/Shiny_Interface.R
# and open http://127.0.0.1:8050 in a browser. From RStudio:
#   source(file.path("70_Shiny_Interface", "Shiny_Interface.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Paths and functions
# The interface is a self-contained folder: its paths are built
# here, from the root of the repository, and its functions are
# those of its own 03_Functions/.
# -------------------------------------------------------------
{
  interface_folder <- "70_Shiny_Interface"

  paths <- list(
    libraries_file = file.path(interface_folder, "02_Config",
                               "00_Libraries.txt"),
    interface_file = file.path(interface_folder, "02_Config",
                               "10_Interface.csv"),
    parts_file     = file.path(interface_folder, "02_Config",
                               "11_Parts.csv"),
    functions      = file.path(interface_folder, "03_Functions"),
    log_folder     = file.path(interface_folder, "90_Output")
  )

  function_files <- list.files(paths$functions,
                               pattern    = "\\.R$",
                               full.names = TRUE)

  for (CONT_001 in seq_along(function_files)) {
    {
      source(function_files[CONT_001])
    }
  }

  rm(list = c("interface_folder", "function_files", "CONT_001"))
}

# -------------------------------------------------------------
# 2. Configuration
# Every part listed shall have its folder and its main script.
# -------------------------------------------------------------
{
  parameters <- list(
    interface = read_config_parameters(file = paths$interface_file),
    parts     = read_config_table(file = paths$parts_file)
  )

  missing_scripts <- file.path(parameters$parts$folder,
                               parameters$parts$script)
  missing_scripts <- missing_scripts[!file.exists(missing_scripts)]

  if (length(missing_scripts) > 0) {
    stop(paste("Main scripts not found:",
               paste(missing_scripts, collapse = ", ")))
  }

  if (parameters$interface$port < 1024 ||
      parameters$interface$port > 65535 ||
      parameters$interface$refresh_seconds <= 0 ||
      parameters$interface$log_lines < 1 ||
      parameters$interface$preview_rows < 1) {
    stop("Values of 10_Interface.csv out of range")
  }

  rm(list = c("missing_scripts"))
}

# -------------------------------------------------------------
# 3. Libraries
# -------------------------------------------------------------
{
  library_lines      <- trimws(readLines(paths$libraries_file, warn = FALSE))
  required_libraries <- library_lines[library_lines != "" &
                                      !startsWith(library_lines, "#")]

  for (CONT_002 in seq_along(required_libraries)) {
    {
      if (!requireNamespace(required_libraries[CONT_002], quietly = TRUE)) {
        install.packages(required_libraries[CONT_002],
                         repos = parameters$interface$cran_repository)
      }
      library(required_libraries[CONT_002], character.only = TRUE)
    }
  }

  rm(list = c("library_lines", "required_libraries", "CONT_002"))
}

# -------------------------------------------------------------
# 4. Start the interface
# build_ui builds the page and build_server its behaviour.
# -------------------------------------------------------------
{
  interface_app <- shiny::shinyApp(
    ui     = build_ui(
      parts = parameters$parts
    ),
    server = build_server(
      parts       = parameters$parts,
      settings    = parameters$interface,
      root_folder = getwd(),
      log_folder  = paths$log_folder
    )
  )

  shiny::runApp(interface_app,
                host           = parameters$interface$host,
                port           = parameters$interface$port,
                launch.browser = interactive())
}
