# Structure of the repository

The repository is a heavy project: each EnergyPlus building model is a part of its own, which runs on its own. Only the documentation is shared. The weather files are kept in a separate repository, `SIM_Reference_Climate` (<https://github.com/robgaray/SIM_Reference_Climate>).

## Shared folders

- `99_Readme/`: one readme folder per process, with the same number and name as its folder (for example `99_Readme/20_Residential_Building/`).

There is no shared code and no shared postprocessing. Everything a model needs, apart from the weather files, is inside its own folder.

## Weather files

The weather files come from the repository `SIM_Reference_Climate`, at the same paths as in that repository:

- `11_Standard_Climate_Files/00_Weather_files.csv`: the catalogue of the typical years (TMYx and the SWEC file of Bilbao). The files themselves are not stored in that repository, because of their licence: its script `11_Standard_Climate_Files/Main.R` downloads them into `11_Standard_Climate_Files/90_Output/<name>/<name>.epw`. Each row gives, in `source_url`, the `.zip` file of climate.onebuilding.org that holds the `.epw` file, or `-` when there is none (the SWEC file). Used by cases 20 and 22.
- `12_Multi_Year_Data/90_Output/02_Weather/`: the ten-year files (ERA5, 2016 to 2025, with leap days) of 20 locations, compressed with gzip (`<name>/<name>.epw.gz`), listed in `00_Weather_files.csv` of that folder. Used by case 21.

Each model finds the catalogue and the selected weather files with `get_climate_file()` (one copy in the `03_Functions/` of each model):

1. In the local copy of the weather repository, the folder `../SIM_Reference_Climate` (key `climate_repository_folder` of the table of paths).
2. In the cache of the model, `01_Input/Weather_cache/` (key `weather_cache_folder`), which git ignores, at the same path as in the weather repository.
3. Downloaded into the cache. The catalogue, and the `.epw.gz` files of case 21, come from GitHub, at the address `climate_raw_url` of `02_Config/10_Simulation.csv`. The typical years of cases 20 and 22 come from the `.zip` file of their `source_url`, from which only the `.epw` file is kept. A file with no address (`-`) stops the run and asks to run `11_Standard_Climate_Files/Main.R` in a local copy of the weather repository. A failed download stops the run with the address it was tried from.

## Folder of a model

Each model has a numbered folder of its own, from `20_` on (`20_Residential_Building/`, then `21_...`, `22_...`, and so on), with:

- `Main.R`: the entry point of the model, run from the root of the repository (`Rscript 20_Residential_Building/Main.R`).
- `01_Input/`: inputs of this model only. `01_Input/Weather_cache/` holds the weather files downloaded from GitHub or climate.onebuilding.org.
- `02_Config/`: the configuration of the model, with its table of paths.
- `03_Functions/`: the functions of the model, one per file.
- `04_Scripts/`: the scripts, in the order `Main.R` runs them: the simulation with EnergyPlus and the treatment of its results.
- `05_Models/`: the EnergyPlus model (`.idf`).
- `90_Output/`: the results of the simulation and of their treatment. Not committed.

## Models

| Folder | Model | Status |
| --- | --- | --- |
| `20_Residential_Building/` | Residential building in Bilbao (CTE zone C1), `Residential_Building.idf` | Ready; run with EnergyPlus 26.1. |
| `21_Residential_Building_Multi_Year/` | The building of case 20 (`Residential_Building_Multi_Year.idf`) simulated over the real years `first_year` to `last_year` of `02_Config/10_Simulation.csv` (2023 to 2025 by default), as actual years with leap days, with the ten-year ERA5 weather files cut to those years | Ready; run with EnergyPlus 26.1 for Bilbao, Sevilla and Helsinki, 2023 to 2025. |
| `22_Residential_Building_Stochastic_Occupancy/` | The building of case 20 (`Residential_Building_Base.idf`) with stochastic occupancy schedules, drawn in R and read by the model as `Schedule:File` objects | Ready. |

## Code of a model

`20_Residential_Building/Main.R` runs, in order:

1. `01_initiation.R`: paths, functions, configuration and its validation, libraries.
2. `02_weather_selection.R`: the weather files with `run = 1` in `02_Config/11_Weather_selection.csv`, checked against the catalogue `11_Standard_Climate_Files/00_Weather_files.csv` of the weather repository, and found or downloaded with `get_climate_file()`.
3. `03_simulation.R`: checks the EnergyPlus program and the version of the model, and runs EnergyPlus once per weather file, several at a time, into `90_Output/01_Raw/<weather file>/`.
4. `04_results.R`: for each run that ended well, keeps the output variables of `02_Config/12_Output_variables.csv`, checks their ranges, and writes `90_Output/02_Series/<weather file>.csv` and `.rds`, the tables of EnergyPlus and a row of `90_Output/03_Summary/annual_summary.csv`, with the warnings, severe errors and fatal errors that `count_energyplus_errors()` counts in the `eplusout.err` of the run before its folder may be removed. It names in the console each run with severe errors, and stops at the end if any run failed.

## 13_HVAC_Variants

`13_HVAC_Variants/Main.R` runs `01_initiation.R` (configuration `10_Generation.csv` and `11_Variants.csv`, checked by `validate_variants`) and `02_variants.R`, which writes one model per variant with `build_hvac_variant`, from `20_Residential_Building/05_Models/Residential_Building.idf`, into `90_Output/`.

## 70_Shiny_Interface

`70_Shiny_Interface/Shiny_Interface.R` reads its configuration (`10_Interface.csv`, `11_Parts.csv`), builds the page (`build_ui`) and its behaviour (`build_server`), and starts the interface. Each part is run with `run_part_script`, in a separate R process, and its status is read from its log with `read_run_status`.

## Code of case 21

As case 20, with these differences:

- `02_weather_selection.R` takes the ten-year files (`.epw.gz`) of the catalogue `12_Multi_Year_Data/90_Output/02_Weather/00_Weather_files.csv` of the weather repository, and cuts each one to the years `first_year` to `last_year` of `02_Config/10_Simulation.csv` with `cut_epw_years()`, into `90_Output/00_Model/Weather/`. `cut_epw_years()` reads the compressed file directly, so no full uncompressed copy is written. The cut file keeps the leap days, says so in its header, and its `DATA PERIODS` gives the cut dates.
- `03_simulation.R` first writes `90_Output/00_Model/Residential_Building_Multi_Year_run.idf` with `write_multi_year_model()`: a RunPeriod from 1 January of `first_year` to 31 December of `last_year`, with the day of the week of its first day, `Treat Weather as Actual` and `Use Weather File Holidays and Special Days` set to `Yes`, and every `Output:Variable` reported at `output_frequency` (`Timestep` or `Hourly`).
- `04_results.R` reads the years of the run, leap days included, and gives the annual summary of each year. With `keep_raw_output` = 0, it removes the cut weather file with the files of EnergyPlus.

## Code of case 22

`22_Residential_Building_Stochastic_Occupancy/Main.R` runs, in order:

1. `01_initiation.R`: as in case 20, plus the configuration of the occupancy (`13_Occupancy.csv` to `20_Plots.csv`), checked against the zones and the time step of the base model.
2. `02_occupancy_profiles.R`: calendar, households and occupants, vacations, types of day, Markov chains of the occupants and of the retail unit, and the occupancy schedule of each zone, saved in `90_Output/00_Occupancy/`.
3. `03_stochastic_model.R`: writes `90_Output/00_Occupancy/Residential_Building_Stochastic.idf` from the base model, with the schedules as `Schedule:File` objects.
4. `04_occupancy_figures.R`: graphs of the occupancy in `90_Output/04_Figures/`.
5. to 7. `05_weather_selection.R`, `06_simulation.R`, `07_results.R`: as steps 2 to 4 of case 20, with the model written in step 3.

## Relations between the folders

```
SIM_Reference_Climate (local copy), GitHub or climate.onebuilding.org
        │ ──> <case>/01_Input/Weather_cache/ (only when downloaded)
        │ .epw (case 21: .epw.gz, cut to its years)
        ├─> EnergyPlus ─> <case>/90_Output/
<case>/05_Models/*.idf ──┘
```
