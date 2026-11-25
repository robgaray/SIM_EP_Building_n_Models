# Simulation of case 21

Case 21 simulates the residential building of case 20, described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md), over several consecutive real years. The building is the same as in case 20; only the period simulated and the weather change.

## Period

The years are set in `21_Residential_Building_Multi_Year/02_Config/10_Simulation.csv`, with `first_year` and `last_year`. By default they are 2023 to 2025. The run goes from 1 January of `first_year` to 31 December of `last_year`.

The years are simulated as actual years: each day has its real day of the week, and the leap days (29 February) are included. Any years of the weather files can be chosen: 2016 to 2025 for the ten-year ERA5 files.

## Weather

The weather files come from the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate). Each one holds ten real years, 2016 to 2025, for one of 20 locations of Spain and Europe, built from the ERA5 reanalysis. They are kept there as compressed (gzip) files. Their list is `12_Multi_Year_Data/90_Output/02_Weather/00_Weather_files.csv` of that repository.

Each selected weather file is taken from the local copy of SIM_Reference_Climate, when it is cloned next to this repository. Otherwise it is downloaded from GitHub into `21_Residential_Building_Multi_Year/01_Input/Weather_cache/`, where the next runs find it. This cache is not kept in git.

The run then cuts each weather file to the years of the simulation, by itself. The cut file is written to `21_Residential_Building_Multi_Year/90_Output/00_Model/Weather/`, and the model is simulated with it.

## Differences with case 20

- The period is that of `first_year` and `last_year`, as actual years with their leap days, instead of one typical year.
- The output variables are written at the frequency `output_frequency` of `10_Simulation.csv`: `Hourly` (the default) or `Timestep` (every 10 minutes, the time step of the model). Hourly output makes the series of several years much smaller.
- The annual summary has one row per weather file and year.
- A run of three years takes about three times longer than a run of one year. With hourly output, the series of three years take about 210 MB per weather file.

## How to run it

1. Install EnergyPlus 26.1 and R.
2. Copy the weather files to simulate into `11_Weather_Files/02_Multi_Year/` (see "Weather" above). The file of Bilbao is already there.
3. Choose the weather files in `21_Residential_Building_Multi_Year/02_Config/11_Weather_selection.csv`: write 1 in the column `run` of each one to simulate. A new weather file is added as a new row. At first, only Bilbao is selected; Sevilla and Helsinki are listed, but not selected.
4. Check `21_Residential_Building_Multi_Year/02_Config/10_Simulation.csv`: the years (`first_year`, `last_year`), the output frequency (`output_frequency`), the extensions of the weather files (`weather_extensions`, `.epw.gz .epw`), and the other parameters, as for case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)).
5. Run, from the root of the repository:

   ```bash
   Rscript 21_Residential_Building_Multi_Year/Main.R
   ```

## Results

As in case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)), in `21_Residential_Building_Multi_Year/90_Output/`, not kept in git:

- `02_Series/<weather file>.csv` and `.rds`: the series of all the years simulated, at the output frequency, with the time in UTC.
- `03_Summary/annual_summary.csv`: one row per weather file and year, with the heating and cooling energy and the hours outside the setpoints of that year, separately for the residential zones and for the retail unit, as in case 20. The columns `warnings`, `severe_errors` and `fatal_errors` count the messages of EnergyPlus for the whole run, so every year of one weather file shows the same counts.
- `03_Summary/<weather file>_eplustbl.htm`: the tables of EnergyPlus for the whole run.
- `00_Model/`: the model of the run and the cut weather files. With `keep_raw_output` = 0, the cut weather files are removed at the end of the run.
