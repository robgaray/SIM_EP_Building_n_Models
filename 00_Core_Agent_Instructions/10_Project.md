# Project

The rules of this file belong to this repository only. The files `01` to `08` of this folder are common to every repository of the author, and refer to this file for what is specific.

## Type and object

- Type: generator of reference data by simulation. Heavy project (see "Light and heavy projects" in `02_Repository_Structure.md`).
- Object: a set of EnergyPlus building models, generated automatically with LLMs, and the weather files they are simulated with. Their simulation produces synthetic series of reference, used to test processes of automated validation of building energy models.
- Language: R. EnergyPlus is called as an external program.

## Repository

- Name: SIM_EP_Building_n_Models
- Address: <https://github.com/robgaray/SIM_EP_Building_n_Models>
- RStudio project: `SIM_EP_Building_n_Models.Rproj`
- Working copy: this repository is the private working copy, `SIM_EP_Building_n_Models_work`. The public repository, `SIM_EP_Building_n_Models`, at the address above, receives the versions written by `999_Public_Export/public_export.py`, without the agent folders (`00_` to `05_`), `CLAUDE.md`, `.claude/`, the interim code (`60_` to `69_`) and the `999_` tools. Code headers keep the name and address of the public repository. The version history is kept in `README.md`.

The code headers use this name and address (see "Code headers" in `03_Code_Style.md`).

## Folders

The repository follows the common folder scheme for a heavy project (see "Folder scheme" in `02_Repository_Structure.md`). Each EnergyPlus building model is a part of its own. There is no shared code and no shared postprocessing; the only shared input is the folder of weather files.

- `11_Weather_Files/`: the weather files, shared by every model, which the user copies there by hand. `01_Typical_Years/` holds the typical years (`<name>/<name>.epw`), used by cases 20 and 22; `02_Multi_Year/` the files of several real years (`<name>/<name>.epw.gz` or `.epw`), used by case 21. Git ignores their content, apart from the files that keep the folders and the example ERA5 file of Bilbao.
- `13_HVAC_Variants/`: a part of its own that writes HVAC variants of the model of case 20, one per row of its `02_Config/11_Variants.csv` (heating and cooling of the apartments and of the retail unit, each unlimited, manual or autosized). Its models, in `13_HVAC_Variants/90_Output/`, are committed as examples.
- One folder per building model (case), numbered from `20_` on: `20_Residential_Building/` (one typical year), `21_Residential_Building_Multi_Year/` (the real years `first_year` to `last_year` of its configuration, 2023 to 2025 by default, leap days included, with weather files cut from the ten-year ERA5 files) and `22_Residential_Building_Stochastic_Occupancy/` (stochastic occupancy). Each has `Main.R`, `01_Input/` (inputs of this model only, when needed), `02_Config/`, `03_Functions/`, `04_Scripts/` (the simulation and the treatment of its results), `05_Models/` (the EnergyPlus model, `.idf`) and `90_Output/` (the results). Case 20 can also be simulated with envelope variants (levels of other periods and retrofits, with Spanish or TABULA values), configured in its `02_Config/14_Envelope_variants.csv` to `27_Envelope_field_ranges.csv`; the tables that document their sources are in `99_Readme/20_Residential_Building/Envelope_Sources/`.
- `70_Shiny_Interface/`: an auxiliary tool (see "Self-contained folders" in `02_Repository_Structure.md`), run by `70_Shiny_Interface/Shiny_Interface.R`, a Shiny interface that edits the configuration of every part, runs its main script, shows its log and its outputs, and adds HVAC variants. It holds no calculation of its own: every process stays in its part.
- `90_Structure/`: the models, their code and the relations between the folders.
- `99_Readme/`: one readme folder per process, with the same number and name as its folder (for example `99_Readme/20_Residential_Building/`, one per model and one per tool). Together with `README.md`, it is the only documentation shared by the whole project.
- `999_Repository_Checks/`: the checks of the rules that can be checked mechanically (see "Before closing a change" in `01_General_Rules.md`). Its configuration lists the configuration and function folders and the table of paths of every part.
- `999_Public_Export/`: writes the public copy of the repository into a clone of the public repository. Its configuration lists what is left out.

Each case reads its weather files from `11_Weather_Files/` only, by the names listed in its `02_Config/11_Weather_selection.csv`, and stops with a clear message when a selected file is missing. The code never downloads weather files and never reads other repositories. The separate repository SIM_Reference_Climate (<https://github.com/robgaray/SIM_Reference_Climate>) is an independent tool that the user may run to download or build them, with the same names and layout.

Each `Main.R` is run from the root of the repository, for example `Rscript 20_Residential_Building/Main.R`, and every path of its table of paths is relative to the root.

## Private data

The project has no private data: the buildings are synthetic and the weather files are public.

## Variables and units

- The output variables of each model are listed in its `02_Config/12_Output_variables.csv`: the name in EnergyPlus, the short name, the unit and the range of each one.
- The series keep the units that EnergyPlus gives the variables (SI units; a variable without unit is written `-`), at the time step that EnergyPlus reports them. Their columns are named `<short_name>__<key of EnergyPlus>`, and their time is the column `time`, the end of each time step, in UTC.
- Short names start with a letter for the magnitude: `T_` temperatures, `Q_` heat flows, `P_` electric power, `G_` solar irradiance, `H_` heat loss coefficients, `t_` times, `ach_` air change rates, `f_` fractions.
- Lighting is only on when its zone is occupied: the bedrooms (private zones) are not lit from 0 to 7 h, and the retail unit only while it is open. Case 22 ties the lighting of each zone to its stochastic occupancy. The equipment keeps its schedules, whatever the occupancy.

## Other rules

- Weather files are copied by the user into `11_Weather_Files/`. Only the example ERA5 file of Bilbao, `11_Weather_Files/02_Multi_Year/ESP_PV_Bilbao.AP.080250_ERA5.2016-2025/`, is committed; the others, typical years included, are not, as their licences may not allow it. The sources and licences of the committed file are given in `README.md`.
- The building models are written for EnergyPlus 26.1. A model for another version is converted, or its version is stated in its documentation and in the configuration of the simulation.
- A new building model gets a new numbered folder `NN_Name/` with the full set of subfolders, and its documentation in `99_Readme/NN_Name/`, in the same change. Its configuration and function folders and its table of paths are added to `999_Repository_Checks/check_repository_config.csv`.
- The results of the `90_Output/` folder of each model, CSV and RDS series included, are not committed: they are regenerated by running its `Main.R`. The one exception is the models of `13_HVAC_Variants/90_Output/`.
- The heating and cooling energy of the ideal loads systems is that of their supply air (`Zone Ideal Loads Supply Air Total Heating/Cooling`, short names `Q_heat`, `Q_cool`). The zone variables (`Zone Ideal Loads Zone Total Heating/Cooling`, `Q_heat_zone`, `Q_cool_zone`) also count the effect of the outdoor air on the zone: in the apartments, which have no cooling, the cool ventilation air shows as zone cooling.
- Heating and cooling are always given separately for the residential zones and for the retail unit: in the HVAC variants, in the annual summaries (`retail_pattern` of `10_Simulation.csv`) and in the reports.
