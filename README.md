# SIM_EP_Building_n_Models

Automatically generated (LLM) EnergyPlus simulation files for reference, and testing of automated model validation processes.

**Version 0.4 (alpha).** See "Versions" below.

> **Alpha stage.** This repository is in an early stage of development. Its models, code, configuration and results may change from one version to the next without keeping compatibility, and they have not been fully validated. It is made public before it is finished because collaborators already use its content. Use it with care, check the results you rely on, and state the version you used when you cite or share them.

## About this repository

This repository holds a set of building energy models for EnergyPlus, together with the code that runs the simulations and saves their results. The weather files they are simulated with are copied by the user into the folder `11_Weather_Files/` (see "Weather data" below).

The building models were generated with the help of large language models (LLMs). They are not meant to describe a real building. They are meant to produce synthetic data of reference: series of indoor temperatures, heating and cooling loads, ventilation, solar gains and shading, for many climates. Because the model behind the data is fully known, these series can be used to test automated processes that calibrate and validate building energy models. For example, a method can be checked on whether it finds the properties of a building that are written in its model.

The repository has three kinds of content:

- Weather files. They are shared by every model, and are copied by the user into `11_Weather_Files/` (see "Weather data" below).
- Cases. Each case is one building model, with its own folder, its own configuration, its own scripts and its own results. Cases are numbered from `20_` on.
- Documentation. `README.md` (this file), `90_Structure/Structure.md` for the folders and how they relate, and one readme folder per process in `99_Readme/`, with the same number and name as the folder it describes.

The models are written for EnergyPlus 26.1, and the code is written in R.

## Weather data

The cases read their weather files from the folder `11_Weather_Files/`, at the root of the repository. The code does not download them: the user copies them there by hand.

- `11_Weather_Files/01_Typical_Years/`: typical-year weather files (`.epw`), used by cases 20 and 22. Each one goes in a folder of its own, `<name>/<name>.epw`, or directly in the folder as `<name>.epw`. None is kept in this repository. The default selection of cases 20 and 22 is the SWEC file of Bilbao, `ESP_Bilbao.08250_SWEC`, which must be copied there before the first run.
- `11_Weather_Files/02_Multi_Year/`: weather files of several real years, compressed with gzip (`.epw.gz`) or not (`.epw`), used by case 21. Each one goes in a folder of its own, `<name>/<name>.epw.gz`, or directly in the folder.

Each case lists the weather files it is simulated with, by name, in its `02_Config/11_Weather_selection.csv`. When a selected file is not in its folder, the run stops before simulating anything, and names every missing file and the folder to copy it into.

### Example file

One weather file is kept in this repository as an example, so that case 21 can be run without copying anything: the ERA5 file of Bilbao for the ten years 2016 to 2025, `11_Weather_Files/02_Multi_Year/ESP_PV_Bilbao.AP.080250_ERA5.2016-2025/ESP_PV_Bilbao.AP.080250_ERA5.2016-2025.epw.gz` (about 2 MB). It holds the hourly data of the ERA5 cell nearest to Bilbao airport.

### How to get other weather files

The repository [SIM_Reference_Climate](https://github.com/robgaray/SIM_Reference_Climate) is an independent tool that downloads or builds weather files on the computer of the user. It does not store weather files online. It writes them with the names and the folder layout that this repository expects, so its output folders can be copied as they are:

- Typical years: the typical meteorological years (TMYx) of [climate.onebuilding.org](https://climate.onebuilding.org) for the capitals of the Spanish provinces and the main European cities, and the SWEC file of Bilbao. Copy the folders of its `11_Standard_Climate_Files/90_Output/` into `11_Weather_Files/01_Typical_Years/`. The TMYx files are not distributed with this repository: each user gets them from their source.
- Ten-year files: hourly files of 2016 to 2025 for 20 locations, built from the ERA5 reanalysis. Copy the folders of its `12_Multi_Year_Data/90_Output/02_Weather/` into `11_Weather_Files/02_Multi_Year/`.

Any other `.epw` file can also be used, by copying it into the right folder and adding its name to the weather selection of the case.

### Sources and licences

The example file of Bilbao is derived from the ERA5 hourly reanalysis of the Copernicus Climate Change Service, distributed under the Licence to Use Copernicus Products:

- Contains modified Copernicus Climate Change Service information 2026. Neither the European Commission nor ECMWF is responsible for any use that may be made of the Copernicus information or data it contains.
- Hersbach, H., Bell, B., Berrisford, P., Biavati, G., Horányi, A., Muñoz Sabater, J., Nicolas, J., Peubey, C., Radu, R., Rozum, I., Schepers, D., Simmons, A., Soci, C., Dee, D., Thépaut, J-N. (2023): ERA5 hourly data on single levels from 1940 to present. Copernicus Climate Change Service (C3S) Climate Data Store (CDS). DOI: [10.24381/cds.adbb2d47](https://doi.org/10.24381/cds.adbb2d47).

The typical-year files (TMYx, SWEC) are not distributed with this repository. Their sources and licences are given by SIM_Reference_Climate and by climate.onebuilding.org.

## HVAC variants

- `13_HVAC_Variants/`: writes variants of the EnergyPlus model of the residential building with the heating and cooling chosen by the user, separately for the apartments and the retail unit: on or off, and unlimited, manual or automatic (EnergyPlus) sizing. Five example variants are kept in `13_HVAC_Variants/90_Output/`. [`99_Readme/13_HVAC_Variants/HVAC_Variants.md`](99_Readme/13_HVAC_Variants/HVAC_Variants.md) explains them.

## Shiny interface

- `70_Shiny_Interface/`: a web interface to configure and run every process of the repository, follow its log and look at its outputs, and to define new HVAC variants. Start it with `Rscript 70_Shiny_Interface/Shiny_Interface.R`. [`99_Readme/70_Shiny_Interface/Shiny_Interface.md`](99_Readme/70_Shiny_Interface/Shiny_Interface.md) explains it.

## Cases

| Folder | Case | Simulated period | Status | Description of the model |
| --- | --- | --- | --- | --- |
| `20_Residential_Building/` | High-rise residential building with ground-floor retail and underground garage, Bilbao (CTE climate zone C1). 66 thermal zones, 60 windows with controlled shading. It can be simulated with 68 envelope variants: the model as it is written, seven new-build levels from before 1940 to the Spanish building code of 2019, and retrofits, with the values of the climate zone of each Spanish weather file or of the building typology of the country of the others. | One typical year, at a time step of 10 minutes | Ready. Run with the Bilbao weather file; envelope variants validated in several climates. | [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Envelope variants: [`99_Readme/20_Residential_Building/Envelope_Variants.md`](99_Readme/20_Residential_Building/Envelope_Variants.md) |
| `21_Residential_Building_Multi_Year/` | The same building as case 20, simulated over consecutive real years, with weather files cut from multi-year weather files, such as the ten-year ERA5 file of Bilbao kept as an example. | From `first_year` to `last_year` (2023 to 2025 by default), leap days included, with hourly output | Ready. Run for Bilbao, Sevilla and Helsinki. | Building: [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Simulation: [`99_Readme/21_Residential_Building_Multi_Year/Simulation.md`](99_Readme/21_Residential_Building_Multi_Year/Simulation.md) |
| `22_Residential_Building_Stochastic_Occupancy/` | The same building as case 20, with a stochastic occupancy: households of 1 to 5 people (10 % of the apartments empty), occupants with student, worker, unemployed or retired profiles, telework, vacations and holidays, and the moves of each occupant between the public and private zones of its apartment, drawn as Markov chains; the retail unit also has a stochastic occupancy. | One typical year, at a time step of 10 minutes | Ready. | Building: [`99_Readme/20_Residential_Building/Model_Documentation.md`](99_Readme/20_Residential_Building/Model_Documentation.md). Occupancy: [`99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md`](99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md) |

How to run a case and how to read its results is explained in `99_Readme/<case>/Simulation.md`, for example [`99_Readme/20_Residential_Building/Simulation.md`](99_Readme/20_Residential_Building/Simulation.md).

## Heating and cooling capacities

The heating and cooling systems of the building have limited capacities, like real equipment. Each case sizes them before it simulates the model, so that a cold climate or an old building gets more heating and a hot climate more cooling.

In case 20, by default, each run (one weather file with one envelope variant) is first simulated without capacity limits. The capacity of each system is then the load that is exceeded in only 1 % of the hours of that simulation, rounded up to the next 500 W, and the run is simulated again with it. So the capacities follow both the climate and the envelope, and a run takes about one and a half times as long.

Cases 21 and 22 size the capacities from the annual heating and cooling degree-days of the weather file (HDD and CDD, from the daily mean temperatures, with a base of 15 °C); case 20 can also do so. Case 21 uses their mean over all the complete years of its multi-year weather file. The capacities are, before rounding up to the next 500 W:

- heating of each apartment zone: 33 · √HDD W;
- heating of the retail unit: 5.5 · HDD W;
- cooling of the retail unit: 550 · √CDD W.

For Bilbao (SWEC typical year) this gives 1 000 W per apartment zone, 5 000 W of heating and 13 000 W of cooling in the retail unit, the values written in the models of the cases. These formulas do not follow the envelope variants. Each system can also keep the capacity of the model. Both ways of sizing, their settings and examples are explained in [`99_Readme/20_Residential_Building/Simulation.md`](99_Readme/20_Residential_Building/Simulation.md).

## How to run a case

1. Install [EnergyPlus 26.1](https://github.com/NatLabRockies/EnergyPlus/releases/tag/v26.1.0) and R.
2. Copy the weather files to simulate into `11_Weather_Files/` (see "Weather data" above). Case 21 can run with the example file of Bilbao, which is already there.
3. Choose the weather files to simulate in `<case>/02_Config/11_Weather_selection.csv`. It lists every weather file of SIM_Reference_Climate for the case (151 typical years for cases 20 and 22, 20 ten-year ERA5 locations for case 21); only Bilbao is selected at first. In case 20, choose also the envelope variants in `20_Residential_Building/02_Config/14_Envelope_variants.csv`; only the model as it is written is selected at first.
4. Run the `Main.R` of the case from the root of the repository, for example:

   ```bash
   Rscript 20_Residential_Building/Main.R
   ```

The results (the model simulated in each run, with its capacities, the series of the output variables as CSV and RDS files, an annual summary with the degree-days, the sizing and the capacities of each run, and the tables of EnergyPlus) are written to the `90_Output/` folder of the case. A run is one weather file, and in case 20 one weather file with one envelope variant. They are not kept in git: they are made again by running the case. A one-year run takes a few minutes (about one and a half times as long in case 20, with its pre-simulation), and its series take several hundred MB.

## Future development

This repository will grow in several ways:

- New cases: other types of buildings (for example offices, schools or single-family houses), other construction standards, and other heating, cooling and ventilation systems.
- Variations of the existing cases: changes in their envelope, their systems, their control or their occupancy, to produce families of related models.
- More weather data: other locations, other periods, and weather files of several years.
- More results: other output variables, other time steps, and new ways to summarise and compare the simulations.
- Tools that use the data of reference to test the calibration and validation of building energy models.

## Known issues

- In case 20, every apartment zone gets the same heating capacity: the middle value (the median) of the capacities that the pre-simulation finds for the 56 zones. This stands for the same equipment in every flat. In buildings with an old roof (the variant `PRE1940`, and the retrofits of windows and facade that keep the old roof), the flats of the top floor lose much more heat than the others. There, the top-floor zones stay below their heating setpoint in up to about 19 % of their hours, and all the apartment zones together in up to about 3 % of their hours, instead of about 1 %. The shortfall is real in the results: it stays in the top floor, where it can be seen and measured in the series.

## Versions

The repository is developed in a private working copy. Versions are published here from time to time. Each version is the state of the repository on its date. The number of a version grows by 0.1 with each published version while the repository is in its alpha stage.

| Version | Date | Content |
| --- | --- | --- |
| 0.4 | December 2026 | First public version. Envelope variants of case 20, and heating and cooling capacities sized for each run. |
| 0.3 | November 2026 | HVAC variants, Shiny interface, lighting tied to occupancy, shared weather folder and heating and cooling capacities from the degree-days. |
| 0.2 | November 2026 | Repository structure, simulation code of the residential building, weather files, and cases 21 and 22. |
| 0.1 | September 2026 | First EnergyPlus model of the residential building. |

### Version 0.4

- Case 20 can be simulated with envelope variants: the construction of other periods (from before 1940 to the Spanish CTE 2019) and their retrofits. Spanish weather files take the Spanish values of their climate zone. Weather files of other countries take the values of their national typology of TABULA. By default, only the model as it is written is simulated.
- The documentation of the envelope variants gives the source of every value.
- The Shiny interface lets the user choose the envelope variants of case 20.
- In case 20, the heating and cooling capacities of each run are sized by a first simulation of the same run without capacity limits. The capacity of each system is the 99th percentile of its hourly load, rounded up to 500 W. A run then takes about one and a half times as long.
- The annual summary of case 20 gives the envelope variant, the climate zone and the heat loss coefficients of each run.

### Version 0.3

- HVAC variants of the model of case 20 (`13_HVAC_Variants/`): heating and cooling of the apartments and of the retail unit, each unlimited, manual or autosized.
- Shiny interface (`70_Shiny_Interface/`): it edits the configuration of every part, runs it, and shows its log and its outputs.
- Heating and cooling are given separately for the residential zones and for the retail unit.
- Lighting is only on when its zone is occupied.
- Every case reads its weather files from the shared folder `11_Weather_Files/`. The example ERA5 file of Bilbao (2016 to 2025) is included.
- Case 21 simulates the real years 2023 to 2025 by default, leap days included, and several of its errors were corrected.
- The heating and cooling capacities of every case are sized from the heating and cooling degree-days of the weather file.
- The full lists of weather files are back in the configuration of each case, all of them inactive except Bilbao.

### Version 0.2

- The repository gets its folder structure: one folder per case, shared weather files and documentation.
- Case 20: simulation of the residential building with EnergyPlus 26.1, and series of its output variables.
- Weather files of the Spanish provincial capitals and of the main European cities.
- Case 21: the residential building simulated with several real years of weather data (ERA5).
- Case 22: the residential building with stochastic occupancy.

### Version 0.1

- First EnergyPlus model of the residential building, generated with the help of large language models.

## Authorship

Developed by Roberto Garay Martinez.

The building models, part of their documentation and part of the code were generated with the help of large language models, and reviewed by the author.

## License

This repository is distributed under the GNU General Public License v3.0. See [`LICENSE`](LICENSE).
