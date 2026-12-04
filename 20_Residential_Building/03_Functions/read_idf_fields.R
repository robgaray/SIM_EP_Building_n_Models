# -------------------------------------------------------------
# Function: read_idf_fields.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Reads the fields of every object of one type of an EnergyPlus
# model (.idf). The objects are found as find_idf_objects() finds
# them, and the model is expected to give one field per line, as
# EnergyPlus and its editors write it. The value of each field is
# the text of its line before the comment (!), without its comma
# or semicolon and without blanks around it.
# -------------------------------------------------------------
# Inputs
#   model_lines : character. The lines of the model.
#   object_type : character. The type of object (for example
#                 Construction), compared without regard to case.
# -------------------------------------------------------------
# Outputs
#   A list with the elements:
#   - objects: data frame, as find_idf_objects() returns it, one
#     row per object, with the columns start, end and name
#   - fields: list, one element per object: a character vector
#     with the value of each field, the name first
# -------------------------------------------------------------
# Code outline
# 1. Find the objects
# 2. Read their fields
# -------------------------------------------------------------
# Usage instructions
# constructions <- read_idf_fields(
#   model_lines = model_lines,
#   object_type = "Construction"
# )
# -------------------------------------------------------------
read_idf_fields <- function(model_lines,
                            object_type
                            ) {

  # -------------------------------------------------------------
  # 1. Find the objects
  # find_idf_objects gives the first and the last line of each
  # object of the type.
  # -------------------------------------------------------------
  {
    objects <- find_idf_objects(
      model_lines = model_lines,
      object_type = object_type
    )
  }

  # -------------------------------------------------------------
  # 2. Read their fields
  # The fields are the lines after the type, up to the last one.
  # -------------------------------------------------------------
  {
    values <- trimws(sub("[,;]\\s*$", "",
                         trimws(sub("!.*$", "", model_lines))))
    fields <- vector("list", nrow(objects))

    for (CONT_001 in seq_len(nrow(objects))) {
      {
        fields[[CONT_001]] <- values[(objects$start[CONT_001] + 1):
                                     objects$end[CONT_001]]
      }
    }

    rm(list = intersect(c("values", "CONT_001"), ls()))
  }

  return(list(objects = objects,
              fields  = fields))
}
