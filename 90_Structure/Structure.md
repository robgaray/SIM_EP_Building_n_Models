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
| `20_Residential_Building/` | Residential building in Bilbao (CTE zone C1), `Residential_Building.idf` | Simulation and treatment of the results written; not yet run with EnergyPlus. |

## Code of a model

`20_Residential_Building/Main.R` runs, in order:

1. `01_initiation.R`: paths, functions, configuration and its validation, libraries.
2. `02_weather_selection.R`: the weather files with `run = 1` in `02_Config/11_Weather_selection.csv`, checked against `11_Standard_Climate_Files/00_Weather_files.csv`.
3. `03_simulation.R`: checks the EnergyPlus program and the version of the model, and runs EnergyPlus once per weather file, several at a time, into `90_Output/01_Raw/<weather file>/`.
4. `04_results.R`: for each run that ended well, keeps the output variables of `02_Config/12_Output_variables.csv`, checks their ranges, and writes `90_Output/02_Series/<weather file>.csv` and `.rds`, the tables of EnergyPlus and a row of `90_Output/03_Summary/annual_summary.csv`. It stops at the end if any run failed.

## Relations between the folders

```
11_Standard_Climate_Files/*.epw ──┐
                            ├─> EnergyPlus ─> 20_Residential_Building/90_Output/
20_Residential_Building/05_Models/*.idf ──┘
```
