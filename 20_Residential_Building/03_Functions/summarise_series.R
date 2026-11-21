# -------------------------------------------------------------
# Function: summarise_series.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the annual summary of one run: one total per variable of
# the configuration whose summary is energy or time, adding every
# key and every time step.
# Each total is given separately for the residential zones and for
# the retail unit: a column belongs to the retail unit when its key
# of EnergyPlus (the part of its name after __) matches
# retail_pattern, without regard to case.
# - energy: a rate in W, added up as energy in kWh. Each value is
#   the mean rate over its time step, so it is multiplied by the
#   length of the time step.
# - time: a time in hr per time step, added up in hours. With one
#   key per zone, the total is in zone-hours.
# -------------------------------------------------------------
# Inputs
#   series    : data frame. The series of one run, with the column
#               time (POSIXct) and the columns <short_name>__<KEY>.
#   variables : data frame. The table of output variables, with the
#               columns short_name and summary.
#   retail_pattern : character. The regular expression of the keys
#               of the retail unit.
# -------------------------------------------------------------
# Outputs
#   A data frame of one row, with two columns per summarised
#   variable, for the residential zones and for the retail unit,
#   named <short_name>_<group>_kWh for an energy and
#   <short_name>_<group>_h for a time, group being residential or
#   retail.
# -------------------------------------------------------------
# Code outline
# 1. Find the length of the time step
# 2. Add up each variable
# -------------------------------------------------------------
# Usage instructions
# run_summary <- summarise_series(
#   series    = series,
#   variables = parameters$output_variables,
#   retail_pattern = "^RETAIL"
# )
# -------------------------------------------------------------
summarise_series <- function(series,
                             variables,
                             retail_pattern
                             ) {

  # -------------------------------------------------------------
  # 1. Find the length of the time step
  # The series has one equal time step, checked when it was read.
  # -------------------------------------------------------------
  {
    time_step <- as.numeric(series$time[2]) - as.numeric(series$time[1])
  }

  # -------------------------------------------------------------
  # 2. Add up each variable
  # 3.6e6 turns J into kWh.
  # -------------------------------------------------------------
  {
    run_summary <- list()
    summarised  <- variables[variables$summary %in% c("energy", "time"), ]

    for (CONT_001 in seq_len(nrow(summarised))) {
      {
        prefix  <- paste0(summarised$short_name[CONT_001], "__")
        columns <- names(series)[startsWith(names(series), prefix)]
        retail  <- grepl(retail_pattern, sub("^.*?__", "", columns, perl = TRUE),
                         ignore.case = TRUE)
        groups  <- list(residential = columns[!retail],
                        retail      = columns[retail])

        for (CONT_002 in names(groups)) {
          {
            total <- sum(as.matrix(series[groups[[CONT_002]]]))
            name  <- paste0(summarised$short_name[CONT_001], "_", CONT_002)

            if (summarised$summary[CONT_001] == "energy") {
              run_summary[[paste0(name, "_kWh")]] <- total * time_step /
                                                     3.6e6
            } else {
              run_summary[[paste0(name, "_h")]] <- total
            }
          }
        }
      }
    }

    run_summary <- as.data.frame(run_summary)

    rm(list = c("time_step", "summarised", "retail", "groups", "total",
                "name", "CONT_001", "CONT_002"))
  }

  return(run_summary)
}
