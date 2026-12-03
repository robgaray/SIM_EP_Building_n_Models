# -------------------------------------------------------------
# Function: simulate_run.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Simulates one run (a pair of weather file and envelope variant)
# with EnergyPlus. When some of its heating and cooling systems
# are sized by pre-simulation, the run takes two simulations, one
# after the other:
# - The pre-simulation: the model of the run, with the same weather
#   file, without capacity limit in those systems and with only the
#   outputs that their sizing needs. The percentile of the load of
#   each system gives its capacity, which is written into the
#   model of the run. The capacities and the loads that set them
#   are kept in <run name>_capacities.csv, in the folder of the
#   pre-simulations. The model and the results of the
#   pre-simulation are then removed, unless keep_raw_output is 1.
# - The simulation of the model of the run, with those capacities.
# A run whose pre-simulation fails is not simulated, and the
# folder of its pre-simulation is kept to find the cause.
# -------------------------------------------------------------
# Inputs
#   energyplus_path       : character. The full path of EnergyPlus.
#   run_name              : character. The name of the run.
#   model_file            : character. The path of the model of the
#                           run (.idf). Its capacities are changed
#                           in place by the pre-simulation.
#   weather_file          : character. The path of the weather file
#                           (.epw).
#   output_folder         : character. The folder of the run.
#   presimulation_folder  : character. The folder of the
#                           pre-simulations of every run.
#   presimulation_systems : character. The systems sized by
#                           pre-simulation, among apt_heating,
#                           ret_heating and ret_cooling; empty when
#                           there is no pre-simulation.
#   sizing                : list. The sizing settings, with the
#                           elements presimulation_percentile [%],
#                           presimulation_frequency,
#                           presimulation_heating_variable,
#                           presimulation_cooling_variable and
#                           capacity_step [W].
#   retail_pattern        : character. The regular expression of the
#                           names of the systems of the retail unit.
#   reference_year        : integer [year]. The year given to the
#                           typical year of the weather file.
#   time_zone             : numeric [h]. The time zone of the
#                           weather file, from UTC.
#   keep_raw_output       : integer [0/1]. 1 to keep the files of the
#                           pre-simulation.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - status: the exit status of EnergyPlus for the run, 0 when it
#     ended well; that of the pre-simulation when it failed
#   - capacities: a named numeric vector [W], with the elements
#     apt_heating, ret_heating and ret_cooling, the capacities of
#     the model simulated, as set_hvac_capacities() returns them;
#     NULL when there was no pre-simulation or it failed
#   - log_folder: the folder that holds the log of EnergyPlus of
#     the last simulation of the run
#   The results of EnergyPlus, in output_folder.
#   <run name>_capacities.csv, in presimulation_folder, with the
#   columns system, load_W and capacity_W.
# -------------------------------------------------------------
# Code outline
# 1. Pre-simulation
# 2. Simulation
# -------------------------------------------------------------
# Usage instructions
# run_result <- simulate_run(
#   energyplus_path       = energyplus_path,
#   run_name              = simulation_runs$name[1],
#   model_file            = simulation_runs$model_file[1],
#   weather_file          = simulation_runs$weather_file[1],
#   output_folder         = simulation_runs$run_folder[1],
#   presimulation_folder  = paths$presimulation_folder,
#   presimulation_systems = c("apt_heating", "ret_heating"),
#   sizing                = parameters$hvac_sizing,
#   retail_pattern        = parameters$simulation$retail_pattern,
#   reference_year        = parameters$simulation$reference_year,
#   time_zone             = simulation_runs$time_zone[1],
#   keep_raw_output       = parameters$simulation$keep_raw_output
# )
# -------------------------------------------------------------
simulate_run <- function(energyplus_path,
                         run_name,
                         model_file,
                         weather_file,
                         output_folder,
                         presimulation_folder,
                         presimulation_systems,
                         sizing,
                         retail_pattern,
                         reference_year,
                         time_zone,
                         keep_raw_output
                         ) {

  # -------------------------------------------------------------
  # 1. Pre-simulation
  # The model of the pre-simulation is written next to the folder
  # of the pre-simulation, because run_energyplus empties that
  # folder before it copies the model into it.
  # -------------------------------------------------------------
  {
    capacities <- NULL

    if (length(presimulation_systems) > 0) {
      presimulation_model <- file.path(presimulation_folder,
                                       paste0(run_name, ".idf"))
      presimulation_run   <- file.path(presimulation_folder, run_name)

      # write_presimulation_model writes the model of the run
      # without limit in the systems to size, and with only the
      # loads of their supply air as outputs.
      write_presimulation_model(
        template_file  = model_file,
        model_file     = presimulation_model,
        systems        = presimulation_systems,
        retail_pattern = retail_pattern,
        variables      = c(sizing$presimulation_heating_variable,
                           sizing$presimulation_cooling_variable),
        frequency      = sizing$presimulation_frequency
      )

      # run_energyplus simulates the model of the pre-simulation in
      # its own folder.
      status <- run_energyplus(
        energyplus_path = energyplus_path,
        model_file      = presimulation_model,
        weather_file    = weather_file,
        output_folder   = presimulation_run
      )

      unlink(presimulation_model)

      if (status != 0) {
        return(list(status     = status,
                    capacities = NULL,
                    log_folder = presimulation_run))
      }

      # read_energyplus_csv keeps the rows of the year of the
      # pre-simulation.
      presimulation_results <- read_energyplus_csv(
        file           = file.path(presimulation_run, "eplusout.csv"),
        reference_year = reference_year,
        time_zone      = time_zone
      )

      # compute_presimulation_capacities turns the percentile of the
      # load of each system into its capacity.
      sized <- compute_presimulation_capacities(
        results          = presimulation_results,
        systems          = presimulation_systems,
        retail_pattern   = retail_pattern,
        heating_variable = sizing$presimulation_heating_variable,
        cooling_variable = sizing$presimulation_cooling_variable,
        percentile       = sizing$presimulation_percentile,
        capacity_step    = sizing$capacity_step
      )

      write.csv(sized,
                file      = file.path(presimulation_folder,
                                      paste0(run_name,
                                             "_capacities.csv")),
                row.names = FALSE)

      if (keep_raw_output == 0) {
        unlink(presimulation_run, recursive = TRUE)
      }

      # set_hvac_capacities writes the capacities of the
      # pre-simulation into the model of the run, and returns those
      # of the model, which include the ones kept from it.
      capacities <- set_hvac_capacities(
        template_file  = model_file,
        model_file     = model_file,
        capacities     = setNames(sized$capacity_W, sized$system),
        retail_pattern = retail_pattern
      )

      rm(list = c("presimulation_model", "presimulation_run",
                  "presimulation_results", "sized"))
    }
  }

  # -------------------------------------------------------------
  # 2. Simulation
  # run_energyplus simulates the model of the run with its weather
  # file, in its own folder.
  # -------------------------------------------------------------
  {
    status <- run_energyplus(
      energyplus_path = energyplus_path,
      model_file      = model_file,
      weather_file    = weather_file,
      output_folder   = output_folder
    )
  }

  return(list(status     = status,
              capacities = capacities,
              log_folder = output_folder))
}
