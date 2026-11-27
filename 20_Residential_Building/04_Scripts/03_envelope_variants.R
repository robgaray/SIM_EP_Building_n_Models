# -------------------------------------------------------------
# Script: 03_envelope_variants.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the runs of the simulation, one per selected weather file
# and selected envelope variant, and writes the model of each run
# with the envelope of its variant. The heating and cooling
# capacities are set later, in 04_simulation.R.
# - Each weather file takes the envelope values of its source:
#   the Spanish levels of its zone of the CTE, or the typology of
#   its country (resolve_envelope_source()).
# - A pair of weather file and variant is not simulated, and the
#   console says why, when the source of the file is not known
#   (only MODEL can be simulated with it), or when the variant is
#   a retrofit whose standard does not apply to that source (a
#   version of the CTE outside the Spanish levels, or a
#   refurbishment of TABULA with them).
# - The variant MODEL keeps the model as it is written, and its
#   run keeps the name of the weather file. Any other run is named
#   <weather file>__<variant>.
# - The heat loss coefficient H of an apartment zone and of the
#   retail unit is computed for the model of each run and for the
#   model as it is written, so that the capacities can follow the
#   envelope.
# -------------------------------------------------------------
# Inputs
#   weather_runs : data frame, from 02_weather_selection.R
#   paths        : list, from 01_initiation.R
#   parameters   : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   simulation_runs : data frame. One row per run, with the
#                     columns:
#                     - name: the name of the run
#                     - weather, city, time_zone, weather_file,
#                       cte_zone: those of its weather file
#                     - envelope_variant: the variant
#                     - envelope_source: ESP or the typology whose
#                       values the variant takes; - for MODEL
#                     - H_apt, H_ret: the heat loss coefficient of
#                       an apartment zone and of the retail unit of
#                       its model [W/K]
#                     - model_file: the path of its model
#   heat_loss_base : named numeric. H_apt and H_ret of the model as
#                    it is written [W/K].
#   The model of each run, with its envelope, in
#   paths$sized_model_folder.
# -------------------------------------------------------------
# Code outline
# 1. Build the runs
# 2. Write the model of each run
# -------------------------------------------------------------
# Usage instructions
# Run by 20_Residential_Building/Main.R, after
# 02_weather_selection.R:
#   source(file.path("20_Residential_Building",
#                    "04_Scripts",
#                    "03_envelope_variants.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Build the runs
# Each selected weather file is paired with each selected variant.
# The envelope of each pair is built here, so that a pair that does
# not apply is left out before any model is written.
# -------------------------------------------------------------
{
  variants <- parameters$envelope$variants
  variants <- variants[variants$run == 1, ]

  if (nrow(variants) == 0) {
    stop("No envelope variant has run = 1")
  }

  run_rows   <- list()
  run_specs  <- list()
  left_out   <- character(0)

  for (CONT_001 in seq_len(nrow(weather_runs))) {
    {
      # resolve_envelope_source finds the Spanish zone or the
      # typology whose values the weather file takes.
      source_zone <- resolve_envelope_source(
        weather_name    = weather_runs$name[CONT_001],
        cte_zone        = weather_runs$cte_zone[CONT_001],
        envelope_source = weather_runs$envelope_source[CONT_001],
        countries       = parameters$envelope$countries
      )

      for (CONT_002 in seq_len(nrow(variants))) {
        {
          variant <- variants[CONT_002, ]
          is_base <- variant$level == "-"
          spec    <- NULL

          if (!is_base) {
            if (is.na(source_zone$source)) {
              left_out <- c(left_out, paste0(
                weather_runs$name[CONT_001], " with ", variant$variant,
                ": the weather file has no envelope source (its ",
                "country is not in the table of countries, or it ",
                "takes the Spanish levels and has no cte_zone)"))
              next
            }

            # build_envelope_variant builds the layers, the window,
            # the airtightness and the ventilation of the variant
            # for the source of the weather file, or gives NULL
            # when the variant does not apply to it.
            spec <- build_envelope_variant(
              variant  = variant,
              source   = source_zone$source,
              zone     = source_zone$zone,
              envelope = parameters$envelope
            )

            if (is.null(spec)) {
              left_out <- c(left_out, paste0(
                weather_runs$name[CONT_001], " with ", variant$variant,
                ": the standard ", variant$standard, " does not apply ",
                "to the envelope source ", source_zone$source))
              next
            }
          }

          run_name <- ifelse(is_base,
                             weather_runs$name[CONT_001],
                             paste0(weather_runs$name[CONT_001], "__",
                                    variant$variant))

          run_rows[[run_name]] <- data.frame(
            name             = run_name,
            weather          = weather_runs$name[CONT_001],
            city             = weather_runs$city[CONT_001],
            time_zone        = weather_runs$time_zone[CONT_001],
            weather_file     = weather_runs$weather_file[CONT_001],
            cte_zone         = weather_runs$cte_zone[CONT_001],
            envelope_variant = variant$variant,
            envelope_source  = ifelse(is_base, "-", source_zone$source),
            stringsAsFactors = FALSE
          )
          run_specs[[run_name]] <- spec
        }
      }
    }
  }

  for (CONT_003 in seq_along(left_out)) {
    {
      message("Not simulated: ", left_out[CONT_003])
    }
  }

  if (length(run_rows) == 0) {
    stop("No pair of weather file and envelope variant can be simulated")
  }

  simulation_runs            <- do.call(rbind, run_rows)
  rownames(simulation_runs)  <- NULL
  simulation_runs$model_file <- file.path(paths$sized_model_folder,
                                          paste0(simulation_runs$name,
                                                 ".idf"))

  message(nrow(simulation_runs), " run(s): ",
          paste(simulation_runs$name, collapse = ", "))

  rm(list = intersect(c("variants", "run_rows", "left_out", "CONT_001",
                        "CONT_002", "CONT_003", "source_zone",
                        "variant", "is_base", "spec", "run_name"),
                      ls()))
}

# -------------------------------------------------------------
# 2. Write the model of each run
# The model of a run of MODEL is the model as it is written.
# -------------------------------------------------------------
{
  template_lines <- readLines(paths$model_file, warn = FALSE)

  # compute_heat_loss_coefficients gives the heat loss coefficient
  # of the model as it is written, the reference of the capacities.
  heat_loss_base <- compute_heat_loss_coefficients(
    model_lines       = template_lines,
    general           = parameters$envelope$general,
    retail_pattern    = parameters$simulation$retail_pattern,
    air_heat_capacity = parameters$hvac_sizing$air_heat_capacity
  )[c("H_apt", "H_ret")]

  simulation_runs$H_apt <- NA_real_
  simulation_runs$H_ret <- NA_real_

  dir.create(paths$sized_model_folder,
             recursive    = TRUE,
             showWarnings = FALSE)

  for (CONT_004 in seq_len(nrow(simulation_runs))) {
    {
      run_spec <- run_specs[[simulation_runs$name[CONT_004]]]

      if (is.null(run_spec)) {
        model_lines <- template_lines
      } else {
        # write_envelope_variant writes the layers, the window, the
        # infiltration and the ventilation of the variant into the
        # model.
        model_lines <- write_envelope_variant(
          model_lines = template_lines,
          spec        = run_spec,
          general     = parameters$envelope$general
        )
      }

      writeLines(model_lines, simulation_runs$model_file[CONT_004])

      # compute_heat_loss_coefficients gives the heat loss
      # coefficient of the model of the run.
      heat_loss <- compute_heat_loss_coefficients(
        model_lines       = model_lines,
        general           = parameters$envelope$general,
        retail_pattern    = parameters$simulation$retail_pattern,
        air_heat_capacity = parameters$hvac_sizing$air_heat_capacity
      )

      simulation_runs$H_apt[CONT_004] <- heat_loss[["H_apt"]]
      simulation_runs$H_ret[CONT_004] <- heat_loss[["H_ret"]]

      message(sprintf(paste0("%s: envelope %s (%s), H = %.1f W/K per ",
                             "apartment zone and %.0f W/K in the ",
                             "retail unit"),
                      simulation_runs$name[CONT_004],
                      simulation_runs$envelope_variant[CONT_004],
                      simulation_runs$envelope_source[CONT_004],
                      heat_loss[["H_apt"]],
                      heat_loss[["H_ret"]]))
    }
  }

  rm(list = intersect(c("template_lines", "run_specs", "CONT_004",
                        "run_spec", "model_lines", "heat_loss"), ls()))
}
