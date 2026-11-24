# -------------------------------------------------------------
# Function: write_stochastic_model.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes the model of the case from the base model, with the
# stochastic occupancy:
# - one Schedule:File object per zone with a schedule, which reads
#   its column of the file of occupancy schedules, at the time step
#   of the profiles
# - the People object of each zone of an apartment takes its
#   schedule, and as number of people the size of the household
#   (1 for an empty apartment, whose schedule is always 0)
# - the People object of the retail zone takes its schedule, and
#   keeps its design occupancy
# - the Lights object of each zone takes its lighting schedule,
#   read from the file of lighting schedules in the same way
# - the RunPeriod starts on the day of the week of 1 January of
#   the calendar year, so that the weekdays of the model and those
#   of the profiles agree
# - one Output:Variable at every time step for each output
#   variable with add_to_model = 1
# The file of schedules is named by its full path, so that
# EnergyPlus finds it from the folder of each run.
# -------------------------------------------------------------
# Inputs
#   base_model_file : character. The path of the base model.
#   model_file      : character. The path of the model to write.
#   schedules_file  : character. The path of the occupancy
#                     schedules (CSV, one header row, one column
#                     per zone).
#   zone_names      : character. The zones of the schedules, in the
#                     order of their columns.
#   people_numbers  : named numeric. The number of people of the
#                     People object of each zone of an apartment,
#                     named after the zone.
#   start_weekday   : character. The day of the week of 1 January
#                     (for example Sunday).
#   time_step_minutes : numeric [min]. The time step of the
#                     schedules.
#   lighting_file   : character. The path of the lighting
#                     schedules (CSV, same columns as the occupancy
#                     schedules).
#   added_variables : character. The output variables to add.
# -------------------------------------------------------------
# Outputs
#   Nothing. The model, in model_file.
# -------------------------------------------------------------
# Code outline
# 1. Read the base model
# 2. Change the People objects
# 3. Change the RunPeriod and the Lights objects
# 4. Add the schedules and the output variables
# 5. Write the model
# -------------------------------------------------------------
# Usage instructions
# write_stochastic_model(
#   base_model_file   = paths$base_model_file,
#   model_file        = paths$model_file,
#   schedules_file    = paths$schedules_file,
#   zone_names        = names(zone_schedules),
#   people_numbers    = people_numbers,
#   start_weekday     = "Sunday",
#   time_step_minutes = 10,
#   lighting_file     = paths$lighting_schedules_file,
#   added_variables   = "Zone People Occupant Count"
# )
# -------------------------------------------------------------
write_stochastic_model <- function(base_model_file,
                                   model_file,
                                   schedules_file,
                                   zone_names,
                                   people_numbers,
                                   start_weekday,
                                   time_step_minutes,
                                   lighting_file,
                                   added_variables
                                   ) {

  # -------------------------------------------------------------
  # 1. Read the base model
  # set_field replaces the value of one field of an object, and
  # keeps its comma or semicolon and its comment.
  # -------------------------------------------------------------
  {
    model_lines <- readLines(base_model_file, warn = FALSE)

    set_field <- function(line, value) {
      sub("^(\\s*)[^,;!]*([,;])", paste0("\\1", value, "\\2"), line)
    }

    schedule_names <- paste0("Occupancy_", zone_names)
  }

  # -------------------------------------------------------------
  # 2. Change the People objects
  # The fields of People are: name, zone, schedule, calculation
  # method, number of people. Every zone of the schedules shall
  # have exactly one People object.
  # -------------------------------------------------------------
  {
    # find_idf_objects finds every People object of the base model.
    people  <- find_idf_objects(
      model_lines = model_lines,
      object_type = "People"
    )
    people_zones <- trimws(sub("[,;].*$", "",
                               model_lines[people$start + 2]))

    for (CONT_001 in seq_along(zone_names)) {
      {
        object_row <- which(toupper(people_zones) ==
                            toupper(zone_names[CONT_001]))

        if (length(object_row) != 1) {
          stop(paste("Zone", zone_names[CONT_001], "has",
                     length(object_row), "People objects, not 1"))
        }

        start <- people$start[object_row]
        model_lines[start + 3] <- set_field(model_lines[start + 3],
                                            schedule_names[CONT_001])

        if (zone_names[CONT_001] %in% names(people_numbers)) {
          model_lines[start + 4] <- set_field(model_lines[start + 4],
                                              "People")
          model_lines[start + 5] <- set_field(
            model_lines[start + 5],
            format(people_numbers[[zone_names[CONT_001]]]))
        }
      }
    }

    rm(list = c("people", "people_zones", "object_row", "start",
                "CONT_001"))
  }

  # -------------------------------------------------------------
  # 3. Change the RunPeriod and the Lights objects
  # The eighth field of the RunPeriod is the day of the week of its
  # first day.
  # -------------------------------------------------------------
  {
    # find_idf_objects finds the RunPeriod of the base model.
    run_periods <- find_idf_objects(
      model_lines = model_lines,
      object_type = "RunPeriod"
    )

    if (nrow(run_periods) != 1) {
      stop(paste("The base model has", nrow(run_periods),
                 "RunPeriod objects, not 1"))
    }

    model_lines[run_periods$start + 8] <- set_field(
      model_lines[run_periods$start + 8], start_weekday)

    rm(list = c("run_periods"))

    # The fields of Lights are: name, zone, schedule. Every zone of
    # the schedules shall have exactly one Lights object.
    lights <- find_idf_objects(
      model_lines = model_lines,
      object_type = "Lights"
    )
    lights_zones <- trimws(sub("[,;].*$", "",
                               model_lines[lights$start + 2]))

    for (CONT_002 in seq_along(zone_names)) {
      {
        object_row <- which(toupper(lights_zones) ==
                            toupper(zone_names[CONT_002]))
        if (length(object_row) != 1) {
          stop(paste("Zone", zone_names[CONT_002], "has",
                     length(object_row), "Lights objects, not 1"))
        }
        model_lines[lights$start[object_row] + 3] <- set_field(
          model_lines[lights$start[object_row] + 3],
          paste0("Lighting_", zone_names[CONT_002]))
      }
    }

    rm(list = c("lights", "lights_zones", "object_row", "CONT_002"))
  }

  # -------------------------------------------------------------
  # 4. Add the schedules and the output variables
  # The rows of the schedules cover 8760 hours, after one header
  # row.
  # -------------------------------------------------------------
  {
    schedule_file_objects <- function(names, path) {
      unlist(lapply(
        seq_along(zone_names),
        function(column) {
          c("",
            "  Schedule:File,",
            paste0("    ", names[column], ",  !- Name"),
            "    Fraction,  !- Schedule Type Limits Name",
            paste0("    ", path, ",  !- File Name"),
            paste0("    ", column, ",  !- Column Number"),
            "    1,  !- Rows to Skip at Top",
            "    8760,  !- Number of Hours of Data",
            "    Comma,  !- Column Separator",
            "    No,  !- Interpolate to Timestep",
            paste0("    ", time_step_minutes, ",  !- Minutes per Item"),
            "    No;  !- Adjust Schedule for Daylight Savings")
        }))
    }

    schedule_objects <- c(
      schedule_file_objects(schedule_names,
                            normalizePath(schedules_file, winslash = "/")),
      schedule_file_objects(paste0("Lighting_", zone_names),
                            normalizePath(lighting_file, winslash = "/")))

    variable_objects <- unlist(lapply(
      added_variables,
      function(variable) {
        c("",
          "  Output:Variable,",
          "    *,  !- Key Value",
          paste0("    ", variable, ",  !- Variable Name"),
          "    Timestep;  !- Reporting Frequency")
      }))

    model_lines <- c(model_lines,
                     "",
                     "!- Stochastic occupancy of the apartments and the retail unit",
                     schedule_objects,
                     variable_objects)

    rm(list = c("schedule_file_objects", "schedule_objects",
                "variable_objects", "schedule_names"))
  }

  # -------------------------------------------------------------
  # 5. Write the model
  # -------------------------------------------------------------
  {
    dir.create(dirname(model_file),
               recursive    = TRUE,
               showWarnings = FALSE)
    writeLines(model_lines, model_file)
  }

  return(invisible(NULL))
}
