# Comparación con robgaray/EP_Reference_Building_WORK (23/11/2026)

## Rama main de EP_Reference_Building_WORK (b59e46a, 22/08/2026)

Sus 15 archivos son idénticos byte a byte al volcado inicial de este repositorio (commit b57cf09). Dónde están hoy aquí:

| EP_Reference_Building_WORK | SIM_EP_Building_n_Models | Estado |
| --- | --- | --- |
| `01_Building_IDF_files/Residential_Building.idf` | `20_Residential_Building/05_Models/Residential_Building.idf` | 2 `Output:Variable` añadidas (aire de impulsión de los sistemas ideales) |
| (el mismo) | `22_Residential_Building_Stochastic_Occupancy/05_Models/Residential_Building_Base.idf` | Idéntico |
| (el mismo) | `21_Residential_Building_Multi_Year/05_Models/Residential_Building_Multi_Year.idf` | `RunPeriod` 2021-2023 empezando en viernes y las 2 salidas añadidas |
| `02_Weather_EPW_files/ESP_Bilbao.08250_SWEC/*` | `11_Standard_Climate_Files/ESP_Bilbao.08250_SWEC/*` | Idénticos |
| `Model_Documentation.md` | `99_Readme/20_Residential_Building/Model_Documentation.md` | Solo la línea 5 (ruta del IDF) |
| `images/*` (8) | `99_Readme/20_Residential_Building/images/*` | Idénticas |
| `LICENSE` | `LICENSE` | Idéntico |
| `README.md` | `README.md` | Reescrito |

## Rama claude/repository-access-m5wpru (338f0aa, 27/09/2026), no fusionada en main

Tiene 7 commits más que main (unas 506 000 líneas), que no están en este repositorio:

- `10_Multiannual_Simulation/`: clima real de Bilbao de varios años, en R base:
  - fuente NASA POWER (reanálisis MERRA-2, radiación CERES, sin clave); adaptador alternativo Open-Meteo/ERA5;
  - EPW de 2016-2025 (10 años) y 2022-2025 (4 años), con 29 de febrero, radiación infrarroja calculada (Clark & Allen), códigos de tiempo presente para la lluvia, temperaturas del terreno y validación previa;
  - IDF multianuales: `RunPeriod` con años, `Treat Weather as Actual = Yes`, indicadores de nieve y salidas horarias;
  - script de simulación, test de extremo a extremo y `Mathematical_Reference.md`;
  - simulaciones con EnergyPlus 26.1 (base, 4 y 10 años, 0 errores severos) y un estudio del efecto de inicialización.
- `README.md` y `Model_Documentation.md` actualizados (rutas del IDF y del clima).

## Diferencias con 12_Multi_Year_Data y el caso 21 de este repositorio

| Aspecto | WORK (rama) | Este repositorio |
| --- | --- | --- |
| Fuente | NASA POWER (MERRA-2 0,5°×0,625°; CERES 1°) | ERA5 de Copernicus CDS (0,25°) |
| Ubicaciones | Solo Bilbao | 99 (capitales de provincia y ciudades europeas) |
| Años | 2016-2025 y 2022-2025 | 2021-2023 |
| Años bisiestos | Incluidos (29 de febrero) | Excluidos (solo años no bisiestos) |
| Radiación infrarroja | Calculada (Clark & Allen) | De ERA5 (`strd`) |
| Lluvia en el EPW | Códigos de tiempo presente | Solo profundidad de precipitación; códigos como ausentes |
| `Treat Weather as Actual` | Sí | No indicado (por defecto, No) |
| Frecuencia de salida | Horaria | 10 min (paso del modelo) |
| Archivos en git | EPW e IDF incluidos | EPW fuera de git |

## Pendiente de decisión del usuario

Qué hacer con el trabajo de la rama de EP_Reference_Building_WORK.
