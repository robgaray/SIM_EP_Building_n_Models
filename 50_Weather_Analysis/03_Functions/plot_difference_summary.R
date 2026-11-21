# -------------------------------------------------------------
# Function: plot_difference_summary.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws, for one variable and one percentile, the difference
# between the multi-year files (all their years together) and the
# typical years, by month, over every location: one box per
# month, with the median, the quartiles and the extremes of the
# differences of the locations. A dashed grey line marks no
# difference.
# -------------------------------------------------------------
# Inputs
#   differences   : data frame, with the columns variable, source,
#                   month, percentile and difference, one row per
#                   location.
#   variable      : character. temperature or irradiation.
#   percentile    : numeric [%]. The percentile drawn.
#   half_range    : numeric. Half the range of the y axis.
#   y_label       : character. The label of the y axis.
#   title         : character. The title of the graph.
#   plot_settings : list. The graph parameters, with the elements
#                   cex_title, cex_label and cex_axis.
# -------------------------------------------------------------
# Outputs
#   Nothing. The graph, on the open device.
# -------------------------------------------------------------
# Code outline
# 1. Draw the boxes
# -------------------------------------------------------------
# Usage instructions
# plot_difference_summary(
#   differences   = differences,
#   variable      = "temperature",
#   percentile    = 50,
#   half_range    = 6,
#   y_label       = "ERA5 - TMYx [degC]",
#   title         = "Median of the hourly temperature",
#   plot_settings = parameters$plots
# )
# -------------------------------------------------------------
plot_difference_summary <- function(differences,
                                    variable,
                                    percentile,
                                    half_range,
                                    y_label,
                                    title,
                                    plot_settings
                                    ) {

  # -------------------------------------------------------------
  # 1. Draw the boxes
  # -------------------------------------------------------------
  {
    rows <- differences$variable == variable &
            differences$source == "all_years" &
            differences$percentile == percentile

    par(mar = c(5, 6, 4, 1))

    boxplot(difference ~ factor(month, levels = 1:12),
            data     = differences[rows, ],
            ylim     = c(-half_range, half_range),
            yaxs     = "i",
            col      = "white",
            border   = "black",
            main     = title,
            xlab     = "Month",
            ylab     = y_label,
            cex.main = plot_settings$cex_title,
            cex.lab  = plot_settings$cex_label,
            cex.axis = plot_settings$cex_axis)

    abline(h = 0, col = "grey", lty = 2)

    rm(list = c("rows"))
  }

  return(invisible(NULL))
}
