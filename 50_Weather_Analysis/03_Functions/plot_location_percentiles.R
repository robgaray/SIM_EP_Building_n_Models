# -------------------------------------------------------------
# Function: plot_location_percentiles.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws, for one location, the monthly percentiles of the hourly
# temperature (left) and of the daily irradiation (right). The
# typical year is drawn in black: its median as a solid line and
# its band between the low and high reference percentiles as
# dashed lines. Each year of the multi-year file is drawn in the
# next basic colours (red, green, blue): its median as a solid
# line and its band as dotted lines. The legend gives the colour of
# each source, and in grey the three kinds of line.
# -------------------------------------------------------------
# Inputs
#   location_percentiles : data frame, from monthly_percentiles().
#   band                 : numeric [%], length 2. The low and high
#                          percentiles of the bands.
#   title                : character. The title of the graph.
#   plot_settings        : list. The graph parameters, with the
#                          elements cex_title, cex_label, cex_axis,
#                          cex_legend, line_width, temperature_low,
#                          temperature_high and radiation_high.
# -------------------------------------------------------------
# Outputs
#   Nothing. The graph, on the open device.
# -------------------------------------------------------------
# Code outline
# 1. Prepare the sources and their colours
# 2. Draw the two panels
# -------------------------------------------------------------
# Usage instructions
# plot_location_percentiles(
#   location_percentiles = location_percentiles,
#   band                 = c(10, 90),
#   title                = "Bilbao (ESP)",
#   plot_settings        = parameters$plots
# )
# -------------------------------------------------------------
plot_location_percentiles <- function(location_percentiles,
                                      band,
                                      title,
                                      plot_settings
                                      ) {

  # -------------------------------------------------------------
  # 1. Prepare the sources and their colours
  # The years of the multi-year file are drawn one by one; their
  # pool (all_years) is left to the tables.
  # -------------------------------------------------------------
  {
    sources     <- setdiff(unique(location_percentiles$source), "all_years")
    colours     <- c("black", "red", "green", "blue",
                     gray.colors(max(0, length(sources) - 4),
                                 start = 0, end = 0.6))[seq_along(sources)]
    band_type   <- ifelse(sources == "TMYx", 2, 3)

    panels <- list(
      list(variable = "temperature",
           ylim     = c(plot_settings$temperature_low,
                        plot_settings$temperature_high),
           ylab     = "Hourly dry bulb temperature [degC]"),
      list(variable = "irradiation",
           ylim     = c(0, plot_settings$radiation_high),
           ylab     = "Daily global irradiation [kWh/m2]")
    )

    get_values <- function(variable, source, percentile) {
      rows <- location_percentiles$variable == variable &
              location_percentiles$source == source &
              location_percentiles$percentile == percentile
      values <- location_percentiles$value[rows]
      values[order(location_percentiles$month[rows])]
    }
  }

  # -------------------------------------------------------------
  # 2. Draw the two panels
  # -------------------------------------------------------------
  {
    par(mfrow = c(1, 2),
        mar   = c(5, 5, 3, 1),
        oma   = c(5, 0, 3, 0))

    for (CONT_001 in seq_along(panels)) {
      {
        panel <- panels[[CONT_001]]

        plot(NA,
             xlim     = c(0.5, 12.5),
             ylim     = panel$ylim,
             xaxs     = "i",
             yaxs     = "i",
             xaxt     = "n",
             xlab     = "Month",
             ylab     = panel$ylab,
             cex.lab  = plot_settings$cex_label,
             cex.axis = plot_settings$cex_axis)
        axis(1, at = 1:12, cex.axis = plot_settings$cex_axis)

        if (panel$ylim[1] < 0) {
          abline(h = 0, col = "grey", lty = 2)
        }

        for (CONT_002 in seq_along(sources)) {
          {
            lines(1:12, get_values(panel$variable, sources[CONT_002], 50),
                  col = colours[CONT_002],
                  lwd = plot_settings$line_width)

            for (CONT_003 in band) {
              {
                lines(1:12,
                      get_values(panel$variable, sources[CONT_002], CONT_003),
                      col = colours[CONT_002],
                      lwd = plot_settings$line_width / 2,
                      lty = band_type[CONT_002])
              }
            }
          }
        }
      }
    }

    mtext(title,
          side  = 3,
          outer = TRUE,
          font  = 2,
          cex   = plot_settings$cex_title)

    par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0),
        new = TRUE)
    plot(0, 0, type = "n", bty = "n", xaxt = "n", yaxt = "n")
    legend("bottom",
           legend = c(sources, "median (solid)",
                      paste0("P", band[1], "-P", band[2], " TMYx"),
                      paste0("P", band[1], "-P", band[2], " years")),
           col    = c(colours, "grey40", "grey40", "grey40"),
           lty    = c(rep(1, length(sources)), 1, 2, 3),
           lwd    = plot_settings$line_width,
           horiz  = TRUE,
           bty    = "n",
           cex    = plot_settings$cex_legend)

    rm(list = c("sources", "colours", "band_type", "panels", "panel",
                "get_values", "CONT_001", "CONT_002", "CONT_003"))
  }

  return(invisible(NULL))
}
