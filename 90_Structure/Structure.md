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
| `20_Residential_Building/` | Residential building in Bilbao (CTE zone C1), `Residential_Building.idf`, with its envelope variants | Ready; run with EnergyPlus 26.1. |
| `21_Residential_Building_Multi_Year/` | The building of case 20 (`Residential_Building_Multi_Year.idf`) simulated over the real years `first_year` to `last_year` of `02_Config/10_Simulation.csv` (2023 to 2025 by default), as actual years with leap days, with the ten-year ERA5 weather files cut to those years | Ready; run with EnergyPlus 26.1 for Bilbao, Sevilla and Helsinki, 2023 to 2025. |
| `22_Residential_Building_Stochastic_Occupancy/` | The building of case 20 (`Residential_Building_Base.idf`) with stochastic occupancy schedules, drawn in R and read by the model as `Schedule:File` objects | Ready. |

## Code of a model

`20_Residential_Building/Main.R` runs, in order:

1. `01_initiation.R`: paths, functions, configuration and its validation, libraries. The parameter files are checked against `02_Config/08_Parameter_ranges.csv` with `validate_parameters()`, and the tables of the envelope and the weather selection against `02_Config/27_Envelope_field_ranges.csv` with `validate_config_table()`. `validate_envelope_tables()` then checks that the envelope tables agree with each other.
2. `02_weather_selection.R`: the weather files with `run = 1` in `02_Config/11_Weather_selection.csv`, found in `11_Weather_Files/01_Typical_Years/` with `select_weather_runs()`, with their `cte_zone` and `envelope_source`.
3. `03_envelope_variants.R`: pairs each selected weather file with each envelope variant with `run = 1` in `02_Config/14_Envelope_variants.csv`, and writes the model of each pair, `90_Output/00_Model/<run>.idf`, with the envelope of its variant (see "Envelope variants" below). A run is named `<weather file>__<variant>`, or `<weather file>` for `MODEL`.
4. `04_simulation.R`: checks the EnergyPlus program and the version of the model; computes the degree-days of the weather file of each run, writes into its model the capacities of the systems sized from them (see "Sizing of the heating and cooling" below); and runs each run, several at a time, with `simulate_run()`: first, when a system is sized by pre-simulation, the pre-simulation of the run without limits in those systems, into `90_Output/04_Presimulation/<run>/`, whose capacities are written into the model of the run; then EnergyPlus for the run, into `90_Output/01_Raw/<run>/`.
5. `05_results.R`: for each run that ended well, keeps the output variables of `02_Config/12_Output_variables.csv`, checks their ranges, and writes `90_Output/02_Series/<run>.csv` and `.rds`, the tables of EnergyPlus and a row of `90_Output/03_Summary/annual_summary.csv`, with the weather file, the envelope variant, its heat loss coefficients, the degree-days, the sizing and the capacities of the run, the warnings, severe errors and fatal errors that `count_energyplus_errors()` counts in the `eplusout.err` of the run before its folder may be removed. It names in the console each run with severe errors, and stops at the end if any run failed.

## Envelope variants

Only case 20 has envelope variants. Its configuration holds the tables of the variants (`14_Envelope_variants.csv`), their general parameters (`15_Envelope_general.csv`), the Spanish levels (`16_` to `20_`) and those of other countries (`21_` to `26_`). The tables that document their sources, which the code does not read, are in `99_Readme/20_Residential_Building/Envelope_Sources/`. The functions, in `20_Residential_Building/03_Functions/`:

- `resolve_envelope_source()`: the source of the values of a weather file: `ESP` and the winter zone of its `cte_zone`, or the typology of its country (`21_Envelope_countries.csv`) or of its `envelope_source`.
- `build_envelope_variant()`: the envelope of a variant for a source: the layers of each element (`build_layer_set()`), the insulation of a retrofit (`add_layer_insulation()`), the thermal bridges of the facade as an equivalent conductivity (`apply_thermal_bridge()`), the window, the permeabilities and the ventilation. It gives `NULL` when the standard of a retrofit does not apply to the source.
- `write_envelope_variant()`: writes that envelope into the lines of the model: new materials and constructions for the facade, the ceiling of the top floor and the floor over the garage (and their reversed constructions), the glazing, the infiltration of each zone with a facade (DB-HE annex H, with the areas of `compute_zone_geometry()`), the outdoor air of the apartments, and the removal of the fixed exterior convection coefficients of a facade that is not ventilated.
- `compute_heat_loss_coefficients()`: the heat loss coefficient of an apartment zone and of the retail unit of a model, from its constructions, areas, infiltration and outdoor air (read with `read_idf_fields()`).

## Sizing of the heating and cooling

Each case has one copy of three functions in its `03_Functions/`, and its settings in `02_Config/13_HVAC_Sizing.csv` (`22_HVAC_Sizing.csv` in case 22):

- `compute_degree_days()`: the annual heating and cooling degree-days of a weather file, from the daily mean of its dry-bulb temperature (base 15 °C). In case 21, the mean over every complete year of the multi-year file.
- `compute_hvac_capacities()`: the capacity of each system sized from the degree-days (`degree_days`), as coefficient · DD^exponent rounded up to the next 500 W, or NA when the system is sized otherwise. In case 20 it rounds with `round_capacity()`.
- `set_hvac_capacities()`: writes the copy of the model with those capacities (in case 20, into the model of the run that `03_envelope_variants.R` wrote), in the `ZoneHVAC:IdealLoadsAirSystem` objects (with `find_idf_objects()`), keeps the ratio of the cooling air flow to the cooling capacity of the retail unit, and returns the capacities of the copy.

Case 20 also sizes by pre-simulation (`pre_simulation`, its default), with four more functions:

- `simulate_run()`: the pre-simulation and the simulation of one run, one after the other, in a parallel worker.
- `write_presimulation_model()`: the model of the pre-simulation: the model of the run with `NoLimit` in the systems to size, and only the hourly supply-air loads as outputs.
- `compute_presimulation_capacities()`: the 99th percentile of the hourly load of each system in the pre-simulation (for the heating of the apartments, the median over the apartment zones), rounded with `round_capacity()`, written to `90_Output/04_Presimulation/<run>_capacities.csv`.
- `round_capacity()`: rounds a capacity up to the next 500 W, with 500 W as the least.

## 13_HVAC_Variants

`13_HVAC_Variants/Main.R` runs `01_initiation.R` (configuration `10_Generation.csv` and `11_Variants.csv`, checked by `validate_variants`) and `02_variants.R`, which writes one model per variant with `build_hvac_variant`, from `20_Residential_Building/05_Models/Residential_Building.idf`, into `90_Output/`.

## 70_Shiny_Interface

`70_Shiny_Interface/Shiny_Interface.R` reads its configuration (`10_Interface.csv`, `11_Parts.csv`), builds the page (`build_ui`) and its behaviour (`build_server`), and starts the interface. Each part is run with `run_part_script`, in a separate R process, and its status is read from its log with `read_run_status`.

## Code of case 21

As case 20 without its envelope variants (its scripts `03_simulation.R` and `04_results.R` do what steps 4 and 5 of case 20 do, for one model per weather file), with these differences:

- `02_weather_selection.R` takes the multi-year files (`.epw.gz` or `.epw`) of `11_Weather_Files/02_Multi_Year/`, and cuts each one to the years `first_year` to `last_year` of `02_Config/10_Simulation.csv` with `cut_epw_years()`, into `90_Output/00_Model/Weather/`. `cut_epw_years()` reads the compressed file directly, so no full uncompressed copy is written. The cut file keeps the leap days, says so in its header, and its `DATA PERIODS` gives the cut dates.
- `03_simulation.R` first writes `90_Output/00_Model/Residential_Building_Multi_Year_run.idf` with `write_multi_year_model()`: a RunPeriod from 1 January of `first_year` to 31 December of `last_year`, with the day of the week of its first day, `Treat Weather as Actual` and `Use Weather File Holidays and Special Days` set to `Yes`, and every `Output:Variable` reported at `output_frequency` (`Timestep` or `Hourly`). The heating and cooling are then sized from the whole multi-year file of each weather file, not from its cut file, and each copy of that model is written to `90_Output/00_Model/<weather file>_<first_year>-<last_year>.idf`.
- `04_results.R` reads the years of the run, leap days included, and gives the annual summary of each year. With `keep_raw_output` = 0, it removes the cut weather file with the files of EnergyPlus.

## Code of case 22

`22_Residential_Building_Stochastic_Occupancy/Main.R` runs, in order:

1. `01_initiation.R`: as in case 20, plus the configuration of the occupancy (`13_Occupancy.csv` to `20_Plots.csv`), checked against the zones and the time step of the base model.
2. `02_occupancy_profiles.R`: calendar, households and occupants, vacations, types of day, Markov chains of the occupants and of the retail unit, and the occupancy schedule of each zone, saved in `90_Output/00_Occupancy/`.
3. `03_stochastic_model.R`: writes `90_Output/00_Occupancy/Residential_Building_Stochastic.idf` from the base model, with the schedules as `Schedule:File` objects.
4. `04_occupancy_figures.R`: graphs of the occupancy in `90_Output/04_Figures/`.
5. to 7. `05_weather_selection.R`, `06_simulation.R`, `07_results.R`: as steps 2, 4 and 5 of case 20, without envelope variants, with the model written in step 3, whose copies with the capacities of each weather file go to `90_Output/00_Model/`.

## Relations between the folders

```
SIM_Reference_Climate (independent tool, run by the user)
        │ copied by hand
11_Weather_Files/01_Typical_Years/ (cases 20, 22)
11_Weather_Files/02_Multi_Year/ (case 21, cut to its years)
        │ .epw (case 21: .epw.gz or .epw)
        ├─> degree-days ─> capacities ──┐
        │   (case 20: pre-simulation    │
        │    of each run, unlimited) ──>│
        │                               v
        │   <case>/05_Models/*.idf ─> <case>/90_Output/00_Model/<run>.idf
        │                               │
        └──────────> EnergyPlus <───────┘
                         │
                         v
                 <case>/90_Output/
```
