# Simulation of case 21

Case 21 simulates the residential building of case 20, described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md), over three consecutive real years: from 1 January 2021 to 31 December 2023. The building is the same; only the period simulated and the weather change.

## Weather

The weather files are those of `12_Multi_Year_Data/`: three real years of the ERA5 reanalysis for 99 locations of Spain and Europe (see [`99_Readme/12_Multi_Year_Data/Multi_Year_Data.md`](../12_Multi_Year_Data/Multi_Year_Data.md)). They shall be built before this case is run.

## Differences with case 20

- The run period of the model goes from 1 January 2021 (a Friday) to 31 December 2023, with the years written in the model, so EnergyPlus uses the actual days of the week of those years.
- The years are set in `21_Residential_Building_Multi_Year/02_Config/10_Simulation.csv` (`first_year`, `last_year`). They shall be those of the run period of the model and of the weather files, and shall not include a leap year.
- The annual summary has one row per weather file and year.
- A run of three years takes about three times longer than a run of one year, and its series take about three times more space (about 1 GB per weather file while it runs).

## How to run it

1. Build the multi-year weather files: `Rscript 12_Multi_Year_Data/Main.R`.
2. Choose the weather files in `21_Residential_Building_Multi_Year/02_Config/11_Weather_selection.csv` (at first, only Bilbao).
3. Run, from the root of the repository:

   ```bash
   Rscript 21_Residential_Building_Multi_Year/Main.R
   ```

## Results

As in case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)), in `21_Residential_Building_Multi_Year/90_Output/`, not kept in git:

- `02_Series/<weather file>.csv` and `.rds`: the series of the three years, every 10 minutes, with the time in UTC.
- `03_Summary/annual_summary.csv`: one row per weather file and year, with the heating and cooling energy and the hours outside the setpoints of that year, separately for the residential zones and for the retail unit, as in case 20.
- `03_Summary/<weather file>_eplustbl.htm`: the tables of EnergyPlus for the whole run.
