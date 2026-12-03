# Paths, libraries, functions and scripts

This file sets how the code finds its files, loads its libraries and functions, and chains its scripts. It uses the folder names of a light project (see "Light and heavy projects" in `02_Repository_Structure.md`). In a heavy project, each part applies these rules on its own, with its own folders (`02_Config` instead of `12_Config`, and so on), its own `Main.R` and its own initiation script. In a repository that keeps older folder names, `10_Project.md` gives the folder that plays each role.

`14_Scripts/01_initiation.R` does the first three, in this order: paths, functions, configuration and libraries. `Main.R` does the last one.

## Paths

Every file and folder that the analysis reads or writes is listed in the table of paths, `12_Config/05_File_paths.csv`. The code never writes a path of its own. The only exceptions are the table itself and the two functions that read it (`read_config_table()` and `build_paths()`), which `01_initiation.R` loads by name, because they are needed before the table can be read.

Each row of the table has a key, a path relative to the root of the repository, with `/` between folders, and a `check` field: 1 when the file or folder must exist before the run starts, and 0 for what the run itself creates. For example:

```text
key,path,check
-,-(text),-(boolean 0/1)
input_data,11_Input/input_data.rds,1
preprocessed_data,19_Output/02_Data/data_preprocessed.rds,0
```

`build_paths()` turns the table into a single list named `paths`, rebuilding each path with `file.path()`. Before anything else runs, it checks the paths marked with `check` = 1, and stops the execution with a message that lists every one that is missing.

The code reads a path from the list by its key, and never builds one by pasting text:

```r
data <- readRDS(paths$input_data)
```

A new file gets a new row in the table, in the same change that adds the code that uses it. The folders that the run creates are created where they are written:

```r
dir.create(dirname(paths$preprocessed_data),
           recursive    = TRUE,
           showWarnings = FALSE)
```

The working directory is the root of the repository: the one that the RStudio project of the repository (`10_Project.md`) sets, or the one where `Rscript Main.R` is run.

## Libraries

The R libraries are listed in `12_Config/00_Libraries.txt`, one per line, with a comment that says what each one is used for. Only the libraries that the code actually calls are listed. The SessionStart hook reads the same file to install them in cloud sessions.

`01_initiation.R` goes through the list, checks each library with `requireNamespace()`, installs the missing ones, and loads them with `library()`. The installation settings are in `12_Config/06_Computing.csv`:

```text
parameter,value,unit
cran_repository,https://cloud.r-project.org,-(text)
library_folder,,-(text)
```

- `cran_repository`: the CRAN mirror the libraries are installed from. The hook reads it too.
- `library_folder`: empty, the main library directory is used. On a machine where that directory cannot be written (for example a supercomputer), it names a folder of the user, which is put first in the library paths, so that the libraries are installed and loaded there. The code does not change.

A new library gets a line, with its comment, in `00_Libraries.txt`, in the same change that adds the code that calls it. A library that the code no longer calls is removed from the file. The code never calls `install.packages()` or `library()` outside `01_initiation.R`, apart from the auxiliary scripts, which load their own (see "Auxiliary scripts" below).

## Functions

Each function lives in its own file of `13_Functions/`, named after it (see "Content of code files" in `03_Code_Style.md`). The functions that build a model are kept in `15_Models/`.

`01_initiation.R` loads every file of `13_Functions/`, of `15_Models/` and of their subfolders in the global environment:

```r
function_files <- list.files(c(paths$functions_folder,
                               paths$models_folder),
                             pattern    = "\\.R$",
                             recursive  = TRUE,
                             full.names = TRUE)

for (CONT_001 in seq_along(function_files)) {
  {
    source(function_files[CONT_001])
  }
}
```

So a new function needs no other change to be loaded: it is enough to write its file in `13_Functions/`, or in `15_Models/` for a model. It is then called by name, with one argument per line and a comment before the call (see "Comment before calling another script or function" in `03_Code_Style.md`):

```r
# fill_gaps fills the gaps of this variable that are not longer
# than max_gap, so that the later steps work on a regular series.
data_filled$temperature <- fill_gaps(
  x       = data$temperature,
  time    = data$time,
  max_gap = parameters$preprocessing$max_gap
)
```

A function receives everything it needs as arguments and returns its result. It never reads `paths` or `parameters` from the global environment, and it never declares a default for a value of the configuration.

The global environment is the handiest for an interactive analysis in RStudio. If the code grows much, the functions shall move to an environment of their own, so that they do not mix with the objects of the user. That is a separate change, which the user decides. The loading would then become, for example:

```r
analysis_functions <- new.env()
source(function_files[CONT_001], local = analysis_functions)
```

## Scripts

`Main.R`, at the root, is the single entry point. It runs the scripts of `14_Scripts/` in the order of their numbers, each in its own numbered block with a comment that says what the script does:

```r
# -------------------------------------------------------------
# 3. Gap filling
# 03_gap_filling.R brings the data to a regular time step, fills
# the short gaps and saves the result.
# -------------------------------------------------------------
{
  source(file.path("14_Scripts", "03_gap_filling.R"), echo = TRUE)
}
```

Scripts and functions are always sourced with a path built by `file.path()`, one folder per argument.

A script works in the global environment. It reads the objects that the earlier scripts left there (`paths`, `parameters`, `data`, and so on), and leaves there the objects that the later scripts need. Its header lists both under "Inputs" and "Outputs". It removes every other object it creates when it no longer needs it.

A new step of the analysis is a new numbered script in `14_Scripts/`, with its own block in `Main.R`. When it must go between two existing scripts, the scripts after it are renumbered in the same change.

What a later step, or a later session, needs from a script is saved to a file of `19_Output/`, whose path is in the table of paths, with `saveRDS()`, and read back with `readRDS()`. The R session (`.RData`) is never saved.

## Auxiliary scripts

An auxiliary script of `70_*/` to `79_*/` is self-contained (see "Self-contained folders" in `02_Repository_Structure.md`). `Main.R` never runs it, and it does not use `paths`, `parameters` or the functions of `13_Functions/`. It builds its own paths from the root of the repository, loads its own libraries, and keeps its functions in its own `03_Functions`. It is run from the root of the repository:

```bash
Rscript 70_Tool_Name/Tool_Name.R
```
