# -------------------------------------------------------------
# Function: build_server.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the server of the Shiny interface. For each part:
# - Run starts its main script in the background
#   (run_part_script), unless it is already running; its status and
#   the last lines of its log are refreshed every refresh_seconds
#   (read_run_status)
# - the configuration files of its 02_Config/ folder are listed;
#   the selected one is shown as text, and Save writes the edited
#   text back to it
# - the files of its 90_Output/ folder are listed with their size
#   and date; the selected one is previewed: images as images, CSV
#   files as a table of their first preview_rows rows, and other
#   text files as text
# - for 13_HVAC_Variants, Add the variant appends a line to its
#   table of variants (build_variant_line)
# - for 20_Residential_Building, the envelope variants are shown as
#   boxes ticked when their run is 1, and Save the choice writes
#   their run (set_envelope_variant_runs)
# -------------------------------------------------------------
# Inputs
#   parts       : data frame. The parts, with the columns folder and
#                 script.
#   settings    : list. The interface parameters, with the elements
#                 log_lines, refresh_seconds and preview_rows.
#   root_folder : character. The root of the repository.
#   log_folder  : character. The folder of the logs.
# -------------------------------------------------------------
# Outputs
#   A Shiny server function.
# -------------------------------------------------------------
# Code outline
# 1. Server of one part
# 2. Server of every part
# -------------------------------------------------------------
# Usage instructions
# server <- build_server(
#   parts       = parameters$parts,
#   settings    = parameters$interface,
#   root_folder = ".",
#   log_folder  = paths$log_folder
# )
# -------------------------------------------------------------
build_server <- function(parts,
                         settings,
                         root_folder,
                         log_folder
                         ) {

  # -------------------------------------------------------------
  # 1. Server of one part
  # -------------------------------------------------------------
  {
    part_server <- function(index, input, output, session) {
      prefix        <- paste0("p", index, "_")
      folder        <- file.path(root_folder, parts$folder[index])
      config_folder <- file.path(folder, "02_Config")
      output_folder <- file.path(folder, "90_Output")
      log_file      <- file.path(log_folder,
                                 paste0(parts$folder[index], ".log"))
      id            <- function(name) paste0(prefix, name)

      # 1.1. Run and status
      run_state <- shiny::reactivePoll(
        settings$refresh_seconds * 1000,
        session,
        checkFunc = function() {
          if (file.exists(log_file)) file.mtime(log_file) else 0
        },
        valueFunc = function() {
          read_run_status(log_file  = log_file,
                          log_lines = settings$log_lines)
        })

      shiny::observeEvent(input[[id("run")]], {
        if (run_state()$status == "running") {
          shiny::showNotification("The script is already running")
          return()
        }
        # run_part_script starts the script in the background.
        run_part_script(
          root_folder = root_folder,
          script      = file.path(parts$folder[index], parts$script[index]),
          log_file    = log_file
        )
        shiny::showNotification(paste("Started", parts$folder[index]))
      })

      output[[id("status")]] <- shiny::renderText({
        paste("Status:", run_state()$status)
      })

      output[[id("log")]] <- shiny::renderText({
        paste(run_state()$tail, collapse = "\n")
      })

      # 1.2. Configuration files
      shiny::observe({
        config_files <- sort(list.files(config_folder,
                                        pattern = "\\.(csv|txt)$"))
        shiny::updateSelectInput(session, id("config_file"),
                                 choices = config_files)
      })

      shiny::observeEvent(input[[id("config_file")]], {
        file <- file.path(config_folder, input[[id("config_file")]])
        if (nzchar(input[[id("config_file")]]) && file.exists(file) &&
            !dir.exists(file)) {
          shiny::updateTextAreaInput(
            session, id("config_text"),
            value = paste(readLines(file, warn = FALSE), collapse = "\n"))
        }
      })

      shiny::observeEvent(input[[id("save_config")]], {
        if (!nzchar(input[[id("config_file")]])) {
          return()
        }
        file <- file.path(config_folder, input[[id("config_file")]])
        writeLines(strsplit(input[[id("config_text")]], "\n")[[1]], file)
        output[[id("config_message")]] <- shiny::renderText(
          paste("Saved", file, format(Sys.time(), "%H:%M:%S")))
      })

      # 1.3. Outputs
      output_table <- shiny::reactive({
        input[[id("refresh_outputs")]]
        run_state()
        files <- list.files(output_folder, recursive = TRUE)
        files <- files[!basename(files) %in% c(".gitkeep", ".gitignore")]
        info  <- file.info(file.path(output_folder, files))
        data.frame(file     = files,
                   size_kB  = round(info$size / 1024, 1),
                   modified = format(info$mtime, "%Y-%m-%d %H:%M"),
                   stringsAsFactors = FALSE)
      })

      output[[id("outputs")]] <- DT::renderDT({
        DT::datatable(output_table(),
                      selection = "single",
                      options   = list(pageLength = 10))
      })

      output[[id("preview")]] <- shiny::renderUI({
        selected <- input[[paste0(id("outputs"), "_rows_selected")]]
        if (length(selected) == 0) {
          return(shiny::p("Select a file to preview it."))
        }
        file <- file.path(output_folder, output_table()$file[selected])
        if (grepl("\\.(jpg|jpeg|png)$", file, ignore.case = TRUE)) {
          output[[id("image")]] <- shiny::renderImage(
            list(src = file, width = "100%"), deleteFile = FALSE)
          return(shiny::imageOutput(id("image"), height = "auto"))
        }
        if (grepl("\\.csv$", file, ignore.case = TRUE)) {
          output[[id("csv")]] <- DT::renderDT(
            DT::datatable(utils::read.csv(file,
                                          comment.char = "#",
                                          nrows = settings$preview_rows,
                                          check.names = FALSE),
                          options = list(scrollX = TRUE, pageLength = 10)))
          return(DT::DTOutput(id("csv")))
        }
        if (file.info(file)$size > 5e6) {
          return(shiny::p("The file is too large to preview."))
        }
        shiny::pre(paste(utils::head(readLines(file, warn = FALSE),
                                     settings$preview_rows),
                         collapse = "\n"))
      })

      # 1.4. Envelope variants of the residential building
      if (parts$folder[index] == "20_Residential_Building") {
        variants_file <- file.path(config_folder,
                                   "14_Envelope_variants.csv")

        shiny::observe({
          input[[id("save_config")]]
          # read_config_table reads the variants and their run.
          variants <- read_config_table(file = variants_file)
          shiny::updateCheckboxGroupInput(
            session, id("envelope_variants"),
            choices  = variants$variant,
            selected = variants$variant[variants$run == 1])
        })

        shiny::observeEvent(input[[id("save_envelope")]], {
          message_text <- tryCatch({
            # set_envelope_variant_runs writes the column run of the
            # table of variants.
            run_count <- set_envelope_variant_runs(
              variants_file = variants_file,
              selected      = input[[id("envelope_variants")]]
            )
            paste("Saved", variants_file, ":", run_count,
                  "variant(s) with run = 1")
          }, error = function(e) paste("Not saved:", conditionMessage(e)))
          output[[id("envelope_message")]] <- shiny::renderText(message_text)
        })
      }

      # 1.5. New HVAC variant
      if (parts$folder[index] == "13_HVAC_Variants") {
        shiny::observeEvent(input[[id("add_variant")]], {
          systems <- lapply(
            c(apt_heating = "apt_heating", apt_cooling = "apt_cooling",
              ret_heating = "ret_heating", ret_cooling = "ret_cooling"),
            function(system) {
              list(on       = input[[id(paste0(system, "_on"))]],
                   sizing   = input[[id(paste0(system, "_sizing"))]],
                   capacity = input[[id(paste0(system, "_capacity"))]])
            })
          variants_file <- file.path(config_folder, "11_Variants.csv")
          message_text <- tryCatch({
            # build_variant_line checks the answers and builds the
            # line of the table of variants.
            variant_line <- build_variant_line(
              name        = input[[id("variant_name")]],
              description = input[[id("variant_description")]],
              systems     = systems
            )
            existing <- sub(",.*$", "",
                            readLines(variants_file, warn = FALSE))
            if (input[[id("variant_name")]] %in% existing) {
              stop("A variant with that name already exists")
            }
            cat(variant_line, "\n", file = variants_file, append = TRUE,
                sep = "")
            paste("Added to", variants_file, ":", variant_line,
                  "\nRun the part to write its model.")
          }, error = function(e) paste("Not added:", conditionMessage(e)))
          output[[id("variant_message")]] <- shiny::renderText(message_text)
        })
      }
    }
  }

  # -------------------------------------------------------------
  # 2. Server of every part
  # -------------------------------------------------------------
  {
    server <- function(input, output, session) {
      for (CONT_001 in seq_len(nrow(parts))) {
        {
          local({
            index <- CONT_001
            part_server(index, input, output, session)
          })
        }
      }
    }
  }

  return(server)
}
