# -------------------------------------------------------------
# Script: 02_variants.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes one EnergyPlus model per row of the table of variants,
# from the base model, with the heating and cooling of that
# variant.
# -------------------------------------------------------------
# Inputs
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
#   The base model, in paths$base_model_file.
# -------------------------------------------------------------
# Outputs
#   One model per variant, <variant>.idf, in
#   13_HVAC_Variants/90_Output/.
# -------------------------------------------------------------
# Code outline
# 1. Write the variants
# -------------------------------------------------------------
# Usage instructions
# Run by 13_HVAC_Variants/Main.R, after 01_initiation.R:
#   source(file.path("13_HVAC_Variants",
#                    "04_Scripts",
#                    "02_variants.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Write the variants
# build_hvac_variant sets the ideal loads systems, the thermostats
# and the sizing of each variant.
# -------------------------------------------------------------
{
  base_lines <- readLines(paths$base_model_file, warn = FALSE)

  dir.create(paths$variants_folder,
             recursive    = TRUE,
             showWarnings = FALSE)

  for (CONT_001 in seq_len(nrow(parameters$variants))) {
    {
      variant_lines <- build_hvac_variant(
        model_lines = base_lines,
        variant     = parameters$variants[CONT_001, ],
        settings    = parameters$generation
      )

      writeLines(variant_lines,
                 file.path(paths$variants_folder,
                           paste0(parameters$variants$variant[CONT_001],
                                  ".idf")))

      message("Variant ", parameters$variants$variant[CONT_001])
    }
  }

  rm(list = c("base_lines", "variant_lines", "CONT_001"))
}
