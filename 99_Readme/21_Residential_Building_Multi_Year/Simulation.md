# Simulation of case 21

Case 21 simulates the residential building of case 20, described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md), over several consecutive real years. The building is the same as in case 20; only the period simulated and the weather change.

## Period

The years are set in `21_Residential_Building_Multi_Year/02_Config/10_Simulation.csv`, with `first_year` and `last_year`. By default they are 2023 to 2025. The run goes from 1 January of `first_year` to 31 December of `last_year`.

The years are simulated as actual years: each day has its real day of the week, and the leap days (29 February) are included. Any years of the weather files can be chosen: 2016 to 2025 for the ten-year ERA5 files.

## Weather

The weather files come from the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate). Each one holds ten real years, 2016 to 2025, for one of 20 locations of Spain and Europe, built from the ERA5 reanalysis. Its scripts build them as compressed (gzip) files. Their list is `12_Multi_Year_Data/90_Output/02_Weather/00_Weather_files.csv` of that repository.

The user copies the ten-year weather files of SIM_Reference_Climate (its `12_Multi_Year_Data/90_Output/02_Weather/`) into `11_Weather_Files/02_Multi_Year/`, as `<name>/<name>.epw.gz` or `.epw`; the file of Bilbao is already there. Nothing is downloaded: a selected file that is missing stops the run, naming it.

The run then cuts each weather file to the years of the simulation, by itself. The cut file is written to `21_Residential_Building_Multi_Year/90_Output/00_Model/Weather/`, and the model is simulated with it.

## Heating and cooling capacities

As in case 20, the heating and cooling capacities of the model are sized for the climate of each weather file, from its heating and cooling degree-days with a base temperature of 15 °C, before the model is simulated with it. The formulas, the rounding to the next 500 W and the settings are those of case 20 (see "Heating and cooling capacities" in [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)). The settings are in `21_Residential_Building_Multi_Year/02_Config/13_HVAC_Sizing.csv`.

The difference is the degree-days. A weather file of several real years gives one value of HDD and CDD per year, and they change much from one year to the next. The capacities are sized with the mean of the yearly values over every complete year of the weather file (the ten years 2016 to 2025 of the ERA5 files), not only over the years simulated. So the capacities stay the same whatever `first_year` and `last_year` are, as the equipment of a real building does not change from one year to the next.

For the example file of Bilbao, the mean of 2016 to 2025 is 913 HDD and 548 CDD. This gives 1 000 W per apartment zone, 5 500 W of heating and 13 000 W of cooling in the retail unit: 500 W more retail heating than with the typical year of Bilbao (SWEC) of case 20.

For each weather file, the run writes a copy of the model with its capacities, `21_Residential_Building_Multi_Year/90_Output/00_Model/<weather file>_<first_year>-<last_year>.idf`, and simulates that copy. The capacities of each run are given in the console and in the annual summary.

## Differences with case 20

- The period is that of `first_year` and `last_year`, as actual years with their leap days, instead of one typical year.
- The output variables are written at the frequency `output_frequency` of `10_Simulation.csv`: `Hourly` (the default) or `Timestep` (every 10 minutes, the time step of the model). Hourly output makes the series of several years much smaller.
- The annual summary has one row per weather file and year.
- A run of three years takes about three times longer than a run of one year. With hourly output, the series of three years take about 210 MB per weather file.

## How to run it

1. Install EnergyPlus 26.1 and R.
2. Copy the weather files to simulate into `11_Weather_Files/02_Multi_Year/` (see "Weather" above). The file of Bilbao is already there.
3. Choose the weather files in `21_Residential_Building_Multi_Year/02_Config/11_Weather_selection.csv`: write 1 in the column `run` of each one to simulate. A new weather file is added as a new row. The file lists the 20 ten-year ERA5 locations of SIM_Reference_Climate. At first, only Bilbao is selected.
4. Check `21_Residential_Building_Multi_Year/02_Config/10_Simulation.csv`: the years (`first_year`, `last_year`), the output frequency (`output_frequency`), the extensions of the weather files (`weather_extensions`, `.epw.gz .epw`), and the other parameters, as for case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)).
5. Check the sizing of the heating and cooling in `21_Residential_Building_Multi_Year/02_Config/13_HVAC_Sizing.csv` (see "Heating and cooling capacities" above).
6. Run, from the root of the repository:

   ```bash
   Rscript 21_Residential_Building_Multi_Year/Main.R
   ```

## Results

As in case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)), in `21_Residential_Building_Multi_Year/90_Output/`, not kept in git:

- `02_Series/<weather file>.csv` and `.rds`: the series of all the years simulated, at the output frequency, with the time in UTC.
- `03_Summary/annual_summary.csv`: one row per weather file and year. The columns `hdd` and `cdd` give the mean degree-days of the weather file over all its complete years, and `apt_heating_capacity_W`, `ret_heating_capacity_W` and `ret_cooling_capacity_W` the capacities of the model simulated, in W; they are the same in every year of one weather file. Then come the year, with the heating and cooling energy and the hours outside the setpoints of that year, separately for the residential zones and for the retail unit, as in case 20. The columns `warnings`, `severe_errors` and `fatal_errors` count the messages of EnergyPlus for the whole run, so every year of one weather file shows the same counts.
- `03_Summary/<weather file>_eplustbl.htm`: the tables of EnergyPlus for the whole run.
- `00_Model/`: the model of the run, its copy with the capacities of each weather file, and the cut weather files. With `keep_raw_output` = 0, the cut weather files are removed at the end of the run.
