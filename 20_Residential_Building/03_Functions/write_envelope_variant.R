# -------------------------------------------------------------
# Function: write_envelope_variant.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes the envelope of one variant into the lines of an
# EnergyPlus model (.idf):
# - Constructions: the facade, the ceiling of the top floor and the
#   floor over the garage, and their reversed constructions, take
#   the layers of the variant, each layer as a material of its own,
#   named after its construction and its position. The floor
#   between the retail unit and the apartments, the roof over the
#   attic and the inner walls and floors keep those of the model.
# - Facade finish: the outer layer of the facade takes the solar
#   absorptance and the roughness of the finish. A ventilated
#   facade keeps the fixed exterior convection coefficients of the
#   model; any other finish has them removed, so that EnergyPlus
#   computes the convection with the wind.
# - Windows: the glazing of the model takes the transmittance and
#   the solar heat gain coefficient of the window of the variant.
# - Infiltration: each zone with a facade gets a constant flow
#   computed with the method of annex H of the DB-HE from the
#   areas of its facade and its windows:
#     flow [m3/h] = coefficient * (Co * Ao + Ch * Ah) / divisor
#   with Co and Ch the permeabilities of the opaque part and of the
#   windows at 100 Pa, and Ao and Ah their areas.
# - Ventilation: with natural or mechanical constant ventilation,
#   the outdoor air of the apartments becomes a constant flow per
#   floor area, without the part per person. With the ventilation
#   of the model it does not change. The retail unit keeps its
#   ventilation.
# The model is expected to give one field per line, as EnergyPlus
# and its editors write it.
# -------------------------------------------------------------
# Inputs
#   model_lines : character. The lines of the model.
#   spec        : list. The envelope of the variant, as
#                 build_envelope_variant() returns it.
#   general     : list. The general parameters of the envelope
#                 (15_Envelope_general.csv): the names of the
#                 constructions, the glazing and the outdoor air of
#                 the model, the surface properties of the finishes
#                 and of the layers, and the coefficients of the
#                 infiltration.
# -------------------------------------------------------------
# Outputs
#   A character vector: the lines of the model with the envelope
#   of the variant. The new materials and constructions are at its
#   end.
# -------------------------------------------------------------
# Code outline
# 1. Measure the model
# 2. Set the windows, the infiltration and the ventilation
# 3. Remove the constructions replaced and the convection
#    coefficients of a facade that is not ventilated
# 4. Write the new materials and constructions
# -------------------------------------------------------------
# Usage instructions
# model_lines <- write_envelope_variant(
#   model_lines = readLines(paths$model_file),
#   spec        = envelope_spec,
#   general     = parameters$envelope$general
# )
# -------------------------------------------------------------
write_envelope_variant <- function(model_lines,
                                   spec,
                                   general
                                   ) {

  # -------------------------------------------------------------
  # 1. Measure the model
  # set_field replaces the value of one field, and keeps its comma
  # or semicolon and its comment. compute_zone_geometry gives the
  # areas of the facades and of the windows of each zone.
  # -------------------------------------------------------------
  {
    set_field <- function(line, value) {
      sub("^(\\s*)[^,;!]*([,;])", paste0("\\1", value, "\\2"), line)
    }

    number_text <- function(x) {
      format(signif(x, 6), scientific = FALSE, trim = TRUE)
    }

    geometry <- compute_zone_geometry(
      model_lines = model_lines
    )

    facade_rows <- toupper(geometry$surfaces$construction) ==
                   toupper(general$facade_construction) &
                   toupper(geometry$surfaces$boundary) == "OUTDOORS"
    facade_surfaces <- geometry$surfaces[facade_rows, ]
  }

  # -------------------------------------------------------------
  # 2. Set the windows, the infiltration and the ventilation
  # The fields used are, from the type of each object:
  # - WindowMaterial:SimpleGlazingSystem: 2 U-factor and 3 solar
  #   heat gain coefficient
  # - ZoneInfiltration:DesignFlowRate: 2 zone, 4 calculation
  #   method, 5 design flow rate and 8 air changes per hour
  # - DesignSpecification:OutdoorAir: 3 flow per person and 4 flow
  #   per floor area
  # -------------------------------------------------------------
  {
    # find_idf_objects finds the glazing of the model.
    glazing <- find_idf_objects(
      model_lines = model_lines,
      object_type = "WindowMaterial:SimpleGlazingSystem"
    )
    glazing <- glazing[toupper(glazing$name) ==
                       toupper(general$window_glazing), ]

    if (nrow(glazing) != 1) {
      stop(paste("The model has no single glazing",
                 general$window_glazing))
    }

    model_lines[glazing$start + 2] <- set_field(
      model_lines[glazing$start + 2], number_text(spec$window_u))
    model_lines[glazing$start + 3] <- set_field(
      model_lines[glazing$start + 3], number_text(spec$window_shgc))

    # read_idf_fields reads the zone of each infiltration object.
    infiltration <- read_idf_fields(
      model_lines = model_lines,
      object_type = "ZoneInfiltration:DesignFlowRate"
    )

    for (CONT_001 in seq_len(nrow(infiltration$objects))) {
      {
        zone_rows <- toupper(facade_surfaces$zone) ==
                     toupper(infiltration$fields[[CONT_001]][2])

        if (!any(zone_rows)) {
          next
        }

        flow <- general$n50_formula_coefficient *
                (spec$opaque_permeability *
                   sum(facade_surfaces$opaque_area[zone_rows]) +
                 spec$window_permeability *
                   sum(facade_surfaces$window_area[zone_rows])) /
                general$n50_to_infiltration_divisor / 3600

        start <- infiltration$objects$start[CONT_001]
        model_lines[start + 4] <- set_field(model_lines[start + 4],
                                            "Flow/Zone")
        model_lines[start + 5] <- set_field(model_lines[start + 5],
                                            number_text(flow))
        model_lines[start + 8] <- set_field(model_lines[start + 8], "")
      }
    }

    if (spec$ventilation != "model") {
      # find_idf_objects finds the outdoor air of the apartments.
      outdoor_air <- find_idf_objects(
        model_lines = model_lines,
        object_type = "DesignSpecification:OutdoorAir"
      )
      outdoor_air <- outdoor_air[toupper(outdoor_air$name) ==
                                 toupper(general$apartment_outdoor_air), ]

      if (nrow(outdoor_air) != 1) {
        stop(paste("The model has no single outdoor air",
                   general$apartment_outdoor_air))
      }

      model_lines[outdoor_air$start + 3] <- set_field(
        model_lines[outdoor_air$start + 3], "0")
      model_lines[outdoor_air$start + 4] <- set_field(
        model_lines[outdoor_air$start + 4],
        number_text(spec$ventilation_flow / 1000))

      rm(list = c("outdoor_air"))
    }

    rm(list = intersect(c("glazing", "infiltration", "CONT_001",
                          "zone_rows", "flow", "start"), ls()))
  }

  # -------------------------------------------------------------
  # 3. Remove the constructions replaced and the convection
  #    coefficients of a facade that is not ventilated
  # -------------------------------------------------------------
  {
    construction_names <- c(
      facade         = general$facade_construction,
      roof           = general$roof_construction,
      roof_reversed  = general$roof_construction_reversed,
      floor          = general$floor_construction,
      floor_reversed = general$floor_construction_reversed
    )

    # find_idf_objects finds the constructions of the model.
    constructions <- find_idf_objects(
      model_lines = model_lines,
      object_type = "Construction"
    )
    removed <- constructions[toupper(constructions$name) %in%
                             toupper(construction_names), ]

    if (nrow(removed) != length(construction_names)) {
      stop(paste("The model does not have every construction of the",
                 "envelope:", paste(construction_names, collapse = ", ")))
    }

    if (spec$facade_finish != "ventilated") {
      # find_idf_objects finds the fixed convection coefficients.
      coefficients <- find_idf_objects(
        model_lines = model_lines,
        object_type = "SurfaceProperty:ConvectionCoefficients"
      )
      removed <- rbind(removed,
                       coefficients[toupper(coefficients$name) %in%
                                    toupper(facade_surfaces$name), ])
      rm(list = c("coefficients"))
    }

    keep <- rep(TRUE, length(model_lines))

    for (CONT_002 in seq_len(nrow(removed))) {
      {
        keep[removed$start[CONT_002]:removed$end[CONT_002]] <- FALSE
      }
    }

    model_lines <- model_lines[keep]

    rm(list = c("constructions", "removed", "keep", "CONT_002",
                "geometry", "facade_rows", "facade_surfaces"))
  }

  # -------------------------------------------------------------
  # 4. Write the new materials and constructions
  # The outer layer of the facade takes the surface of its finish;
  # every other layer, the surface properties of the layers.
  # -------------------------------------------------------------
  {
    new_lines <- c("", "! Envelope of the variant")

    for (CONT_003 in c("facade", "roof", "floor")) {
      {
        layers         <- spec[[CONT_003]]
        material_names <- paste0(construction_names[[CONT_003]], "_L",
                                 seq_len(nrow(layers)))
        roughness      <- rep(general$layer_roughness, nrow(layers))
        solar          <- rep(general$layer_solar_absorptance, nrow(layers))

        if (CONT_003 == "facade") {
          roughness[1] <- general[[paste0(spec$facade_finish,
                                          "_roughness")]]
          solar[1]     <- general[[paste0(spec$facade_finish,
                                          "_solar_absorptance")]]
        }

        for (CONT_004 in seq_len(nrow(layers))) {
          {
            if (is.na(layers$conductivity[CONT_004])) {
              new_lines <- c(
                new_lines, "",
                "  Material:AirGap,",
                paste0("    ", material_names[CONT_004], ","),
                paste0("    ", number_text(layers$resistance[CONT_004]),
                       ";")
              )
            } else {
              new_lines <- c(
                new_lines, "",
                "  Material,",
                paste0("    ", material_names[CONT_004], ","),
                paste0("    ", roughness[CONT_004], ","),
                paste0("    ", number_text(layers$thickness[CONT_004]),
                       ","),
                paste0("    ",
                       number_text(layers$conductivity[CONT_004]), ","),
                paste0("    ", number_text(layers$density[CONT_004]),
                       ","),
                paste0("    ",
                       number_text(layers$specific_heat[CONT_004]), ","),
                paste0("    ",
                       number_text(general$layer_thermal_absorptance),
                       ","),
                paste0("    ", number_text(solar[CONT_004]), ","),
                paste0("    ", number_text(solar[CONT_004]), ";")
              )
            }
          }
        }

        construction_layers <- list(material_names)
        construction_keys   <- CONT_003

        if (CONT_003 != "facade") {
          construction_layers <- c(construction_layers,
                                   list(rev(material_names)))
          construction_keys   <- c(construction_keys,
                                   paste0(CONT_003, "_reversed"))
        }

        for (CONT_005 in seq_along(construction_keys)) {
          {
            layer_names <- construction_layers[[CONT_005]]
            new_lines   <- c(
              new_lines, "",
              "  Construction,",
              paste0("    ", construction_names[[construction_keys[CONT_005]]],
                     ","),
              paste0("    ", layer_names,
                     ifelse(seq_along(layer_names) == length(layer_names),
                            ";", ","))
            )
          }
        }
      }
    }

    model_lines <- c(model_lines, new_lines, "")

    rm(list = intersect(c("new_lines", "CONT_003", "CONT_004",
                          "CONT_005", "layers", "material_names",
                          "roughness", "solar", "construction_layers",
                          "construction_keys", "layer_names",
                          "construction_names", "set_field",
                          "number_text"), ls()))
  }

  return(model_lines)
}
