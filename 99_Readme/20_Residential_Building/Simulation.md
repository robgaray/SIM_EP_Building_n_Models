# Simulation of the residential building

This readme explains how to simulate the residential building of `20_Residential_Building/` with EnergyPlus, and what results come out. The model itself is described in `Model_Documentation.md`, in this same folder.

## What it does

The model is simulated for a full year once per selected weather file. For each weather file, the run gives the series of the output variables of the model, at the time step of the model (10 minutes), and a row of an annual summary.

## Weather files

The weather files come from the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate). Its catalogue, `11_Standard_Climate_Files/00_Weather_files.csv`, lists the typical years that this case can be simulated with: one typical meteorological year (TMYx) per location, from [climate.onebuilding.org](https://climate.onebuilding.org), and the SWEC file of Bilbao.

Each selected weather file is looked for in this order:

1. In the local copy of SIM_Reference_Climate, a folder `SIM_Reference_Climate` next to the folder of this repository, when its weather files have been downloaded there.
2. In `20_Residential_Building/01_Input/Weather_cache/`, where an earlier run left it. This cache is not kept in git.
3. On climate.onebuilding.org: the `.zip` file of the weather file, given by the catalogue, is downloaded, and its `.epw` file is kept in the cache.

The catalogue itself is taken from the local copy, or else downloaded from GitHub into the cache. Only the catalogue and the selected weather files are downloaded.

The SWEC file of Bilbao has no download address. When it is not in the local copy or in the cache, the run stops and asks to clone SIM_Reference_Climate next to this repository and to run `Rscript 11_Standard_Climate_Files/Main.R` in it, which gets its typical years. A failed download also stops the run, with the address it was tried from.

## Requirements

- EnergyPlus 26.1, installed from the official EnergyPlus releases. The model is written for that version, and the run stops before starting if the version does not match.
- R, run from the root of the repository.
- Optionally, a local copy of SIM_Reference_Climate next to this repository. Without it, an internet connection is needed the first time each weather file is used.

## How to run it

1. Choose the weather files in `20_Residential_Building/02_Config/11_Weather_selection.csv`: write 1 in the column `run` of each weather file to simulate. At first, only the SWEC file of Bilbao is selected. Each weather file gives several hundred MB of results while it runs.
2. Check `20_Residential_Building/02_Config/10_Simulation.csv`:
   - `energyplus_executable`: `energyplus` when EnergyPlus is in the PATH of the system, or the full path of the program otherwise.
   - `parallel_runs`: the number of simulations that run at the same time. On Windows they always run one by one.
   - `keep_raw_output`: 1 to keep every file that EnergyPlus writes, 0 to remove them once the results are saved.
   - `reference_year`: the year given to the typical year of the weather files. It shall not be a leap year.
   - `weather_catalogue`: the catalogue of the weather files, as a path inside SIM_Reference_Climate.
   - `climate_raw_url`: the address of the files of SIM_Reference_Climate on GitHub, from where the catalogue is downloaded when there is no local copy.
   - `download_timeout`: the longest time, in seconds, that a download may take.
3. Run, from the root of the repository:

   ```bash
   Rscript 20_Residential_Building/Main.R
   ```

## Results

The results are written to `20_Residential_Building/90_Output/`. They are not kept in git: they are made again by running the simulation.

- `02_Series/<weather file>.csv` and `.rds`: the series of one weather file. The column `time` is the end of each 10 minute step, in UTC. The other columns are named `<short name>__<key>`, where the key is the zone, the window or `ENVIRONMENT` that EnergyPlus reports, and keep the units of EnergyPlus. The variables, their short names, units and ranges are listed in `20_Residential_Building/02_Config/12_Output_variables.csv`.
- `03_Summary/annual_summary.csv`: one row per weather file, with, separately for the residential zones (`_residential_`) and for the retail unit (`_retail_`), the annual heating and cooling energy supplied by the ideal loads systems (`Q_heat_..._kWh`, `Q_cool_..._kWh`) and the hours that the zones spend below the heating setpoint or above the cooling setpoint (`t_heat_unmet_..._h`, `t_cool_unmet_..._h`, in zone-hours). The energy is that of the supply air of the systems; the zone totals of EnergyPlus (`Q_heat_zone`, `Q_cool_zone` in the series) also count the effect of the outdoor air on the zones, which shows as cooling of the apartments though they have no cooling. The last columns, `warnings`, `severe_errors` and `fatal_errors`, give the number of messages of each kind that EnergyPlus wrote for the run. A run can end well and still have severe errors, for example when the first days of the simulation do not settle; each such run is also named in the console. Running again with other weather files adds their rows and keeps the others.
- `03_Summary/<weather file>_eplustbl.htm`: the tables that EnergyPlus writes for each run.
- `01_Raw/<weather file>/`: all the files of EnergyPlus, kept when `keep_raw_output` is 1, or when the run failed. A failed run stops the execution at the end, after the other runs are saved, and names this folder: its `eplusout.err` file gives the cause.

The results are checked before they are saved: every value shall lie inside the range of its variable in `12_Output_variables.csv`. A value outside it stops the execution, as it means a wrong model or a wrong run.
