# -------------------------------------------------------------
# Function: build_lighting_schedules.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the lighting schedule of every zone from its occupancy:
# the fraction of the lighting table for its type of zone and the
# hour of the time step, when the zone is occupied, and 0 when it
# is not. A zone of an apartment is occupied when at least one
# occupant is in it; the retail unit, when it is open. The
# lighting does not depend on how many occupants there are.
# -------------------------------------------------------------
# Inputs
#   zone_schedules    : data frame, from build_zone_schedules().
#   apartment_zones   : data frame. Columns public_zone and
#                       private_zone.
#   retail_zone       : character. The name of the retail zone.
#   retail_open       : logical. TRUE at each time step when the
#                       retail unit is open.
#   lighting          : data frame. Columns zone_type (public,
#                       private or retail), from_hour, to_hour and
#                       fraction.
#   time_step_minutes : numeric [min]. The time step.
# -------------------------------------------------------------
# Outputs
#   A data frame with the same rows and columns as zone_schedules:
#   the lighting fraction of each zone at each time step.
# -------------------------------------------------------------
# Code outline
# 1. Check the lighting table
# 2. Fraction of each type of zone at each time step
# 3. Lighting of each zone
# -------------------------------------------------------------
# Usage instructions
# lighting_schedules <- build_lighting_schedules(
#   zone_schedules    = zone_schedules,
#   apartment_zones   = parameters$apartment_zones,
#   retail_zone       = "Retail",
#   retail_open       = retail_occupancy$open,
#   lighting          = parameters$lighting,
#   time_step_minutes = 10
# )
# -------------------------------------------------------------
build_lighting_schedules <- function(zone_schedules,
                                     apartment_zones,
                                     retail_zone,
                                     retail_open,
                                     lighting,
                                     time_step_minutes
                                     ) {

  # -------------------------------------------------------------
  # 1. Check the lighting table
  # Each type of zone shall cover the day from 0 to 24 h without
  # gaps or overlaps, with fractions from 0 to 1.
  # -------------------------------------------------------------
  {
    zone_types <- c("public", "private", "retail")

    for (CONT_001 in zone_types) {
      {
        rows <- lighting[lighting$zone_type == CONT_001, ]
        rows <- rows[order(rows$from_hour), ]
        if (nrow(rows) == 0 || rows$from_hour[1] != 0 ||
            rows$to_hour[nrow(rows)] != 24 ||
            any(rows$to_hour <= rows$from_hour) ||
            any(head(rows$to_hour, -1) != rows$from_hour[-1]) ||
            any(rows$fraction < 0 | rows$fraction > 1)) {
          stop(paste("The lighting of", CONT_001,
                     "zones does not cover 0 to 24 h with fractions",
                     "from 0 to 1"))
        }
      }
    }

    if (!all(lighting$zone_type %in% zone_types)) {
      stop("Unknown type of zone in the lighting table")
    }

    rm(list = c("rows", "CONT_001"))
  }

  # -------------------------------------------------------------
  # 2. Fraction of each type of zone at each time step
  # The hour of a time step is that of its start.
  # -------------------------------------------------------------
  {
    step_hour <- ((seq_len(nrow(zone_schedules)) - 1) *
                  time_step_minutes / 60) %% 24

    type_fraction <- lapply(
      setNames(zone_types, zone_types),
      function(zone_type) {
        rows <- lighting[lighting$zone_type == zone_type, ]
        rows <- rows[order(rows$from_hour), ]
        rows$fraction[findInterval(step_hour, rows$from_hour)]
      })

    rm(list = c("step_hour"))
  }

  # -------------------------------------------------------------
  # 3. Lighting of each zone
  # -------------------------------------------------------------
  {
    lighting_schedules <- zone_schedules

    for (CONT_002 in names(zone_schedules)) {
      {
        if (CONT_002 == retail_zone) {
          lighting_schedules[[CONT_002]] <- type_fraction$retail *
                                            retail_open
        } else if (CONT_002 %in% apartment_zones$public_zone) {
          lighting_schedules[[CONT_002]] <- type_fraction$public *
                                            (zone_schedules[[CONT_002]] > 0)
        } else {
          lighting_schedules[[CONT_002]] <- type_fraction$private *
                                            (zone_schedules[[CONT_002]] > 0)
        }
      }
    }

    rm(list = c("zone_types", "type_fraction", "CONT_002"))
  }

  return(lighting_schedules)
}
