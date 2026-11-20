# -------------------------------------------------------------
# Script: 03_download.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Downloads the ERA5 hourly series of every location from the
# Climate Data Store of Copernicus, one CSV file per location. A
# location whose file is already there is not downloaded again,
# so an interrupted run goes on where it stopped. Several
# locations are requested at the same time (parallel_requests);
# on Windows they run one by one. A location that fails is tried
# again up to max_attempts times. The run stops at the end if any
# location could not be downloaded.
# The address of the API and the personal access token are read
# from the environment variables named in the configuration
# (CDSAPI_URL and CDSAPI_KEY by default).
# -------------------------------------------------------------
# Inputs
#   locations  : data frame, from 02_locations.R
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   locations : data frame, with the column era5_file, the path of
#               the ERA5 series of each location.
#   The ERA5 series, one CSV file per location, in
#   12_Multi_Year_Data/90_Output/01_ERA5/.
# -------------------------------------------------------------
# Code outline
# 1. Read the access to the CDS
# 2. Download the locations
# 3. Report the failed locations
# -------------------------------------------------------------
# Usage instructions
# Run by 12_Multi_Year_Data/Main.R, after 02_locations.R:
#   source(file.path("12_Multi_Year_Data",
#                    "04_Scripts",
#                    "03_download.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Read the access to the CDS
# -------------------------------------------------------------
{
  api_url <- Sys.getenv(parameters$download$api_url_variable)
  api_key <- Sys.getenv(parameters$download$api_key_variable)

  if (api_url == "" || api_key == "") {
    stop(paste("Set the environment variables",
               parameters$download$api_url_variable, "and",
               parameters$download$api_key_variable,
               "with the address of the CDS API and your personal",
               "access token"))
  }

  locations$era5_file <- file.path(paths$era5_folder,
                                   paste0(locations$name, ".csv"))
  pending <- which(!file.exists(locations$era5_file))

  message(length(pending), " location(s) to download")
}

# -------------------------------------------------------------
# 2. Download the locations
# request_era5_timeseries sends the request of one location, waits
# for its job and saves its series. An error of one location is
# kept as text, so that the other locations go on.
# -------------------------------------------------------------
{
  if (.Platform$OS.type == "windows") {
    request_cores <- 1
  } else {
    request_cores <- parameters$download$parallel_requests
  }

  download_status <- parallel::mclapply(
    pending,
    function(CONT_001) {
      for (CONT_002 in seq_len(parameters$download$max_attempts)) {
        {
          outcome <- tryCatch(
            request_era5_timeseries(
              api_url          = api_url,
              api_key          = api_key,
              dataset          = parameters$download$dataset,
              variables        = strsplit(parameters$download$variables,
                                          ";", fixed = TRUE)[[1]],
              latitude         = locations$latitude[CONT_001],
              longitude        = locations$longitude[CONT_001],
              first_date       = parameters$download$first_date,
              last_date        = parameters$download$last_date,
              output_file      = locations$era5_file[CONT_001],
              poll_seconds     = parameters$download$poll_seconds,
              max_wait_minutes = parameters$download$max_wait_minutes
            ),
            error = function(e) conditionMessage(e)
          )

          if (identical(outcome, locations$era5_file[CONT_001])) {
            message("Downloaded ", locations$name[CONT_001])
            return("ok")
          }
        }
      }
      return(outcome)
    },
    mc.cores       = request_cores,
    mc.preschedule = FALSE
  )

  rm(list = c("api_url", "api_key", "request_cores"))
}

# -------------------------------------------------------------
# 3. Report the failed locations
# -------------------------------------------------------------
{
  failed <- pending[vapply(download_status,
                           function(status) !identical(status, "ok"),
                           logical(1))]

  if (length(failed) > 0) {
    stop(paste0("The ERA5 series of ", length(failed),
                " location(s) could not be downloaded:\n  ",
                paste(locations$name[failed], ":",
                      unlist(download_status)[match(failed, pending)],
                      collapse = "\n  ")))
  }

  rm(list = c("pending", "download_status", "failed"))
}
