# -------------------------------------------------------------
# Function: get_climate_file.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Finds one file of the weather repository SIM_Reference_Climate
# (a catalogue of weather files or a weather file) and returns the
# path of a copy of it on disk. The file is looked for in this
# order:
# 1. In the local copy of the weather repository, a folder next to
#    the root of this repository.
# 2. In the cache of weather files of the model, where an earlier
#    run left it.
# 3. On GitHub, from where it is downloaded into the cache, so that
#    the next run finds it there.
# The large weather files of the weather repository are stored
# with Git LFS. A copy that has not been fetched with Git LFS, and
# the address of the normal files of GitHub, give a small text
# file (an LFS pointer, which starts with "version
# https://git-lfs") instead of the file itself. Such a pointer is
# never used: a local pointer is skipped, and a downloaded pointer
# is replaced by the file downloaded from the address of the LFS
# files of GitHub.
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
#   raw_url          : character. The address of the normal files
#                      of the weather repository on GitHub, ending
#                      with /.
#   lfs_url          : character. The address of the files of the
#                      weather repository stored with Git LFS on
#                      GitHub, ending with /.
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
# -------------------------------------------------------------
# Usage instructions
# catalogue_file <- get_climate_file(
#   relative_path    = parameters$simulation$weather_catalogue,
#   climate_folder   = paths$climate_repository_folder,
#   cache_folder     = paths$weather_cache_folder,
#   raw_url          = parameters$simulation$climate_raw_url,
#   lfs_url          = parameters$simulation$climate_lfs_url,
#   download_timeout = parameters$simulation$download_timeout
# )
# -------------------------------------------------------------
get_climate_file <- function(relative_path,
                             climate_folder,
                             cache_folder,
                             raw_url,
                             lfs_url,
                             download_timeout
                             ) {

  # -------------------------------------------------------------
  # 1. Look for the file in the local copy and in the cache
  # A file is usable when it exists and is not an LFS pointer.
  # -------------------------------------------------------------
  {
    is_usable <- function(file) {
      if (!file.exists(file)) {
        return(FALSE)
      }
      first_line <- readLines(file, n = 1, warn = FALSE)
      return(length(first_line) == 0 ||
             !startsWith(first_line, "version https://git-lfs"))
    }

    local_file <- file.path(climate_folder, relative_path)
    cache_file <- file.path(cache_folder, relative_path)

    if (is_usable(local_file)) {
      return(local_file)
    }

    if (is_usable(cache_file)) {
      return(cache_file)
    }
  }

  # -------------------------------------------------------------
  # 2. Download the file into the cache
  # The file is first written with the extension .part, and only
  # renamed when the download is complete, so that a cut download
  # is never taken for the file.
  # -------------------------------------------------------------
  {
    dir.create(dirname(cache_file),
               recursive    = TRUE,
               showWarnings = FALSE)

    part_file   <- paste0(cache_file, ".part")
    old_options <- options(timeout = download_timeout)
    on.exit(options(old_options), add = TRUE)

    # Every warning and error of the download is kept, as the cause
    # (for example HTTP status 404) may be in any of them.
    download <- function(url) {
      message("Downloading ", url)
      problems <- character(0)
      result   <- tryCatch(
        withCallingHandlers(
          utils::download.file(url      = url,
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
                    "from:\n  ", url, "\n  ",
                    paste(unique(problems), collapse = "\n  ")))
      }
    }

    download(paste0(raw_url, utils::URLencode(relative_path)))

    if (!is_usable(part_file)) {
      download(paste0(lfs_url, utils::URLencode(relative_path)))
    }

    if (!is_usable(part_file)) {
      unlink(part_file)
      stop(paste0("The weather file ", relative_path, " downloaded ",
                  "from ", lfs_url, " is still a Git LFS pointer"))
    }

    file.rename(part_file, cache_file)

    rm(list = c("is_usable", "local_file", "part_file", "download"))
  }

  return(cache_file)
}
