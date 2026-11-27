# -------------------------------------------------------------
# Function: build_envelope_variant.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the envelope of one variant for one weather file: the
# layers of the facade, of the ceiling of the top floor (roof) and
# of the floor over the garage, the finish of the facade, the
# window, the air permeabilities and the ventilation of the
# apartments.
# The new-build level takes its values:
# - for the source ESP, from the Spanish levels of the winter zone
#   of the weather file;
# - for a typology of another country, from its levels. Its
#   ventilation is that of the Spanish level of the same epoch.
# A retrofit starts from the level and renews the elements of its
# package: W the window, W+F also the facade, W+F+R also the roof.
# - With a version of the CTE (CTE2006, CTE2013, CTE2019) it takes
#   the Spanish requirements for retrofits of the zone: the window
#   of the requirements, and the insulation that the facade and
#   the roof need to meet their limits.
# - With a refurbishment of TABULA (usual, advanced) it takes the
#   window and the limits of the facade and the roof of the
#   typology.
# - A renewed facade gets the thermal bridges of an external
#   insulation system and its render, and the opaque part takes
#   the permeability of a retrofit. The ventilation does not
#   change.
# Last, the thermal bridges of the facade are added to its layers.
# A version of the CTE applies only to the source ESP, and a
# refurbishment of TABULA only to the other sources; a variant
# that does not apply gives NULL.
# -------------------------------------------------------------
# Inputs
#   variant  : data frame. One row of the table of variants, with
#              the columns variant, level, package and standard.
#   source   : character. ESP or a typology of another country, as
#              resolve_envelope_source() gives it.
#   zone     : character. The winter zone of the CTE (alpha, A to
#              E) for the source ESP; NA otherwise.
#   envelope : list. The envelope tables, with the elements
#              general (list of parameters), materials, layers,
#              windows, levels, retrofit_requirements,
#              country_materials, country_layers, country_levels
#              and country_retrofits (data frames).
# -------------------------------------------------------------
# Outputs
#   NULL when the variant does not apply to the source. Otherwise
#   a list with the elements:
#   - facade, roof, floor: data frames, the layers of each
#     element, as build_layer_set() returns them, thermal bridges
#     included in the facade
#   - facade_finish: character, render_old, etics_render or
#     ventilated
#   - window_u [W/m2K], window_shgc [-]: the window
#   - opaque_permeability, window_permeability [m3/h.m2]: the air
#     permeabilities at 100 Pa
#   - ventilation: character, natural, mechanical_constant or
#     model
#   - ventilation_flow [l/s.m2]: the outdoor air of the
#     apartments per floor area; NA when it is that of the model
# -------------------------------------------------------------
# Code outline
# 1. Check that the variant applies to the source
# 2. Take the values of the level
# 3. Apply the retrofit
# 4. Add the thermal bridges of the facade
# -------------------------------------------------------------
# Usage instructions
# envelope_spec <- build_envelope_variant(
#   variant  = parameters$envelope$variants[3, ],
#   source   = "ESP",
#   zone     = "C",
#   envelope = parameters$envelope
# )
# -------------------------------------------------------------
build_envelope_variant <- function(variant,
                                   source,
                                   zone,
                                   envelope
                                   ) {

  # -------------------------------------------------------------
  # 1. Check that the variant applies to the source
  # The materials of both catalogues are looked up together, as a
  # retrofit of another country adds the insulation of the
  # Spanish catalogue over its ceiling. A material in both has the
  # same values in both.
  # -------------------------------------------------------------
  {
    general  <- envelope$general
    spanish  <- source == "ESP"
    retrofit <- variant$package != "-"

    if (retrofit &&
        (variant$standard %in% c("CTE2006", "CTE2013", "CTE2019")) !=
        spanish) {
      return(NULL)
    }

    shared_columns <- c("material", "conductivity", "density",
                        "specific_heat", "resistance")
    materials      <- unique(rbind(
      envelope$materials[, shared_columns],
      envelope$country_materials[, shared_columns]
    ))

    r_surfaces <- c(facade = general$r_surfaces_facade,
                    roof   = general$r_surfaces_roof,
                    floor  = general$r_surfaces_floor)

    rm(list = c("shared_columns"))
  }

  # -------------------------------------------------------------
  # 2. Take the values of the level
  # -------------------------------------------------------------
  {
    if (spanish) {
      level  <- envelope$levels[envelope$levels$level == variant$level &
                                envelope$levels$zone == zone, ]
      layers <- envelope$layers
      window <- envelope$windows[envelope$windows$window == level$window, ]

      window_u    <- window$u_window
      window_shgc <- window$shgc
    } else {
      level  <- envelope$country_levels[
        envelope$country_levels$source == source &
          envelope$country_levels$level == variant$level, ]
      layers <- envelope$country_layers

      window_u    <- level$window_u
      window_shgc <- level$shgc
    }

    if (nrow(level) != 1) {
      stop(paste0("The envelope tables have no single row for the ",
                  "level ", variant$level, " of the source ", source,
                  ifelse(spanish, paste0(" and the zone ", zone), "")))
    }

    # The ventilation follows the Spanish level of the same epoch,
    # which is the same in every zone.
    ventilation_row <- envelope$levels[envelope$levels$level ==
                                         variant$level, ][1, ]

    # build_layer_set builds the layers of each element with the
    # insulation thickness of the level.
    elements <- list(
      facade = build_layer_set(
        layer_set  = level$facade_set,
        insulation = level$facade_insulation,
        layers     = layers,
        materials  = materials
      ),
      roof   = build_layer_set(
        layer_set  = level$roof_set,
        insulation = level$roof_insulation,
        layers     = layers,
        materials  = materials
      ),
      floor  = build_layer_set(
        layer_set  = level$floor_garage_set,
        insulation = level$floor_garage_insulation,
        layers     = layers,
        materials  = materials
      )
    )

    if (level$facade_finish == "ventilated") {
      r_surfaces[["facade"]] <- general$r_surfaces_facade_ventilated
    }

    facade_bridge       <- level$facade_bridge
    facade_finish       <- level$facade_finish
    opaque_permeability <- level$opaque_permeability
    window_permeability <- level$window_permeability
    ventilation         <- ventilation_row$ventilation
    ventilation_flow    <- suppressWarnings(
      as.numeric(as.character(ventilation_row$ventilation_flow)))

    rm(list = c("layers", "ventilation_row"))
  }

  # -------------------------------------------------------------
  # 3. Apply the retrofit
  # -------------------------------------------------------------
  {
    if (retrofit) {
      if (spanish) {
        requirement <- envelope$retrofit_requirements[
          envelope$retrofit_requirements$version == variant$standard &
            envelope$retrofit_requirements$zone == zone, ]
        new_window  <- envelope$windows[envelope$windows$window ==
                                          requirement$window, ]
        facade_u_max        <- requirement$facade_u_max
        roof_u_max          <- requirement$roof_u_max
        window_u            <- new_window$u_window
        window_shgc         <- new_window$shgc
        window_permeability <- requirement$window_permeability
        rm(list = c("new_window"))
      } else {
        requirement <- envelope$country_retrofits[
          envelope$country_retrofits$source == source &
            envelope$country_retrofits$start_level == variant$level &
            envelope$country_retrofits$refurbishment ==
              variant$standard, ]
        facade_u_max        <- requirement$wall_u_max
        roof_u_max          <- requirement$roof_u_max
        window_u            <- requirement$window_u
        window_shgc         <- requirement$shgc
        window_permeability <- requirement$window_permeability
      }

      if (nrow(requirement) != 1) {
        stop(paste("The envelope tables have no single retrofit",
                   variant$standard, "for the level", variant$level,
                   "of the source", source))
      }

      renewed <- strsplit(variant$package, "+", fixed = TRUE)[[1]]

      if ("F" %in% renewed) {
        # add_layer_insulation adds the insulation outside the
        # facade, under a render, until it meets its limit.
        facade_retrofit <- add_layer_insulation(
          layers           = elements$facade,
          element          = "facade",
          u_max            = facade_u_max,
          r_surfaces       = r_surfaces[["facade"]],
          insulation       = materials[materials$material ==
                                         general$retrofit_facade_insulation, ],
          render           = materials[materials$material ==
                                         general$retrofit_facade_render, ],
          render_thickness = general$retrofit_facade_render_thickness
        )

        elements$facade     <- facade_retrofit$layers
        opaque_permeability <- general$retrofit_opaque_permeability

        if (facade_retrofit$added > 0) {
          facade_bridge <- general$bridge_etics
          facade_finish <- general$retrofit_facade_finish
        }

        rm(list = c("facade_retrofit"))
      }

      if ("R" %in% renewed) {
        # add_layer_insulation adds the insulation over the slab of
        # the ceiling of the top floor until it meets its limit.
        elements$roof <- add_layer_insulation(
          layers           = elements$roof,
          element          = "roof",
          u_max            = roof_u_max,
          r_surfaces       = r_surfaces[["roof"]],
          insulation       = materials[materials$material ==
                                         general$retrofit_roof_insulation, ],
          render           = NULL,
          render_thickness = 0
        )$layers
      }

      rm(list = c("requirement", "renewed", "facade_u_max",
                  "roof_u_max"))
    }
  }

  # -------------------------------------------------------------
  # 4. Add the thermal bridges of the facade
  # apply_thermal_bridge raises the conductivity of the layer of
  # largest resistance of the facade by the increase of the level
  # or of the retrofit.
  # -------------------------------------------------------------
  {
    elements$facade <- apply_thermal_bridge(
      layers     = elements$facade,
      bridge     = facade_bridge,
      r_surfaces = r_surfaces[["facade"]]
    )

    rm(list = c("materials", "general", "level", "r_surfaces",
                "spanish", "retrofit"))
  }

  return(list(facade              = elements$facade,
              roof                = elements$roof,
              floor               = elements$floor,
              facade_finish       = facade_finish,
              window_u            = window_u,
              window_shgc         = window_shgc,
              opaque_permeability = opaque_permeability,
              window_permeability = window_permeability,
              ventilation         = ventilation,
              ventilation_flow    = ventilation_flow))
}
