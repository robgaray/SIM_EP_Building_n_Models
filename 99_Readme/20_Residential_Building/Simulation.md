# Simulation of the residential building

This readme explains how to simulate the residential building of `20_Residential_Building/` with EnergyPlus, and what results come out. The model itself is described in `Model_Documentation.md`, in this same folder.

## What it does

The model is simulated for a full year once per selected weather file, with heating and cooling capacities sized for the climate of that file. For each weather file, the run gives the series of the output variables of the model, at the time step of the model (10 minutes), and a row of an annual summary.

## Weather files

The model is simulated with typical-year weather files (`.epw`). This repository does not hold them, and the run does not download them. The user copies them into the folder `11_Weather_Files/01_Typical_Years/`, at the root of the repository, which every case of typical years shares.

Each weather file can be copied in a folder of its own, `<name>/<name>.epw`, or directly as `<name>.epw`. The first layout is the one that the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate) writes, so its folders can be copied as they are. SIM_Reference_Climate is an independent tool: it gets the typical meteorological years (TMYx) of [climate.onebuilding.org](https://climate.onebuilding.org) and the SWEC file of Bilbao, and keeps their sources and licences. Any other typical-year `.epw` file can also be used.

The weather files to simulate are listed in `20_Residential_Building/02_Config/11_Weather_selection.csv`, by their name without the extension. The city and the time zone of each one are read from the file itself. When a selected file is not in `11_Weather_Files/01_Typical_Years/`, the run stops before simulating anything, names every missing file, and says where to copy it.

## Heating and cooling capacities

The heating and cooling systems of the model have a limited capacity, like real equipment. A capacity that suits Bilbao would be far too small in a cold climate and too large in a hot one. So, before the model is simulated with a weather file, the run sizes the capacities for the climate of that file. There are three capacities: the heating of each apartment zone, the heating of the retail unit and the cooling of the retail unit. The apartments have no cooling.

First, the run works out the annual heating degree-days (HDD) and cooling degree-days (CDD) of the weather file. It takes the mean dry-bulb temperature of each day of the file, and adds up over the year how far each day is below or above the base temperature of 15 °C:

- HDD = Σ max(0, 15 − daily mean temperature)
- CDD = Σ max(0, daily mean temperature − 15)

Then it computes each capacity, in W:

| System | Capacity before rounding [W] |
| --- | --- |
| Heating of each apartment zone | 33 · √HDD |
| Heating of the retail unit | 5.5 · HDD |
| Cooling of the retail unit | 550 · √CDD |

Each capacity is rounded up to the next 500 W, and it is never below 500 W. The maximum cooling air flow of the retail unit changes in proportion to its cooling capacity, so that the air is supplied at the same temperature at full capacity (1.0769 m³/s at 13 000 W).

The formulas give a capacity that covers the load of all but the 1 % highest hours of the year (about 88 hours). In those hours, mostly the first hour after the night setback of the apartments, the zones stay below their heating setpoint for a while. In a normal year, this happens in about 1 to 3 % of the zone-hours of the apartments. This is intended: real systems are not oversized, and the series show it.

Some examples:

| Weather file | HDD | CDD | Heating per apartment zone | Retail heating | Retail cooling |
| --- | --- | --- | --- | --- | --- |
| Bilbao, SWEC | 881 | 535 | 1 000 W | 5 000 W | 13 000 W |
| Helsinki, TMYx | 3 138 | 222 | 2 000 W | 17 500 W | 8 500 W |
| Sevilla, TMYx | 389 | 1 959 | 1 000 W | 2 500 W | 24 500 W |

The model of `20_Residential_Building/05_Models/` holds the capacities of Bilbao SWEC. For each weather file, the run writes a copy of it with the capacities of that climate, `20_Residential_Building/90_Output/00_Model/<weather file>.idf`, and simulates that copy. The capacities of each run are given in the console and in the annual summary.

The sizing is set in `20_Residential_Building/02_Config/13_HVAC_Sizing.csv`:

- `hdd_base_temperature`, `cdd_base_temperature`: the base temperatures of the degree-days, 15 °C.
- `apt_heating_sizing`, `ret_heating_sizing`, `ret_cooling_sizing`: `degree_days` to size the capacity of the system from the degree-days, as above, or `model` to keep the capacity that the model gives. `model` is the choice when the model has capacities of its own that must not change, for example a variant of `13_HVAC_Variants/`.
- `apt_heating_coefficient`, `apt_heating_exponent`, and the same for `ret_heating` and `ret_cooling`: the coefficient and the exponent of the formula of each system (capacity = coefficient · DD^exponent).
- `capacity_step`: the rounding step, 500 W.
- `min_dry_bulb_temperature`, `max_dry_bulb_temperature`: the range of the temperatures of a weather file. A temperature outside it, or missing, stops the run.

## Requirements

- EnergyPlus 26.1, installed from the official EnergyPlus releases. The model is written for that version, and the run stops before starting if the version does not match.
- R, run from the root of the repository.
- The selected weather files, copied into `11_Weather_Files/01_Typical_Years/` (see "Weather files" above).

## How to run it

1. Copy the weather files into `11_Weather_Files/01_Typical_Years/`, and choose them in `20_Residential_Building/02_Config/11_Weather_selection.csv`: write 1 in the column `run` of each weather file to simulate. The file lists the 151 typical years of the catalogue of SIM_Reference_Climate (the SWEC files of Spain and the TMYx files of Spain and Europe). A new weather file is added as a new row. At first, only the SWEC file of Bilbao, `ESP_Bilbao.08250_SWEC`, is selected. Each weather file gives several hundred MB of results while it runs.
2. Check `20_Residential_Building/02_Config/10_Simulation.csv`:
   - `energyplus_executable`: `energyplus` when EnergyPlus is in the PATH of the system, or the full path of the program otherwise.
   - `parallel_runs`: the number of simulations that run at the same time. On Windows they always run one by one.
   - `keep_raw_output`: 1 to keep every file that EnergyPlus writes, 0 to remove them once the results are saved.
   - `reference_year`: the year given to the typical year of the weather files. It shall not be a leap year.
   - `weather_extensions`: the extension of the weather files, `.epw`.
3. Check the sizing of the heating and cooling in `20_Residential_Building/02_Config/13_HVAC_Sizing.csv` (see "Heating and cooling capacities" above).
4. Run, from the root of the repository:

   ```bash
   Rscript 20_Residential_Building/Main.R
   ```

## Results

The results are written to `20_Residential_Building/90_Output/`. They are not kept in git: they are made again by running the simulation.

- `00_Model/<weather file>.idf`: the model simulated with each weather file, with the heating and cooling capacities of its climate.
- `02_Series/<weather file>.csv` and `.rds`: the series of one weather file. The column `time` is the end of each 10 minute step, in UTC. The other columns are named `<short name>__<key>`, where the key is the zone, the window or `ENVIRONMENT` that EnergyPlus reports, and keep the units of EnergyPlus. The variables, their short names, units and ranges are listed in `20_Residential_Building/02_Config/12_Output_variables.csv`.
- `03_Summary/annual_summary.csv`: one row per weather file. After the name and the city of the weather file, the columns `hdd` and `cdd` give its heating and cooling degree-days (base 15 °C), and `apt_heating_capacity_W`, `ret_heating_capacity_W` and `ret_cooling_capacity_W` the capacities of the model simulated: heating of each apartment zone, heating and cooling of the retail unit, in W. Then come, separately for the residential zones (`_residential_`) and for the retail unit (`_retail_`), the annual heating and cooling energy supplied by the ideal loads systems (`Q_heat_..._kWh`, `Q_cool_..._kWh`) and the hours that the zones spend below the heating setpoint or above the cooling setpoint (`t_heat_unmet_..._h`, `t_cool_unmet_..._h`, in zone-hours). The energy is that of the supply air of the systems; the zone totals of EnergyPlus (`Q_heat_zone`, `Q_cool_zone` in the series) also count the effect of the outdoor air on the zones, which shows as cooling of the apartments though they have no cooling. The last columns, `warnings`, `severe_errors` and `fatal_errors`, give the number of messages of each kind that EnergyPlus wrote for the run. A run can end well and still have severe errors, for example when the first days of the simulation do not settle; each such run is also named in the console. Running again with other weather files adds their rows and keeps the others.
- `03_Summary/<weather file>_eplustbl.htm`: the tables that EnergyPlus writes for each run.
- `01_Raw/<weather file>/`: all the files of EnergyPlus, kept when `keep_raw_output` is 1, or when the run failed. A failed run stops the execution at the end, after the other runs are saved, and names this folder: its `eplusout.err` file gives the cause.

The results are checked before they are saved: every value shall lie inside the range of its variable in `12_Output_variables.csv`. A value outside it stops the execution, as it means a wrong model or a wrong run.
