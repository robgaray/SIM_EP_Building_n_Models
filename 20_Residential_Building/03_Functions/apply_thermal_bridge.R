# -------------------------------------------------------------
# Function: apply_thermal_bridge.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Adds the thermal bridges of a facade to its layers as an
# increase of its thermal transmittance. The increase is written
# as an equivalent conductivity, so that the thicknesses do not
# change: the layer with mass of largest thermal resistance (the
# insulation, or the main leaf when there is none or it is
# thinner) loses the resistance that makes the transmittance of
# the facade rise by the increase. When that layer is too thin to
# lose it (a thin insulation next to the insulation that a
# retrofit adds), the insulation layers lose it together, each in
# proportion to its resistance.
# -------------------------------------------------------------
# Inputs
#   layers     : data frame. The layers of the facade, as
#                build_layer_set() returns them.
#   bridge     : numeric [W/m2K]. The increase of the
#                transmittance.
#   r_surfaces : numeric [m2K/W]. The sum of the two surface
#                resistances of the facade.
# -------------------------------------------------------------
# Outputs
#   The data frame of layers, with the conductivity and the
#   resistance of the layers that carry the thermal bridges
#   changed.
# -------------------------------------------------------------
# Code outline
# 1. Find the layers that carry the thermal bridges
# 2. Change their conductivity
# -------------------------------------------------------------
# Usage instructions
# facade_layers <- apply_thermal_bridge(
#   layers     = facade_layers,
#   bridge     = 0.25,
#   r_surfaces = 0.17
# )
# -------------------------------------------------------------
apply_thermal_bridge <- function(layers,
                                 bridge,
                                 r_surfaces
                                 ) {

  # -------------------------------------------------------------
  # 1. Find the layers that carry the thermal bridges
  # -------------------------------------------------------------
  {
    if (bridge <= 0) {
      return(layers)
    }

    u_layers   <- 1 / (r_surfaces + sum(layers$resistance))
    r_decrease <- 1 / u_layers - 1 / (u_layers + bridge)
    with_mass  <- which(!is.na(layers$conductivity))
    carriers   <- with_mass[which.max(layers$resistance[with_mass])]

    if (layers$resistance[carriers] <= r_decrease) {
      carriers <- intersect(with_mass, which(layers$role == "insulation"))
    }

    if (length(carriers) == 0 ||
        sum(layers$resistance[carriers]) <= r_decrease) {
      stop(paste0("The thermal bridges of ", bridge, " W/m2K cannot ",
                  "be carried by the layers of the facade, whose ",
                  "resistance is too small"))
    }
  }

  # -------------------------------------------------------------
  # 2. Change their conductivity
  # -------------------------------------------------------------
  {
    scale <- 1 - r_decrease / sum(layers$resistance[carriers])

    layers$resistance[carriers]   <- layers$resistance[carriers] * scale
    layers$conductivity[carriers] <- layers$thickness[carriers] /
                                     layers$resistance[carriers]

    rm(list = c("u_layers", "r_decrease", "with_mass", "carriers",
                "scale"))
  }

  return(layers)
}
