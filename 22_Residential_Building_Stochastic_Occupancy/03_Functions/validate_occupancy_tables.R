# -------------------------------------------------------------
# Function: validate_occupancy_tables.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks the tables of the stochastic occupancy:
# - household sizes: whole numbers from 1, probabilities from 0
#   to 1 that add up to 1
# - occupant profiles: student, worker, unemployed and retired,
#   each once, probabilities that add up to 1
# - presence targets: a row set for every profile and type of day
#   (telework for workers only), probabilities from 0 to 1 that
#   add up to 1 in each row, and periods that cover the day from 0
#   to 24 h without gaps or overlaps
# - retail targets: the types of day weekday, saturday and closed,
#   targets from 0 to 1, and periods that cover the day
# - apartment zones: every apartment once, and every zone of it a
#   zone of the base model
# Every failure is listed, and the execution stops with all of
# them in one message.
# -------------------------------------------------------------
# Inputs
#   household_size   : data frame. Columns occupants, probability.
#   profiles         : data frame. Columns profile, probability.
#   presence_targets : data frame. Columns profile, day_type,
#                      from_hour, to_hour, p_away, p_public,
#                      p_private.
#   retail_targets   : data frame. Columns day_type, from_hour,
#                      to_hour, target.
#   apartment_zones  : data frame. Columns apartment, public_zone,
#                      private_zone.
#   model_zones      : character. The zones of the base model.
# -------------------------------------------------------------
# Outputs
#   Nothing. The execution stops with a message on any failure.
# -------------------------------------------------------------
# Code outline
# 1. Check the household sizes and the profiles
# 2. Check the presence targets
# 3. Check the retail targets
# 4. Check the apartment zones
# 5. Stop if anything failed
# -------------------------------------------------------------
# Usage instructions
# validate_occupancy_tables(
#   household_size   = parameters$household_size,
#   profiles         = parameters$occupant_profiles,
#   presence_targets = parameters$presence_targets,
#   retail_targets   = parameters$retail_targets,
#   apartment_zones  = parameters$apartment_zones,
#   model_zones      = model_zones
# )
# -------------------------------------------------------------
validate_occupancy_tables <- function(household_size,
                                      profiles,
                                      presence_targets,
                                      retail_targets,
                                      apartment_zones,
                                      model_zones
                                      ) {

  # -------------------------------------------------------------
  # 1. Check the household sizes and the profiles
  # A sum of probabilities is accepted within 1e-6 of 1, to allow
  # for the rounding of the decimals of the files.
  # -------------------------------------------------------------
  {
    failures <- character(0)

    check_probabilities <- function(values, label) {
      found <- character(0)
      if (!is.numeric(values) || any(is.na(values)) ||
          any(values < 0 | values > 1)) {
        found <- c(found, paste("probabilities of", label,
                                "are not numbers from 0 to 1"))
      } else if (abs(sum(values) - 1) > 1e-6) {
        found <- c(found, paste("probabilities of", label,
                                "do not add up to 1"))
      }
      return(found)
    }

    if (!is.numeric(household_size$occupants) ||
        any(household_size$occupants < 1) ||
        any(household_size$occupants != round(household_size$occupants)) ||
        any(duplicated(household_size$occupants))) {
      failures <- c(failures,
                    "household occupants are not distinct whole numbers from 1")
    }

    failures <- c(failures,
                  check_probabilities(household_size$probability,
                                      "the household sizes"),
                  check_probabilities(profiles$probability,
                                      "the occupant profiles"))

    profile_names <- c("student", "worker", "unemployed", "retired")

    if (!setequal(profiles$profile, profile_names) ||
        any(duplicated(profiles$profile))) {
      failures <- c(failures,
                    paste("the occupant profiles shall be",
                          paste(profile_names, collapse = ", "),
                          "each once"))
    }
  }

  # -------------------------------------------------------------
  # 2. Check the presence targets
  # -------------------------------------------------------------
  {
    check_periods <- function(from_hour, to_hour, label) {
      order_rows <- order(from_hour)
      from_hour  <- from_hour[order_rows]
      to_hour    <- to_hour[order_rows]
      if (from_hour[1] != 0 || to_hour[length(to_hour)] != 24 ||
          any(to_hour <= from_hour) ||
          any(head(to_hour, -1) != from_hour[-1])) {
        return(paste("the periods of", label,
                     "do not cover 0 to 24 h without gaps or overlaps"))
      }
      return(character(0))
    }

    needed_sets <- rbind(
      expand.grid(profile  = profile_names,
                  day_type = c("workday", "free"),
                  stringsAsFactors = FALSE),
      data.frame(profile  = "worker",
                 day_type = "telework",
                 stringsAsFactors = FALSE)
    )

    for (CONT_001 in seq_len(nrow(needed_sets))) {
      {
        set_label <- paste(needed_sets$profile[CONT_001],
                           needed_sets$day_type[CONT_001])
        set_rows  <- presence_targets$profile == needed_sets$profile[CONT_001] &
                     presence_targets$day_type == needed_sets$day_type[CONT_001]

        if (!any(set_rows)) {
          failures <- c(failures,
                        paste("no presence targets for", set_label))
          next
        }

        failures <- c(failures,
                      check_periods(presence_targets$from_hour[set_rows],
                                    presence_targets$to_hour[set_rows],
                                    set_label))
      }
    }

    extra_sets <- unique(paste(presence_targets$profile,
                               presence_targets$day_type))
    extra_sets <- setdiff(extra_sets,
                          paste(needed_sets$profile, needed_sets$day_type))
    failures   <- c(failures,
                    sprintf("presence targets for an unknown profile or day type: %s",
                            extra_sets))

    target_values <- as.matrix(presence_targets[c("p_away", "p_public",
                                                  "p_private")])

    if (!is.numeric(target_values) || any(is.na(target_values)) ||
        any(target_values < 0 | target_values > 1)) {
      failures <- c(failures,
                    "presence targets are not numbers from 0 to 1")
    } else {
      bad_rows <- which(abs(rowSums(target_values) - 1) > 1e-6)
      failures <- c(failures,
                    sprintf("presence targets of row %d do not add up to 1",
                            bad_rows))
    }

    rm(list = c("needed_sets", "extra_sets", "target_values", "CONT_001"))
  }

  # -------------------------------------------------------------
  # 3. Check the retail targets
  # -------------------------------------------------------------
  {
    for (CONT_002 in c("weekday", "saturday", "closed")) {
      {
        set_rows <- retail_targets$day_type == CONT_002

        if (!any(set_rows)) {
          failures <- c(failures,
                        paste("no retail targets for", CONT_002))
          next
        }

        failures <- c(failures,
                      check_periods(retail_targets$from_hour[set_rows],
                                    retail_targets$to_hour[set_rows],
                                    paste("retail", CONT_002)))
      }
    }

    if (!is.numeric(retail_targets$target) ||
        any(retail_targets$target < 0 | retail_targets$target > 1)) {
      failures <- c(failures, "retail targets are not numbers from 0 to 1")
    }

    if (any(retail_targets$target[retail_targets$day_type == "closed"] != 0)) {
      failures <- c(failures, "retail targets of closed days are not 0")
    }

    rm(list = c("CONT_002"))
  }

  # -------------------------------------------------------------
  # 4. Check the apartment zones
  # -------------------------------------------------------------
  {
    failures <- c(failures,
                  sprintf("apartment written twice: %s",
                          unique(apartment_zones$apartment[
                            duplicated(apartment_zones$apartment)])))

    apartment_zone_names <- c(apartment_zones$public_zone,
                              apartment_zones$private_zone)

    failures <- c(failures,
                  sprintf("zone written twice in the apartment zones: %s",
                          unique(apartment_zone_names[
                            duplicated(toupper(apartment_zone_names))])),
                  sprintf("zone not in the base model: %s",
                          apartment_zone_names[
                            !toupper(apartment_zone_names) %in%
                            toupper(model_zones)]))

    rm(list = c("apartment_zone_names"))
  }

  # -------------------------------------------------------------
  # 5. Stop if anything failed
  # -------------------------------------------------------------
  {
    if (length(failures) > 0) {
      stop(paste0("Validation of the occupancy tables failed:\n  ",
                  paste(failures, collapse = "\n  ")))
    }
  }

  return(invisible(NULL))
}
