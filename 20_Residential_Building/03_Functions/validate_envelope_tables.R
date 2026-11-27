# -------------------------------------------------------------
# Function: validate_envelope_tables.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks that the envelope tables agree with each other, once the
# type and the range of each value have been checked, and stops the
# execution with a message that lists every failure:
# - Each name that refers to another table is in it: the layer
#   sets of the levels (of the right element), the materials of the
#   layers, the windows, the typologies of the countries and of the
#   weather selection, and the materials of the retrofits.
# - The keys are not repeated: variants, levels by zone, levels by
#   typology, retrofits, layers by set and position, materials.
# - Each layer set has at most one adjustable layer.
# - A material that is in both catalogues has the same values.
# - The ventilation of each Spanish level is the same in every
#   zone, and it has a flow unless it is that of the model.
# - Each window of the Spanish retrofits meets its limit.
# - A variant is either the model (level, package and standard -),
#   a new-build level (package and standard -) or a retrofit of a
#   level before the CTE (package and standard given).
# -------------------------------------------------------------
# Inputs
#   envelope          : list. The envelope tables, with the
#                       elements general (list), variants,
#                       materials, layers, windows, levels,
#                       retrofit_requirements, countries,
#                       country_materials, country_constructions,
#                       country_layers, country_levels and
#                       country_retrofits (data frames).
#   weather_selection : data frame. The weather selection, with
#                       the column envelope_source.
# -------------------------------------------------------------
# Outputs
#   None. The execution stops if a check fails.
# -------------------------------------------------------------
# Code outline
# 1. Repeated keys
# 2. Variants
# 3. Layer sets and materials
# 4. Levels, windows and ventilation
# 5. Typologies and retrofits
# 6. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_envelope_tables(
#   envelope          = parameters$envelope,
#   weather_selection = parameters$weather_selection
# )
# -------------------------------------------------------------
validate_envelope_tables <- function(envelope,
                                     weather_selection
                                     ) {

  # -------------------------------------------------------------
  # 1. Repeated keys
  # repeated lists the keys of a table that appear more than once.
  # -------------------------------------------------------------
  {
    repeated <- function(table_name, key_columns) {
      keys <- do.call(paste, c(envelope[[table_name]][key_columns],
                               sep = " / "))
      sprintf("%s: %s is repeated", table_name,
              unique(keys[duplicated(keys)]))
    }

    failures <- c(
      repeated("variants", "variant"),
      repeated("materials", "material"),
      repeated("country_materials", "material"),
      repeated("layers", c("layer_set", "position")),
      repeated("country_layers", c("layer_set", "position")),
      repeated("windows", "window"),
      repeated("levels", c("level", "zone")),
      repeated("retrofit_requirements", c("version", "zone")),
      repeated("countries", "country"),
      repeated("country_constructions", "layer_set"),
      repeated("country_levels", c("source", "level")),
      repeated("country_retrofits", c("source", "start_level",
                                      "refurbishment"))
    )

    rm(list = c("repeated"))
  }

  # -------------------------------------------------------------
  # 2. Variants
  # -------------------------------------------------------------
  {
    variants <- envelope$variants
    model    <- variants$level == "-"
    newbuild <- !model & variants$package == "-"
    pre_cte  <- unique(envelope$country_retrofits$start_level)

    failures <- c(
      failures,
      sprintf("variant %s: the model has package and standard -",
              variants$variant[model & (variants$package != "-" |
                                        variants$standard != "-")]),
      sprintf("variant %s: a new-build level has standard -",
              variants$variant[newbuild & variants$standard != "-"]),
      sprintf(paste("variant %s: a retrofit starts from a level before",
                    "the CTE and has a standard"),
              variants$variant[!model & !newbuild &
                               (!variants$level %in% pre_cte |
                                variants$standard == "-")])
    )

    rm(list = c("variants", "model", "newbuild", "pre_cte"))
  }

  # -------------------------------------------------------------
  # 3. Layer sets and materials
  # -------------------------------------------------------------
  {
    material_columns <- c("material", "conductivity", "density",
                          "specific_heat", "resistance")
    shared <- merge(envelope$materials[, material_columns],
                    envelope$country_materials[, material_columns],
                    by = "material")
    differs <- vapply(material_columns[-1],
                      function(column) {
                        as.character(shared[[paste0(column, ".x")]]) !=
                          as.character(shared[[paste0(column, ".y")]])
                      },
                      logical(nrow(shared)))
    failures <- c(failures,
                  sprintf("material %s has other values in the other catalogue",
                          shared$material[rowSums(matrix(differs,
                                                         nrow = nrow(shared))) > 0]))

    for (CONT_001 in c("", "country_")) {
      {
        layers    <- envelope[[paste0(CONT_001, "layers")]]
        materials <- envelope[[paste0(CONT_001, "materials")]]

        failures <- c(
          failures,
          sprintf("%slayers: material %s is not in its catalogue",
                  CONT_001,
                  unique(layers$material[!layers$material %in%
                                         materials$material])),
          sprintf("%slayers: set %s has more than one adjustable layer",
                  CONT_001,
                  names(which(tapply(layers$adjustable, layers$layer_set,
                                     sum) > 1)))
        )
      }
    }

    all_materials <- c(envelope$materials$material,
                       envelope$country_materials$material)
    retrofit_materials <- unlist(envelope$general[
      c("retrofit_facade_insulation", "retrofit_facade_render",
        "retrofit_roof_insulation")])
    failures <- c(failures,
                  sprintf("general: material %s is not in a catalogue",
                          retrofit_materials[!retrofit_materials %in%
                                             all_materials]))

    failures <- c(
      failures,
      sprintf("country_layers: set %s is not in the constructions",
              unique(setdiff(envelope$country_layers$layer_set,
                             envelope$country_constructions$layer_set))),
      sprintf("country_constructions: set %s has no layers",
              setdiff(envelope$country_constructions$layer_set,
                      envelope$country_layers$layer_set))
    )

    rm(list = c("material_columns", "shared", "differs", "CONT_001",
                "layers", "materials", "all_materials",
                "retrofit_materials"))
  }

  # -------------------------------------------------------------
  # 4. Levels, windows and ventilation
  # missing_sets lists the sets of a column of a table of levels
  # that are not sets of that element in its table of layers.
  # -------------------------------------------------------------
  {
    missing_sets <- function(levels, layers, column, element) {
      element_sets <- unique(layers$layer_set[layers$element == element])
      sprintf("%s %s is not a %s set of its table of layers", column,
              unique(levels[[column]][!levels[[column]] %in%
                                      element_sets]),
              element)
    }

    for (CONT_002 in c("", "country_")) {
      {
        levels <- envelope[[paste0(CONT_002, "levels")]]
        layers <- envelope[[paste0(CONT_002, "layers")]]

        failures <- c(failures,
                      missing_sets(levels, layers, "facade_set", "facade"),
                      missing_sets(levels, layers, "roof_set", "roof"),
                      missing_sets(levels, layers, "floor_garage_set",
                                   "floor"))
      }
    }

    windows <- envelope$windows
    failures <- c(
      failures,
      sprintf("levels: window %s is not in the catalogue",
              unique(setdiff(envelope$levels$window, windows$window))),
      sprintf("retrofit_requirements: window %s is not in the catalogue",
              unique(setdiff(envelope$retrofit_requirements$window,
                             windows$window)))
    )

    requirement_u <- windows$u_window[match(
      envelope$retrofit_requirements$window, windows$window)]
    failures <- c(
      failures,
      sprintf("retrofit_requirements: window of %s %s exceeds its limit",
              envelope$retrofit_requirements$version,
              envelope$retrofit_requirements$zone)[
        !is.na(requirement_u) &
          requirement_u > envelope$retrofit_requirements$window_u_max]
    )

    ventilation <- unique(envelope$levels[, c("level", "ventilation",
                                              "ventilation_flow")])
    failures <- c(
      failures,
      sprintf("levels: the ventilation of %s differs between zones",
              unique(ventilation$level[duplicated(ventilation$level)])),
      sprintf("levels: the ventilation of %s has no flow",
              ventilation$level[ventilation$ventilation != "model" &
                                ventilation$ventilation_flow == "-"]),
      sprintf("country_levels: level %s has no Spanish level",
              unique(setdiff(envelope$country_levels$level,
                             envelope$levels$level)))
    )

    rm(list = c("missing_sets", "CONT_002", "levels", "layers",
                "windows", "requirement_u", "ventilation"))
  }

  # -------------------------------------------------------------
  # 5. Typologies and retrofits
  # -------------------------------------------------------------
  {
    sources <- c("ESP", unique(envelope$country_levels$source))
    failures <- c(
      failures,
      sprintf("countries: source %s has no levels",
              unique(setdiff(envelope$countries$source, sources))),
      sprintf("weather selection: envelope_source %s has no levels",
              unique(setdiff(weather_selection$envelope_source,
                             c("-", sources)))),
      sprintf("country_retrofits: source %s has no levels",
              unique(setdiff(envelope$country_retrofits$source, sources)))
    )

    rm(list = c("sources"))
  }

  # -------------------------------------------------------------
  # 6. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the envelope tables failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(invisible(NULL))
}
