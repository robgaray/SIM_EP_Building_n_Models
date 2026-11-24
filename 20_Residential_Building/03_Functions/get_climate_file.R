# -------------------------------------------------------------
# Function: get_climate_file.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Finds one file of the weather repository SIM_Reference_Climate
# (a catalogue of weather files, a weather file, or a compressed
# weather file) and returns the path of a copy of it on disk. The
# file is looked for in this order:
# 1. In the local copy of the weather repository, a folder next to
#    the root of this repository.
# 2. In the cache of weather files of the model, where an earlier
#    run left it.
# 3. At its download address, from where it is downloaded into the
#    cache, so that the next run finds it there.
# The download address is either the file itself (for example on
# GitHub), or a .zip file that holds it among other files (as the
# typical years of climate.onebuilding.org). From a .zip file,
# only the file with the name of relative_path is kept.
# A file with no download address (-) is only taken from the
# local copy or the cache. When it is in neither, the execution
# stops and asks the user to get it with the weather repository.
# A download that fails stops the execution with a message that
# names the address it was tried from.
# -------------------------------------------------------------
# Inputs
#   relative_path    : character. The path of the file inside the
#                      weather repository, with / between folders.
#   climate_folder   : character. The local copy of the weather
#                      repository.
#   cache_folder     : character. The cache of weather files of the
#                      model.
#   download_url     : character. The address the file, or a .zip
#                      file that holds it, is downloaded from; -
#                      when there is none.
#   download_timeout : numeric [s]. The longest time a download may
#                      take.
# -------------------------------------------------------------
# Outputs
#   A character: the path of the file on disk.
#   The downloaded file, in the cache, at relative_path.
# -------------------------------------------------------------
# Code outline
# 1. Look for the file in the local copy and in the cache
# 2. Download the file into the cache
# 3. Take the file out of a .zip file
# -------------------------------------------------------------
# Usage instructions
# catalogue_file <- get_climate_file(
#   relative_path    = parameters$simulation$weather_catalogue,
#   climate_folder   = paths$climate_repository_folder,
#   cache_folder     = paths$weather_cache_folder,
#   download_url     = paste0(parameters$simulation$climate_raw_url,
#                             parameters$simulation$weather_catalogue),
#   download_timeout = parameters$simulation$download_timeout
# )
# -------------------------------------------------------------
get_climate_file <- function(relative_path,
                             climate_folder,
                             cache_folder,
                             download_url,
                             download_timeout
                             ) {

  # -------------------------------------------------------------
  # 1. Look for the file in the local copy and in the cache
  # -------------------------------------------------------------
  {
    local_file <- file.path(climate_folder, relative_path)
    cache_file <- file.path(cache_folder, relative_path)

    if (file.exists(local_file)) {
      return(local_file)
    }

    if (file.exists(cache_file)) {
      return(cache_file)
    }

    if (download_url == "-") {
      stop(paste0("The weather file ", relative_path, " is not in ",
                  "the local copy of the weather repository (",
                  climate_folder, ") nor in the cache (",
                  cache_folder, "), and it has no download address. ",
                  "Clone the repository SIM_Reference_Climate next ",
                  "to this repository, and run in it:\n  ",
                  "Rscript 11_Standard_Climate_Files/Main.R"))
    }
  }

  # -------------------------------------------------------------
  # 2. Download the file into the cache
  # The download is first written with the extension .part, and
  # only renamed when it is complete, so that a cut download is
  # never taken for the file. Every warning and error of the
  # download is kept, as the cause (for example HTTP status 404)
  # may be in any of them.
  # -------------------------------------------------------------
  {
    dir.create(dirname(cache_file),
               recursive    = TRUE,
               showWarnings = FALSE)

    is_zip      <- grepl("\\.zip$", download_url, ignore.case = TRUE)
    part_file   <- paste0(cache_file, ifelse(is_zip, ".zip.part", ".part"))
    old_options <- options(timeout = download_timeout)
    on.exit(options(old_options), add = TRUE)

    message("Downloading ", download_url)
    problems <- character(0)
    result   <- tryCatch(
      withCallingHandlers(
        utils::download.file(url      = download_url,
                             destfile = part_file,
                             mode     = "wb",
                             quiet    = TRUE),
        warning = function(condition) {
          problems <<- c(problems, conditionMessage(condition))
          invokeRestart("muffleWarning")
        }
      ),
      error = function(condition) {
        problems <<- c(problems, conditionMessage(condition))
        NA
      }
    )

    if (length(problems) > 0 || is.na(result) || result != 0) {
      unlink(part_file)
      stop(paste0("The weather file ", relative_path, " is not in ",
                  "the local copy of the weather repository (",
                  climate_folder, ") nor in the cache (",
                  cache_folder, "), and it could not be downloaded ",
                  "from:\n  ", download_url, "\n  ",
                  paste(unique(problems), collapse = "\n  ")))
    }

    rm(list = c("problems", "result"))
  }

  # -------------------------------------------------------------
  # 3. Take the file out of a .zip file
  # The file of the .zip file whose name is that of relative_path
  # is extracted into a temporary folder of the cache, and moved
  # to its place. The .zip file and the temporary folder are then
  # removed. A file that is not a .zip file is only renamed.
  # -------------------------------------------------------------
  {
    if (is_zip) {
      zip_entries <- tryCatch(utils::unzip(part_file, list = TRUE)$Name,
                              error = function(condition) character(0))
      entry       <- zip_entries[basename(zip_entries) ==
                                 basename(relative_path)]

      if (length(entry) != 1) {
        unlink(part_file)
        stop(paste0("The file downloaded from ", download_url,
                    " is not a .zip file that holds ",
                    basename(relative_path)))
      }

      unzip_folder <- paste0(cache_file, ".unzip")
      utils::unzip(part_file,
                   files     = entry,
                   exdir     = unzip_folder,
                   junkpaths = TRUE)
      file.rename(file.path(unzip_folder, basename(relative_path)),
                  cache_file)
      unlink(c(part_file, unzip_folder), recursive = TRUE)

      rm(list = c("zip_entries", "entry", "unzip_folder"))
    } else {
      file.rename(part_file, cache_file)
    }

    rm(list = c("is_zip", "local_file", "part_file"))
  }

  return(cache_file)
}
