# -------------------------------------------------------------
# Function: request_era5_timeseries.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Downloads the ERA5 hourly time series of one point from the
# Climate Data Store (CDS) of Copernicus, as a CSV file. The CDS
# answers each request as a job: the request is sent, its job is
# checked every poll_seconds until it is successful, and then its
# result is downloaded. ERA5 gives the series of the cell of its
# 0.25 degree grid nearest to the point.
# The request is sent with the personal access token of the user
# in the header PRIVATE-TOKEN. The token is never written to a
# file or to the console.
# -------------------------------------------------------------
# Inputs
#   api_url          : character. The address of the CDS API.
#   api_key          : character. The personal access token.
#   dataset          : character. The ERA5 dataset of point time
#                      series.
#   variables        : character. The ERA5 variables.
#   latitude         : numeric [deg]. The latitude of the point.
#   longitude        : numeric [deg]. The longitude of the point.
#   first_date       : character. The first date (YYYY-MM-DD).
#   last_date        : character. The last date (YYYY-MM-DD).
#   output_file      : character. The path of the CSV file.
#   poll_seconds     : numeric [s]. Time between two checks.
#   max_wait_minutes : numeric [min]. Time after which the request
#                      is given up.
# -------------------------------------------------------------
# Outputs
#   The path of the CSV file. The execution stops with a message
#   if the CDS refuses the request, if its job fails, or if it
#   takes longer than max_wait_minutes.
# -------------------------------------------------------------
# Code outline
# 1. Send the request
# 2. Wait for the job
# 3. Download the result
# -------------------------------------------------------------
# Usage instructions
# request_era5_timeseries(
#   api_url          = Sys.getenv("CDSAPI_URL"),
#   api_key          = Sys.getenv("CDSAPI_KEY"),
#   dataset          = "reanalysis-era5-single-levels-timeseries",
#   variables        = c("2m_temperature", "surface_pressure"),
#   latitude         = 43.30,
#   longitude        = -2.91,
#   first_date       = "2020-12-31",
#   last_date        = "2024-01-01",
#   output_file      = "era5_bilbao.csv",
#   poll_seconds     = 5,
#   max_wait_minutes = 60
# )
# -------------------------------------------------------------
request_era5_timeseries <- function(api_url,
                                    api_key,
                                    dataset,
                                    variables,
                                    latitude,
                                    longitude,
                                    first_date,
                                    last_date,
                                    output_file,
                                    poll_seconds,
                                    max_wait_minutes
                                    ) {

  # -------------------------------------------------------------
  # 1. Send the request
  # -------------------------------------------------------------
  {
    api_url <- sub("/+$", "", api_url)

    cds_request <- function(address) {
      httr2::req_headers(httr2::request(address),
                         "PRIVATE-TOKEN" = api_key,
                         .redact         = "PRIVATE-TOKEN")
    }

    request_body <- list(
      inputs = list(
        variable    = as.list(variables),
        location    = list(longitude = longitude,
                           latitude  = latitude),
        date        = list(paste0(first_date, "/", last_date)),
        data_format = "csv"
      )
    )

    job <- httr2::resp_body_json(httr2::req_perform(
      httr2::req_body_json(
        cds_request(paste0(api_url, "/retrieve/v1/processes/", dataset,
                           "/execution")),
        request_body)))

    job_address <- paste0(api_url, "/retrieve/v1/jobs/", job$jobID)

    rm(list = c("request_body"))
  }

  # -------------------------------------------------------------
  # 2. Wait for the job
  # -------------------------------------------------------------
  {
    started <- Sys.time()

    repeat {
      {
        status <- httr2::resp_body_json(
          httr2::req_perform(cds_request(job_address)))$status

        if (status == "successful") {
          break
        }

        if (status %in% c("failed", "rejected", "dismissed", "deleted")) {
          stop(paste0("The CDS job of (", latitude, ", ", longitude,
                      ") ended as ", status))
        }

        if (difftime(Sys.time(), started, units = "mins") > max_wait_minutes) {
          stop(paste0("The CDS job of (", latitude, ", ", longitude,
                      ") took more than ", max_wait_minutes, " min"))
        }

        Sys.sleep(poll_seconds)
      }
    }

    rm(list = c("started", "status"))
  }

  # -------------------------------------------------------------
  # 3. Download the result
  # The result may come as a ZIP file with the CSV file inside, or
  # as the CSV file itself.
  # -------------------------------------------------------------
  {
    result <- httr2::resp_body_json(
      httr2::req_perform(cds_request(paste0(job_address, "/results"))))

    download_file <- tempfile(fileext = ".download")
    httr2::req_perform(httr2::request(result$asset$value$href),
                       path = download_file)

    dir.create(dirname(output_file),
               recursive    = TRUE,
               showWarnings = FALSE)

    zip_content <- tryCatch(unzip(download_file, list = TRUE),
                            error = function(e) NULL)

    if (is.null(zip_content)) {
      file.copy(download_file, output_file, overwrite = TRUE)
    } else {
      csv_name <- zip_content$Name[grepl("\\.csv$", zip_content$Name)][1]
      if (is.na(csv_name)) {
        stop("The result of the CDS holds no CSV file")
      }
      unzip(download_file,
            files = csv_name,
            exdir = tempdir())
      file.copy(file.path(tempdir(), csv_name), output_file, overwrite = TRUE)
      unlink(file.path(tempdir(), csv_name))
    }

    unlink(download_file)

    rm(list = c("result", "download_file", "zip_content", "job",
                "job_address", "cds_request"))
  }

  return(output_file)
}
