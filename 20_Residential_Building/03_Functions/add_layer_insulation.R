# -------------------------------------------------------------
# Function: add_layer_insulation.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Adds to the layers of an element the insulation that a retrofit
# needs so that its thermal transmittance does not exceed a limit,
# without thermal bridges. The rule asks only for the limit, so:
# - An element that already meets it is left as it is.
# - Otherwise the insulation is the smallest whole number of
#   centimetres that meets it.
# - The insulation goes outside, where the existing insulation of
#   the element is:
#   - facade: an external insulation system. If the facade already
#     has one (a render over insulation), the new insulation goes
#     under its render; if that insulation is of the same material,
#     it is made thicker instead. Otherwise the insulation and a
#     new render are put outside the existing layers, which keep
#     their own render.
#   - roof (the ceiling of the top floor): over the slab, on the
#     side of the attic. If there is already insulation there, the
#     new one goes on its attic side, or it is made thicker when it
#     is of the same material. A ceiling without a slab gets it
#     over its fill, or over all its layers when it has none.
# -------------------------------------------------------------
# Inputs
#   layers           : data frame. The layers of the element, as
#                      build_layer_set() returns them.
#   element          : character. facade or roof.
#   u_max            : numeric [W/m2K]. The highest transmittance.
#   r_surfaces       : numeric [m2K/W]. The sum of the two surface
#                      resistances of the element.
#   insulation       : data frame. One row of the table of
#                      materials: the insulation added.
#   render           : data frame or NULL. One row of the table of
#                      materials: the render of a new external
#                      insulation system of a facade.
#   render_thickness : numeric [cm]. The thickness of that render.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - layers: data frame, the layers of the element after the
#     retrofit, with the columns of build_layer_set()
#   - added: numeric [cm], the thickness of insulation added; 0
#     when the element already met the limit
# -------------------------------------------------------------
# Code outline
# 1. Check whether the element already meets the limit
# 2. Find where the insulation goes
# 3. Compute its thickness and add it
# -------------------------------------------------------------
# Usage instructions
# retrofit <- add_layer_insulation(
#   layers           = facade_layers,
#   element          = "facade",
#   u_max            = 0.49,
#   r_surfaces       = 0.17,
#   insulation       = materials[materials$material == "ins_eps", ],
#   render           = materials[materials$material ==
#                                "render_cement", ],
#   render_thickness = 1
# )
# -------------------------------------------------------------
add_layer_insulation <- function(layers,
                                 element,
                                 u_max,
                                 r_surfaces,
                                 insulation,
                                 render,
                                 render_thickness
                                 ) {

  # -------------------------------------------------------------
  # 1. Check whether the element already meets the limit
  # A small tolerance keeps a value equal to the limit, once
  # rounded, from asking for one more centimetre.
  # -------------------------------------------------------------
  {
    tolerance <- 1e-6
    u_now     <- 1 / (r_surfaces + sum(layers$resistance))

    if (u_now <= u_max + tolerance) {
      return(list(layers = layers,
                  added  = 0))
    }
  }

  # -------------------------------------------------------------
  # 2. Find where the insulation goes
  # existing is the existing insulation, outside on the facade or
  # over the slab on the roof, or NA. new_render tells whether a
  # render is put outside with the insulation.
  # -------------------------------------------------------------
  {
    insulated  <- which(layers$role == "insulation")
    existing   <- NA
    new_render <- FALSE

    if (element == "facade") {
      if (length(insulated) > 0 && insulated[1] == 2 &&
          layers$role[1] == "finish") {
        existing <- 2
      } else {
        new_render <- TRUE
      }
    } else {
      if (length(insulated) > 0) {
        existing <- insulated[1]
      }
    }

    thicken <- !is.na(existing) &&
               layers$material[existing] == insulation$material
  }

  # -------------------------------------------------------------
  # 3. Compute its thickness and add it
  # The thickness that meets the limit is computed with the
  # resistance of the other layers, and rounded up to whole
  # centimetres. A thickened layer keeps the centimetres it had.
  # -------------------------------------------------------------
  {
    conductivity <- as.numeric(insulation$conductivity)
    r_others     <- sum(layers$resistance)

    if (thicken) {
      r_others <- r_others - layers$resistance[existing]
    }
    if (new_render) {
      r_others <- r_others + render_thickness / 100 /
                  as.numeric(render$conductivity)
    }

    thickness_cm <- ceiling(((1 / u_max - r_surfaces - r_others) *
                             conductivity) * 100 - tolerance)

    new_layer <- data.frame(
      material         = insulation$material,
      role             = "insulation",
      adjustable       = FALSE,
      thickness        = thickness_cm / 100,
      conductivity     = conductivity,
      density          = as.numeric(insulation$density),
      specific_heat    = as.numeric(insulation$specific_heat),
      resistance       = thickness_cm / 100 / conductivity,
      stringsAsFactors = FALSE
    )

    if (thicken) {
      added                         <- thickness_cm -
                                       round(layers$thickness[existing] *
                                             100)
      layers[existing, ]            <- new_layer
      layers$adjustable[existing]   <- TRUE
    } else if (new_render) {
      render_layer <- data.frame(
        material         = render$material,
        role             = "finish",
        adjustable       = FALSE,
        thickness        = render_thickness / 100,
        conductivity     = as.numeric(render$conductivity),
        density          = as.numeric(render$density),
        specific_heat    = as.numeric(render$specific_heat),
        resistance       = render_thickness / 100 /
                           as.numeric(render$conductivity),
        stringsAsFactors = FALSE
      )
      added  <- thickness_cm
      layers <- rbind(render_layer, new_layer, layers)
      rm(list = c("render_layer"))
    } else {
      if (is.na(existing)) {
        existing <- c(which(layers$role == "main"),
                      which(layers$role == "fill"), 1)[1]
      }
      added  <- thickness_cm
      layers <- rbind(layers[seq_len(existing - 1), ],
                      new_layer,
                      layers[existing:nrow(layers), ])
    }

    rownames(layers) <- NULL

    rm(list = c("tolerance", "u_now", "insulated", "existing",
                "new_render", "thicken", "conductivity", "r_others",
                "thickness_cm", "new_layer"))
  }

  return(list(layers = layers,
              added  = added))
}
