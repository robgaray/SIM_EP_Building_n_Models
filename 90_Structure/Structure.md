# Structure of the repository

The repository is a heavy project with two parts. Each part has its own `Main.R`, run from the root of the repository.

## 20_Simulation

Runs EnergyPlus for each combination of building model and weather file.

- `01_Input/01_Weather/`: the weather files, one subfolder per location (`.epw`, `.stat`, `.ddy`).
- `02_Config/`: the configuration of the part, with its table of paths.
- `03_Functions/`: the functions of the part, one per file.
- `04_Scripts/`: the scripts, in the order `20_Simulation/Main.R` runs them.
- `05_Models/`: the EnergyPlus building models, one numbered subfolder per model (for example `01_Residential_Building/Residential_Building.idf`).
- `90_Output/`: the simulation results. Not committed.

Status: only the initiation script exists. The scripts that call EnergyPlus are pending.

## 30_Postprocessing

Reads the results of `20_Simulation/90_Output/` and turns them into the series and summaries used to test the automated validation of models.

- `02_Config/`, `03_Functions/`, `04_Scripts/` and `90_Output/`, as above.

Status: only the initiation script exists.

## Relations between the parts

```
20_Simulation/05_Models/*.idf  ─┐
                                ├─> EnergyPlus ─> 20_Simulation/90_Output/ ─> 30_Postprocessing ─> 30_Postprocessing/90_Output/
20_Simulation/01_Input/01_Weather/*.epw ─┘
```

## Documentation of the models

Each model of `20_Simulation/05_Models/NN_Name/` has its documentation in `99_Readme/NN_Name/`, with the same number and name.
