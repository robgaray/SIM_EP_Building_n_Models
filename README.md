# SIM_EP_Building_n_Models
Automatically generated (LLM) Energy Plus simulation files for reference, and testing of automated model validation processes

## Content

- `11_Standard_Climate_Files/`: the weather files shared by every simulation, one subfolder per location (`.epw`, `.stat`, `.ddy`): the 50 capitals of the Spanish provinces and the main European cities. `11_Standard_Climate_Files/00_Weather_files.csv` lists them, and `99_Readme/11_Standard_Climate_Files/Standard_Climate_Files.md` explains where they come from.
- One folder per EnergyPlus building model, numbered from `20_` on. Each folder holds the model, its configuration, its scripts and its results. For now there is one: `20_Residential_Building/`, a residential building in Bilbao.
- `90_Structure/`: the folders of the repository and how they relate.
- `99_Readme/`: one readme folder per process, with the same number and name as its folder. For example, `99_Readme/11_Standard_Climate_Files/Standard_Climate_Files.md` and `99_Readme/20_Residential_Building/Model_Documentation.md`.

## How to run a model

Each model folder has its own `Main.R`, which is run from the root of the repository:

```bash
Rscript 20_Residential_Building/Main.R
```

EnergyPlus 26.1 shall be installed. The weather files to simulate are chosen in the configuration of the model. The results (series as CSV and RDS, and an annual summary) are written to the `90_Output/` folder of the model, and are not kept in git. `99_Readme/20_Residential_Building/Simulation.md` explains the steps and the results.

The models are written for EnergyPlus 26.1.
