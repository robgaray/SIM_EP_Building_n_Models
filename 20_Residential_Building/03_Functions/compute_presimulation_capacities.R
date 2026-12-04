# -------------------------------------------------------------
# Function: compute_presimulation_capacities.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes the capacities of the heating and cooling systems of
# one run from the results of its pre-simulation, in which those
# systems had no capacity limit. The load of each system is the
# chosen percentile of the load of its supply air over every
# reported time step of the year, zero loads included:
# - apt_heating: the percentile of the heating load of each
#   apartment system, and then the median over the apartment
#   systems, so that every apartment zone gets the same capacity
#   and a few zones with unusual loads do not set it
# - ret_heating: the percentile of the heating load of the retail
#   system
# - ret_cooling: the percentile of the cooling load of the retail
#   system
# The systems whose key matches retail_pattern, without regard to
# case, are those of the retail unit; the others are those of the
# apartment zones. Each load is rounded up to the next multiple of
# capacity_step, and at least one step, which gives the capacity.
# The percentile is that of type 7 of quantile(), which
# interpolates linearly between the sorted values.
# -------------------------------------------------------------
# Inputs
#   results          : data frame. The results of the
#                      pre-simulation, as read_energyplus_csv()
#                      returns them, with one column per key of
#                      each output variable [W].
#   systems          : character. The systems to size, among
#                      apt_heating, ret_heating and ret_cooling.
#   retail_pattern   : character. The regular expression of the
#                      keys of the systems of the retail unit.
#   heating_variable : character. The name in EnergyPlus of the
#                      heating load of the supply air.
#   cooling_variable : character. The name in EnergyPlus of the
#                      cooling load of the supply air.
#   percentile       : numeric [%]. The percentile of the load
#                      that sizes each system.
#   capacity_step    : numeric [W]. The step of the rounding.
# -------------------------------------------------------------
# Outputs
#   A data frame, one row per system of apt_heating, ret_heating
#   and ret_cooling, with the columns:
#   - system: the name of the system
#   - load_W: the percentile of its load [W], NA when it is not
#     sized here
#   - capacity_W: its capacity [W], NA when it is not sized here
# -------------------------------------------------------------
# Code outline
# 1. Find the columns of each system
# 2. Compute the load and the capacity of each system
# -------------------------------------------------------------
# Usage instructions
# sized <- compute_presimulation_capacities(
#   results          = presimulation_results,
#   systems          = c("apt_heating", "ret_heating", "ret_cooling"),
#   retail_pattern   = parameters$simulation$retail_pattern,
#   heating_variable =
#     parameters$hvac_sizing$presimulation_heating_variable,
#   cooling_variable =
#     parameters$hvac_sizing$presimulation_cooling_variable,
#   percentile       = parameters$hvac_sizing$presimulation_percentile,
#   capacity_step    = parameters$hvac_sizing$capacity_step
# )
# -------------------------------------------------------------
compute_presimulation_capacities <- function(results,
                                             systems,
                                             retail_pattern,
                                             heating_variable,
                                             cooling_variable,
                                             percentile,
                                             capacity_step
                                             ) {

  # -------------------------------------------------------------
  # 1. Find the columns of each system
  # EnergyPlus names each column <KEY>:<variable> [<unit>](<freq>).
  # -------------------------------------------------------------
  {
    column_names <- names(results)
    column_keys  <- sub(":.*$", "", column_names)
    is_retail    <- grepl(retail_pattern, column_keys, ignore.case = TRUE)
    is_heating   <- grepl(paste0(":", heating_variable, " ["),
                          column_names,
                          fixed = TRUE)
    is_cooling   <- grepl(paste0(":", cooling_variable, " ["),
                          column_names,
                          fixed = TRUE)

    system_columns <- list(
      apt_heating = column_names[is_heating & !is_retail],
      ret_heating = column_names[is_heating & is_retail],
      ret_cooling = column_names[is_cooling & is_retail]
    )

    rm(list = c("column_names", "column_keys", "is_retail",
                "is_heating", "is_cooling"))
  }

  # -------------------------------------------------------------
  # 2. Compute the load and the capacity of each system
  # A system to size whose columns are not in the results stops
  # the execution, as its capacity cannot be known.
  # -------------------------------------------------------------
  {
    sized <- data.frame(system           = names(system_columns),
                        load_W           = NA_real_,
                        capacity_W       = NA_real_,
                        stringsAsFactors = FALSE)

    for (CONT_001 in which(sized$system %in% systems)) {
      {
        columns <- system_columns[[sized$system[CONT_001]]]

        if (length(columns) == 0) {
          stop(paste("The results of the pre-simulation have no",
                     "column for the system", sized$system[CONT_001]))
        }

        column_loads <- vapply(columns,
                               function(column) {
                                 quantile(results[[column]],
                                          probs = percentile / 100,
                                          type  = 7,
                                          names = FALSE)
                               },
                               numeric(1))

        sized$load_W[CONT_001] <- median(column_loads)
      }
    }

    # round_capacity rounds each load up to the next step, which
    # gives the capacity of the system.
    sized$capacity_W <- round_capacity(
      capacity = sized$load_W,
      step     = capacity_step
    )

    rm(list = intersect(c("system_columns", "columns", "column_loads",
                          "CONT_001"), ls()))
  }

  return(sized)
}
