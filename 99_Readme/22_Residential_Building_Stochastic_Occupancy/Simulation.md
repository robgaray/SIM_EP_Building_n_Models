# Simulation of case 22

Case 22 simulates the residential building of case 20 with a stochastic occupancy of every apartment and of the retail unit. The building is described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md), and the occupancy in [`Occupancy_Profiles.md`](Occupancy_Profiles.md), in this same folder.

## How to run it

1. Install EnergyPlus 26.1 and R.
2. If needed, change the occupancy in `22_Residential_Building_Stochastic_Occupancy/02_Config/13_Occupancy.csv` to `19_Retail_targets.csv` (see [`Occupancy_Profiles.md`](Occupancy_Profiles.md), §11).
3. Choose the weather files in `22_Residential_Building_Stochastic_Occupancy/02_Config/11_Weather_selection.csv`, and check `10_Simulation.csv`, as for case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)). The weather files are typical years, copied by the user into `11_Weather_Files/01_Typical_Years/` as in case 20, and nothing is downloaded. At first, only the SWEC file of Bilbao, `ESP_Bilbao.08250_SWEC`, is selected.
4. Run, from the root of the repository:

   ```bash
   Rscript 22_Residential_Building_Stochastic_Occupancy/Main.R
   ```

The run first draws the occupancy (a few seconds), writes the model of the case with it, and draws the graphs of the occupancy. It then simulates the model with each selected weather file and saves the results.

## Results

The results are written to `22_Residential_Building_Stochastic_Occupancy/90_Output/`, and are not kept in git:

- `00_Occupancy/`: the households, occupants, vacations and occupancy schedules, and the model of the case (`Residential_Building_Stochastic.idf`).
- `04_Figures/`: the graphs of the occupancy.
- `02_Series/`, `03_Summary/` and `01_Raw/`: the series, the annual summary and the files of EnergyPlus, as in case 20. The series also hold the number of occupants of each zone (`n_occ__<zone>`), so that the occupancy used by EnergyPlus can be compared with the drawn profiles.
