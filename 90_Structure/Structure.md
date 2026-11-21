# Structure of the repository

The repository is a heavy project: each EnergyPlus building model is a part of its own, which runs on its own. Only the weather files and the documentation are shared.

## Shared folders

- `11_Standard_Climate_Files/`: the weather files that every model may use, one subfolder per location (`.epw`, `.stat`, `.ddy`), listed in `11_Standard_Climate_Files/00_Weather_files.csv`.
- `99_Readme/`: one readme folder per process, with the same number and name as its folder (for example `99_Readme/11_Standard_Climate_Files/` and `99_Readme/20_Residential_Building/`).

There is no shared code and no shared postprocessing. Everything a model needs, apart from the weather files, is inside its own folder.

## Folder of a model

Each model has a numbered folder of its own, from `20_` on (`20_Residential_Building/`, then `21_...`, `22_...`, and so on), with:

- `Main.R`: the entry point of the model, run from the root of the repository (`Rscript 20_Residential_Building/Main.R`).
- `01_Input/`: inputs of this model only, other than the shared weather files. Only when needed.
- `02_Config/`: the configuration of the model, with its table of paths.
- `03_Functions/`: the functions of the model, one per file.
- `04_Scripts/`: the scripts, in the order `Main.R` runs them: the simulation with EnergyPlus and the treatment of its results.
- `05_Models/`: the EnergyPlus model (`.idf`).
- `90_Output/`: the results of the simulation and of their treatment. Not committed.

## Models

| Folder | Model | Status |
| --- | --- | --- |
| `20_Residential_Building/` | Residential building in Bilbao (CTE zone C1), `Residential_Building.idf` | Ready; run with EnergyPlus 26.1. |
| `21_Residential_Building_Multi_Year/` | The building of case 20 with a RunPeriod from 2021 to 2023 (`Residential_Building_Multi_Year.idf`), simulated with the multi-year weather files of `12_Multi_Year_Data/` | Ready; tested with a synthetic three-year weather file. |
| `22_Residential_Building_Stochastic_Occupancy/` | The building of case 20 (`Residential_Building_Base.idf`) with stochastic occupancy schedules, drawn in R and read by the model as `Schedule:File` objects | Ready. |

## Code of a model

`20_Residential_Building/Main.R` runs, in order:

1. `01_initiation.R`: paths, functions, configuration and its validation, libraries.
2. `02_weather_selection.R`: the weather files with `run = 1` in `02_Config/11_Weather_selection.csv`, checked against `11_Standard_Climate_Files/00_Weather_files.csv`.
3. `03_simulation.R`: checks the EnergyPlus program and the version of the model, and runs EnergyPlus once per weather file, several at a time, into `90_Output/01_Raw/<weather file>/`.
4. `04_results.R`: for each run that ended well, keeps the output variables of `02_Config/12_Output_variables.csv`, checks their ranges, and writes `90_Output/02_Series/<weather file>.csv` and `.rds`, the tables of EnergyPlus and a row of `90_Output/03_Summary/annual_summary.csv`. It stops at the end if any run failed.

## 12_Multi_Year_Data

`12_Multi_Year_Data/Main.R` runs, in order:

1. `01_initiation.R`: paths, functions, configuration (`10_Download.csv`, `11_Excluded_locations.csv`) and libraries.
2. `02_locations.R`: the locations of `11_Standard_Climate_Files/00_Weather_files.csv`, without the excluded ones.
3. `03_download.R`: the ERA5 series of each location, from the Copernicus CDS, into `90_Output/01_ERA5/`.
4. `04_weather_files.R`: the EPW file of three years of each location and its catalogue, in `90_Output/02_Weather/`.

## 13_HVAC_Variants

`13_HVAC_Variants/Main.R` runs `01_initiation.R` (configuration `10_Generation.csv` and `11_Variants.csv`, checked by `validate_variants`) and `02_variants.R`, which writes one model per variant with `build_hvac_variant`, from `20_Residential_Building/05_Models/Residential_Building.idf`, into `90_Output/`.

## 70_Shiny_Interface

`70_Shiny_Interface/Shiny_Interface.R` reads its configuration (`10_Interface.csv`, `11_Parts.csv`), builds the page (`build_ui`) and its behaviour (`build_server`), and starts the interface. Each part is run with `run_part_script`, in a separate R process, and its status is read from its log with `read_run_status`.

## 50_Weather_Analysis

`50_Weather_Analysis/Weather_Analysis.R` runs, in order:

1. `01_initiation.R`: paths, functions, configuration (`10_Analysis.csv`, `11_Plots.csv`) and libraries.
2. `02_weather_files.R`: pairs each multi-year file of `12_Multi_Year_Data/90_Output/02_Weather/` with the TMYx file of its station in `11_Standard_Climate_Files/`.
3. `03_percentiles.R`: monthly percentiles of the hourly temperature and the daily irradiation, their differences with the typical year and their summary by month, in `90_Output/01_Tables/`.
4. `04_figures.R`: one graph per location and the summary graphs, in `90_Output/02_Figures/`.

## Code of case 21

As case 20, with the run period, the reading of the results and the annual summary over the years of `02_Config/10_Simulation.csv`, and the weather files of `12_Multi_Year_Data/90_Output/02_Weather/`.

## Code of case 22

`22_Residential_Building_Stochastic_Occupancy/Main.R` runs, in order:

1. `01_initiation.R`: as in case 20, plus the configuration of the occupancy (`13_Occupancy.csv` to `20_Plots.csv`), checked against the zones and the time step of the base model.
2. `02_occupancy_profiles.R`: calendar, households and occupants, vacations, types of day, Markov chains of the occupants and of the retail unit, and the occupancy schedule of each zone, saved in `90_Output/00_Occupancy/`.
3. `03_stochastic_model.R`: writes `90_Output/00_Occupancy/Residential_Building_Stochastic.idf` from the base model, with the schedules as `Schedule:File` objects.
4. `04_occupancy_figures.R`: graphs of the occupancy in `90_Output/04_Figures/`.
5. to 7. `05_weather_selection.R`, `06_simulation.R`, `07_results.R`: as steps 2 to 4 of case 20, with the model written in step 3.

## Relations between the folders

```
11_Standard_Climate_Files/*.epw ──┐
                            ├─> EnergyPlus ─> 20_Residential_Building/90_Output/
20_Residential_Building/05_Models/*.idf ──┘
```
