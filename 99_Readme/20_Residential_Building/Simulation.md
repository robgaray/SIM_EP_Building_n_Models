# Simulation of the residential building

This readme explains how to simulate the residential building of `20_Residential_Building/` with EnergyPlus, and what results come out. The model itself is described in `Model_Documentation.md`, and its envelope variants in `Envelope_Variants.md`, both in this same folder.

## What it does

The model is simulated for a full year once per selected weather file and selected envelope variant. An envelope variant gives the building the envelope of another period, or of an old building that was retrofitted (see "Envelope variants" below). Each run has heating and cooling capacities sized for its climate and its envelope, by default by a short simulation of the same run without capacity limits (see "Heating and cooling capacities" below). For each run, the simulation gives the series of the output variables of the model, at the time step of the model (10 minutes), and a row of an annual summary.

## Weather files

The model is simulated with typical-year weather files (`.epw`). This repository does not hold them, and the run does not download them. The user copies them into the folder `11_Weather_Files/01_Typical_Years/`, at the root of the repository, which every case of typical years shares.

Each weather file can be copied in a folder of its own, `<name>/<name>.epw`, or directly as `<name>.epw`. The first layout is the one that the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate) writes, so its folders can be copied as they are. SIM_Reference_Climate is an independent tool: it gets the typical meteorological years (TMYx) of [climate.onebuilding.org](https://climate.onebuilding.org) and the SWEC file of Bilbao, and keeps their sources and licences. Any other typical-year `.epw` file can also be used.

The weather files to simulate are listed in `20_Residential_Building/02_Config/11_Weather_selection.csv`, by their name without the extension. The city and the time zone of each one are read from the file itself. When a selected file is not in `11_Weather_Files/01_Typical_Years/`, the run stops before simulating anything, names every missing file, and says where to copy it.

## Envelope variants

The envelope variants are listed in `20_Residential_Building/02_Config/14_Envelope_variants.csv`. Write 1 in the column `run` of each variant to simulate: the model is simulated once with each selected weather file and each selected variant. At first only `MODEL`, the model as it is written, is selected.

There are seven new-build levels, from `PRE1940` to `CTE2019`, 36 Spanish retrofits and 24 retrofits of other countries. A Spanish weather file takes the values of its climate zone of the CTE, written in the column `cte_zone` of the weather selection. A weather file of another country takes the values of the building typology of its country, or of the typology written in the column `envelope_source`. Some pairs of weather file and variant do not apply, and are not simulated: the console names them and says why.

`Envelope_Variants.md` explains each variant, where its values come from and what is not verified. The tables it is built from are the files `15_Envelope_general.csv` to `26_Envelope_country_retrofits.csv` of `20_Residential_Building/02_Config/`, and the type and range of their fields are checked against `27_Envelope_field_ranges.csv` before anything runs.

## Heating and cooling capacities

The heating and cooling systems of the model have a limited capacity, like real equipment. A capacity that suits Bilbao would be far too small in a cold climate or in an old building, and too large in a hot climate or in a well insulated one. So each run gets capacities sized for its own climate and its own envelope. There are three capacities: the heating of each apartment zone, the heating of the retail unit and the cooling of the retail unit. The apartments have no cooling.

### Sizing by pre-simulation

By default, each run is simulated twice, one simulation after the other:

1. The pre-simulation. The model of the run is simulated with its weather file, with heating and cooling systems that have no capacity limit. So the systems always meet the setpoints, and their load is the load that the building really asks for, hour by hour.
2. From that load, the run takes the capacity of each system: the load that is exceeded in only 1 % of the hours of the year (the 99th percentile, about 88 hours). For the heating of the apartments, it takes this value for each of the 56 apartment zones, and gives every zone the middle value (the median) of the 56. For the retail unit, it takes the value of its heating and of its cooling. Because every apartment zone gets the same capacity, the zones that lose most heat get less than they need: in buildings with an old roof, the top-floor zones stay below their heating setpoint in up to about 19 % of their hours (see "Known issues" in `README.md`).
3. Each capacity is rounded up to the next 500 W, and it is never below 500 W. The maximum cooling air flow of the retail unit changes in proportion to its cooling capacity, so that the air is supplied at the same temperature at full capacity (0.4142 m³/s per 5 000 W).
4. The simulation. The model of the run is simulated again with these capacities. Its results are the ones that are saved.

So, in the 1 % hours of highest load, mostly the first hour after the night setback of the apartments, the zones stay below their heating setpoint for a while. The typical apartment zone stays below its setpoint in about 1 % of the hours. The zones that need more heating than the typical one, such as those under an old roof, stay below it more often, so that in old buildings up to about 3 % of all the zone-hours of the apartments are below the setpoint. The retail unit stays below its heating setpoint, or above its cooling setpoint, for about 50 to 200 hours a year. This is intended: real systems are not oversized, and the series show it.

The pre-simulation writes only the loads that it needs, so it is faster than the simulation. A run with a pre-simulation takes about one and a half times as long as a run without it. The capacities that the pre-simulation gives, and the load that set each one, are kept in `20_Residential_Building/90_Output/04_Presimulation/<run>_capacities.csv`.

For example, the model as it is written, with the SWEC weather file of Bilbao, gets 1 000 W of heating per apartment zone, 5 500 W of heating in the retail unit and 12 000 W of cooling in the retail unit.

### Sizing from the degree-days

Each system can instead be sized from the heating and cooling degree-days of the weather file, without a pre-simulation (`degree_days`). This is faster, but the capacity follows only the climate, not the envelope variant: an old building gets the same capacities as the model, and so its zones stay below the setpoint much more often.

The run works out the annual heating degree-days (HDD) and cooling degree-days (CDD) of the weather file. It takes the mean dry-bulb temperature of each day of the file, and adds up over the year how far each day is below or above the base temperature of 15 °C:

- HDD = Σ max(0, 15 − daily mean temperature)
- CDD = Σ max(0, daily mean temperature − 15)

Then it computes each capacity, in W, and rounds it as above:

| System | Capacity before rounding [W] |
| --- | --- |
| Heating of each apartment zone | 33 · √HDD |
| Heating of the retail unit | 5.5 · HDD |
| Cooling of the retail unit | 550 · √CDD |

These formulas were fitted on the 99th percentile of the load of the model as it is written, simulated with 102 typical years. Some examples:

| Weather file | HDD | CDD | Heating per apartment zone | Retail heating | Retail cooling |
| --- | --- | --- | --- | --- | --- |
| Bilbao, SWEC | 881 | 535 | 1 000 W | 5 000 W | 13 000 W |
| Helsinki, TMYx | 3 138 | 222 | 2 000 W | 17 500 W | 8 500 W |
| Sevilla, TMYx | 389 | 1 959 | 1 000 W | 2 500 W | 24 500 W |

The degree-days of the weather file are given in the annual summary of every run, whatever the sizing.

### Capacities of the model

Each system can also keep the capacity that the model gives (`model`). This is the choice when the model has capacities of its own that must not change, for example a variant of `13_HVAC_Variants/`.

### Settings

The model of `20_Residential_Building/05_Models/` holds the capacities of Bilbao SWEC from the degree-days (1 000 / 5 000 / 13 000 W). For each run, the simulation writes a copy of it with the envelope of its variant and the capacities of the run, `20_Residential_Building/90_Output/00_Model/<run>.idf`, and simulates that copy. The capacities of each run, and how each one was sized, are given in the console and in the annual summary.

The sizing is set in `20_Residential_Building/02_Config/13_HVAC_Sizing.csv`:

- `apt_heating_sizing`, `ret_heating_sizing`, `ret_cooling_sizing`: how the capacity of each system is sized: `pre_simulation` (the default), `degree_days` or `model`, as above. When no system is sized by pre-simulation, there is no pre-simulation.
- `presimulation_percentile`: the percentile of the load that sizes a system in the pre-simulation, 99 %.
- `presimulation_frequency`: the time step of the loads of the pre-simulation, `Hourly`.
- `presimulation_heating_variable`, `presimulation_cooling_variable`: the output variables of EnergyPlus that give the heating and cooling load of the supply air of each system.
- `hdd_base_temperature`, `cdd_base_temperature`: the base temperatures of the degree-days, 15 °C.
- `apt_heating_coefficient`, `apt_heating_exponent`, and the same for `ret_heating` and `ret_cooling`: the coefficient and the exponent of the formula of the degree-days of each system (capacity = coefficient · DD^exponent).
- `air_heat_capacity`: the heat capacity of a cubic metre of air (1 206 J/m³K), with which the infiltration and the ventilation enter the heat loss coefficient that the annual summary gives.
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
3. Choose the envelope variants in `20_Residential_Building/02_Config/14_Envelope_variants.csv`: write 1 in the column `run` of each variant to simulate (see "Envelope variants" above). Each variant adds one run per selected weather file. The Shiny interface (`70_Shiny_Interface/`) also lets the user tick the variants in a list.
4. Check the sizing of the heating and cooling in `20_Residential_Building/02_Config/13_HVAC_Sizing.csv` (see "Heating and cooling capacities" above).
5. Run, from the root of the repository:

   ```bash
   Rscript 20_Residential_Building/Main.R
   ```

## Results

The results are written to `20_Residential_Building/90_Output/`. They are not kept in git: they are made again by running the simulation.

Each run is named after its weather file and its envelope variant, `<weather file>__<variant>`, for example `ESP_Bilbao.08250_SWEC__CTE2006`. A run of `MODEL` keeps the name of its weather file alone.

- `00_Model/<run>.idf`: the model simulated in each run, with the envelope of its variant and its heating and cooling capacities.
- `02_Series/<run>.csv` and `.rds`: the series of one run. The column `time` is the end of each 10 minute step, in UTC. The other columns are named `<short name>__<key>`, where the key is the zone, the window or `ENVIRONMENT` that EnergyPlus reports, and keep the units of EnergyPlus. The variables, their short names, units and ranges are listed in `20_Residential_Building/02_Config/12_Output_variables.csv`.
- `03_Summary/annual_summary.csv`: one row per run. After the name of the run, the name and the city of its weather file, come its envelope variant (`envelope_variant`), the CTE zone of the weather file as written in the weather selection (`cte_zone`), the source of the envelope values (`envelope_source`: `ESP` for the Spanish levels, the name of a typology for another country, `-` for `MODEL`), and the heat loss coefficient of an apartment zone and of the retail unit (`H_apt_W_K`, `H_ret_W_K`, in W/K; see `Envelope_Variants.md`). Then the columns `hdd` and `cdd` give the heating and cooling degree-days of the weather file (base 15 °C), `apt_heating_sizing`, `ret_heating_sizing` and `ret_cooling_sizing` how each capacity was sized (`pre_simulation`, `degree_days` or `model`), and `apt_heating_capacity_W`, `ret_heating_capacity_W` and `ret_cooling_capacity_W` the capacities of the model simulated: heating of each apartment zone, heating and cooling of the retail unit, in W. Then come, separately for the residential zones (`_residential_`) and for the retail unit (`_retail_`), the annual heating and cooling energy supplied by the ideal loads systems (`Q_heat_..._kWh`, `Q_cool_..._kWh`) and the hours that the zones spend below the heating setpoint or above the cooling setpoint (`t_heat_unmet_..._h`, `t_cool_unmet_..._h`, in zone-hours). The energy is that of the supply air of the systems; the zone totals of EnergyPlus (`Q_heat_zone`, `Q_cool_zone` in the series) also count the effect of the outdoor air on the zones, which shows as cooling of the apartments though they have no cooling. The last columns, `warnings`, `severe_errors` and `fatal_errors`, give the number of messages of each kind that EnergyPlus wrote for the run. A run can end well and still have severe errors, for example when the first days of the simulation do not settle; each such run is also named in the console. Running again with other weather files or variants adds their rows and keeps the others, as long as the columns of the summary have not changed.
- `03_Summary/<run>_eplustbl.htm`: the tables that EnergyPlus writes for each run. Its envelope summary gives the U-value of every construction of the run.
- `01_Raw/<run>/`: all the files of EnergyPlus, kept when `keep_raw_output` is 1, or when the run failed. A failed run stops the execution at the end, after the other runs are saved, and names this folder: its `eplusout.err` file gives the cause.
- `04_Presimulation/<run>_capacities.csv`: the capacities sized by the pre-simulation of each run (`capacity_W`, in W), with the load that set each one (`load_W`, the 99th percentile of the hourly load, in W; for the heating of the apartments, the median over the apartment zones). `04_Presimulation/<run>/` holds all the files of the pre-simulation, kept when `keep_raw_output` is 1, or when the pre-simulation failed; then the run is not simulated, and the execution names this folder at the end.

The results are checked before they are saved: every value shall lie inside the range of its variable in `12_Output_variables.csv`. A value outside it stops the execution, as it means a wrong model or a wrong run.
