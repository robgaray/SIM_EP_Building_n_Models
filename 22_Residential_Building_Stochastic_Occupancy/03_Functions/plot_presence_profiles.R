# -------------------------------------------------------------
# Function: plot_presence_profiles.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the share of occupants at home, and the share of them in
# the private zone, by hour of the day, for each profile, on
# working days (left) and on free days (right), from the drawn
# occupancy of the whole year. Telework days and vacation days are
# left out. One line per profile, in the basic colours in order:
# black, red, green, blue. Solid lines give the share at home, and
# dashed lines the share in the private zone.
# -------------------------------------------------------------
# Inputs
#   states            : integer matrix, from
#                       simulate_occupant_states().
#   day_types         : character matrix, from draw_day_types().
#   profiles          : character. The profile of each occupant.
#   time_step_minutes : numeric [min]. The time step.
#   plot_settings     : list. The graph parameters, with the
#                       elements cex_title, cex_label, cex_axis,
#                       cex_legend and line_width.
# -------------------------------------------------------------
# Outputs
#   Nothing. The graph, on the open device.
# -------------------------------------------------------------
# Code outline
# 1. Average the states by hour
# 2. Draw the two panels
# -------------------------------------------------------------
# Usage instructions
# plot_presence_profiles(
#   states            = states,
#   day_types         = day_types,
#   profiles          = building$occupants$profile,
#   time_step_minutes = parameters$occupancy$time_step_minutes,
#   plot_settings     = parameters$plots
# )
# -------------------------------------------------------------
plot_presence_profiles <- function(states,
                                   day_types,
                                   profiles,
                                   time_step_minutes,
                                   plot_settings
                                   ) {

  # -------------------------------------------------------------
  # 1. Average the states by hour
  # Each time step takes the type of day of its day.
  # -------------------------------------------------------------
  {
    steps_per_day <- 1440 / time_step_minutes
    step_hour     <- rep(((seq_len(steps_per_day) - 1) *
                          time_step_minutes) %/% 60,
                         times = nrow(day_types))
    step_day      <- rep(seq_len(nrow(day_types)), each = steps_per_day)
    profile_names <- c("student", "worker", "unemployed", "retired")
    profile_names <- profile_names[profile_names %in% profiles]
    line_colours  <- c("black", "red", "green", "blue")
    panels        <- c("workday", "free")

    shares <- array(NA,
                    dim = c(length(panels), length(profile_names), 24, 2))

    for (CONT_001 in seq_along(panels)) {
      {
        for (CONT_002 in seq_along(profile_names)) {
          {
            columns <- which(profiles == profile_names[CONT_002])
            in_type <- day_types[step_day, columns, drop = FALSE] ==
                       panels[CONT_001]
            at_home <- states[, columns, drop = FALSE] != 1L
            private <- states[, columns, drop = FALSE] == 3L

            for (CONT_003 in 0:23) {
              {
                hour_cells <- in_type & step_hour == CONT_003
                if (any(hour_cells)) {
                  shares[CONT_001, CONT_002, CONT_003 + 1, 1] <-
                    mean(at_home[hour_cells])
                  shares[CONT_001, CONT_002, CONT_003 + 1, 2] <-
                    mean(private[hour_cells])
                }
              }
            }
          }
        }
      }
    }

    rm(list = c("steps_per_day", "step_hour", "step_day", "columns",
                "in_type", "at_home", "private", "hour_cells",
                "CONT_001", "CONT_002", "CONT_003"))
  }

  # -------------------------------------------------------------
  # 2. Draw the two panels
  # Each hour is drawn at its middle.
  # -------------------------------------------------------------
  {
    par(mfrow = c(1, 2),
        mar   = c(5, 5, 4, 1),
        oma   = c(4, 0, 0, 0))

    panel_titles <- c("Working days", "Free days")

    for (CONT_004 in seq_along(panels)) {
      {
        plot(NA,
             xlim     = c(0, 24),
             ylim     = c(0, 1),
             xaxs     = "i",
             yaxs     = "i",
             xaxt     = "n",
             main     = panel_titles[CONT_004],
             xlab     = "Hour of the day [h]",
             ylab     = "Share of occupants [-]",
             cex.main = plot_settings$cex_title,
             cex.lab  = plot_settings$cex_label,
             cex.axis = plot_settings$cex_axis)
        axis(1, at = seq(0, 24, 3), cex.axis = plot_settings$cex_axis)

        for (CONT_005 in seq_along(profile_names)) {
          {
            lines(0:23 + 0.5, shares[CONT_004, CONT_005, , 1],
                  col = line_colours[CONT_005],
                  lwd = plot_settings$line_width)
            lines(0:23 + 0.5, shares[CONT_004, CONT_005, , 2],
                  col = line_colours[CONT_005],
                  lwd = plot_settings$line_width,
                  lty = 2)
          }
        }
      }
    }

    par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0),
        new = TRUE)
    plot(0, 0, type = "n", bty = "n", xaxt = "n", yaxt = "n")
    legend("bottom",
           legend = c(profile_names, "at home", "in the private zone"),
           col    = c(line_colours[seq_along(profile_names)], "black",
                      "black"),
           lty    = c(rep(1, length(profile_names)), 1, 2),
           lwd    = plot_settings$line_width,
           horiz  = TRUE,
           bty    = "n",
           cex    = plot_settings$cex_legend)

    rm(list = c("shares", "panels", "panel_titles", "profile_names",
                "line_colours", "CONT_004", "CONT_005"))
  }

  return(invisible(NULL))
}
