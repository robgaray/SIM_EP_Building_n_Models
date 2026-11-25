# Structure of the repository

The repository is a heavy project: each EnergyPlus building model is a part of its own, which runs on its own. Only the documentation and the input folder of weather files are shared.

## Shared folders

- `11_Weather_Files/`: the weather files, which the user copies there by hand (see "Weather files" below).
- `99_Readme/`: one readme folder per process, with the same number and name as its folder (for example `99_Readme/20_Residential_Building/`).

There is no shared code and no shared postprocessing. Everything a model needs, apart from the weather files, is inside its own folder.

## Weather files

The weather files are not downloaded by the code. The user copies them into `11_Weather_Files/`, at the root of the repository:

- `01_Typical_Years/`: typical-year files (`.epw`), used by cases 20 and 22 (key `typical_weather_folder` of their table of paths).
- `02_Multi_Year/`: files of several real years, compressed with gzip (`.epw.gz`) or not (`.epw`), used by case 21 (key `multi_year_weather_folder`).

Each file is in a folder of its own, `<name>/<name>.epw` or `<name>/<name>.epw.gz`, as the independent repository `SIM_Reference_Climate` (<https://github.com/robgaray/SIM_Reference_Climate>) writes them, or directly in the folder, `<name>.epw`. The extensions accepted by each case are `weather_extensions` of its `02_Config/10_Simulation.csv`.

Git ignores the content of both folders, apart from their `.gitkeep` and `.gitignore` files and one example: the ten-year ERA5 file of Bilbao, `02_Multi_Year/ESP_PV_Bilbao.AP.080250_ERA5.2016-2025/ESP_PV_Bilbao.AP.080250_ERA5.2016-2025.epw.gz`.

Each model lists the weather files it is simulated with in `02_Config/11_Weather_selection.csv`, by name. `select_weather_runs()` (one copy in the `03_Functions/` of each model) checks the selection, finds each selected file, and reads its city and time zone from its `LOCATION` line with `read_epw_location()`. A selected file that is missing stops the run, with every missing file and the folder to copy it into.

## Folder of a model

Each model has a numbered folder of its own, from `20_` on (`20_Residential_Building/`, then `21_...`, `22_...`, and so on), with:

- `Main.R`: the entry point of the model, run from the root of the repository (`Rscript 20_Residential_Building/Main.R`).
- `01_Input/`: inputs of this model only, when needed.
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
2. `02_weather_selection.R`: the weather files with `run = 1` in `02_Config/11_Weather_selection.csv`, found in `11_Weather_Files/01_Typical_Years/` with `select_weather_runs()`.
3. `03_simulation.R`: checks the EnergyPlus program and the version of the model; sizes the heating and cooling capacities for each weather file and writes its model, `90_Output/00_Model/<weather file>.idf` (see "Sizing of the heating and cooling" below); and runs EnergyPlus once per weather file, with its model, several at a time, into `90_Output/01_Raw/<weather file>/`.
4. `04_results.R`: for each run that ended well, keeps the output variables of `02_Config/12_Output_variables.csv`, checks their ranges, and writes `90_Output/02_Series/<weather file>.csv` and `.rds`, the tables of EnergyPlus and a row of `90_Output/03_Summary/annual_summary.csv`, with the degree-days and the capacities of the run, the warnings, severe errors and fatal errors that `count_energyplus_errors()` counts in the `eplusout.err` of the run before its folder may be removed. It names in the console each run with severe errors, and stops at the end if any run failed.

## Sizing of the heating and cooling

Each case has one copy of three functions in its `03_Functions/`, and its settings in `02_Config/13_HVAC_Sizing.csv` (`22_HVAC_Sizing.csv` in case 22):

- `compute_degree_days()`: the annual heating and cooling degree-days of a weather file, from the daily mean of its dry-bulb temperature (base 15 °C). In case 21, the mean over every complete year of the multi-year file.
- `compute_hvac_capacities()`: the capacity of each system sized from the degree-days (`degree_days`), as coefficient · DD^exponent rounded up to the next 500 W, or NA when the system keeps the capacity of the model (`model`).
- `set_hvac_capacities()`: writes the copy of the model with those capacities, in the `ZoneHVAC:IdealLoadsAirSystem` objects (with `find_idf_objects()`), keeps the ratio of the cooling air flow to the cooling capacity of the retail unit, and returns the capacities of the copy.

## 13_HVAC_Variants

`13_HVAC_Variants/Main.R` runs `01_initiation.R` (configuration `10_Generation.csv` and `11_Variants.csv`, checked by `validate_variants`) and `02_variants.R`, which writes one model per variant with `build_hvac_variant`, from `20_Residential_Building/05_Models/Residential_Building.idf`, into `90_Output/`.

## 70_Shiny_Interface

`70_Shiny_Interface/Shiny_Interface.R` reads its configuration (`10_Interface.csv`, `11_Parts.csv`), builds the page (`build_ui`) and its behaviour (`build_server`), and starts the interface. Each part is run with `run_part_script`, in a separate R process, and its status is read from its log with `read_run_status`.

## Code of case 21

As case 20, with these differences:

- `02_weather_selection.R` takes the multi-year files (`.epw.gz` or `.epw`) of `11_Weather_Files/02_Multi_Year/`, and cuts each one to the years `first_year` to `last_year` of `02_Config/10_Simulation.csv` with `cut_epw_years()`, into `90_Output/00_Model/Weather/`. `cut_epw_years()` reads the compressed file directly, so no full uncompressed copy is written. The cut file keeps the leap days, says so in its header, and its `DATA PERIODS` gives the cut dates.
- `03_simulation.R` first writes `90_Output/00_Model/Residential_Building_Multi_Year_run.idf` with `write_multi_year_model()`: a RunPeriod from 1 January of `first_year` to 31 December of `last_year`, with the day of the week of its first day, `Treat Weather as Actual` and `Use Weather File Holidays and Special Days` set to `Yes`, and every `Output:Variable` reported at `output_frequency` (`Timestep` or `Hourly`). The heating and cooling are then sized from the whole multi-year file of each weather file, not from its cut file, and each copy of that model is written to `90_Output/00_Model/<weather file>_<first_year>-<last_year>.idf`.
- `04_results.R` reads the years of the run, leap days included, and gives the annual summary of each year. With `keep_raw_output` = 0, it removes the cut weather file with the files of EnergyPlus.

## Code of case 22

`22_Residential_Building_Stochastic_Occupancy/Main.R` runs, in order:

1. `01_initiation.R`: as in case 20, plus the configuration of the occupancy (`13_Occupancy.csv` to `20_Plots.csv`), checked against the zones and the time step of the base model.
2. `02_occupancy_profiles.R`: calendar, households and occupants, vacations, types of day, Markov chains of the occupants and of the retail unit, and the occupancy schedule of each zone, saved in `90_Output/00_Occupancy/`.
3. `03_stochastic_model.R`: writes `90_Output/00_Occupancy/Residential_Building_Stochastic.idf` from the base model, with the schedules as `Schedule:File` objects.
4. `04_occupancy_figures.R`: graphs of the occupancy in `90_Output/04_Figures/`.
5. to 7. `05_weather_selection.R`, `06_simulation.R`, `07_results.R`: as steps 2 to 4 of case 20, with the model written in step 3, whose copies with the capacities of each weather file go to `90_Output/00_Model/`.

## Relations between the folders

```
SIM_Reference_Climate (independent tool, run by the user)
        │ copied by hand
11_Weather_Files/01_Typical_Years/ (cases 20, 22)
11_Weather_Files/02_Multi_Year/ (case 21, cut to its years)
        │ .epw (case 21: .epw.gz or .epw)
        ├─> degree-days ─> capacities ──┐
        │                               v
        │   <case>/05_Models/*.idf ─> <case>/90_Output/00_Model/<weather file>.idf
        │                               │
        └──────────> EnergyPlus <───────┘
                         │
                         v
                 <case>/90_Output/
```
