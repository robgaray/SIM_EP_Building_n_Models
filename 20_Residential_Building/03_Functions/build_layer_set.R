# -------------------------------------------------------------
# Function: build_layer_set.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the layers of one element of the envelope from its layer
# set: the layers of the set in their order, with the properties
# of their materials. The adjustable insulation layer takes the
# thickness of the level, and a layer of 0 cm is left out. A layer
# whose conductivity is given in the table of layers (a calibrated
# layer) takes it instead of that of its material. A material
# without mass (an air cavity) gives its resistance, and has no
# thickness.
# -------------------------------------------------------------
# Inputs
#   layer_set  : character. The name of the set.
#   insulation : numeric [cm]. The thickness of the adjustable
#                layer of the set.
#   layers     : data frame. The table of layers, with the columns
#                layer_set, position, material, thickness [cm or
#                -], role, adjustable and conductivity [W/mK or -].
#   materials  : data frame. The table of materials, with the
#                columns material, conductivity [W/mK],
#                density [kg/m3], specific_heat [J/kgK] and
#                resistance [m2K/W], - where they do not apply.
# -------------------------------------------------------------
# Outputs
#   A data frame, one row per layer in the order of the set, with
#   the columns:
#   - material, role: as in the table of layers
#   - adjustable: TRUE for the adjustable insulation layer
#   - thickness [m]: NA for a layer without mass
#   - conductivity [W/mK], density [kg/m3], specific_heat [J/kgK]:
#     NA for a layer without mass
#   - resistance [m2K/W]: the thermal resistance of the layer
# -------------------------------------------------------------
# Code outline
# 1. Take the layers of the set
# 2. Add the properties of their materials
# -------------------------------------------------------------
# Usage instructions
# facade_layers <- build_layer_set(
#   layer_set  = "facade_etics_double",
#   insulation = 4,
#   layers     = layers,
#   materials  = materials
# )
# -------------------------------------------------------------
build_layer_set <- function(layer_set,
                            insulation,
                            layers,
                            materials
                            ) {

  # -------------------------------------------------------------
  # 1. Take the layers of the set
  # -------------------------------------------------------------
  {
    to_number <- function(x) {
      suppressWarnings(as.numeric(as.character(x)))
    }

    set_rows <- layers[layers$layer_set == layer_set, ]
    set_rows <- set_rows[order(set_rows$position), ]

    if (nrow(set_rows) == 0) {
      stop(paste("Layer set not found:", layer_set))
    }

    thickness_cm <- to_number(set_rows$thickness)
    adjustable   <- set_rows$adjustable == 1
    thickness_cm[adjustable] <- insulation

    keep     <- is.na(thickness_cm) | thickness_cm > 0
    set_rows <- set_rows[keep, ]

    set_layers <- data.frame(
      material         = as.character(set_rows$material),
      role             = as.character(set_rows$role),
      adjustable       = adjustable[keep],
      thickness        = thickness_cm[keep] / 100,
      stringsAsFactors = FALSE
    )

    rm(list = c("thickness_cm", "adjustable", "keep"))
  }

  # -------------------------------------------------------------
  # 2. Add the properties of their materials
  # -------------------------------------------------------------
  {
    material_rows <- match(set_layers$material, materials$material)

    if (any(is.na(material_rows))) {
      stop(paste("Material not found for the layer set", layer_set, ":",
                 paste(set_layers$material[is.na(material_rows)],
                       collapse = ", ")))
    }

    set_layers$conductivity  <- to_number(
      materials$conductivity[material_rows])
    set_layers$density       <- to_number(materials$density[material_rows])
    set_layers$specific_heat <- to_number(
      materials$specific_heat[material_rows])
    set_layers$resistance    <- to_number(
      materials$resistance[material_rows])

    if ("conductivity" %in% names(set_rows)) {
      calibrated <- !is.na(to_number(set_rows$conductivity))
      set_layers$conductivity[calibrated] <- to_number(
        set_rows$conductivity[calibrated])
      rm(list = c("calibrated"))
    }

    without_mass <- is.na(set_layers$conductivity)
    set_layers$thickness[without_mass] <- NA
    set_layers$resistance[!without_mass] <-
      set_layers$thickness[!without_mass] /
      set_layers$conductivity[!without_mass]

    if (any(is.na(set_layers$resistance))) {
      stop(paste("A layer of the set", layer_set, "has neither a",
                 "conductivity and a thickness nor a resistance"))
    }

    rm(list = c("material_rows", "without_mass", "set_rows",
                "to_number"))
  }

  return(set_layers)
}
