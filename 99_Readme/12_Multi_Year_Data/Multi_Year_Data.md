# Multi-year weather data

`12_Multi_Year_Data/` builds EnergyPlus weather files of three consecutive real years, 2021 to 2023, for the locations of the standard climate files of `11_Standard_Climate_Files/`. Case 21 is simulated with them.

## Source

The data come from the **ERA5 hourly reanalysis** of the European Centre for Medium-Range Weather Forecasts (ECMWF), distributed by the Copernicus Climate Data Store (CDS). The dataset used is *ERA5 hourly time-series data on single levels* (`reanalysis-era5-single-levels-timeseries`), which gives the hourly series of one point of the ERA5 grid.

ERA5 is a reanalysis: a reconstruction of the past weather that combines observations with a weather model, on a grid of 0.25° (about 25 km in Spain). It covers every location and every hour without gaps, and gives every variable that an EnergyPlus weather file needs, solar radiation included. Its values are those of a grid cell, not of a station: in places where the weather changes over short distances (coasts, mountains, cities), they can differ from the measurements of a nearby station.

## Locations

The locations are those of `11_Standard_Climate_Files/00_Weather_files.csv`, except those listed in `12_Multi_Year_Data/02_Config/11_Excluded_locations.csv`:

- Palencia and Tarragona, left out by decision of the user.
- The SWEC file of Bilbao, as Bilbao is covered by the station of Bilbao airport.

That leaves 99 locations. Each one is requested at the coordinates of its standard weather file, and ERA5 answers with the series of the nearest cell of its grid. The weather file takes the coordinates of that cell, so that the position of the sun agrees with the radiation, and the time zone and elevation of the standard weather file.

## How the weather files are built

For each location, the hourly ERA5 series from 31 December 2020 to 1 January 2024 (one day more on each side, to cover every time zone of Europe) is turned into the hourly rows of an EPW file from 1 January 2021 to 31 December 2023, in local standard time:

| EPW field | From ERA5 |
| --- | --- |
| Dry bulb and dew point temperature [°C] | 2 m temperature and 2 m dew point temperature |
| Relative humidity [%] | From the two temperatures (Magnus formula over water) |
| Atmospheric pressure [Pa] | Surface pressure |
| Horizontal infrared radiation [Wh/m²] | Surface thermal radiation downwards |
| Global horizontal radiation [Wh/m²] | Surface solar radiation downwards |
| Direct normal radiation [Wh/m²] | Total sky direct solar radiation at surface, divided by the cosine of the solar zenith angle at the middle of the hour; 0 when the sun is less than 5° above the horizon |
| Diffuse horizontal radiation [Wh/m²] | Global minus direct horizontal radiation |
| Extraterrestrial radiation [Wh/m²] | Calculated from the position of the sun |
| Wind direction [°] and speed [m/s] | 10 m wind components |
| Total and opaque sky cover [tenths] | Total cloud cover |
| Liquid precipitation depth [mm] | Total precipitation |

ERA5 gives its radiation and precipitation as amounts over the hour that ends at its time stamp, as the EPW format does, so each row of the file takes the ERA5 values of the end of its hour. The other fields of the EPW format (illuminance, visibility, snow…) are written as missing, and EnergyPlus does not use them in these models.

Each weather file is a folder in `12_Multi_Year_Data/90_Output/02_Weather/` with:

- `<name>.epw`: the three years, with a data period from 1/1/2021 to 12/31/2023, so that EnergyPlus reads them as consecutive actual years;
- `<name>.ddy` and `<name>.stat`: the design days and climate summary of the standard weather file of the same location.

`12_Multi_Year_Data/90_Output/02_Weather/00_Weather_files.csv` lists them, with the same columns as the catalogue of the standard climate files. The names end in `_ERA5.2021-2023`, for example `ESP_PV_Bilbao.AP.080250_ERA5.2021-2023`.

The years 2021 to 2023 have no 29 February. Other years can be set in `12_Multi_Year_Data/02_Config/10_Download.csv`, but they shall not include a leap year.

## How to run it

1. Create an account in the [Copernicus Climate Data Store](https://cds.climate.copernicus.eu), and accept the licence of the ERA5 datasets (*Licence to use Copernicus Products*) on the download page of the dataset.
2. Set two environment variables: `CDSAPI_URL` = `https://cds.climate.copernicus.eu/api`, and `CDSAPI_KEY` = your personal access token, from your profile page in the CDS. The token is never written in the repository.
3. Install R with the packages `httr2` and `jsonlite`.
4. Run, from the root of the repository:

   ```bash
   Rscript 12_Multi_Year_Data/Main.R
   ```

Each location is one request to the CDS, which takes about half a minute; four requests run at the same time. The ERA5 series are kept in `12_Multi_Year_Data/90_Output/01_ERA5/`, and a location already downloaded is not requested again, so an interrupted run goes on where it stopped.

The weather files are not kept in git (about 5 MB each, 480 MB in all): they are made again by running this part.

## Licence

ERA5 is distributed under the *Licence to use Copernicus Products*. Users of these weather files shall cite the source: Hersbach, H. et al. (2023): *ERA5 hourly data on single levels from 1940 to present*. Copernicus Climate Change Service (C3S) Climate Data Store (CDS), DOI: 10.24381/cds.adbb2d47.
