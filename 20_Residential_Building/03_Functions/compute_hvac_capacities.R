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
#   coefficient * DD ^ exponent * (H / H_base) ^ h_exponent  [W]
# rounded up to the next multiple of capacity_step, and at least
# one step, so that the formula is a capacity that the system
# always reaches. H / H_base is the ratio of the heat loss
# coefficient of the envelope simulated to that of the model as it
# is written: that of an apartment zone for apt_heating, and that
# of the retail unit for ret_heating and ret_cooling. With the
# envelope of the model the ratio is 1, and the capacity is that of
# the degree-days alone. A system whose sizing is model keeps the
# capacity of the model, and gets NA here.
# -------------------------------------------------------------
# Inputs
#   hdd    : numeric [K.d]. The annual heating degree-days.
#   cdd    : numeric [K.d]. The annual cooling degree-days.
#   sizing : list. The sizing settings, with the elements
#            <system>_sizing (degree_days or model),
#            <system>_coefficient [W/(K.d)^exponent],
#            <system>_exponent [-] and <system>_h_exponent [-]
#            for each system, and capacity_step [W].
#   h_ratio : named numeric [-]. The elements apt and ret: the
#             ratio of the heat loss coefficient of an apartment
#             zone and of the retail unit to that of the model.
# -------------------------------------------------------------
# Outputs
#   A named numeric vector [W], with the elements apt_heating,
#   ret_heating and ret_cooling: the capacity of each system, or
#   NA when the system keeps the capacity of the model.
# -------------------------------------------------------------
# Code outline
# 1. Compute the capacity of each system
# -------------------------------------------------------------
# Usage instructions
# capacities <- compute_hvac_capacities(
#   hdd     = degree_days$hdd,
#   cdd     = degree_days$cdd,
#   sizing  = parameters$hvac_sizing,
#   h_ratio = c(apt = 1.2, ret = 1.5)
# )
# -------------------------------------------------------------
compute_hvac_capacities <- function(hdd,
                                    cdd,
                                    sizing,
                                    h_ratio
                                    ) {

  # -------------------------------------------------------------
  # 1. Compute the capacity of each system
  # The heating systems are sized with the HDD, and the cooling
  # system with the CDD. The heating of the apartments follows the
  # heat loss of an apartment zone, and the systems of the retail
  # unit that of the retail unit.
  # -------------------------------------------------------------
  {
    system_degree_days <- c(apt_heating = hdd,
                            ret_heating = hdd,
                            ret_cooling = cdd)
    system_h_ratio     <- c(apt_heating = h_ratio[["apt"]],
                            ret_heating = h_ratio[["ret"]],
                            ret_cooling = h_ratio[["ret"]])
    capacities         <- system_degree_days * NA

    for (CONT_001 in names(system_degree_days)) {
      {
        if (sizing[[paste0(CONT_001, "_sizing")]] == "model") {
          next
        }

        formula_capacity <- sizing[[paste0(CONT_001, "_coefficient")]] *
                            system_degree_days[[CONT_001]] ^
                            sizing[[paste0(CONT_001, "_exponent")]] *
                            system_h_ratio[[CONT_001]] ^
                            sizing[[paste0(CONT_001, "_h_exponent")]]

        capacities[[CONT_001]] <- max(
          sizing$capacity_step,
          ceiling(formula_capacity / sizing$capacity_step) *
            sizing$capacity_step
        )
      }
    }

    rm(list = intersect(c("system_degree_days", "system_h_ratio",
                          "formula_capacity",
                          "CONT_001"), ls()))
  }

  return(capacities)
}
