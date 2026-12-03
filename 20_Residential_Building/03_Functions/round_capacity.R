# -------------------------------------------------------------
# Function: round_capacity.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Rounds the capacities of heating and cooling systems up to the
# next multiple of a step, with one step as the least capacity, so
# that the capacity given is one that the system always reaches
# and that a system never ends with no capacity at all.
# -------------------------------------------------------------
# Inputs
#   capacity : numeric [W]. The capacities to round. NA stays NA.
#   step     : numeric [W]. The step of the rounding.
# -------------------------------------------------------------
# Outputs
#   A numeric vector [W], of the length and with the names of
#   capacity: the rounded capacities.
# -------------------------------------------------------------
# Code outline
# 1. Round up to the next step, with one step as the least value
# -------------------------------------------------------------
# Usage instructions
# rounded <- round_capacity(
#   capacity = c(apt_heating = 912, ret_heating = 4730),
#   step     = parameters$hvac_sizing$capacity_step
# )
# -------------------------------------------------------------
round_capacity <- function(capacity,
                           step
                           ) {

  # -------------------------------------------------------------
  # 1. Round up to the next step, with one step as the least value
  # -------------------------------------------------------------
  {
    rounded <- pmax(ceiling(capacity / step) * step, step)
  }

  return(rounded)
}
