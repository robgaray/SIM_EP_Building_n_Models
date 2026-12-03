# -------------------------------------------------------------
# Function: set_hvac_capacities.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes a copy of an EnergyPlus model (.idf) with the capacities
# of its ideal loads systems (ZoneHVAC:IdealLoadsAirSystem) set to
# those given, and returns the capacities of the model written.
# The systems whose name matches retail_pattern, without regard to
# case, are those of the retail unit; the others are those of the
# apartment zones. For each capacity that is given (not NA):
# - apt_heating: the Maximum Sensible Heating Capacity of every
#   apartment system, with the Heating Limit LimitCapacity
# - ret_heating: the same, for the retail system
# - ret_cooling: the Maximum Total Cooling Capacity of the retail
#   system, with the Cooling Limit LimitFlowRateAndCapacity. Its
#   Maximum Cooling Air Flow Rate keeps the ratio to the cooling
#   capacity of the model, so that the supply air is as cold as in
#   the model at full capacity.
# A capacity that is NA keeps the value of the model. The model is
# expected to give one field per line, as EnergyPlus and its
# editors write it.
# -------------------------------------------------------------
# Inputs
#   template_file  : character. The path of the model.
#   model_file     : character. The path of the model to write.
#   capacities     : named numeric [W]. The elements apt_heating,
#                    ret_heating and ret_cooling, as
#                    compute_hvac_capacities() returns them.
#   retail_pattern : character. The regular expression of the
#                    names of the systems of the retail unit.
# -------------------------------------------------------------
# Outputs
#   A named numeric vector [W], with the elements apt_heating,
#   ret_heating and ret_cooling: the capacities of the model
#   written. Where the apartment systems differ, apt_heating is the
#   largest of them. A capacity without limit is NA.
#   The model, in model_file.
# -------------------------------------------------------------
# Code outline
# 1. Read the model and find its ideal loads systems
# 2. Set the capacities
# 3. Read the capacities of the model
# 4. Write the model
# -------------------------------------------------------------
# Usage instructions
# model_capacities <- set_hvac_capacities(
#   template_file  = paths$model_file,
#   model_file     = file.path(paths$sized_model_folder,
#                              "ESP_Bilbao.08250_SWEC.idf"),
#   capacities     = capacities,
#   retail_pattern = parameters$simulation$retail_pattern
# )
# -------------------------------------------------------------
set_hvac_capacities <- function(template_file,
                                model_file,
                                capacities,
                                retail_pattern
                                ) {

  # -------------------------------------------------------------
  # 1. Read the model and find its ideal loads systems
  # set_field replaces the value of one field, and keeps its comma
  # or semicolon and its comment. field_value reads the value of a
  # field. The fields of ZoneHVAC:IdealLoadsAirSystem used here
  # are, counted from its type: 10 Heating Limit, 12 Maximum
  # Sensible Heating Capacity, 13 Cooling Limit, 14 Maximum
  # Cooling Air Flow Rate and 15 Maximum Total Cooling Capacity.
  # -------------------------------------------------------------
  {
    set_field <- function(line, value) {
      sub("^(\\s*)[^,;!]*([,;])", paste0("\\1", value, "\\2"), line)
    }

    field_value <- function(line) {
      suppressWarnings(as.numeric(trimws(sub("[,;].*$", "",
                                             sub("!.*$", "", line)))))
    }

    model_lines <- readLines(template_file, warn = FALSE)

    # find_idf_objects finds every ideal loads system of the model.
    ideal_loads <- find_idf_objects(
      model_lines = model_lines,
      object_type = "ZoneHVAC:IdealLoadsAirSystem"
    )

    retail_starts <- ideal_loads$start[grepl(retail_pattern,
                                             ideal_loads$name,
                                             ignore.case = TRUE)]
    apt_starts    <- setdiff(ideal_loads$start, retail_starts)

    if (length(retail_starts) == 0 || length(apt_starts) == 0) {
      stop(paste("The model", template_file, "has",
                 length(apt_starts), "ideal loads systems of apartments",
                 "and", length(retail_starts), "of the retail unit;",
                 "at least one of each is expected"))
    }

    fields <- c(heating_limit = 10, heating_capacity = 12,
                cooling_limit = 13, cooling_flow = 14,
                cooling_capacity = 15)

    rm(list = c("ideal_loads"))
  }

  # -------------------------------------------------------------
  # 2. Set the capacities
  # The ratio of the cooling air flow to the cooling capacity is
  # read from the retail system of the model, before it changes.
  # -------------------------------------------------------------
  {
    heating_starts <- list(apt_heating = apt_starts,
                           ret_heating = retail_starts)

    for (CONT_001 in names(heating_starts)) {
      {
        if (is.na(capacities[[CONT_001]])) {
          next
        }

        limit_lines    <- heating_starts[[CONT_001]] +
                          fields[["heating_limit"]]
        capacity_lines <- heating_starts[[CONT_001]] +
                          fields[["heating_capacity"]]

        model_lines[limit_lines]    <- set_field(model_lines[limit_lines],
                                                 "LimitCapacity")
        model_lines[capacity_lines] <- set_field(
          model_lines[capacity_lines],
          format(capacities[[CONT_001]], scientific = FALSE)
        )
      }
    }

    if (!is.na(capacities[["ret_cooling"]])) {
      flow_lines     <- retail_starts + fields[["cooling_flow"]]
      capacity_lines <- retail_starts + fields[["cooling_capacity"]]
      limit_lines    <- retail_starts + fields[["cooling_limit"]]
      flow_ratio     <- field_value(model_lines[flow_lines]) /
                        field_value(model_lines[capacity_lines])

      if (any(is.na(flow_ratio)) || any(flow_ratio <= 0)) {
        stop(paste("The retail system of the model", template_file,
                   "does not give a Maximum Cooling Air Flow Rate and",
                   "a Maximum Total Cooling Capacity above 0, which",
                   "the cooling capacity from the degree-days needs"))
      }

      model_lines[limit_lines]    <- set_field(model_lines[limit_lines],
                                               "LimitFlowRateAndCapacity")
      model_lines[flow_lines]     <- set_field(
        model_lines[flow_lines],
        format(capacities[["ret_cooling"]] * flow_ratio,
               scientific = FALSE)
      )
      model_lines[capacity_lines] <- set_field(
        model_lines[capacity_lines],
        format(capacities[["ret_cooling"]], scientific = FALSE)
      )

      rm(list = c("flow_lines", "flow_ratio"))
    }

    rm(list = intersect(c("heating_starts", "limit_lines",
                          "capacity_lines", "CONT_001"), ls()))
  }

  # -------------------------------------------------------------
  # 3. Read the capacities of the model
  # -------------------------------------------------------------
  {
    apt_capacities <- field_value(model_lines[apt_starts +
                                              fields[["heating_capacity"]]])

    model_capacities <- c(
      apt_heating = ifelse(all(is.na(apt_capacities)), NA,
                           max(apt_capacities, na.rm = TRUE)),
      ret_heating = field_value(model_lines[retail_starts[1] +
                                            fields[["heating_capacity"]]]),
      ret_cooling = field_value(model_lines[retail_starts[1] +
                                            fields[["cooling_capacity"]]])
    )

    rm(list = c("apt_capacities", "apt_starts", "retail_starts", "fields"))
  }

  # -------------------------------------------------------------
  # 4. Write the model
  # -------------------------------------------------------------
  {
    dir.create(dirname(model_file),
               recursive    = TRUE,
               showWarnings = FALSE)
    writeLines(model_lines, model_file)

    rm(list = c("model_lines", "set_field", "field_value"))
  }

  return(model_capacities)
}
