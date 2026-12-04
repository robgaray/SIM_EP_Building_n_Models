# -------------------------------------------------------------
# Function: write_multi_year_model.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes the EnergyPlus model (.idf) that is simulated, from the
# model of the part, with two changes:
# - The RunPeriod goes from 1 January of first_year to 31 December
#   of last_year. The day of the week of its first day is computed
#   from the date. The weather is treated as actual years, so that
#   EnergyPlus follows the dates of the weather file, 29 February
#   included, and the holidays and special days of the weather
#   file are used. The daylight saving period is not used, so that
#   the series stay in local standard time.
# - Every Output:Variable is reported at output_frequency
#   (Timestep or Hourly).
# The model is expected to give one field per line, as EnergyPlus
# and its editors write it, and to hold one RunPeriod.
# -------------------------------------------------------------
# Inputs
#   template_file    : character. The path of the model of the
#                      part.
#   model_file       : character. The path of the model to write.
#   first_year       : integer [year]. The first year simulated.
#   last_year        : integer [year]. The last year simulated.
#   output_frequency : character. The reporting frequency of the
#                      output variables: Timestep or Hourly.
# -------------------------------------------------------------
# Outputs
#   Nothing. The model, in model_file.
# -------------------------------------------------------------
# Code outline
# 1. Read the model
# 2. Write the RunPeriod
# 3. Set the reporting frequency of the output variables
# 4. Write the model
# -------------------------------------------------------------
# Usage instructions
# write_multi_year_model(
#   template_file    = paths$model_file,
#   model_file       = paths$run_model_file,
#   first_year       = parameters$simulation$first_year,
#   last_year        = parameters$simulation$last_year,
#   output_frequency = parameters$simulation$output_frequency
# )
# -------------------------------------------------------------
write_multi_year_model <- function(template_file,
                                   model_file,
                                   first_year,
                                   last_year,
                                   output_frequency
                                   ) {

  # -------------------------------------------------------------
  # 1. Read the model
  # -------------------------------------------------------------
  {
    model_lines <- readLines(template_file, warn = FALSE)
  }

  # -------------------------------------------------------------
  # 2. Write the RunPeriod
  # find_idf_objects finds the RunPeriod of the model, which is
  # replaced by one with the years of the simulation. The names
  # of the days of the week are written in English, as EnergyPlus
  # reads them, whatever the language of the session.
  # -------------------------------------------------------------
  {
    run_periods <- find_idf_objects(
      model_lines = model_lines,
      object_type = "RunPeriod"
    )

    if (nrow(run_periods) != 1) {
      stop(paste("The model", template_file, "has", nrow(run_periods),
                 "RunPeriod objects, not 1"))
    }

    weekday <- c("Monday", "Tuesday", "Wednesday", "Thursday",
                 "Friday", "Saturday", "Sunday")[
                 as.integer(format(as.Date(sprintf("%d-01-01",
                                                   first_year)),
                                   "%u"))]

    # Each field is written on its own line, with its name as a
    # comment, as EnergyPlus writes it.
    field_values <- c(sprintf("Years_%d_%d", first_year, last_year),
                      "1", "1", first_year, "12", "31", last_year,
                      weekday, "Yes", "No", "No", "Yes", "Yes", "Yes")
    field_names  <- c("Name",
                      "Begin Month",
                      "Begin Day of Month",
                      "Begin Year",
                      "End Month",
                      "End Day of Month",
                      "End Year",
                      "Day of Week for Start Day",
                      "Use Weather File Holidays and Special Days",
                      "Use Weather File Daylight Saving Period",
                      "Apply Weekend Holiday Rule",
                      "Use Weather File Rain Indicators",
                      "Use Weather File Snow Indicators",
                      "Treat Weather as Actual")
    field_ends   <- c(rep(",", length(field_values) - 1), ";")
    run_period   <- c("  RunPeriod,",
                      sprintf("    %-36s!- %s",
                              paste0(field_values, field_ends),
                              field_names))

    model_lines <- c(model_lines[seq_len(run_periods$start - 1)],
                     run_period,
                     model_lines[-seq_len(run_periods$end)])

    rm(list = c("run_periods", "weekday", "field_values", "field_names",
                "field_ends", "run_period"))
  }

  # -------------------------------------------------------------
  # 3. Set the reporting frequency of the output variables
  # The fields of an Output:Variable are its key, its variable name
  # and its reporting frequency, the third line after its type.
  # The value of that line is replaced, and its comma or semicolon
  # and its comment are kept.
  # -------------------------------------------------------------
  {
    output_variables <- find_idf_objects(
      model_lines = model_lines,
      object_type = "Output:Variable"
    )

    if (nrow(output_variables) == 0) {
      stop(paste("The model", template_file, "has no Output:Variable"))
    }

    frequency_lines <- output_variables$start + 3

    if (any(frequency_lines > output_variables$end)) {
      stop(paste("An Output:Variable of", template_file, "has no",
                 "reporting frequency"))
    }

    model_lines[frequency_lines] <- sub("^(\\s*)[^,;!]*([,;])",
                                        paste0("\\1", output_frequency,
                                               "\\2"),
                                        model_lines[frequency_lines])

    rm(list = c("output_variables", "frequency_lines"))
  }

  # -------------------------------------------------------------
  # 4. Write the model
  # -------------------------------------------------------------
  {
    dir.create(dirname(model_file),
               recursive    = TRUE,
               showWarnings = FALSE)
    writeLines(model_lines, model_file)

    rm(list = c("model_lines"))
  }

  return(invisible(NULL))
}
