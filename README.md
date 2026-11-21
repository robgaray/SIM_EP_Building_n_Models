# SIM_EP_Building_n_Models

Automatically generated (LLM) EnergyPlus simulation files for reference, and testing of automated model validation processes.

## About this repository

This repository holds a set of building energy models for EnergyPlus, together with the weather files they are simulated with and the code that runs the simulations and saves their results.

The building models were generated with the help of large language models (LLMs). They are not meant to describe a real building. They are meant to produce synthetic data of reference: series of indoor temperatures, heating and cooling loads, ventilation, solar gains and shading, for many climates. Because the model behind the data is fully known, these series can be used to test automated processes that calibrate and validate building energy models. For example, a method can be checked on whether it finds the properties of a building that are written in its model.

The repository has three kinds of content:

- Weather files. They are shared by every model, and come only from recognised sources of weather data for building simulation (see "Weather data" below).
- Cases. Each case is one building model, with its own folder, its own configuration, its own scripts and its own results. Cases are numbered from `20_` on.
- Documentation. `README.md` (this file), `90_Structure/Structure.md` for the folders and how they relate, and one readme folder per process in `99_Readme/`, with the same number and name as the folder it describes.

The models are written for EnergyPlus 26.1, and the code is written in R.

## Weather data

- `11_Standard_Climate_Files/`: one typical year per location, for the 50 capitals of the Spanish provinces and 51 main European cities. They are typical meteorological years (TMYx) from [climate.onebuilding.org](https://climate.onebuilding.org), the repository of weather files that the EnergyPlus web site points to, plus the original SWEC file of Bilbao. `11_Standard_Climate_Files/00_Weather_files.csv` lists every file, and `99_Readme/11_Standard_Climate_Files/Standard_Climate_Files.md` explains where they come from and how the stations were chosen.
- `12_Multi_Year_Data/`: weather files of three consecutive real years (2021 to 2023) for 99 of the same locations, built from the ERA5 hourly reanalysis of the Copernicus Climate Data Store, with the process that builds them. The files are not kept in git: they are built by running `12_Multi_Year_Data/Main.R`, which needs a free Copernicus account. `99_Readme/12_Multi_Year_Data/Multi_Year_Data.md` explains the source and the method.

## HVAC variants

- `13_HVAC_Variants/`: writes variants of the EnergyPlus model of the residential building with the heating and cooling chosen by the user, separately for the apartments and the retail unit: on or off, and unlimited, manual or automatic (EnergyPlus) sizing. Five example variants are kept in `13_HVAC_Variants/90_Output/`. [`99_Readme/13_HVAC_Variants/HVAC_Variants.md`](99_Readme/13_HVAC_Variants/HVAC_Variants.md) explains them.

## Shiny interface

- `70_Shiny_Interface/`: a web interface to configure and run every process of the repository, follow its log and look at its outputs, and to define new HVAC variants. Start it with `Rscript 70_Shiny_Interface/Shiny_Interface.R`. [`99_Readme/70_Shiny_Interface/Shiny_Interface.md`](99_Readme/70_Shiny_Interface/Shiny_Interface.md) explains it.

## Analyses

- `50_Weather_Analysis/`: compares, month by month, the percentiles of the hourly temperature and of the daily solar irradiation of the multi-year weather files (each year 2021 to 2023 and all together) with those of the typical year of the same station, for the 99 locations. [`99_Readme/50_Weather_Analysis/Weather_Analysis.md`](99_Readme/50_Weather_Analysis/Weather_Analysis.md) explains it. Run it with `Rscript 50_Weather_Analysis/Weather_Analysis.R`, after `12_Multi_Year_Data/`.

## Cases

| Folder | Case | Simulated period | Status | Description of the model |
| --- | --- | --- | --- | --- |
| `20_Residential_Building/` | High-rise residential building with ground-floor retail and underground garage, Bilbao (CTE climate zone C1). 66 thermal zones, 60 windows with controlled shading. | One typical year, at a time step of 10 minutes | Ready. First run with the Bilbao weather file done. | [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md) |
| `21_Residential_Building_Multi_Year/` | The same building as case 20, simulated over three consecutive real years, with the weather files of `12_Multi_Year_Data/`. | 2021 to 2023, at a time step of 10 minutes | Ready; needs the weather files of `12_Multi_Year_Data/`. | Building: [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Simulation: [`99_Readme/21_Residential_Building_Multi_Year/Simulation.md`](99_Readme/21_Residential_Building_Multi_Year/Simulation.md) |
| `22_Residential_Building_Stochastic_Occupancy/` | The same building as case 20, with a stochastic occupancy: households of 1 to 5 people (10 % of the apartments empty), occupants with student, worker, unemployed or retired profiles, telework, vacations and holidays, and the moves of each occupant between the public and private zones of its apartment, drawn as Markov chains; the retail unit also has a stochastic occupancy. | One typical year, at a time step of 10 minutes | Ready. | Building: [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Occupancy: [`99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md`](99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md) |

How to run a case and how to read its results is explained in `99_Readme/<case>/Simulation.md`, for example [`99_Readme/20_Residential_Building/Simulation.md`](99_Readme/20_Residential_Building/Simulation.md).

## How to run a case

1. Install [EnergyPlus 26.1](https://github.com/NatLabRockies/EnergyPlus/releases/tag/v26.1.0) and R.
2. Choose the weather files to simulate in `<case>/02_Config/11_Weather_selection.csv`.
3. Run the `Main.R` of the case from the root of the repository, for example:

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
