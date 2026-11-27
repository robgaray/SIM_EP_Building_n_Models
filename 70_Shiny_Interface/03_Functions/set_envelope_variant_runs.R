# -------------------------------------------------------------
# Function: set_envelope_variant_runs.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Sets the column run of the table of envelope variants of
# 20_Residential_Building (14_Envelope_variants.csv) to the
# variants that the user chose in the interface: 1 for the chosen
# ones and 0 for the others. Every other line of the file
# (comments, header, units and the other columns) is kept as it
# is. run is the last column of the table.
# -------------------------------------------------------------
# Inputs
#   variants_file : character. The path of the table of envelope
#                   variants.
#   selected      : character. The names of the chosen variants.
# -------------------------------------------------------------
# Outputs
#   An integer: the number of variants with run = 1. The file is
#   written again. The execution stops with a message if no
#   variant is chosen.
# -------------------------------------------------------------
# Code outline
# 1. Find the lines of the variants
# 2. Set their run and write the file
# -------------------------------------------------------------
# Usage instructions
# set_envelope_variant_runs(
#   variants_file = file.path("20_Residential_Building",
#                             "02_Config",
#                             "14_Envelope_variants.csv"),
#   selected      = c("MODEL", "CTE2006")
# )
# -------------------------------------------------------------
set_envelope_variant_runs <- function(variants_file,
                                      selected
                                      ) {

  # -------------------------------------------------------------
  # 1. Find the lines of the variants
  # The first line that is not a comment is the header, and the
  # next one the units; the rest are the variants.
  # -------------------------------------------------------------
  {
    if (length(selected) == 0) {
      stop("Choose at least one envelope variant")
    }

    file_lines <- readLines(variants_file, warn = FALSE)
    data_lines <- which(trimws(file_lines) != "" &
                        !startsWith(trimws(file_lines), "#"))
    data_lines <- data_lines[-c(1, 2)]
  }

  # -------------------------------------------------------------
  # 2. Set their run and write the file
  # -------------------------------------------------------------
  {
    variant_names <- sub(",.*$", "", file_lines[data_lines])

    file_lines[data_lines] <- paste0(
      sub(",[^,]*$", "", file_lines[data_lines]),
      ",",
      ifelse(variant_names %in% selected, 1, 0)
    )

    writeLines(file_lines, variants_file)

    run_count <- sum(variant_names %in% selected)

    rm(list = c("file_lines", "data_lines", "variant_names"))
  }

  return(run_count)
}
