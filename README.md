# SIM_EP_Building_n_Models
Automatically generated (LLM) Energy Plus simulation files for reference, and testing of automated model validation processes

## Content

- `20_Simulation/`: the EnergyPlus building models (`05_Models/`, one subfolder per model) and the weather files (`01_Input/01_Weather/`), with the code that simulates them. The simulation results are written to `20_Simulation/90_Output/`.
- `30_Postprocessing/`: the treatment of the simulation results.
- `90_Structure/`: the parts of the repository and how they relate.
- `99_Readme/`: the documentation of each building model, for example `99_Readme/01_Residential_Building/Model_Documentation.md`.

The models are written for EnergyPlus 26.1.
