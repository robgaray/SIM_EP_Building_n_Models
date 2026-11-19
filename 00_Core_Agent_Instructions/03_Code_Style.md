# Code style

## Content of code files

Each file shall contain no more than one script or function.

The file name shall match the name of the script or function it contains. For example, `interpolate_gaps.R` contains the function `interpolate_gaps()`.

### Auxiliary functions exception

If several simple functions are used exclusively as auxiliary elements of a main function, they may be stored in a single file. In that case:

- The file header shall list all the functions contained in the file.
- The file header shall identify the parent function or script that uses these auxiliary functions.
- The file header shall describe the global purpose of the collection.
- After the file header, each individual function shall have its own header, following the standard format defined below.
- The file name shall match the name of the main (parent) function.

## Code headers

Each code file shall start with a header comment block with this structure:

```text
# -------------------------------------------------------------
# Script: Script_Name.R (alternatively: Function: ...)
# Part of the <REPOSITORY_NAME> repository
# <<REPOSITORY_URL>>
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# What the script or function does, its purpose, and how it fits
# into the overall project. Use as many lines as required to give
# a clear and concise description. If required, sub-blocks are
# possible with their own headers (for example "The model",
# "The data"), each separated by a line of dashes.
# -------------------------------------------------------------
# Inputs
# The inputs of the script or function, with their types,
# expected formats and units.
# -------------------------------------------------------------
# Outputs
# The outputs of the script or function, with their types,
# formats and units.
# -------------------------------------------------------------
# Code outline
# A high-level outline of the code structure, with its main steps
# or sections: a numbered list, bullet points, or a flowchart.
# -------------------------------------------------------------
# Usage instructions
# How to run the script or use the function, with any required
# dependencies, and example commands or function calls.
# -------------------------------------------------------------
```

`<REPOSITORY_NAME>` and `<REPOSITORY_URL>` are the name and the address of the repository, given in "Repository" in `10_Project.md`.

### Header maintenance and completeness

Every code header shall be kept aligned with the current content of the file: if a parameter, an input, an output or a step changes, the header shall be updated in the same change.

A header shall not list the scripts or functions that call the file, nor the ones the file calls. Those relations are read from the code itself, and a list kept by hand in a header goes out of date as soon as a call changes. The one exception is the parent function of a file of auxiliary functions (see "Auxiliary functions exception" above).

## Comments

### What comments describe

The code shall not refer, in code or in comments, to interim code, to agent processes or to past versions of the code. Comments describe what the analysis does.

Agents shall not introduce comments about the changes they perform. Every comment describes what a script, function or block does with the content of the file after the change, not its differences with previous versions.

### References to agent documents

The code and the documentation shall never send the reader to an agent document. This covers code, comments, file headers, the comment lines of configuration files, console messages and the text of reports, in every file of the repository outside the agent folders listed below, `CLAUDE.md` and `.claude/`: the code, the configuration, the examples and reports, the auxiliary scripts, the validation tools, `README.md` and `99_Readme/`.

An agent document is any file of these folders:

- `00_Core_Agent_Instructions/`
- `01_Instructions_to_Agents/`
- `02_Answers_from_Agents/`
- `03_Agent_Reports/`
- `04_Consolidated_Decisions/`
- `05_Notas/`

The rule also covers the names of plans, proposals, audits and diagnoses (for example `20261117_Diagnostico_Residuos.md`), and their internal numbering: parts, phases, sections or findings (for example "Parte B.4", "Fase 3" or "finding 3").

The reason is simple. Agent documents record a conversation. They are archived, renamed or deleted, and a reader of the code does not have them. A comment that sends the reader to one of them stops being useful as soon as the document moves.

When the reasoning of a plan, an audit or a rule matters to understand the code, write that reasoning in the comment itself. Describe what the code does now and why, in the present tense. When a rule of `00_Core_Agent_Instructions/` is the reason for a behavior, describe the behavior, not the rule.

The repository checks search for these references before a change is closed (see "Before closing a change" in `01_General_Rules.md`).

### Comment before calling another script or function

Immediately before any call to another script or function, a short comment shall state what is about to happen and why, not just repeat the name of what is being called. For example:

```r
# 2. Fill short gaps
# Gaps up to the maximum length of the preprocessing settings are
# filled by linear interpolation. Longer gaps stay empty, so that
# the estimation does not learn from invented values.
data_filled <- interpolate_gaps(
  data    = data_resampled,
  max_gap = parameters$preprocessing$max_gap
)
```

This applies to every call to a project function or sourced script, not only to the first call in a block.

### Lists

A list in a comment is written as bullet points, one item per line, never as items separated by commas in running text. This covers headers and comments alike: the inputs of a function, the objects a step creates, the columns a table holds, and so on.

### Length

Comments that are too long shall be split into lines. No comment line shall be longer than 80 characters, counting its indentation and its comment sign. This covers the comment lines of code files (`.R`, `.cpp`, `.py`, `.sh`) and of configuration files. A line that holds code and a comment after it shall not exceed 80 characters either: the comment then goes on its own line, before the code.

The separator line of headers and blocks keeps its own length, shorter than the limit:

```r
# -------------------------------------------------------------
```

### Blocks

All code blocks (as per the main outline) and sub-blocks (if required) shall be preceded by a comment header. The comment header shall be numbered (for example `3. xxxx` or `3.3. xxxx`) and contain a descriptive title. It shall contain a brief description of the block or sub-block and, if required, a more detailed description of its logic and purpose. If the block is further divided, the header shall contain an index of the dependent sub-blocks.

All headers shall be preceded and followed by a line of dashes for clarity, for example:

```r
# -------------------------------------------------------------
# 3.3.1. Sub-block title
# Description of the sub-block, its logic and purpose, and if
# required, an index of dependent sub-blocks.
# -------------------------------------------------------------
```

All headers shall be preceded by a blank line, and all blocks shall be separated by a blank line.

## Coding style

### Paths, libraries, functions and scripts

How the code finds its files, loads its libraries and functions, and chains its scripts is set in `07_Paths_Libraries_Functions_and_Scripts.md`.

### Parameters

Parameters shall be wrapped into sublists for better organization and readability, for example:

```r
preprocessing_parameters <- list(max_gap = 7200, ...)
```

All parameter sublists shall then be wrapped into a main list, for example:

```r
parameters <- list(
  preprocessing = preprocessing_parameters,
  periods       = period_parameters,
  plots         = plot_parameters,
  models        = model_parameters,
  ...
)
```

This structure allows an easier access to parameters (for example `parameters$preprocessing$max_gap`) and a better organization of related parameters into logical groups.

### Hardcoded values

No parameter and no threshold shall be written in the code. This covers every number that a user could legitimately want to change or would need to know in order to understand what the analysis did: time steps and maximum gap lengths, the dates of the estimation and testing periods, initial values and bounds of model parameters, significance levels and tolerances, validation ranges, the scales of the graphs and their reference lines, and seeds. It applies to the whole repository: functions, scripts and reports alike.

Such values shall live in the configuration files of `12_Config/`, and the code shall read them from there (see "Configuration files" in `04_Configuration_and_Data.md`). The self-contained folders keep theirs in their own `02_Config` (see "Self-contained folders" in `02_Repository_Structure.md`).

The same value shall never be written in two places. A value that several files need shall be read from its configuration file by each of them, and a function that receives it as an argument shall not declare a default for it: a default is a second, silent copy of the value that stops agreeing with the file as soon as one of the two changes.

Numbers that are part of the structure of a calculation are not parameters and are not covered by this rule: unit conversions (for example `/3600` to turn seconds into hours, or `(x - 32) * 5 / 9` to turn degrees Fahrenheit into degrees Celsius), and the neutral elements of an operation (0 and 1 in an initialization, an accumulator, or an interpolation endpoint).

### Indexes for loops

Loops shall use a generic index variable `CONT_XXX`, where `XXX` is a number.

### Code block modulation

Code shall be split in blocks and sub-blocks. Each block shall be wrapped by brackets. Lines with brackets for block modulation shall contain only the brackets and no other code or comments, to separate the blocks visually and improve readability. Brackets shall be indented to separate the blocks visually. Block headers are written outside the brackets.

### Removal of unused objects

All objects that are not used in the code shall be removed, to improve readability and reduce memory usage. This includes variables, functions and libraries that are not used in the script or function. Objects are removed at the end of a block or sub-block, after all the code that uses them has been executed, so that each object is available to all the code that needs it. This can be done with `rm(list = c("object_1", "object_2"))`.

All internal variables created inside scripts shall be removed after their use, so they do not remain in memory after the script ends.

### Function parametrization

Functions shall be written and called with one parameter per line, and the parameters aligned, to improve readability. The closing bracket shall be on a separate line, aligned with the first character of the line where the function starts.

### Alignment of operations

When several operations are written in a block, they shall be aligned so that all their operators are aligned, to improve readability.

## Templates

These two files follow every rule of this file and of `07_Paths_Libraries_Functions_and_Scripts.md`. A new function or script starts from them.

### Function

A file of `13_Functions/`, named after its function (here `count_gaps.R`):

```r
# -------------------------------------------------------------
# Function: count_gaps.R
# Part of the <REPOSITORY_NAME> repository
# <<REPOSITORY_URL>>
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Counts the gaps of one variable that are longer than a given
# length, so that the user knows how much of the series cannot be
# filled. A gap is a run of consecutive missing values.
# -------------------------------------------------------------
# Inputs
#   x       : numeric vector. The values of the variable.
#   time    : POSIXct vector. The time of each value of x.
#   min_gap : numeric [s]. The length from which a gap is counted.
# -------------------------------------------------------------
# Outputs
#   An integer: the number of gaps longer than min_gap.
# -------------------------------------------------------------
# Code outline
# 1. Find the runs of missing values
# 2. Count the long ones
# -------------------------------------------------------------
# Usage instructions
# long_gaps <- count_gaps(
#   x       = data$temperature,
#   time    = data$time,
#   min_gap = parameters$preprocessing$max_gap
# )
# -------------------------------------------------------------
count_gaps <- function(x,
                       time,
                       min_gap
                       ) {

  # -------------------------------------------------------------
  # 1. Find the runs of missing values
  # Each run is described by its first and its last position.
  # -------------------------------------------------------------
  {
    runs      <- rle(is.na(x))
    run_end   <- cumsum(runs$lengths)
    run_start <- run_end - runs$lengths + 1
  }

  # -------------------------------------------------------------
  # 2. Count the long ones
  # The length of a run is the time between the values around it.
  # The runs at the start or at the end of the series have no
  # value on one side, and are not counted.
  # -------------------------------------------------------------
  {
    long_gaps <- 0

    for (CONT_001 in seq_along(runs$values)) {
      {
        if (!runs$values[CONT_001] ||
            run_start[CONT_001] == 1 ||
            run_end[CONT_001] == length(x)) {
          next
        }

        gap_length <- as.numeric(difftime(time[run_end[CONT_001] + 1],
                                          time[run_start[CONT_001] - 1],
                                          units = "secs"))

        if (gap_length > min_gap) {
          long_gaps <- long_gaps + 1
        }
      }
    }

    rm(list = c("runs", "run_start", "run_end"))
  }

  return(long_gaps)
}
```

### Script

A file of `14_Scripts/`, numbered in the order `Main.R` runs it (here `05_gap_report.R`), with its own block in `Main.R`:

```r
# -------------------------------------------------------------
# Script: 05_gap_report.R
# Part of the <REPOSITORY_NAME> repository
# <<REPOSITORY_URL>>
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes a table with the number of long gaps of each numeric
# variable, so that the user can see which variables have parts of
# the series that cannot be filled.
# -------------------------------------------------------------
# Inputs
#   data       : data frame, from 02_data_loading.R
#   variables  : data frame, from 02_data_loading.R
#   paths      : list, from 01_initiation.R
#   parameters : list, from 01_initiation.R
# -------------------------------------------------------------
# Outputs
#   gap_report : data frame. One row per numeric variable, with the
#                columns:
#                - variable: the name of the variable
#                - long_gaps: the number of gaps longer than max_gap
#   The same table, in the file of paths$gap_report.
# -------------------------------------------------------------
# Code outline
# 1. Count the long gaps of each variable
# 2. Save the table
# -------------------------------------------------------------
# Usage instructions
# Run by Main.R, after 02_data_loading.R:
#   source(file.path("14_Scripts", "05_gap_report.R"))
# -------------------------------------------------------------

# -------------------------------------------------------------
# 1. Count the long gaps of each variable
# Only the numeric variables can be filled, so only they are
# counted.
# -------------------------------------------------------------
{
  numeric_variables <- variables$name[variables$type %in%
                                      c("integer", "number")]
  long_gap_counts   <- integer(length(numeric_variables))

  for (CONT_001 in seq_along(numeric_variables)) {
    {
      # count_gaps counts the gaps of this variable that the
      # preprocessing will leave empty, because they are longer
      # than max_gap.
      long_gap_counts[CONT_001] <- count_gaps(
        x       = data[[numeric_variables[CONT_001]]],
        time    = data$time,
        min_gap = parameters$preprocessing$max_gap
      )
    }
  }

  gap_report <- data.frame(
    variable  = numeric_variables,
    long_gaps = long_gap_counts
  )

  rm(list = c("numeric_variables", "long_gap_counts", "CONT_001"))
}

# -------------------------------------------------------------
# 2. Save the table
# The path comes from the table of paths, with check = 0, because
# the run creates the file.
# -------------------------------------------------------------
{
  dir.create(dirname(paths$gap_report),
             recursive    = TRUE,
             showWarnings = FALSE)

  write.csv(gap_report,
            file      = paths$gap_report,
            row.names = FALSE)
}
```

## Graphs

The rules of the graphs are in `08_Graphs.md`.
