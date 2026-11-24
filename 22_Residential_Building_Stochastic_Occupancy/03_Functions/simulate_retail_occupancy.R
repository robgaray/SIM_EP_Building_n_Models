# -------------------------------------------------------------
# Function: simulate_retail_occupancy.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the occupancy of the retail unit at every time step of the
# year, as a Markov chain over retail_levels + 1 levels, from 0
# (empty) to retail_levels (its full design occupancy).
# The chain
# At each time step, the level is kept with probability
# exp(-time_step / persistence). Otherwise, a new level is drawn
# from a binomial distribution with retail_levels trials and the
# target of the type of day and hour as probability, so that its
# mean is the target. When the target is 0 (the unit is closed),
# the level drops to 0 at once.
# Types of day
# Sunday is closed, Saturday has its own targets, and Monday to
# Friday are weekdays. Holidays are closed when
# retail_closed_on_holidays is 1, and otherwise follow their day
# of the week.
# -------------------------------------------------------------
# Inputs
#   calendar          : data frame, from build_calendar().
#   retail_targets    : data frame. Columns day_type, from_hour,
#                       to_hour, target.
#   settings          : list. The occupancy parameters, with the
#                       elements time_step_minutes, retail_levels,
#                       retail_persistence_minutes and
#                       retail_closed_on_holidays.
# -------------------------------------------------------------
# Outputs
#   A data frame, one row per time step, with the columns:
#   - fraction: the occupied fraction of the retail unit, 0 to 1
#   - open: TRUE when the retail unit is open (target above 0)
# -------------------------------------------------------------
# Code outline
# 1. Build the target of each time step
# 2. Run the chain
# -------------------------------------------------------------
# Usage instructions
# retail_occupancy <- simulate_retail_occupancy(
#   calendar       = calendar,
#   retail_targets = parameters$retail_targets,
#   settings       = parameters$occupancy
# )
# -------------------------------------------------------------
simulate_retail_occupancy <- function(calendar,
                                      retail_targets,
                                      settings
                                      ) {

  # -------------------------------------------------------------
  # 1. Build the target of each time step
  # -------------------------------------------------------------
  {
    day_type <- ifelse(calendar$weekday == 7, "closed",
                       ifelse(calendar$weekday == 6, "saturday",
                              "weekday"))

    if (settings$retail_closed_on_holidays == 1) {
      day_type[calendar$holiday] <- "closed"
    }

    hourly_target <- matrix(0,
                            nrow     = 3,
                            ncol     = 24,
                            dimnames = list(c("weekday", "saturday",
                                              "closed"), NULL))

    for (CONT_001 in seq_len(nrow(retail_targets))) {
      {
        hourly_target[retail_targets$day_type[CONT_001],
                      seq(retail_targets$from_hour[CONT_001] + 1,
                          retail_targets$to_hour[CONT_001])] <-
          retail_targets$target[CONT_001]
      }
    }

    steps_per_day <- 1440 / settings$time_step_minutes
    step_day      <- rep(seq_len(nrow(calendar)), each = steps_per_day)
    step_hour     <- rep(((seq_len(steps_per_day) - 1) *
                          settings$time_step_minutes) %/% 60 + 1,
                         times = nrow(calendar))
    step_target   <- hourly_target[cbind(match(day_type[step_day],
                                               rownames(hourly_target)),
                                         step_hour)]

    rm(list = c("day_type", "hourly_target", "steps_per_day", "step_day",
                "step_hour", "CONT_001"))
  }

  # -------------------------------------------------------------
  # 2. Run the chain
  # -------------------------------------------------------------
  {
    levels_n      <- settings$retail_levels
    keep          <- exp(-settings$time_step_minutes /
                         settings$retail_persistence_minutes)
    level         <- integer(length(step_target))
    current_level <- 0L

    for (CONT_002 in seq_along(step_target)) {
      {
        if (step_target[CONT_002] == 0) {
          current_level <- 0L
        } else if (CONT_002 == 1 || step_target[CONT_002 - 1] == 0 ||
                   runif(1) >= keep) {
          current_level <- rbinom(1, levels_n, step_target[CONT_002])
        }

        level[CONT_002] <- current_level
      }
    }

    retail_occupancy <- data.frame(fraction = level / levels_n,
                                   open     = step_target > 0)

    rm(list = c("levels_n", "keep", "level", "current_level",
                "step_target", "CONT_002"))
  }

  return(retail_occupancy)
}
