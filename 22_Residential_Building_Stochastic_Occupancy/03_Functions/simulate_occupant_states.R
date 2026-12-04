# -------------------------------------------------------------
# Function: simulate_occupant_states.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the state of every occupant at every time step of the
# year, as a Markov chain with three states: 1 away, 2 in the
# public zone of the apartment, 3 in its private zone.
# The chain
# At each time step, an occupant keeps its state with probability
# exp(-time_step / persistence), where the persistence is the mean
# time of its current state. Otherwise, its new state is drawn
# from the presence targets of its profile, of its type of day and
# of the hour of the time step, so that it may also draw the same
# state again. The transition probability from state i to state j
# is therefore
#   P(i -> j) = s_i * [i == j] + (1 - s_i) * pi_j(t)
# with s_i the probability to keep state i and pi(t) the targets.
# The share of time in each state follows the targets, delayed and
# smoothed by the persistence, and the time of every change is
# random.
# Vacation days
# On a vacation day, the occupant is away at every time step.
# -------------------------------------------------------------
# Inputs
#   day_types         : character matrix, from draw_day_types().
#   profiles          : character. The profile of each occupant.
#   presence_targets  : data frame. Columns profile, day_type,
#                       from_hour, to_hour, p_away, p_public,
#                       p_private.
#   time_step_minutes : numeric [min]. The time step.
#   persistence       : numeric [min], length 3. The mean time of
#                       the states away, public and private.
# -------------------------------------------------------------
# Outputs
#   An integer matrix, one row per time step and one column per
#   occupant, with the state at each time step: 1 away, 2 public,
#   3 private. Time step k covers the interval that ends k time
#   steps after the start of the year, in local standard time.
# -------------------------------------------------------------
# Code outline
# 1. Build the table of targets
# 2. Run the chain
# -------------------------------------------------------------
# Usage instructions
# states <- simulate_occupant_states(
#   day_types         = day_types,
#   profiles          = building$occupants$profile,
#   presence_targets  = parameters$presence_targets,
#   time_step_minutes = parameters$occupancy$time_step_minutes,
#   persistence       = c(parameters$occupancy$persistence_away_minutes,
#                         parameters$occupancy$persistence_public_minutes,
#                         parameters$occupancy$persistence_private_minutes)
# )
# -------------------------------------------------------------
simulate_occupant_states <- function(day_types,
                                     profiles,
                                     presence_targets,
                                     time_step_minutes,
                                     persistence
                                     ) {

  # -------------------------------------------------------------
  # 1. Build the table of targets
  # One row per profile, type of day and hour, so that the targets
  # of every occupant are found by index at each time step. The
  # vacation days take the target away = 1.
  # -------------------------------------------------------------
  {
    profile_names <- c("student", "worker", "unemployed", "retired")
    type_names    <- c("workday", "telework", "free", "vacation")

    targets <- array(0,
                     dim = c(length(profile_names), length(type_names),
                             24, 3))
    targets[, 4, , 1] <- 1

    for (CONT_001 in seq_len(nrow(presence_targets))) {
      {
        row_hours <- seq(presence_targets$from_hour[CONT_001] + 1,
                         presence_targets$to_hour[CONT_001])
        profile_i <- match(presence_targets$profile[CONT_001], profile_names)
        type_i    <- match(presence_targets$day_type[CONT_001], type_names)

        for (CONT_002 in 1:3) {
          {
            targets[profile_i, type_i, row_hours, CONT_002] <-
              presence_targets[[c("p_away", "p_public",
                                  "p_private")[CONT_002]]][CONT_001]
          }
        }
      }
    }

    occupant_profile <- match(profiles, profile_names)
    day_type_index   <- matrix(match(day_types, type_names),
                               nrow = nrow(day_types))
    keep_probability <- exp(-time_step_minutes / persistence)

    rm(list = c("profile_names", "type_names", "row_hours", "profile_i",
                "type_i", "CONT_001", "CONT_002"))
  }

  # -------------------------------------------------------------
  # 2. Run the chain
  # Every occupant moves at once at each time step. The first
  # state is drawn from the targets.
  # -------------------------------------------------------------
  {
    steps_per_day <- 1440 / time_step_minutes
    step_count    <- nrow(day_types) * steps_per_day
    occupant_n    <- length(profiles)
    states        <- matrix(0L, nrow = step_count, ncol = occupant_n)
    current       <- integer(occupant_n)

    for (CONT_003 in seq_len(step_count)) {
      {
        day  <- (CONT_003 - 1) %/% steps_per_day + 1
        hour <- (((CONT_003 - 1) %% steps_per_day) * time_step_minutes) %/%
                60 + 1

        target_index <- cbind(occupant_profile, day_type_index[day, ], hour)
        p_away       <- targets[cbind(target_index, 1)]
        p_public     <- targets[cbind(target_index, 2)]

        draw     <- runif(occupant_n)
        new_draw <- ifelse(draw < p_away, 1L,
                           ifelse(draw < p_away + p_public, 2L, 3L))

        if (CONT_003 == 1) {
          current <- new_draw
        } else {
          keep    <- runif(occupant_n) < keep_probability[current]
          current <- ifelse(keep, current, new_draw)
        }

        # A vacation day leaves the occupant away at once.
        current[day_type_index[day, ] == 4] <- 1L

        states[CONT_003, ] <- current
      }
    }

    rm(list = c("targets", "occupant_profile", "day_type_index",
                "keep_probability", "steps_per_day", "step_count",
                "occupant_n", "current", "day", "hour", "target_index",
                "p_away", "p_public", "draw", "new_draw", "CONT_003"))
  }

  return(states)
}
