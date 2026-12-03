# -------------------------------------------------------------
# Function: build_variant_line.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the line of a new HVAC variant for the table of variants
# of 13_HVAC_Variants (11_Variants.csv), from the answers of the
# user in the interface. Commas are taken out of the description,
# as they separate the fields. A system that is off takes the
# sizing "-" and the capacity 0, and a capacity that is not manual
# takes 0. The name shall be made of letters, digits, _ and -.
# -------------------------------------------------------------
# Inputs
#   name        : character. The name of the variant.
#   description : character. Its description.
#   systems     : list with one element per system (apt_heating,
#                 apt_cooling, ret_heating, ret_cooling), each a
#                 list with on (logical), sizing (unlimited, manual
#                 or autosize) and capacity (numeric, W).
# -------------------------------------------------------------
# Outputs
#   A character: the line of the variant. The execution stops with
#   a message if the name or a manual capacity is not valid.
# -------------------------------------------------------------
# Code outline
# 1. Check the answers
# 2. Build the line
# -------------------------------------------------------------
# Usage instructions
# line <- build_variant_line(
#   name        = "06_My_Variant",
#   description = "Heating only",
#   systems     = list(apt_heating = list(on = TRUE,
#                                         sizing = "manual",
#                                         capacity = 1500), ...)
# )
# -------------------------------------------------------------
build_variant_line <- function(name,
                               description,
                               systems
                               ) {

  # -------------------------------------------------------------
  # 1. Check the answers
  # -------------------------------------------------------------
  {
    if (!grepl("^[A-Za-z0-9_-]+$", name)) {
      stop("The name of the variant shall be made of letters, digits, _ and -")
    }

    for (CONT_001 in names(systems)) {
      {
        system <- systems[[CONT_001]]
        if (isTRUE(system$on) && system$sizing == "manual" &&
            (is.na(system$capacity) || system$capacity <= 0)) {
          stop(paste("The manual capacity of", CONT_001,
                     "shall be above 0 W"))
        }
      }
    }
  }

  # -------------------------------------------------------------
  # 2. Build the line
  # The systems go in the order of the columns of the table.
  # -------------------------------------------------------------
  {
    fields <- c(name, gsub(",", ";", description))

    for (CONT_002 in c("apt_heating", "apt_cooling", "ret_heating",
                       "ret_cooling")) {
      {
        system <- systems[[CONT_002]]
        if (isTRUE(system$on)) {
          capacity <- ifelse(system$sizing == "manual", system$capacity, 0)
          fields   <- c(fields, "1", system$sizing, format(capacity))
        } else {
          fields   <- c(fields, "0", "-", "0")
        }
      }
    }

    variant_line <- paste(fields, collapse = ",")

    rm(list = c("fields", "system", "capacity", "CONT_001", "CONT_002"))
  }

  return(variant_line)
}
