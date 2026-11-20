# Weather files

The folder `11_Standard_Climate_Files/` holds the weather files that every building model of the repository can be simulated with. They are shared: no model keeps weather files of its own.

## Content

There is one subfolder per weather file. Each subfolder holds three files with the same name:

- `.epw`: the hourly weather of a typical year, which EnergyPlus reads.
- `.ddy`: the design days of the location, for the sizing of systems.
- `.stat`: a summary of the climate of the location.

The file `11_Standard_Climate_Files/00_Weather_files.csv` lists every weather file: the city it stands for, the country, the weather station, its WMO number, the data set, the latitude, longitude, time zone and elevation of the station, the folder and the address it was downloaded from.

## Locations

- The 50 capitals of the Spanish provinces.
- The main European cities: the capitals of the countries of the European Union, of the United Kingdom, Norway, Switzerland, Iceland, Andorra and the Western Balkans, and some other large cities (Lyon, Marseille, Hamburg, Munich, Frankfurt, Milan, Naples, Rotterdam, Krakow, Porto, Zurich, Geneva, Manchester, Birmingham and Edinburgh).

When a city has several stations, the one chosen is a station in the city itself when there is one, and otherwise its main airport. When a city has no station, the closest one is used (for example Valletta uses Luqa, the airport of Malta).

## Sources

All the files come from [climate.onebuilding.org](https://climate.onebuilding.org), the repository of weather files for building simulation that the EnergyPlus web site points to. No file was generated or modified for this repository.

- TMYx files: typical meteorological years built from the hourly records of each station (NOAA Integrated Surface Database). The period 2009-2023 is used. For Palencia and Tarragona, whose stations have no file for that period, the TMYx file built from the whole record of the station is used.
- SWEC file of Bilbao (`ESP_Bilbao.08250_SWEC`): Spanish Weather for Energy Calculations, from the EnergyPlus weather data. It came with the first version of the repository and is kept. The TMYx file of Bilbao airport is also available.

## Adding a weather file

A new weather file is added as a new subfolder with its `.epw`, `.ddy` and `.stat` files, and a new row in `00_Weather_files.csv`. Files are only taken from recognised sources of weather data for building simulation, never generated from other weather services.
