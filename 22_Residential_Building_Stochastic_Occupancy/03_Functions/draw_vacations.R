# -------------------------------------------------------------
# Function: draw_vacations.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the vacation days of every occupied household. The whole
# household is away on its vacation days.
# The summer block
# A share of the vacation days, drawn between the minimum and the
# maximum summer fractions (and never less than half of them), is
# taken as one block of consecutive days inside the summer window
# of the calendar. Its month is drawn with the summer weights, and
# its start day at random within that month, so that the block
# fits in the window.
# The other blocks
# The rest of the days are taken as blocks of chunk_min_days to
# chunk_max_days consecutive days. The start of each block is
# drawn among the days where it fits without touching other
# vacation days, with a weight per day: base_day_weight, plus
# holiday_day_weight if a holiday is within holiday_reach_days
# days, plus festive_day_weight in the Christmas and Easter
# periods. The weight of a start is the mean weight of the days of
# its block, so that blocks gather near holidays and in the
# festive periods.
# -------------------------------------------------------------
# Inputs
#   households : data frame. Columns apartment, empty.
#   calendar   : data frame, from build_calendar().
#   settings   : list. The occupancy parameters, with the elements
#                vacation_days, summer_block_min_fraction,
#                summer_block_max_fraction, summer_weight_jun,
#                summer_weight_jul, summer_weight_aug,
#                summer_weight_sep, chunk_min_days, chunk_max_days,
#                base_day_weight, holiday_day_weight,
#                holiday_reach_days and festive_day_weight.
# -------------------------------------------------------------
# Outputs
#   A logical matrix, one row per day and one column per apartment
#   (named after it): TRUE on the vacation days of the household.
#   Empty apartments have no vacation days.
# -------------------------------------------------------------
# Code outline
# 1. Prepare the weights of the days
# 2. Draw the vacations of each household
# -------------------------------------------------------------
# Usage instructions
# vacations <- draw_vacations(
#   households = building$households,
#   calendar   = calendar,
#   settings   = parameters$occupancy
# )
# -------------------------------------------------------------
draw_vacations <- function(households,
                           calendar,
                           settings
                           ) {

  # -------------------------------------------------------------
  # 1. Prepare the weights of the days
  # A day is near a holiday when a holiday lies within
  # holiday_reach_days days before or after it.
  # -------------------------------------------------------------
  {
    day_count    <- nrow(calendar)
    holiday_days <- which(calendar$holiday)
    near_holiday <- vapply(seq_len(day_count),
                           function(day) {
                             any(abs(holiday_days - day) <=
                                 settings$holiday_reach_days)
                           },
                           logical(1))

    day_weight <- settings$base_day_weight +
                  settings$holiday_day_weight * near_holiday +
                  settings$festive_day_weight * calendar$festive

    summer_days   <- which(calendar$summer)
    summer_months <- c(6, 7, 8, 9)
    month_weights <- c(settings$summer_weight_jun,
                       settings$summer_weight_jul,
                       settings$summer_weight_aug,
                       settings$summer_weight_sep)
    day_month     <- as.integer(format(calendar$date, "%m"))

    vacations <- matrix(FALSE,
                        nrow     = day_count,
                        ncol     = nrow(households),
                        dimnames = list(NULL, households$apartment))

    rm(list = c("holiday_days", "near_holiday"))
  }

  # -------------------------------------------------------------
  # 2. Draw the vacations of each household
  # -------------------------------------------------------------
  {
    for (CONT_001 in which(!households$empty)) {
      {
        taken <- logical(day_count)

        # 2.1. The summer block, of at least half of the days
        summer_share  <- runif(1,
                               settings$summer_block_min_fraction,
                               settings$summer_block_max_fraction)
        summer_length <- max(ceiling(settings$vacation_days / 2),
                             round(settings$vacation_days * summer_share))
        summer_length <- min(summer_length,
                             settings$vacation_days,
                             length(summer_days))

        if (summer_length > 0) {
          last_start   <- max(summer_days) - summer_length + 1
          valid_starts <- summer_days[summer_days <= last_start]
          start_weight <- month_weights[match(day_month[valid_starts],
                                              summer_months)]
          start_weight[is.na(start_weight)] <- 0

          if (sum(start_weight) == 0) {
            start_weight[] <- 1
          }

          block_start <- valid_starts[
            sample.int(length(valid_starts), 1, prob = start_weight)]
          taken[block_start:(block_start + summer_length - 1)] <- TRUE
        }

        # 2.2. The other blocks, near holidays and festive periods
        remaining <- settings$vacation_days - sum(taken)

        while (remaining > 0) {
          {
            chunk_length <- min(remaining,
                                sample(settings$chunk_min_days:
                                       settings$chunk_max_days, 1))

            # A block may start on a day when it fits in the year
            # and neither it nor the day before or after it is
            # already a vacation day.
            starts      <- seq_len(day_count - chunk_length + 1)
            free_starts <- starts[vapply(
              starts,
              function(start) {
                block_days <- max(1, start - 1):
                              min(day_count, start + chunk_length)
                !any(taken[block_days])
              },
              logical(1))]

            if (length(free_starts) == 0) {
              break
            }

            start_weight <- vapply(
              free_starts,
              function(start) {
                mean(day_weight[start:(start + chunk_length - 1)])
              },
              numeric(1))

            block_start <- free_starts[
              sample.int(length(free_starts), 1, prob = start_weight)]
            taken[block_start:(block_start + chunk_length - 1)] <- TRUE
            remaining <- remaining - chunk_length
          }
        }

        vacations[, CONT_001] <- taken
      }
    }

    rm(list = c("day_count", "day_weight", "summer_days", "summer_months",
                "month_weights", "day_month"))
  }

  return(vacations)
}
