# Primera ejecución real de 12_Multi_Year_Data y del caso 21 (20/11/2026)

Ejecutado en una sesión del mismo entorno con las variables de Copernicus (`CDSAPI_URL`, `CDSAPI_KEY`), sobre el commit b8505fd. Los archivos generados quedan fuera de git.

## 12_Multi_Year_Data

- `Rscript 12_Multi_Year_Data/Main.R`: termina sin errores en 744 s (unos 10 min de descarga, 4 peticiones a la vez, y 2 min de construcción de los EPW). Las 99 ubicaciones se descargaron a la primera.
- 99 EPW, todos con 8 + 26 280 líneas (2021-2023).

Comparación con el TMYx 2009-2023 de la misma estación (`11_Standard_Climate_Files/`):

| Ciudad | T media ERA5 2021 / 2022 / 2023 [°C] | T media TMYx [°C] | GHI ERA5 2021 / 2022 / 2023 [kWh/m²] | GHI TMYx [kWh/m²] |
| --- | --- | --- | --- | --- |
| Bilbao | 13.3 / 14.5 / 14.6 | 14.9 | 1325 / 1402 / 1374 | 1382 |
| Madrid | 14.8 / 16.0 / 15.6 | 15.2 | 1740 / 1741 / 1797 | 1736 |
| Sevilla | 18.7 / 19.5 / 19.5 | 19.3 | 1874 / 1865 / 1913 | 1875 |
| Helsinki | 6.0 / 6.5 / 6.5 | 7.0 | 1013 / 1062 / 1066 | 1039 |
| Atenas | 18.4 / 18.2 / 18.8 | 19.0 | 1779 / 1797 / 1750 | 1755 |

La radiación global anual está dentro de ±5 % del TMYx. La temperatura de ERA5 sale entre 0,2 y 1,6 °C por debajo en las estaciones costeras, lo esperable de una celda de 0,25° frente a una estación.

## Caso 21 (Bilbao, ERA5 2021-2023)

- `Rscript 21_Residential_Building_Multi_Year/Main.R`: termina sin errores en 646 s.
- Serie: 157 680 pasos de 10 min, de 2020-12-31 23:10 a 2023-12-31 23:00 UTC, 683 columnas. T_out entre −0,1 y 34,7 °C, sin valores ausentes.

| Año | Calefacción [kWh] | Refrigeración [kWh] | Zona-horas bajo consigna de calefacción | Zona-horas sobre consigna de refrigeración |
| --- | --- | --- | --- | --- |
| 2021 | 29 558 | 110 559 | 6 943 | 959 |
| 2022 | 23 539 | 116 393 | 5 044 | 1 362 |
| 2023 | 23 855 | 116 685 | 5 372 | 1 467 |

Caso 20 (año típico SWEC de Bilbao), para comparar: 32 459 kWh de calefacción, 99 696 kWh de refrigeración, 5 934 y 1 008 zona-horas.

## Observaciones

- 2021 fue el año más frío de los tres en Bilbao (13,3 °C de media), y es el de más calefacción y más horas bajo consigna.
- La refrigeración, unas 4 veces la calefacción, y las horas bajo consigna de calefacción (unas 5 000-7 000 zona-horas al año) vienen del modelo, no del clima: ya aparecen en el caso 20. Las viviendas tienen refrigeración ideal sin límite aunque su documentación dice que solo tienen calefacción, y la calefacción de cada vivienda está limitada a 1 000 W por zona (ver `20261120_First_Run_EnergyPlus.md`).
