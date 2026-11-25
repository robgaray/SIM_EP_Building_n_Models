# Simulation of the residential building

This readme explains how to simulate the residential building of `20_Residential_Building/` with EnergyPlus, and what results come out. The model itself is described in `Model_Documentation.md`, in this same folder.

## What it does

The model is simulated for a full year once per selected weather file. For each weather file, the run gives the series of the output variables of the model, at the time step of the model (10 minutes), and a row of an annual summary.

## Weather files

The model is simulated with typical-year weather files (`.epw`). This repository does not hold them, and the run does not download them. The user copies them into the folder `11_Weather_Files/01_Typical_Years/`, at the root of the repository, which every case of typical years shares.

Each weather file can be copied in a folder of its own, `<name>/<name>.epw`, or directly as `<name>.epw`. The first layout is the one that the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate) writes, so its folders can be copied as they are. SIM_Reference_Climate is an independent tool: it gets the typical meteorological years (TMYx) of [climate.onebuilding.org](https://climate.onebuilding.org) and the SWEC file of Bilbao, and keeps their sources and licences. Any other typical-year `.epw` file can also be used.

The weather files to simulate are listed in `20_Residential_Building/02_Config/11_Weather_selection.csv`, by their name without the extension. The city and the time zone of each one are read from the file itself. When a selected file is not in `11_Weather_Files/01_Typical_Years/`, the run stops before simulating anything, names every missing file, and says where to copy it.

## Requirements

- EnergyPlus 26.1, installed from the official EnergyPlus releases. The model is written for that version, and the run stops before starting if the version does not match.
- R, run from the root of the repository.
- The selected weather files, copied into `11_Weather_Files/01_Typical_Years/` (see "Weather files" above).

## How to run it

1. Copy the weather files into `11_Weather_Files/01_Typical_Years/`, and choose them in `20_Residential_Building/02_Config/11_Weather_selection.csv`: write 1 in the column `run` of each weather file to simulate. A new weather file is added as a new row. At first, only the SWEC file of Bilbao, `ESP_Bilbao.08250_SWEC`, is selected. Each weather file gives several hundred MB of results while it runs.
2. Check `20_Residential_Building/02_Config/10_Simulation.csv`:
   - `energyplus_executable`: `energyplus` when EnergyPlus is in the PATH of the system, or the full path of the program otherwise.
   - `parallel_runs`: the number of simulations that run at the same time. On Windows they always run one by one.
   - `keep_raw_output`: 1 to keep every file that EnergyPlus writes, 0 to remove them once the results are saved.
   - `reference_year`: the year given to the typical year of the weather files. It shall not be a leap year.
   - `weather_extensions`: the extension of the weather files, `.epw`.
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
