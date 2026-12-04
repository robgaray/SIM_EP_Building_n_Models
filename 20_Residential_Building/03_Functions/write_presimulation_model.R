# -------------------------------------------------------------
# Function: write_presimulation_model.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes the model of the pre-simulation of one run: a copy of the
# model of the run whose ideal loads systems
# (ZoneHVAC:IdealLoadsAirSystem) sized by the pre-simulation have
# no capacity limit, and that asks EnergyPlus only for the outputs
# that the sizing needs, so that it runs fast and writes little.
# - The systems whose name matches retail_pattern, without regard
#   to case, are those of the retail unit; the others are those of
#   the apartment zones. For each system given:
#   - apt_heating: the Heating Limit of every apartment system
#     becomes NoLimit
#   - ret_heating: the same, for the retail system
#   - ret_cooling: the Cooling Limit of the retail system becomes
#     NoLimit
#   The other systems keep the limits of the model of the run.
# - Every output object of the model (output variables, meters,
#   tables, the dictionary of variables and the SQLite file) is
#   removed, and one Output:Variable is added per variable given,
#   for every key, at the frequency given.
# The model is expected to give one field per line, as EnergyPlus
# and its editors write it.
# -------------------------------------------------------------
# Inputs
#   template_file  : character. The path of the model of the run.
#   model_file     : character. The path of the model to write.
#   systems        : character. The systems without limit, among
#                    apt_heating, ret_heating and ret_cooling.
#   retail_pattern : character. The regular expression of the
#                    names of the systems of the retail unit.
#   variables      : character. The names of the output variables
#                    of EnergyPlus that the pre-simulation writes.
#   frequency      : character. The reporting frequency of those
#                    variables (for example Hourly).
# -------------------------------------------------------------
# Outputs
#   The model of the pre-simulation, in model_file. The function
#   returns model_file, invisibly.
# -------------------------------------------------------------
# Code outline
# 1. Read the model and find its ideal loads systems
# 2. Remove the limits of the systems
# 3. Replace the outputs
# 4. Write the model
# -------------------------------------------------------------
# Usage instructions
# write_presimulation_model(
#   template_file  = simulation_runs$model_file[1],
#   model_file     = file.path(paths$presimulation_folder,
#                              "ESP_Bilbao.08250_SWEC.idf"),
#   systems        = c("apt_heating", "ret_heating", "ret_cooling"),
#   retail_pattern = parameters$simulation$retail_pattern,
#   variables      = c(
#     parameters$hvac_sizing$presimulation_heating_variable,
#     parameters$hvac_sizing$presimulation_cooling_variable),
#   frequency      = parameters$hvac_sizing$presimulation_frequency
# )
# -------------------------------------------------------------
write_presimulation_model <- function(template_file,
                                      model_file,
                                      systems,
                                      retail_pattern,
                                      variables,
                                      frequency
                                      ) {

  # -------------------------------------------------------------
  # 1. Read the model and find its ideal loads systems
  # set_field replaces the value of one field, and keeps its comma
  # or semicolon and its comment. The fields of
  # ZoneHVAC:IdealLoadsAirSystem used here are, counted from its
  # type: 10 Heating Limit and 13 Cooling Limit.
  # -------------------------------------------------------------
  {
    set_field <- function(line, value) {
      sub("^(\\s*)[^,;!]*([,;])", paste0("\\1", value, "\\2"), line)
    }

    model_lines <- readLines(template_file, warn = FALSE)

    # find_idf_objects finds every ideal loads system of the model.
    ideal_loads <- find_idf_objects(
      model_lines = model_lines,
      object_type = "ZoneHVAC:IdealLoadsAirSystem"
    )

    is_retail     <- grepl(retail_pattern,
                           ideal_loads$name,
                           ignore.case = TRUE)
    system_starts <- list(apt_heating = ideal_loads$start[!is_retail],
                          ret_heating = ideal_loads$start[is_retail],
                          ret_cooling = ideal_loads$start[is_retail])
    limit_fields  <- c(apt_heating = 10,
                       ret_heating = 10,
                       ret_cooling = 13)

    if (sum(is_retail) == 0 || sum(!is_retail) == 0) {
      stop(paste("The model", template_file, "has",
                 sum(!is_retail), "ideal loads systems of apartments",
                 "and", sum(is_retail), "of the retail unit;",
                 "at least one of each is expected"))
    }

    rm(list = c("ideal_loads", "is_retail"))
  }

  # -------------------------------------------------------------
  # 2. Remove the limits of the systems
  # With NoLimit, EnergyPlus ignores the capacities and air flows
  # that the model gives.
  # -------------------------------------------------------------
  {
    for (CONT_001 in systems) {
      {
        limit_lines <- system_starts[[CONT_001]] + limit_fields[[CONT_001]]

        model_lines[limit_lines] <- set_field(model_lines[limit_lines],
                                              "NoLimit")
      }
    }

    rm(list = intersect(c("system_starts", "limit_fields", "limit_lines",
                          "CONT_001"), ls()))
  }

  # -------------------------------------------------------------
  # 3. Replace the outputs
  # The lines of every output object are dropped, and the output
  # variables of the pre-simulation are added at the end.
  # -------------------------------------------------------------
  {
    output_types <- c("Output:Variable",
                      "Output:Meter",
                      "Output:Meter:MeterFileOnly",
                      "Output:Meter:Cumulative",
                      "Output:Meter:Cumulative:MeterFileOnly",
                      "Output:Table:SummaryReports",
                      "Output:Table:Monthly",
                      "Output:Table:TimeBins",
                      "Output:VariableDictionary",
                      "Output:SQLite")
    drop_lines   <- integer(0)

    for (CONT_002 in output_types) {
      {
        # find_idf_objects finds every object of this output type.
        output_objects <- find_idf_objects(
          model_lines = model_lines,
          object_type = CONT_002
        )

        for (CONT_003 in seq_len(nrow(output_objects))) {
          {
            drop_lines <- c(drop_lines,
                            seq(output_objects$start[CONT_003],
                                output_objects$end[CONT_003]))
          }
        }
      }
    }

    if (length(drop_lines) > 0) {
      model_lines <- model_lines[-drop_lines]
    }

    for (CONT_004 in seq_along(variables)) {
      {
        model_lines <- c(model_lines,
                         "",
                         "  Output:Variable,",
                         "    *,",
                         paste0("    ", variables[CONT_004], ","),
                         paste0("    ", frequency, ";"))
      }
    }

    rm(list = intersect(c("output_types", "drop_lines", "output_objects",
                          "CONT_002", "CONT_003", "CONT_004"), ls()))
  }

  # -------------------------------------------------------------
  # 4. Write the model
  # -------------------------------------------------------------
  {
    dir.create(dirname(model_file),
               recursive    = TRUE,
               showWarnings = FALSE)
    writeLines(model_lines, model_file)

    rm(list = c("model_lines", "set_field"))
  }

  return(invisible(model_file))
}
