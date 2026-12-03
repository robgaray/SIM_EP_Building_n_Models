# -------------------------------------------------------------
# Function: compute_heat_loss_coefficients.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes the heat loss coefficient H of an apartment zone and of
# the retail unit of an EnergyPlus model (.idf), from the model
# itself, so that the capacities of the heating and cooling
# systems can follow the envelope of each variant. H is the heat
# that a zone loses to the outdoor air per kelvin of difference:
# - Facade: the opaque area of each wall to the outdoor air times
#   its transmittance, computed from the layers of its
#   construction and the sum of the surface resistances of a
#   facade, or of a ventilated facade when the wall has a fixed
#   exterior convection coefficient.
# - Windows: their area times the transmittance of their glazing.
# - Infiltration: the flow of the infiltration objects of the zone
#   (air changes per hour, flow per zone or flow per floor area),
#   times the heat capacity of the air.
# - Ventilation, in the apartments only: the outdoor air of their
#   ideal loads systems with every occupant present (flow per
#   person times the people of the zone, plus the flow per floor
#   area and the air changes per hour), times the heat capacity of
#   the air.
# The zones whose name matches retail_pattern are the retail unit;
# the others with a wall to the outdoor air are apartment zones.
# The H of the apartments is the mean of their zones, which are
# all alike. The H of the retail unit does not count its
# ventilation, which no variant changes, nor the floor over the
# unheated garage.
# -------------------------------------------------------------
# Inputs
#   model_lines       : character. The lines of the model.
#   general           : list. The general parameters of the
#                       envelope (15_Envelope_general.csv), with
#                       r_surfaces_facade,
#                       r_surfaces_facade_ventilated [m2K/W] and
#                       apartment_outdoor_air.
#   retail_pattern    : character. The regular expression of the
#                       names of the zones of the retail unit.
#   air_heat_capacity : numeric [J/m3K]. The heat capacity of a
#                       cubic metre of air.
# -------------------------------------------------------------
# Outputs
#   A named numeric vector [W/K], with the elements:
#   - H_apt, H_ret: the heat loss coefficient of an apartment zone
#     and of the retail unit
#   - apt_facade, apt_window, apt_infiltration, apt_ventilation:
#     the parts of H_apt
#   - ret_facade, ret_window, ret_infiltration: the parts of H_ret
# -------------------------------------------------------------
# Code outline
# 1. Measure the model and read its materials
# 2. Transmittance of the constructions and of the glazings
# 3. Heat loss of each zone with a facade
# 4. Heat loss of an apartment zone and of the retail unit
# -------------------------------------------------------------
# Usage instructions
# heat_loss <- compute_heat_loss_coefficients(
#   model_lines       = model_lines,
#   general           = parameters$envelope$general,
#   retail_pattern    = parameters$simulation$retail_pattern,
#   air_heat_capacity = parameters$hvac_sizing$air_heat_capacity
# )
# -------------------------------------------------------------
compute_heat_loss_coefficients <- function(model_lines,
                                           general,
                                           retail_pattern,
                                           air_heat_capacity
                                           ) {

  # -------------------------------------------------------------
  # 1. Measure the model and read its materials
  # The resistance of a material is its thickness over its
  # conductivity (Material: fields 3 and 4), or the one it gives
  # (Material:NoMass: field 3; Material:AirGap: field 2).
  # -------------------------------------------------------------
  {
    to_number <- function(x) {
      suppressWarnings(as.numeric(x))
    }

    read_objects <- function(object_type) {
      read_idf_fields(
        model_lines = model_lines,
        object_type = object_type
      )$fields
    }

    # compute_zone_geometry gives the areas of the surfaces and of
    # the windows, and the floor area and volume of each zone.
    geometry <- compute_zone_geometry(
      model_lines = model_lines
    )

    material_resistance <- c(
      vapply(read_objects("Material"),
             function(fields) to_number(fields[3]) / to_number(fields[4]),
             numeric(1)),
      vapply(read_objects("Material:NoMass"),
             function(fields) to_number(fields[3]),
             numeric(1)),
      vapply(read_objects("Material:AirGap"),
             function(fields) to_number(fields[2]),
             numeric(1))
    )
    names(material_resistance) <- toupper(c(
      vapply(read_objects("Material"), `[`, "", 1),
      vapply(read_objects("Material:NoMass"), `[`, "", 1),
      vapply(read_objects("Material:AirGap"), `[`, "", 1)
    ))

    glazing_objects <- read_objects("WindowMaterial:SimpleGlazingSystem")
    glazing_u       <- vapply(glazing_objects,
                              function(fields) to_number(fields[2]),
                              numeric(1))
    names(glazing_u) <- toupper(vapply(glazing_objects, `[`, "", 1))

    rm(list = c("glazing_objects"))
  }

  # -------------------------------------------------------------
  # 2. Transmittance of the constructions and of the glazings
  # The resistance of a construction is the sum of those of its
  # layers. A window construction takes the transmittance of its
  # glazing.
  # -------------------------------------------------------------
  {
    construction_objects <- read_objects("Construction")
    construction_names   <- toupper(vapply(construction_objects, `[`, "",
                                           1))

    construction_resistance <- vapply(
      construction_objects,
      function(fields) sum(material_resistance[toupper(fields[-1])]),
      numeric(1)
    )
    names(construction_resistance) <- construction_names

    window_u <- vapply(
      construction_objects,
      function(fields) {
        glazing <- intersect(toupper(fields[-1]), names(glazing_u))
        ifelse(length(glazing) > 0, glazing_u[[glazing[1]]], NA_real_)
      },
      numeric(1)
    )
    names(window_u) <- construction_names

    fixed_surfaces <- toupper(vapply(
      read_objects("SurfaceProperty:ConvectionCoefficients"), `[`, "", 1))

    rm(list = c("construction_objects", "construction_names",
                "material_resistance", "glazing_u"))
  }

  # -------------------------------------------------------------
  # 3. Heat loss of each zone with a facade
  # The fields used are, from the name of each object:
  # - ZoneInfiltration:DesignFlowRate: 2 zone, 4 method, 5 flow, 6
  #   flow per floor area and 8 air changes per hour
  # - People: 2 zone, 4 method and 5 number of people
  # - DesignSpecification:OutdoorAir: 3 flow per person, 4 flow
  #   per floor area and 6 air changes per hour
  # -------------------------------------------------------------
  {
    surfaces <- geometry$surfaces
    walls    <- surfaces[toupper(surfaces$boundary) == "OUTDOORS" &
                         toupper(surfaces$type) == "WALL", ]

    walls$r_surfaces <- ifelse(toupper(walls$name) %in% fixed_surfaces,
                               general$r_surfaces_facade_ventilated,
                               general$r_surfaces_facade)
    walls$h_facade   <- walls$opaque_area /
                        (construction_resistance[toupper(walls$construction)] +
                         walls$r_surfaces)

    windows          <- geometry$windows
    windows$zone     <- surfaces$zone[match(toupper(windows$host),
                                            toupper(surfaces$name))]
    windows$h_window <- windows$area * window_u[toupper(windows$construction)]

    infiltration <- read_objects("ZoneInfiltration:DesignFlowRate")
    people       <- read_objects("People")
    outdoor_air  <- read_objects("DesignSpecification:OutdoorAir")
    apt_air      <- outdoor_air[[which(toupper(vapply(outdoor_air, `[`, "",
                                                      1)) ==
                                         toupper(general$apartment_outdoor_air))]]

    zone_names <- unique(walls$zone)
    zone_loss  <- data.frame(zone             = zone_names,
                             retail           = grepl(retail_pattern,
                                                      zone_names,
                                                      ignore.case = TRUE),
                             facade           = 0,
                             window           = 0,
                             infiltration     = 0,
                             ventilation      = 0,
                             stringsAsFactors = FALSE)

    for (CONT_001 in seq_along(zone_names)) {
      {
        zone_name <- toupper(zone_names[CONT_001])
        zone_geo  <- geometry$zones[toupper(geometry$zones$zone) ==
                                    zone_name, ]

        zone_loss$facade[CONT_001] <- sum(
          walls$h_facade[toupper(walls$zone) == zone_name])
        zone_loss$window[CONT_001] <- sum(
          windows$h_window[toupper(windows$zone) == zone_name],
          na.rm = TRUE)

        infiltration_flow <- 0

        for (CONT_002 in seq_along(infiltration)) {
          {
            fields <- infiltration[[CONT_002]]

            if (toupper(fields[2]) != zone_name) {
              next
            }

            infiltration_flow <- infiltration_flow + switch(
              toupper(fields[4]),
              "AIRCHANGES/HOUR" = to_number(fields[8]) * zone_geo$volume /
                                  3600,
              "FLOW/ZONE"       = to_number(fields[5]),
              "FLOW/AREA"       = to_number(fields[6]) *
                                  zone_geo$floor_area,
              stop(paste("Infiltration method not handled:", fields[4]))
            )
          }
        }

        zone_loss$infiltration[CONT_001] <- infiltration_flow *
                                            air_heat_capacity

        if (!zone_loss$retail[CONT_001]) {
          zone_people <- sum(vapply(
            people,
            function(fields) {
              ifelse(toupper(fields[2]) == zone_name &&
                       toupper(fields[4]) == "PEOPLE",
                     to_number(fields[5]), 0)
            },
            numeric(1)))

          air_values <- to_number(apt_air[c(3, 4, 6)])
          air_values[is.na(air_values)] <- 0

          zone_loss$ventilation[CONT_001] <-
            (air_values[1] * zone_people +
               air_values[2] * zone_geo$floor_area +
               air_values[3] * zone_geo$volume / 3600) *
            air_heat_capacity

          rm(list = c("zone_people", "air_values"))
        }
      }
    }

    rm(list = intersect(c("CONT_001", "CONT_002", "zone_name",
                          "zone_geo", "infiltration_flow", "fields",
                          "infiltration", "people", "outdoor_air",
                          "apt_air", "zone_names", "walls", "windows",
                          "surfaces", "fixed_surfaces", "window_u",
                          "construction_resistance", "geometry",
                          "read_objects", "to_number"), ls()))
  }

  # -------------------------------------------------------------
  # 4. Heat loss of an apartment zone and of the retail unit
  # -------------------------------------------------------------
  {
    apartments <- zone_loss[!zone_loss$retail, ]
    retail     <- zone_loss[zone_loss$retail, ]

    if (nrow(apartments) == 0 || nrow(retail) == 0) {
      stop(paste("The model has", nrow(apartments), "apartment zones",
                 "and", nrow(retail), "retail zones with a facade;",
                 "at least one of each is expected"))
    }

    heat_loss <- c(
      apt_facade       = mean(apartments$facade),
      apt_window       = mean(apartments$window),
      apt_infiltration = mean(apartments$infiltration),
      apt_ventilation  = mean(apartments$ventilation),
      ret_facade       = sum(retail$facade),
      ret_window       = sum(retail$window),
      ret_infiltration = sum(retail$infiltration)
    )

    heat_loss <- c(
      H_apt = sum(heat_loss[c("apt_facade", "apt_window",
                              "apt_infiltration", "apt_ventilation")]),
      H_ret = sum(heat_loss[c("ret_facade", "ret_window",
                              "ret_infiltration")]),
      heat_loss
    )

    rm(list = c("zone_loss", "apartments", "retail"))
  }

  return(heat_loss)
}
