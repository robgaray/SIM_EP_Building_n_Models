# -------------------------------------------------------------
# Function: plot_zone_occupancy.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the occupancy of one or more zones over some days, as a
# step line per zone, in the basic colours in order: black, red,
# green, blue. The values are multiplied by a scale, for example
# the size of the household, to show people instead of fractions.
# Days are marked with dashed grey lines; day d of the year spans
# from d - 1 to d on the x axis.
# -------------------------------------------------------------
# Inputs
#   zone_schedules    : data frame, from build_zone_schedules().
#   zones             : character. The zones to draw.
#   scale             : numeric. The factor of the values.
#   first_day         : integer. The first day of the year drawn.
#   day_count         : integer. The number of days drawn.
#   time_step_minutes : numeric [min]. The time step.
#   y_label           : character. The label of the y axis.
#   title             : character. The title of the graph.
#   plot_settings     : list. The graph parameters, with the
#                       elements cex_title, cex_label, cex_axis,
#                       cex_legend and line_width.
# -------------------------------------------------------------
# Outputs
#   Nothing. The graph, on the open device.
# -------------------------------------------------------------
# Code outline
# 1. Select the time steps
# 2. Draw the zones
# -------------------------------------------------------------
# Usage instructions
# plot_zone_occupancy(
#   zone_schedules    = zone_schedules,
#   zones             = c("F3_APT2_S", "F3_APT2_E"),
#   scale             = 3,
#   first_day         = 58,
#   day_count         = 14,
#   time_step_minutes = 10,
#   y_label           = "Occupants [-]",
#   title             = "Apartment F3_APT2",
#   plot_settings     = parameters$plots
# )
# -------------------------------------------------------------
plot_zone_occupancy <- function(zone_schedules,
                                zones,
                                scale,
                                first_day,
                                day_count,
                                time_step_minutes,
                                y_label,
                                title,
                                plot_settings
                                ) {

  # -------------------------------------------------------------
  # 1. Select the time steps
  # The time of each step is its end, in days from the start of
  # the year.
  # -------------------------------------------------------------
  {
    steps_per_day <- 1440 / time_step_minutes
    step_rows     <- seq((first_day - 1) * steps_per_day + 1,
                         (first_day - 1 + day_count) * steps_per_day)
    step_time     <- step_rows / steps_per_day
    line_colours  <- c("black", "red", "green", "blue")
    y_high        <- max(1, scale * max(as.matrix(zone_schedules[zones])))
  }

  # -------------------------------------------------------------
  # 2. Draw the zones
  # -------------------------------------------------------------
  {
    par(mar = c(5, 5, 4, 1))

    plot(NA,
         xlim     = range(c(first_day - 1, step_time)),
         ylim     = c(0, y_high * 1.15),
         xaxs     = "i",
         yaxs     = "i",
         main     = title,
         xlab     = "Days from 1 January [day]",
         ylab     = y_label,
         cex.main = plot_settings$cex_title,
         cex.lab  = plot_settings$cex_label,
         cex.axis = plot_settings$cex_axis)

    abline(v   = seq(first_day - 1, first_day - 1 + day_count),
           col = "grey",
           lty = 2)

    for (CONT_001 in seq_along(zones)) {
      {
        lines(step_time,
              scale * zone_schedules[[zones[CONT_001]]][step_rows],
              type = "s",
              col  = line_colours[CONT_001],
              lwd  = plot_settings$line_width)
      }
    }

    legend("top",
           legend = zones,
           col    = line_colours[seq_along(zones)],
           lwd    = plot_settings$line_width,
           horiz  = TRUE,
           bty    = "n",
           cex    = plot_settings$cex_legend)

    rm(list = c("steps_per_day", "step_rows", "step_time",
                "line_colours", "y_high", "CONT_001"))
  }

  return(invisible(NULL))
}
