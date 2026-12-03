# -------------------------------------------------------------
# Function: build_zone_schedules.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Turns the states of the occupants and the occupancy of the
# retail unit into one occupancy schedule per zone. The schedule
# of a zone of an apartment is the number of its occupants in that
# zone divided by the number of occupants of the household, so
# that it is a fraction from 0 to 1 of the People object of the
# zone, whose number of people is the size of the household. The
# zones of an empty apartment have a schedule of 0.
# -------------------------------------------------------------
# Inputs
#   states          : integer matrix, from
#                     simulate_occupant_states().
#   occupants       : data frame. Column apartment.
#   households      : data frame. Columns apartment and occupants.
#   apartment_zones : data frame. Columns apartment, public_zone,
#                     private_zone.
#   retail_fraction : numeric. The occupied fraction of the retail
#                     unit at each time step.
#   retail_zone     : character. The name of the retail zone.
# -------------------------------------------------------------
# Outputs
#   A data frame, one row per time step and one column per zone
#   (the zones of the apartments, then the retail zone), with the
#   occupied fraction of each zone.
# -------------------------------------------------------------
# Code outline
# 1. Count the occupants of each zone
# 2. Add the retail unit
# -------------------------------------------------------------
# Usage instructions
# zone_schedules <- build_zone_schedules(
#   states          = states,
#   occupants       = building$occupants,
#   households      = building$households,
#   apartment_zones = parameters$apartment_zones,
#   retail_fraction = retail_fraction,
#   retail_zone     = "Retail"
# )
# -------------------------------------------------------------
build_zone_schedules <- function(states,
                                 occupants,
                                 households,
                                 apartment_zones,
                                 retail_fraction,
                                 retail_zone
                                 ) {

  # -------------------------------------------------------------
  # 1. Count the occupants of each zone
  # -------------------------------------------------------------
  {
    zone_schedules <- list()

    for (CONT_001 in seq_len(nrow(apartment_zones))) {
      {
        apartment <- apartment_zones$apartment[CONT_001]
        size      <- households$occupants[households$apartment == apartment]
        columns   <- which(occupants$apartment == apartment)

        if (size == 0) {
          public_share  <- numeric(nrow(states))
          private_share <- numeric(nrow(states))
        } else {
          apartment_states <- states[, columns, drop = FALSE]
          public_share     <- rowSums(apartment_states == 2L) / size
          private_share    <- rowSums(apartment_states == 3L) / size
        }

        zone_schedules[[apartment_zones$public_zone[CONT_001]]]  <- public_share
        zone_schedules[[apartment_zones$private_zone[CONT_001]]] <- private_share
      }
    }

    rm(list = c("apartment", "size", "columns", "public_share",
                "private_share", "CONT_001"))
  }

  # -------------------------------------------------------------
  # 2. Add the retail unit
  # -------------------------------------------------------------
  {
    zone_schedules[[retail_zone]] <- retail_fraction
    zone_schedules <- as.data.frame(zone_schedules, check.names = FALSE)
  }

  return(zone_schedules)
}
