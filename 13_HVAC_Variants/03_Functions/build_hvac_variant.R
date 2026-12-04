# -------------------------------------------------------------
# Function: build_hvac_variant.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the lines of one HVAC variant of the model, from the
# lines of the base model and one row of the table of variants.
# Every zone of the model is conditioned by a
# ZoneHVAC:IdealLoadsAirSystem; those whose name matches
# retail_pattern serve the retail unit, the others an apartment
# zone. For each of them:
# - a system that is off gets the schedule AlwaysOff as heating
#   (cooling) availability schedule;
# - unlimited: Heating (Cooling) Limit = NoLimit;
# - manual: LimitCapacity, with the capacity of the variant;
# - autosize: LimitCapacity, with the capacity Autosize.
# The flow rate limits are cleared.
# Cooling of the apartments
# The apartments of the base model only have heating setpoints
# (ThermostatSetpoint:SingleHeating). When a variant cools them,
# each of their thermostats becomes a DualSetpoint, with its
# heating setpoint schedule and the constant cooling setpoint of
# the configuration, and a control type schedule of value 4, the
# code of EnergyPlus for a dual setpoint.
# Automatic sizing
# When a system of the variant is autosized, the zone sizing
# calculation of SimulationControl is turned on, and every zone
# with a thermostat gets a Sizing:Zone object with the supply air
# conditions and sizing factors of the configuration. EnergyPlus
# sizes the capacities for the design days of the model.
# The setpoints of the thermostats of the base model are driven
# by EMS programs (a heating gate that needs several days of cold
# weather, and a hysteresis that only switches the heating on below
# the setpoint), which would keep heating and cooling off on the
# design days and size them to 0. So, when a capacity is
# autosized, an EMS program is added that releases every actuator
# of a setpoint schedule of a thermostat (SET ... = Null) in the
# design day environments, which EnergyPlus runs first
# (CurrentEnvironment up to the number of SizingPeriod:DesignDay
# objects). The setpoints then take their scheduled values there.
# -------------------------------------------------------------
# Inputs
#   model_lines : character. The lines of the base model.
#   variant     : data frame of one row, from the table of
#                 variants.
#   settings    : list. The generation parameters, with the
#                 elements retail_pattern,
#                 apartment_cooling_setpoint, heating_sizing_factor,
#                 cooling_sizing_factor, cooling_supply_temperature,
#                 heating_supply_temperature, cooling_supply_humidity,
#                 heating_supply_humidity, and sizing_calling_point
#                 (the EMS calling point of the added program).
# -------------------------------------------------------------
# Outputs
#   A character vector: the lines of the variant.
# -------------------------------------------------------------
# Code outline
# 1. Prepare the editing
# 2. Ideal loads systems
# 3. Thermostats of the apartments
# 4. Automatic sizing
# 5. Added objects
# -------------------------------------------------------------
# Usage instructions
# variant_lines <- build_hvac_variant(
#   model_lines = readLines(paths$base_model_file),
#   variant     = parameters$variants[1, ],
#   settings    = parameters$generation
# )
# -------------------------------------------------------------
build_hvac_variant <- function(model_lines,
                               variant,
                               settings
                               ) {

  # -------------------------------------------------------------
  # 1. Prepare the editing
  # set_field replaces the value of one field of an object, and
  # keeps its comma or semicolon and its comment. field_value reads
  # the value of a line. The fields of an object are on the lines
  # after its type, one per line.
  # -------------------------------------------------------------
  {
    set_field <- function(line, value) {
      sub("^(\\s*)[^,;!]*([,;])", paste0("\\1", value, "\\2"), line)
    }

    field_value <- function(line) {
      trimws(sub("[,;].*$", "", sub("!.*$", "", line)))
    }

    any_autosize <- FALSE
    added_lines  <- character(0)
  }

  # -------------------------------------------------------------
  # 2. Ideal loads systems
  # The fields of ZoneHVAC:IdealLoadsAirSystem used here are:
  # 10 Heating Limit, 11 Maximum Heating Air Flow Rate, 12 Maximum
  # Sensible Heating Capacity, 13 Cooling Limit, 14 Maximum Cooling
  # Air Flow Rate, 15 Maximum Total Cooling Capacity, 16 Heating
  # Availability Schedule Name, 17 Cooling Availability Schedule
  # Name.
  # -------------------------------------------------------------
  {
    # find_idf_objects finds every ideal loads system of the model.
    ideal_loads <- find_idf_objects(
      model_lines = model_lines,
      object_type = "ZoneHVAC:IdealLoadsAirSystem"
    )

    fields <- list(heating = c(limit = 10, flow = 11, capacity = 12,
                               schedule = 16),
                   cooling = c(limit = 13, flow = 14, capacity = 15,
                               schedule = 17))

    for (CONT_001 in seq_len(nrow(ideal_loads))) {
      {
        start <- ideal_loads$start[CONT_001]
        group <- ifelse(grepl(settings$retail_pattern,
                              ideal_loads$name[CONT_001]),
                        "ret", "apt")

        for (CONT_002 in c("heating", "cooling")) {
          {
            system   <- paste0(group, "_", CONT_002)
            state    <- variant[[system]]
            sizing   <- variant[[paste0(system, "_sizing")]]
            capacity <- variant[[paste0(system, "_capacity")]]
            lines_of <- start + fields[[CONT_002]]

            model_lines[lines_of["flow"]] <- set_field(
              model_lines[lines_of["flow"]], "")

            if (state == 0) {
              model_lines[lines_of["limit"]] <- set_field(
                model_lines[lines_of["limit"]], "NoLimit")
              model_lines[lines_of["capacity"]] <- set_field(
                model_lines[lines_of["capacity"]], "")
              model_lines[lines_of["schedule"]] <- set_field(
                model_lines[lines_of["schedule"]], "AlwaysOff")
              next
            }

            model_lines[lines_of["schedule"]] <- set_field(
              model_lines[lines_of["schedule"]], "")

            if (sizing == "unlimited") {
              model_lines[lines_of["limit"]] <- set_field(
                model_lines[lines_of["limit"]], "NoLimit")
              model_lines[lines_of["capacity"]] <- set_field(
                model_lines[lines_of["capacity"]], "")
            } else {
              model_lines[lines_of["limit"]] <- set_field(
                model_lines[lines_of["limit"]], "LimitCapacity")
              model_lines[lines_of["capacity"]] <- set_field(
                model_lines[lines_of["capacity"]],
                ifelse(sizing == "autosize", "Autosize",
                       format(as.numeric(capacity))))
              any_autosize <- any_autosize || sizing == "autosize"
            }
          }
        }
      }
    }

    rm(list = c("ideal_loads", "fields", "start", "group", "system",
                "state", "sizing", "capacity", "lines_of", "CONT_001",
                "CONT_002"))
  }

  # -------------------------------------------------------------
  # 3. Thermostats of the apartments
  # The fields of ZoneControl:Thermostat are: 1 name, 2 zone, 3
  # control type schedule, 4 control 1 object type, 5 control 1
  # name. The second field of ThermostatSetpoint:SingleHeating is
  # its heating setpoint schedule.
  # -------------------------------------------------------------
  {
    if (variant$apt_cooling == 1) {
      # find_idf_objects finds the thermostats and the heating
      # setpoints of the model.
      thermostats <- find_idf_objects(
        model_lines = model_lines,
        object_type = "ZoneControl:Thermostat"
      )
      single_heating <- find_idf_objects(
        model_lines = model_lines,
        object_type = "ThermostatSetpoint:SingleHeating"
      )

      for (CONT_003 in seq_len(nrow(thermostats))) {
        {
          start <- thermostats$start[CONT_003]
          zone  <- field_value(model_lines[start + 2])

          if (grepl(settings$retail_pattern, zone) ||
              tolower(field_value(model_lines[start + 4])) !=
              "thermostatsetpoint:singleheating") {
            next
          }

          setpoint_row     <- match(toupper(field_value(model_lines[start + 5])),
                                    toupper(single_heating$name))
          heating_schedule <- field_value(
            model_lines[single_heating$start[setpoint_row] + 2])
          dual_name        <- paste0(zone, "_DualSP")

          model_lines[start + 3] <- set_field(model_lines[start + 3],
                                              "Dual_Setpoint_Control_Type")
          model_lines[start + 4] <- set_field(model_lines[start + 4],
                                              "ThermostatSetpoint:DualSetpoint")
          model_lines[start + 5] <- set_field(model_lines[start + 5],
                                              dual_name)

          added_lines <- c(added_lines,
                           "",
                           "  ThermostatSetpoint:DualSetpoint,",
                           paste0("    ", dual_name, ",  !- Name"),
                           paste0("    ", heating_schedule,
                                  ",  !- Heating Setpoint Temperature Schedule Name"),
                           "    Apartment_Cooling_Setpoint;  !- Cooling Setpoint Temperature Schedule Name")
        }
      }

      added_lines <- c(added_lines,
                       "",
                       "  Schedule:Constant,",
                       "    Dual_Setpoint_Control_Type,  !- Name",
                       "    ControlType,  !- Schedule Type Limits Name",
                       "    4;  !- Hourly Value",
                       "",
                       "  Schedule:Constant,",
                       "    Apartment_Cooling_Setpoint,  !- Name",
                       "    Temperature,  !- Schedule Type Limits Name",
                       paste0("    ", settings$apartment_cooling_setpoint,
                              ";  !- Hourly Value"))

      rm(list = c("thermostats", "single_heating", "start", "zone",
                  "setpoint_row", "heating_schedule", "dual_name",
                  "CONT_003"))
    }
  }

  # -------------------------------------------------------------
  # 4. Automatic sizing
  # The first field of SimulationControl turns on the zone sizing
  # calculation. Each zone with a thermostat gets its Sizing:Zone.
  # -------------------------------------------------------------
  {
    if (any_autosize) {
      # find_idf_objects finds SimulationControl and the
      # thermostats, whose second field is their zone.
      simulation_control <- find_idf_objects(
        model_lines = model_lines,
        object_type = "SimulationControl"
      )
      model_lines[simulation_control$start[1] + 1] <- set_field(
        model_lines[simulation_control$start[1] + 1], "Yes")

      sized_zones <- unique(vapply(
        find_idf_objects(model_lines = model_lines,
                         object_type = "ZoneControl:Thermostat")$start,
        function(start) field_value(model_lines[start + 2]),
        character(1)))

      for (CONT_004 in sized_zones) {
        {
          added_lines <- c(
            added_lines,
            "",
            "  Sizing:Zone,",
            paste0("    ", CONT_004, ",  !- Zone or ZoneList Name"),
            "    SupplyAirTemperature,  !- Zone Cooling Design Supply Air Temperature Input Method",
            paste0("    ", settings$cooling_supply_temperature,
                   ",  !- Zone Cooling Design Supply Air Temperature"),
            "    ,  !- Zone Cooling Design Supply Air Temperature Difference",
            "    SupplyAirTemperature,  !- Zone Heating Design Supply Air Temperature Input Method",
            paste0("    ", settings$heating_supply_temperature,
                   ",  !- Zone Heating Design Supply Air Temperature"),
            "    ,  !- Zone Heating Design Supply Air Temperature Difference",
            paste0("    ", settings$cooling_supply_humidity,
                   ",  !- Zone Cooling Design Supply Air Humidity Ratio"),
            paste0("    ", settings$heating_supply_humidity,
                   ",  !- Zone Heating Design Supply Air Humidity Ratio"),
            "    ,  !- Design Specification Outdoor Air Object Name",
            paste0("    ", settings$heating_sizing_factor,
                   ",  !- Zone Heating Sizing Factor"),
            paste0("    ", settings$cooling_sizing_factor,
                   ";  !- Zone Cooling Sizing Factor"))
        }
      }

      rm(list = c("simulation_control", "sized_zones", "CONT_004"))
    }

    # The setpoint schedules of the thermostats are the second and
    # third fields of their ThermostatSetpoint objects; an actuator
    # names its schedule in its second field.
    if (any_autosize) {
      setpoint_schedules <- character(0)

      for (CONT_005 in c("ThermostatSetpoint:SingleHeating",
                         "ThermostatSetpoint:SingleCooling",
                         "ThermostatSetpoint:DualSetpoint")) {
        {
          setpoint_objects <- find_idf_objects(
            model_lines = model_lines,
            object_type = CONT_005
          )
          for (CONT_006 in seq_len(nrow(setpoint_objects))) {
            {
              object_fields <- seq(setpoint_objects$start[CONT_006] + 2,
                                   setpoint_objects$end[CONT_006])
              setpoint_schedules <- c(setpoint_schedules,
                                      vapply(model_lines[object_fields],
                                             field_value, character(1)))
            }
          }
        }
      }

      actuators <- find_idf_objects(
        model_lines = model_lines,
        object_type = "EnergyManagementSystem:Actuator"
      )
      actuated  <- vapply(model_lines[actuators$start + 2], field_value,
                          character(1))
      released  <- actuators$name[toupper(actuated) %in%
                                  toupper(setpoint_schedules)]

      design_days <- nrow(find_idf_objects(
        model_lines = model_lines,
        object_type = "SizingPeriod:DesignDay"
      ))

      if (length(released) > 0) {
        added_lines <- c(
          added_lines,
          "",
          "  EnergyManagementSystem:Program,",
          "    EMS_Release_Setpoints_For_Sizing,  !- Name",
          paste0("    IF CurrentEnvironment <= ", design_days, ","),
          paste0("      SET ", released, " = Null,"),
          "    ENDIF;",
          "",
          "  EnergyManagementSystem:ProgramCallingManager,",
          "    EMS_Release_Setpoints_For_Sizing_Manager,  !- Name",
          paste0("    ", settings$sizing_calling_point,
                 ",  !- EnergyPlus Model Calling Point"),
          "    EMS_Release_Setpoints_For_Sizing;  !- Program Name")
      }

      rm(list = c("setpoint_schedules", "setpoint_objects", "object_fields",
                  "actuators", "actuated", "released", "design_days",
                  "CONT_005", "CONT_006"))
    }
  }

  # -------------------------------------------------------------
  # 5. Added objects
  # The schedule AlwaysOff is added when a system is off.
  # -------------------------------------------------------------
  {
    systems_off <- any(c(variant$apt_heating, variant$apt_cooling,
                         variant$ret_heating, variant$ret_cooling) == 0)

    if (systems_off) {
      added_lines <- c(added_lines,
                       "",
                       "  Schedule:Constant,",
                       "    AlwaysOff,  !- Name",
                       "    Fraction,  !- Schedule Type Limits Name",
                       "    0;  !- Hourly Value")
    }

    if (length(added_lines) > 0) {
      model_lines <- c(model_lines,
                       "",
                       paste("!- HVAC variant", variant$variant),
                       added_lines)
    }

    rm(list = c("systems_off", "added_lines", "any_autosize",
                "set_field", "field_value"))
  }

  return(model_lines)
}
