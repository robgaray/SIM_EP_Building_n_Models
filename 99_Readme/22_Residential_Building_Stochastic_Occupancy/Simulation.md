# Simulation of case 22

Case 22 simulates the residential building of case 20 with a stochastic occupancy of every apartment and of the retail unit. The building is described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md), and the occupancy in [`Occupancy_Profiles.md`](Occupancy_Profiles.md), in this same folder.

## How to run it

1. Install EnergyPlus 26.1 and R.
2. If needed, change the occupancy in `22_Residential_Building_Stochastic_Occupancy/02_Config/13_Occupancy.csv` to `19_Retail_targets.csv` (see [`Occupancy_Profiles.md`](Occupancy_Profiles.md), §11).
3. Choose the weather files in `22_Residential_Building_Stochastic_Occupancy/02_Config/11_Weather_selection.csv`, and check `10_Simulation.csv`, as for case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)). The weather files are typical years, copied by the user into `11_Weather_Files/01_Typical_Years/` as in case 20, and nothing is downloaded. The file lists the 151 typical years of the catalogue of SIM_Reference_Climate. At first, only the SWEC file of Bilbao, `ESP_Bilbao.08250_SWEC`, is selected.
4. Check the sizing of the heating and cooling in `22_Residential_Building_Stochastic_Occupancy/02_Config/22_HVAC_Sizing.csv` (see "Heating and cooling capacities" below).
5. Run, from the root of the repository:

   ```bash
   Rscript 22_Residential_Building_Stochastic_Occupancy/Main.R
   ```

The run first draws the occupancy (a few seconds), writes the model of the case with it, and draws the graphs of the occupancy. It then sizes the heating and cooling for each selected weather file, simulates the model with it, and saves the results.

## Heating and cooling capacities

As in case 20, the heating and cooling capacities of the model are sized for the climate of each weather file, from its heating and cooling degree-days with a base temperature of 15 °C, before the model is simulated with it. The formulas, the rounding to the next 500 W, the examples and the meaning of each setting are those of case 20 (see "Heating and cooling capacities" in [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)). The settings are in `22_Residential_Building_Stochastic_Occupancy/02_Config/22_HVAC_Sizing.csv`. For Bilbao SWEC, the capacities are 1 000 W per apartment zone, 5 000 W of heating and 13 000 W of cooling in the retail unit, the values of the base model.

The capacities depend only on the weather file, not on the occupancy. For each weather file, the run writes a copy of the model of the case, with its stochastic occupancy and the capacities of that climate, to `22_Residential_Building_Stochastic_Occupancy/90_Output/00_Model/<weather file>.idf`, and simulates that copy.

## Results

The results are written to `22_Residential_Building_Stochastic_Occupancy/90_Output/`, and are not kept in git:

- `00_Occupancy/`: the households, occupants, vacations and occupancy schedules, and the model of the case (`Residential_Building_Stochastic.idf`).
- `04_Figures/`: the graphs of the occupancy.
- `00_Model/`: the model simulated with each weather file, with the capacities of its climate.
- `02_Series/`, `03_Summary/` and `01_Raw/`: the series, the annual summary and the files of EnergyPlus, as in case 20. The annual summary gives the degree-days of each weather file and the capacities of its model (`hdd`, `cdd`, `apt_heating_capacity_W`, `ret_heating_capacity_W`, `ret_cooling_capacity_W`). The series also hold the number of occupants of each zone (`n_occ__<zone>`), so that the occupancy used by EnergyPlus can be compared with the drawn profiles.
