# -------------------------------------------------------------
# Function: draw_households.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the households of the building. A share of the apartments,
# rounded to the nearest whole number, is left empty, chosen at
# random. Each other apartment gets a number of occupants drawn
# from the household sizes, and each occupant a profile drawn from
# the occupant profiles. Each worker teleworks with the telework
# probability.
# -------------------------------------------------------------
# Inputs
#   apartments        : character. The names of the apartments.
#   household_size    : data frame. Columns occupants and
#                       probability.
#   profiles          : data frame. Columns profile and
#                       probability.
#   empty_fraction    : numeric [-]. Share of empty apartments.
#   telework_fraction : numeric [-]. Share of the workers that
#                       telework.
# -------------------------------------------------------------
# Outputs
#   A list with:
#   - households: data frame, one row per apartment, with the
#     columns apartment, empty (logical) and occupants (integer,
#     0 when empty)
#   - occupants: data frame, one row per occupant, with the
#     columns occupant (integer id), apartment, profile and
#     teleworker (logical)
# -------------------------------------------------------------
# Code outline
# 1. Choose the empty apartments
# 2. Draw the occupants of each household
# -------------------------------------------------------------
# Usage instructions
# set.seed(parameters$occupancy$random_seed)
# building <- draw_households(
#   apartments        = parameters$apartment_zones$apartment,
#   household_size    = parameters$household_size,
#   profiles          = parameters$occupant_profiles,
#   empty_fraction    = parameters$occupancy$empty_fraction,
#   telework_fraction = parameters$occupancy$telework_fraction
# )
# -------------------------------------------------------------
draw_households <- function(apartments,
                            household_size,
                            profiles,
                            empty_fraction,
                            telework_fraction
                            ) {

  # -------------------------------------------------------------
  # 1. Choose the empty apartments
  # -------------------------------------------------------------
  {
    empty_count <- round(empty_fraction * length(apartments))
    empty       <- apartments %in% sample(apartments, empty_count)

    occupant_counts <- integer(length(apartments))
    occupant_counts[!empty] <- household_size$occupants[
      sample.int(nrow(household_size),
                 size    = sum(!empty),
                 replace = TRUE,
                 prob    = household_size$probability)]

    households <- data.frame(
      apartment = apartments,
      empty     = empty,
      occupants = occupant_counts,
      stringsAsFactors = FALSE
    )

    rm(list = c("empty_count", "empty", "occupant_counts"))
  }

  # -------------------------------------------------------------
  # 2. Draw the occupants of each household
  # -------------------------------------------------------------
  {
    occupant_apartments <- rep(households$apartment, households$occupants)
    occupant_profiles   <- profiles$profile[
      sample.int(nrow(profiles),
                 size    = length(occupant_apartments),
                 replace = TRUE,
                 prob    = profiles$probability)]

    occupants <- data.frame(
      occupant   = seq_along(occupant_apartments),
      apartment  = occupant_apartments,
      profile    = occupant_profiles,
      teleworker = occupant_profiles == "worker" &
                   runif(length(occupant_apartments)) < telework_fraction,
      stringsAsFactors = FALSE
    )

    rm(list = c("occupant_apartments", "occupant_profiles"))
  }

  return(list(households = households,
              occupants  = occupants))
}
