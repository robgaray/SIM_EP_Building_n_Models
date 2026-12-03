# -------------------------------------------------------------
# Function: find_idf_objects.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Finds the objects of one type in the lines of an EnergyPlus
# model (.idf). An object starts at a line that holds only its
# type followed by a comma, at the start of the file or after an
# object that ended (a value ending with a semicolon), so that a
# field whose value is the name of a type is not taken for an
# object. It ends at the first line whose value ends with a
# semicolon. The model is expected to give one field
# per line, as EnergyPlus and its editors write it. The name of an
# object is its first field.
# -------------------------------------------------------------
# Inputs
#   model_lines : character. The lines of the model.
#   object_type : character. The type of object (for example
#                 People), compared without regard to case.
# -------------------------------------------------------------
# Outputs
#   A data frame, one row per object, with the columns:
#   - start: the line of the type
#   - end: the line of the last field
#   - name: the name of the object
# -------------------------------------------------------------
# Code outline
# 1. Find the start of each object
# 2. Find its end and its name
# -------------------------------------------------------------
# Usage instructions
# people <- find_idf_objects(
#   model_lines = model_lines,
#   object_type = "People"
# )
# -------------------------------------------------------------
find_idf_objects <- function(model_lines,
                             object_type
                             ) {

  # -------------------------------------------------------------
  # 1. Find the start of each object
  # The comments, after !, are dropped before the lines are read.
  # -------------------------------------------------------------
  {
    values      <- trimws(sub("!.*$", "", model_lines))
    value_lines <- which(values != "")
    after_end   <- c(TRUE, endsWith(values[head(value_lines, -1)], ";"))
    starts      <- value_lines[after_end &
                               tolower(values[value_lines]) ==
                               tolower(paste0(object_type, ","))]
  }

  # -------------------------------------------------------------
  # 2. Find its end and its name
  # -------------------------------------------------------------
  {
    ends  <- integer(length(starts))
    names <- character(length(starts))
    semicolon_lines <- which(endsWith(values, ";"))

    for (CONT_001 in seq_along(starts)) {
      {
        ends[CONT_001]  <- semicolon_lines[semicolon_lines > starts[CONT_001]][1]
        names[CONT_001] <- sub("[,;]$", "", values[starts[CONT_001] + 1])
      }
    }

    objects <- data.frame(start = starts,
                          end   = ends,
                          name  = names,
                          stringsAsFactors = FALSE)

    rm(list = c("values", "value_lines", "after_end", "starts", "ends",
                "names", "semicolon_lines"))
  }

  return(objects)
}
