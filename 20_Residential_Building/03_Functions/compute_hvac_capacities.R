# -------------------------------------------------------------
# Function: compute_hvac_capacities.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Computes the capacities of the heating and cooling systems of
# the model for the climate of one weather file, from its annual
# degree-days. There are three systems:
# - apt_heating: the heating of each apartment zone, from the HDD
# - ret_heating: the heating of the retail unit, from the HDD
# - ret_cooling: the cooling of the retail unit, from the CDD
# The capacity of a system whose sizing is degree_days is
#   coefficient * DD ^ exponent  [W]
# rounded up to the next multiple of capacity_step, and at least
# one step, so that the formula is a capacity that the system
# always reaches. The formula depends on the climate only, not on
# the envelope simulated. A system with any other sizing
# (pre_simulation or model) gets NA here.
# -------------------------------------------------------------
# Inputs
#   hdd    : numeric [K.d]. The annual heating degree-days.
#   cdd    : numeric [K.d]. The annual cooling degree-days.
#   sizing : list. The sizing settings, with the elements
#            <system>_sizing (pre_simulation, degree_days or
#            model), <system>_coefficient [W/(K.d)^exponent] and
#            <system>_exponent [-] for each system, and
#            capacity_step [W].
# -------------------------------------------------------------
# Outputs
#   A named numeric vector [W], with the elements apt_heating,
#   ret_heating and ret_cooling: the capacity of each system, or
#   NA when the system is not sized from the degree-days.
# -------------------------------------------------------------
# Code outline
# 1. Compute the capacity of each system
# -------------------------------------------------------------
# Usage instructions
# capacities <- compute_hvac_capacities(
#   hdd    = degree_days$hdd,
#   cdd    = degree_days$cdd,
#   sizing = parameters$hvac_sizing
# )
# -------------------------------------------------------------
compute_hvac_capacities <- function(hdd,
                                    cdd,
                                    sizing
                                    ) {

  # -------------------------------------------------------------
  # 1. Compute the capacity of each system
  # The heating systems are sized with the HDD, and the cooling
  # system with the CDD.
  # -------------------------------------------------------------
  {
    system_degree_days <- c(apt_heating = hdd,
                            ret_heating = hdd,
                            ret_cooling = cdd)
    capacities         <- system_degree_days * NA

    for (CONT_001 in names(system_degree_days)) {
      {
        if (sizing[[paste0(CONT_001, "_sizing")]] != "degree_days") {
          next
        }

        capacities[[CONT_001]] <- sizing[[paste0(CONT_001, "_coefficient")]] *
                                  system_degree_days[[CONT_001]] ^
                                  sizing[[paste0(CONT_001, "_exponent")]]
      }
    }

    # round_capacity rounds each capacity up to the next step, so
    # that the formula is a capacity that the system reaches.
    capacities <- round_capacity(
      capacity = capacities,
      step     = sizing$capacity_step
    )

    rm(list = intersect(c("system_degree_days", "CONT_001"), ls()))
  }

  return(capacities)
}
