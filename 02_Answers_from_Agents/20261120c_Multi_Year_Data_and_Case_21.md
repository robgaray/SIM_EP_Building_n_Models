# Datos plurianuales (12) y caso 21 (20/11/2026)

## Decisiones aplicadas

- 1B: tres años reales (2021-2023) del reanálisis ERA5 de Copernicus.
- 2B: Palencia y Tarragona fuera (99 ubicaciones).
- 3A: Bilbao con la ubicación de la estación del aeropuerto; el SWEC queda fuera de `12_`.
- 4B: los archivos de 3 años no se suben a git; se generan con `Rscript 12_Multi_Year_Data/Main.R`.

## Qué se ha hecho

- `12_Multi_Year_Data/`: parte propia. Descarga de ERA5 con el dataset de series de punto `reanalysis-era5-single-levels-timeseries` (una petición por ubicación, unos 25 s, 4 a la vez, reanudable), conversión a EPW de 3 años y catálogo con las mismas columnas que el de `11_`. Lee `CDSAPI_URL` y `CDSAPI_KEY` del entorno.
- `21_Residential_Building_Multi_Year/`: el edificio del caso 20 con `RunPeriod` de 1/1/2021 a 31/12/2023, lectura de resultados de varios años y resumen por año (en hora local).
- Documentación: `99_Readme/12_Multi_Year_Data/Multi_Year_Data.md`, `99_Readme/21_Residential_Building_Multi_Year/Simulation.md`, README, `10_Project.md` (nueva excepción a la regla de fuentes climáticas, por decisión del usuario) y `90_Structure/Structure.md`.

## Comprobaciones

- Clave y licencia de Copernicus verificadas desde una sesión nueva del mismo entorno (esta sesión no tiene las variables).
- Conversión a EPW probada con una serie sintética con el formato exacto de ERA5: 26 280 horas, periodo 1/1/2021-12/31/2023.
- Caso 21 ejecutado con EnergyPlus 26.1 sobre ese EPW sintético: termina sin errores en 10 min, 157 680 pasos de 10 min, resumen de 2021, 2022 y 2023. Los archivos sintéticos se han borrado.
- Los checks del repositorio pasan.

## Pendiente

- Ejecutar `12_Multi_Year_Data/Main.R` con la clave real y el caso 21 con el EPW real de Bilbao (en una sesión con las variables de Copernicus).
- Las sesiones nuevas necesitan R con `httr2` y `jsonlite`, y EnergyPlus 26.1: el hook común no los instala en un proyecto pesado.
