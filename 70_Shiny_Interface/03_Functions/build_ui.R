# -------------------------------------------------------------
# Function: build_ui.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Builds the page of the Shiny interface: one tab per part of the
# repository. Each tab has, on the left, the description of the
# part, the button that runs its main script, its status and the
# last lines of its log; and on the right its sub-tabs:
# - Configuration: the files of its 02_Config/ folder, which can
#   be edited as text and saved
# - Outputs: the files of its 90_Output/ folder, with a preview of
#   images, CSV tables and text files
# - New variant (13_HVAC_Variants only): a form that asks whether
#   the apartments and the retail unit have heating and cooling,
#   and how each capacity is sized (unlimited, manual or automatic)
# - Envelope variants (20_Residential_Building only): one box per
#   envelope variant, ticked when the model is simulated with it,
#   and a button that saves the choice
# The identifiers of the elements of a tab start with its index.
# -------------------------------------------------------------
# Inputs
#   parts : data frame. The parts, with the columns folder, script,
#           title and description.
# -------------------------------------------------------------
# Outputs
#   A Shiny UI object.
# -------------------------------------------------------------
# Code outline
# 1. Form of a new HVAC variant
# 2. Choice of the envelope variants
# 3. Tab of each part
# 4. Page
# -------------------------------------------------------------
# Usage instructions
# ui <- build_ui(
#   parts = parameters$parts
# )
# -------------------------------------------------------------
build_ui <- function(parts
                     ) {

  # -------------------------------------------------------------
  # 1. Form of a new HVAC variant
  # One block of questions per system: is it on, and how is its
  # capacity sized.
  # -------------------------------------------------------------
  {
    system_block <- function(prefix, system, label) {
      shiny::wellPanel(
        shiny::h4(label),
        shiny::checkboxInput(paste0(prefix, system, "_on"),
                             "On",
                             value = TRUE),
        shiny::radioButtons(paste0(prefix, system, "_sizing"),
                            "Sizing of the capacity",
                            choices  = c("Unlimited" = "unlimited",
                                         "Manual" = "manual",
                                         "Automatic (EnergyPlus)" = "autosize"),
                            selected = "unlimited",
                            inline   = TRUE),
        shiny::numericInput(paste0(prefix, system, "_capacity"),
                            "Manual capacity per zone [W]",
                            value = 1000,
                            min   = 0)
      )
    }

    variant_form <- function(prefix) {
      shiny::tagList(
        shiny::p("Answer for the apartments and for the retail unit",
                 "whether there is heating and cooling, and how each",
                 "capacity is sized. The variant is added to",
                 "13_HVAC_Variants/02_Config/11_Variants.csv."),
        shiny::textInput(paste0(prefix, "variant_name"),
                         "Name (letters, digits, _ and -)",
                         value = "06_My_Variant"),
        shiny::textInput(paste0(prefix, "variant_description"),
                         "Description",
                         value = ""),
        shiny::fluidRow(
          shiny::column(6, system_block(prefix, "apt_heating",
                                        "Apartments: heating")),
          shiny::column(6, system_block(prefix, "apt_cooling",
                                        "Apartments: cooling"))),
        shiny::fluidRow(
          shiny::column(6, system_block(prefix, "ret_heating",
                                        "Retail unit: heating")),
          shiny::column(6, system_block(prefix, "ret_cooling",
                                        "Retail unit: cooling"))),
        shiny::actionButton(paste0(prefix, "add_variant"),
                            "Add the variant",
                            class = "btn-primary"),
        shiny::verbatimTextOutput(paste0(prefix, "variant_message"))
      )
    }
  }

  # -------------------------------------------------------------
  # 2. Choice of the envelope variants
  # One box per variant of the table of envelope variants of
  # 20_Residential_Building; the server fills them in.
  # -------------------------------------------------------------
  {
    envelope_form <- function(prefix) {
      shiny::tagList(
        shiny::p("Choose the envelope variants that the model is",
                 "simulated with. Each one is simulated with every",
                 "weather file with run = 1. Save writes the column",
                 "run of",
                 "20_Residential_Building/02_Config/14_Envelope_variants.csv."),
        shiny::actionButton(paste0(prefix, "save_envelope"),
                            "Save the choice",
                            class = "btn-primary"),
        shiny::verbatimTextOutput(paste0(prefix, "envelope_message")),
        shiny::checkboxGroupInput(paste0(prefix, "envelope_variants"),
                                  "Envelope variants",
                                  choices = character(0),
                                  width   = "100%")
      )
    }
  }

  # -------------------------------------------------------------
  # 3. Tab of each part
  # -------------------------------------------------------------
  {
    part_tabs <- lapply(seq_len(nrow(parts)), function(index) {
      prefix <- paste0("p", index, "_")

      sub_tabs <- list(
        shiny::tabPanel(
          "Configuration",
          shiny::selectInput(paste0(prefix, "config_file"),
                             "Configuration file",
                             choices = character(0),
                             width   = "100%"),
          shiny::textAreaInput(paste0(prefix, "config_text"),
                               NULL,
                               width = "100%",
                               rows  = 25),
          shiny::actionButton(paste0(prefix, "save_config"), "Save"),
          shiny::verbatimTextOutput(paste0(prefix, "config_message"))
        ),
        shiny::tabPanel(
          "Outputs",
          shiny::actionButton(paste0(prefix, "refresh_outputs"), "Refresh"),
          DT::DTOutput(paste0(prefix, "outputs")),
          shiny::h4("Preview"),
          shiny::uiOutput(paste0(prefix, "preview"))
        )
      )

      if (parts$folder[index] == "13_HVAC_Variants") {
        sub_tabs <- c(sub_tabs,
                      list(shiny::tabPanel("New variant",
                                           variant_form(prefix))))
      }

      if (parts$folder[index] == "20_Residential_Building") {
        sub_tabs <- c(sub_tabs,
                      list(shiny::tabPanel("Envelope variants",
                                           envelope_form(prefix))))
      }

      shiny::tabPanel(
        parts$title[index],
        shiny::sidebarLayout(
          shiny::sidebarPanel(
            width = 4,
            shiny::p(parts$description[index]),
            shiny::p(shiny::code(file.path(parts$folder[index],
                                           parts$script[index]))),
            shiny::actionButton(paste0(prefix, "run"),
                                "Run",
                                class = "btn-success"),
            shiny::h4(shiny::textOutput(paste0(prefix, "status"))),
            shiny::verbatimTextOutput(paste0(prefix, "log"))
          ),
          shiny::mainPanel(
            width = 8,
            do.call(shiny::tabsetPanel, sub_tabs)
          )
        )
      )
    })
  }

  # -------------------------------------------------------------
  # 4. Page
  # -------------------------------------------------------------
  {
    ui <- do.call(shiny::navbarPage,
                  c(list(title = "SIM_EP_Building_n_Models",
                         id    = "parts"),
                    part_tabs))

    rm(list = c("system_block", "variant_form", "envelope_form",
                "part_tabs"))
  }

  return(ui)
}
