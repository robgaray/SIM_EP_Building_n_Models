# Structure of the repository

The repository is a heavy project: each EnergyPlus building model is a part of its own, which runs on its own. Only the weather files and the documentation are shared.

## Shared folders

- `11_Input/01_Weather/`: the weather files that every model may use, one subfolder per location (`.epw`, `.stat`, `.ddy`), listed in `11_Input/01_Weather/00_Weather_files.csv`.
- `99_Readme/`: one readme folder per process, with the same number and name as its folder (for example `99_Readme/11_Weather/` and `99_Readme/20_Residential_Building/`).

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
| `20_Residential_Building/` | Residential building in Bilbao (CTE zone C1), `Residential_Building.idf` | Only the initiation script exists. The simulation and the treatment of the results are pending. |

## Relations between the folders

```
11_Input/01_Weather/*.epw ──┐
                            ├─> EnergyPlus ─> 20_Residential_Building/90_Output/
20_Residential_Building/05_Models/*.idf ──┘
```
