# -------------------------------------------------------------
# Function: plot_vacation_calendar.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws the vacation days of every apartment over the year: one
# row per apartment, with its vacation days in black. The holidays
# are marked with red vertical lines, and the weekends with grey
# columns, so that the gathering of the vacation days near them
# can be seen. Empty apartments are left blank.
# -------------------------------------------------------------
# Inputs
#   vacations     : logical matrix, from draw_vacations().
#   calendar      : data frame, from build_calendar().
#   plot_settings : list. The graph parameters, with the elements
#                   cex_title, cex_label, cex_axis and cex_legend.
# -------------------------------------------------------------
# Outputs
#   Nothing. The graph, on the open device.
# -------------------------------------------------------------
# Code outline
# 1. Draw the calendar
# -------------------------------------------------------------
# Usage instructions
# plot_vacation_calendar(
#   vacations     = vacations,
#   calendar      = calendar,
#   plot_settings = parameters$plots
# )
# -------------------------------------------------------------
plot_vacation_calendar <- function(vacations,
                                   calendar,
                                   plot_settings
                                   ) {

  # -------------------------------------------------------------
  # 1. Draw the calendar
  # Each day is the cell from day - 1 to day.
  # -------------------------------------------------------------
  {
    apartment_n <- ncol(vacations)
    month_start <- calendar$day_of_year[format(calendar$date, "%d") == "01"]

    par(mar = c(9, 9, 4, 1))

    plot(NA,
         xlim     = c(0, nrow(calendar)),
         ylim     = c(0, apartment_n),
         xaxs     = "i",
         yaxs     = "i",
         xaxt     = "n",
         yaxt     = "n",
         main     = "Vacation days of each household",
         xlab     = "Month",
         ylab     = "",
         cex.main = plot_settings$cex_title,
         cex.lab  = plot_settings$cex_label)

    weekend_days <- calendar$day_of_year[calendar$weekday >= 6]
    rect(weekend_days - 1, 0, weekend_days, apartment_n,
         col = "grey90", border = NA)

    for (CONT_001 in seq_len(apartment_n)) {
      {
        vacation_days <- which(vacations[, CONT_001])
        if (length(vacation_days) > 0) {
          rect(vacation_days - 1, CONT_001 - 0.9, vacation_days,
               CONT_001 - 0.1, col = "black", border = NA)
        }
      }
    }

    abline(v   = calendar$day_of_year[calendar$holiday] - 0.5,
           col = "red",
           lwd = 2)

    axis(1,
         at       = month_start - 1,
         labels   = format(calendar$date[month_start], "%m"),
         cex.axis = plot_settings$cex_axis)
    axis(2,
         at       = seq_len(apartment_n) - 0.5,
         labels   = colnames(vacations),
         las      = 1,
         cex.axis = plot_settings$cex_axis * 0.5)

    # The legend goes under the x axis, outside the plot.
    legend(x      = nrow(calendar) / 2,
           y      = -0.12 * apartment_n,
           xjust  = 0.5,
           yjust  = 1,
           xpd    = NA,
           horiz  = TRUE,
           legend = c("vacation", "holiday", "weekend"),
           fill   = c("black", NA, "grey90"),
           border = c("black", NA, "grey90"),
           col    = c(NA, "red", NA),
           lty    = c(NA, 1, NA),
           lwd    = c(NA, 2, NA),
           bty    = "n",
           cex    = plot_settings$cex_legend)

    rm(list = c("apartment_n", "month_start", "weekend_days",
                "vacation_days", "CONT_001"))
  }

  return(invisible(NULL))
}
