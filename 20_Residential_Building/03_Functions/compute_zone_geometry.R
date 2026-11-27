# -------------------------------------------------------------
# Function: compute_zone_geometry.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Measures the surfaces and the zones of an EnergyPlus model
# (.idf) from the vertices of its surfaces, so that the envelope
# of a variant (its infiltration) and its heat loss coefficient
# can be computed with the areas of the model.
# - The area of a surface (BuildingSurface:Detailed) or of a
#   window (FenestrationSurface:Detailed) is that of its polygon,
#   computed with the cross products of its vertices (Newell's
#   method). A window counts as many times as its multiplier.
# - The opaque area of a surface is its area less that of its
#   windows.
# - The floor area of a zone is the area of its surfaces of type
#   Floor, and its height the difference between the highest and
#   the lowest vertex of its surfaces, so that its volume is that
#   of a prism. The apartment zones and the retail unit, whose
#   volume is used, are prisms; the attic is not.
# -------------------------------------------------------------
# Inputs
#   model_lines : character. The lines of the model.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - surfaces: data frame, one row per surface, with the columns
#     name, type, construction, zone, boundary (the outside
#     boundary condition), area [m2], window_area [m2] and
#     opaque_area [m2]
#   - windows: data frame, one row per window, with the columns
#     name, construction, host (its surface) and area [m2]
#   - zones: data frame, one row per zone with surfaces, with the
#     columns zone, floor_area [m2], height [m] and volume [m3]
# -------------------------------------------------------------
# Code outline
# 1. Area of a polygon
# 2. Surfaces
# 3. Windows
# 4. Zones
# -------------------------------------------------------------
# Usage instructions
# geometry <- compute_zone_geometry(
#   model_lines = model_lines
# )
# -------------------------------------------------------------
compute_zone_geometry <- function(model_lines
                                  ) {

  # -------------------------------------------------------------
  # 1. Area of a polygon
  # polygon_area takes the coordinates of the vertices, x1, y1,
  # z1, x2, ..., and returns the area of the polygon and the
  # lowest and highest z.
  # -------------------------------------------------------------
  {
    polygon_area <- function(coordinates) {
      vertices <- matrix(as.numeric(coordinates), ncol = 3, byrow = TRUE)
      following <- vertices[c(2:nrow(vertices), 1), , drop = FALSE]
      normal    <- c(sum(vertices[, 2] * following[, 3] -
                         vertices[, 3] * following[, 2]),
                     sum(vertices[, 3] * following[, 1] -
                         vertices[, 1] * following[, 3]),
                     sum(vertices[, 1] * following[, 2] -
                         vertices[, 2] * following[, 1]))
      c(area  = sqrt(sum(normal ^ 2)) / 2,
        z_min = min(vertices[, 3]),
        z_max = max(vertices[, 3]))
    }
  }

  # -------------------------------------------------------------
  # 2. Surfaces
  # The fields of BuildingSurface:Detailed used here are, from the
  # name: 2 type, 3 construction, 4 zone, 6 outside boundary
  # condition, 11 number of vertices and, from 12, the vertices.
  # -------------------------------------------------------------
  {
    # read_idf_fields reads every surface of the model.
    surface_objects <- read_idf_fields(
      model_lines = model_lines,
      object_type = "BuildingSurface:Detailed"
    )$fields

    surface_shapes <- t(vapply(surface_objects,
                               function(fields) {
                                 polygon_area(fields[12:length(fields)])
                               },
                               numeric(3)))

    surfaces <- data.frame(
      name             = vapply(surface_objects, `[`, "", 1),
      type             = vapply(surface_objects, `[`, "", 2),
      construction     = vapply(surface_objects, `[`, "", 3),
      zone             = vapply(surface_objects, `[`, "", 4),
      boundary         = vapply(surface_objects, `[`, "", 6),
      area             = surface_shapes[, "area"],
      window_area      = 0,
      stringsAsFactors = FALSE
    )
  }

  # -------------------------------------------------------------
  # 3. Windows
  # The fields of FenestrationSurface:Detailed used here are, from
  # the name: 3 construction, 4 host surface, 8 multiplier, 9
  # number of vertices and, from 10, the vertices.
  # -------------------------------------------------------------
  {
    # read_idf_fields reads every window of the model.
    window_objects <- read_idf_fields(
      model_lines = model_lines,
      object_type = "FenestrationSurface:Detailed"
    )$fields

    windows <- data.frame(
      name             = vapply(window_objects, `[`, "", 1),
      construction     = vapply(window_objects, `[`, "", 3),
      host             = vapply(window_objects, `[`, "", 4),
      area             = vapply(window_objects,
                                function(fields) {
                                  multiplier <- suppressWarnings(
                                    as.numeric(fields[8]))
                                  if (is.na(multiplier)) {
                                    multiplier <- 1
                                  }
                                  multiplier *
                                    polygon_area(
                                      fields[10:length(fields)])[["area"]]
                                },
                                numeric(1)),
      stringsAsFactors = FALSE
    )

    host_window_area <- tapply(windows$area, toupper(windows$host), sum)
    host_rows        <- toupper(surfaces$name) %in% names(host_window_area)

    surfaces$window_area[host_rows] <- host_window_area[
      toupper(surfaces$name[host_rows])
    ]
    surfaces$opaque_area <- surfaces$area - surfaces$window_area

    rm(list = c("window_objects", "host_window_area", "host_rows"))
  }

  # -------------------------------------------------------------
  # 4. Zones
  # -------------------------------------------------------------
  {
    zone_names <- unique(surfaces$zone)
    zones      <- data.frame(zone             = zone_names,
                             floor_area       = 0,
                             height           = 0,
                             stringsAsFactors = FALSE)

    for (CONT_001 in seq_along(zone_names)) {
      {
        zone_rows <- toupper(surfaces$zone) == toupper(zone_names[CONT_001])

        zones$floor_area[CONT_001] <- sum(
          surfaces$area[zone_rows & toupper(surfaces$type) == "FLOOR"]
        )
        zones$height[CONT_001]     <- max(surface_shapes[zone_rows,
                                                         "z_max"]) -
                                      min(surface_shapes[zone_rows,
                                                         "z_min"])
      }
    }

    zones$volume <- zones$floor_area * zones$height

    rm(list = intersect(c("zone_names", "zone_rows", "CONT_001",
                          "surface_objects", "surface_shapes",
                          "polygon_area"), ls()))
  }

  return(list(surfaces = surfaces,
              windows  = windows,
              zones    = zones))
}
