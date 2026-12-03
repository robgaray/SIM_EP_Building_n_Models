# Graphs

The rules of this file apply to every graph of the repository: the graphs of the analysis, of the examples and reports, of the auxiliary scripts and of the validation tools. `10_Project.md` may set exceptions for a repository.

## Library and colours

Base R graphics shall be used for all plots, avoiding ggplot2 and other plotting libraries, to minimize dependencies and to ensure compatibility with supercomputer environments.

Only basic colours shall be used, in this order: black, red, green, blue. If more colours are needed, a grey scale is used, starting on black.

The exception is a graph whose lines or points stand for an ordered sequence of many values, such as the hours of the day or the months of the year. There a colour ramp over the order may be used, because it shows where in the sequence a line belongs, which a list of unrelated colours does not. A graph that uses the exception shall say so in its code header.

## Axes and text

Unless otherwise stated, all graphs shall have a white background and black axes.

Unless otherwise stated, all axes shall start at, cross or end at the value 0.

Unless otherwise stated, when the same graph is drawn for subsets of the same data, the axes shall be scaled to include the maximum and minimum values of the full data, not only those of the subset. For example, if a full year of data has a variable in the 20-500 range and one month has it in the 50-200 range, the graph of that month shall be scaled to the 0-500 range.

Graph text shall be readable. Titles, axis labels and legends shall be of a size that is easily readable when the graph is displayed at a standard size. For a standard-size graph (for example 800x600 pixels), the text shall be at least 14 points for titles and axis labels, and at least 12 points for legends. For larger graphs, the text size shall grow in proportion.

## Graph files

Graphs are written to files of the output folder, as JPEG images with a white background, unless `10_Project.md` says otherwise. The folder of the graphs is a row of the table of paths, and the name of each file says what it shows (for example `<variable>.jpg`). The extension of the files is read from the configuration.

A single helper function opens the graphics device and another one, or the same one, always closes it, also when the drawing fails (for example with `tryCatch(..., finally = dev.off())`). The folder of the file is created just before it is written. A graph may also be shown on screen, but only when the session is interactive (`interactive()`).

## Graph functions

Each kind of graph has its own function (for example `plot_time_series()`, `plot_deviations()`), which receives its settings as arguments and never reads them from the global environment.

The settings of the graphs live in configuration files, never in the code:

- A file of plot parameters: the width and the height of the image, the text sizes (`cex_title`, `cex_label`, `cex_axis`, `cex_legend`), the line widths, the point sizes, the margins and the position of the legend. Its rows are validated against the table of parameter ranges, like any other parameter file.
- A file of plot scales: the axis range of each magnitude, as `magnitude,lim_low,lim_high`, so that every graph of the same magnitude shares its scale.
- The colours of the series follow the order of the basic colours (see "Library and colours" above), from a helper function or a configuration file that gives one colour to each series, so that a series keeps its colour in every graph.

## Graph content

- Axis labels carry the unit in square brackets, written in plain characters: `Temperature [degC]`, `Energy [kWh]`, `Power [W]`.
- The margins are set with `par(mar = ...)`, from the configuration. A legend that does not fit inside the plot goes in an outer margin or in a panel of its own.
- Reference lines (a zero line, a theoretical value, a tolerance band) are dashed (`lty = 2`) or grey, so that they are not mistaken for data.
