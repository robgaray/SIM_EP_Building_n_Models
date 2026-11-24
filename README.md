# SIM_EP_Building_n_Models

Automatically generated (LLM) EnergyPlus simulation files for reference, and testing of automated model validation processes.

## About this repository

This repository holds a set of building energy models for EnergyPlus, together with the code that runs the simulations and saves their results. The weather files they are simulated with are kept in a separate repository, [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate).

The building models were generated with the help of large language models (LLMs). They are not meant to describe a real building. They are meant to produce synthetic data of reference: series of indoor temperatures, heating and cooling loads, ventilation, solar gains and shading, for many climates. Because the model behind the data is fully known, these series can be used to test automated processes that calibrate and validate building energy models. For example, a method can be checked on whether it finds the properties of a building that are written in its model.

The repository has three kinds of content:

- Weather files. They are shared by every model, and come from the repository SIM_Reference_Climate (see "Weather data" below).
- Cases. Each case is one building model, with its own folder, its own configuration, its own scripts and its own results. Cases are numbered from `20_` on.
- Documentation. `README.md` (this file), `90_Structure/Structure.md` for the folders and how they relate, and one readme folder per process in `99_Readme/`, with the same number and name as the folder it describes.

The models are written for EnergyPlus 26.1, and the code is written in R.

## Weather data

The weather files come from the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate), which lists them, keeps their sources and licences, and explains how they were made. Cases 20 and 22 use typical years: one typical meteorological year (TMYx) per location, for the capitals of the Spanish provinces and the main European cities, plus the SWEC file of Bilbao. SIM_Reference_Climate lists them, and the files themselves are downloaded from [climate.onebuilding.org](https://climate.onebuilding.org). Case 21 uses weather files of ten real years, 2016 to 2025, for 20 locations, built from the ERA5 reanalysis and kept in SIM_Reference_Climate as compressed (gzip) files.

## HVAC variants

- `13_HVAC_Variants/`: writes variants of the EnergyPlus model of the residential building with the heating and cooling chosen by the user, separately for the apartments and the retail unit: on or off, and unlimited, manual or automatic (EnergyPlus) sizing. Five example variants are kept in `13_HVAC_Variants/90_Output/`. [`99_Readme/13_HVAC_Variants/HVAC_Variants.md`](99_Readme/13_HVAC_Variants/HVAC_Variants.md) explains them.

## Shiny interface

- `70_Shiny_Interface/`: a web interface to configure and run every process of the repository, follow its log and look at its outputs, and to define new HVAC variants. Start it with `Rscript 70_Shiny_Interface/Shiny_Interface.R`. [`99_Readme/70_Shiny_Interface/Shiny_Interface.md`](99_Readme/70_Shiny_Interface/Shiny_Interface.md) explains it.

## Cases

| Folder | Case | Simulated period | Status | Description of the model |
| --- | --- | --- | --- | --- |
| `20_Residential_Building/` | High-rise residential building with ground-floor retail and underground garage, Bilbao (CTE climate zone C1). 66 thermal zones, 60 windows with controlled shading. | One typical year, at a time step of 10 minutes | Ready. First run with the Bilbao weather file done. | [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md) |
| `21_Residential_Building_Multi_Year/` | The same building as case 20, simulated over consecutive real years, with weather files cut from the ten-year ERA5 files of SIM_Reference_Climate. | From `first_year` to `last_year` (2023 to 2025 by default), leap days included, with hourly output | Ready. Run for Bilbao, Sevilla and Helsinki. | Building: [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Simulation: [`99_Readme/21_Residential_Building_Multi_Year/Simulation.md`](99_Readme/21_Residential_Building_Multi_Year/Simulation.md) |
| `22_Residential_Building_Stochastic_Occupancy/` | The same building as case 20, with a stochastic occupancy: households of 1 to 5 people (10 % of the apartments empty), occupants with student, worker, unemployed or retired profiles, telework, vacations and holidays, and the moves of each occupant between the public and private zones of its apartment, drawn as Markov chains; the retail unit also has a stochastic occupancy. | One typical year, at a time step of 10 minutes | Ready. | Building: [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Occupancy: [`99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md`](99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md) |

How to run a case and how to read its results is explained in `99_Readme/<case>/Simulation.md`, for example [`99_Readme/20_Residential_Building/Simulation.md`](99_Readme/20_Residential_Building/Simulation.md).

## How to run a case

1. Install [EnergyPlus 26.1](https://github.com/NatLabRockies/EnergyPlus/releases/tag/v26.1.0) and R.
2. Optionally, clone the repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate) next to this repository (in the same parent folder). Without it, each case downloads only the weather files it needs, and keeps them in its `01_Input/Weather_cache/` folder for the next runs.
3. Choose the weather files to simulate in `<case>/02_Config/11_Weather_selection.csv`.
4. Run the `Main.R` of the case from the root of the repository, for example:

   ```bash
   Rscript 20_Residential_Building/Main.R
   ```

The results (the series of the output variables as CSV and RDS files, an annual summary and the tables of EnergyPlus) are written to the `90_Output/` folder of the case. They are not kept in git: they are made again by running the case. A one-year run takes a few minutes per weather file, and its series take several hundred MB.

## Future development

This repository will grow in several ways:

- New cases: other types of buildings (for example offices, schools or single-family houses), other construction standards, and other heating, cooling and ventilation systems.
- Variations of the existing cases: changes in their envelope, their systems, their control or their occupancy, to produce families of related models.
- More weather data: other locations, other periods, and weather files of several years.
- More results: other output variables, other time steps, and new ways to summarise and compare the simulations.
- Tools that use the data of reference to test the calibration and validation of building energy models.

## Authorship

Developed by Roberto Garay Martinez.

The building models, part of their documentation and part of the code were generated with the help of large language models, and reviewed by the author.

## License

This repository is distributed under the GNU General Public License v3.0. See [`LICENSE`](LICENSE).
