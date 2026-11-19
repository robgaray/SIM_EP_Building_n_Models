# Propuesta de configuración de la simulación (19/11/2026)

Para `20_Residential_Building/`. Antes de escribir el código que lanza EnergyPlus, se proponen los archivos de configuración, con los tipos y rangos que validará el código.

## Hechos del modelo

- `Residential_Building.idf`: EnergyPlus 26.1, `Timestep 6` (10 min), un `RunPeriod` de año completo (1/1–31/12).
- 13 `Output:Variable` con clave `*` y frecuencia `Timestep`: temperaturas de zona, cargas ideales de calefacción y refrigeración, horas fuera de consigna, renovaciones por ventilación e infiltración, persianas y radiación solar, temperatura exterior y radiación global horizontal (EMS).
- Con 66 zonas y 60 ventanas, cada simulación anual a 10 min da unas 52 560 filas y cientos de columnas: varios cientos de MB de CSV por clima. Con 102 climas, decenas de GB.

## Archivos propuestos

### 02_Config/10_Simulation.csv (parameter,value,unit)

| Parámetro | Tipo | Rango | Valor inicial |
| --- | --- | --- | --- |
| energyplus_executable | text | — | `energyplus` (en el PATH) |
| energyplus_version | text | — | `26.1`, comparado con `Version` del IDF |
| parallel_runs | integer | 1 – 64 | 4 |
| keep_raw_output | integer (boolean 0/1) | 0 – 1 | 0: se borran los `eplusout.*` tras extraer los datos |

### 02_Config/11_Weather_selection.csv (tabla)

| Columna | Tipo | Valores |
| --- | --- | --- |
| folder | text | una carpeta de `11_Input/01_Weather/00_Weather_files.csv` |
| run | integer (boolean 0/1) | 0 – 1 |

Una fila por archivo climático del catálogo; se simulan las filas con `run = 1`.

### 02_Config/12_Output_variables.csv (tabla de variables)

| Columna | Tipo | Valores |
| --- | --- | --- |
| energyplus_name | text | nombre de la variable en EnergyPlus |
| short_name | text | nombre corto en el código |
| magnitude | text | temperature, power, time, air_change_rate, radiation, angle, fraction |
| unit_source | text | unidad en EnergyPlus (C, W, hr, ach, W/m2, deg, -) |
| unit_analysis | text | unidad del análisis (degC, W, h, 1/h, W/m2, deg, -) |
| lim_low, lim_high | number | rango físico para validar los resultados |

## Salidas

- `90_Output/01_Raw/<clima>/`: salida de EnergyPlus de cada clima (borrada si `keep_raw_output = 0`).
- `90_Output/02_Series/<clima>.rds`: series a 10 min de las variables de la tabla, con columna `time` en UTC.
- `90_Output/03_Summary/`: resumen anual por clima (energía de calefacción y refrigeración, horas fuera de consigna), con los informes `AllSummary` de EnergyPlus.
