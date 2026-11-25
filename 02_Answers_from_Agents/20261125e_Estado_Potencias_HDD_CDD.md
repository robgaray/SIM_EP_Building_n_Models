# Estado de las potencias por HDD/CDD

Resumen de la implementación de `20261125c_Propuesta_Potencias_HDD_CDD.md`, con las decisiones de `20261125d_Decisiones_Potencias_HDD_CDD.md` (todas A).

## Hecho

- Casos 20, 21 y 22: fichero nuevo de parámetros (`13_HVAC_Sizing.csv` en 20 y 21, `22_HVAC_Sizing.csv` en 22), con fila en la tabla de rutas y rangos en `08_Parameter_ranges.csv`. Temperaturas base 15 °C, modo por sistema (`degree_days` o `model`), coeficientes 33 / 5,5 / 550, exponentes 0,5 / 1 / 0,5, paso de 500 W y rango de la temperatura seca del EPW (−70 a 70 °C).
- Tres funciones por caso: `compute_degree_days`, `compute_hvac_capacities` y `set_hvac_capacities` (y `find_idf_objects` copiada al caso 20). Potencia = máx(paso, techo(coef · DD^exp / paso) · paso). El caudal de refrigeración del local mantiene la proporción del modelo.
- Un modelo por clima en `90_Output/00_Model/` de cada caso, simulado en lugar del IDF base. Caso 22: copia del modelo estocástico. Caso 21: copia del modelo de varios años; los grados-día son la media de todos los años completos del fichero (19A).
- `annual_summary.csv` gana `hdd`, `cdd`, `apt_heating_capacity_W`, `ret_heating_capacity_W` y `ret_cooling_capacity_W`; la consola da una línea por clima.
- IDF base de los tres casos: 1 000 / 5 000 / 13 000 W y caudal 1,0769 m³/s (21A). `11_Variants.csv` pasa las variantes `02` y `04` a esos valores y se regeneran; las otras solo cambian espacios en dos comentarios (20A: el código de `13_HVAC_Variants` no cambia).
- Listas completas de climas: 151 años tipo en los casos 20 y 22 y 20 ubicaciones ERA5 en el 21, todas desactivadas salvo Bilbao.
- Documentación: readmes de los tres casos, `Model_Documentation.md`, `HVAC_Variants.md` (con la tabla de resultados de las variantes recalculada), `README.md` y `90_Structure/Structure.md`.

## Validación

| Ejecución | Potencias (W) | Viviendas sin consigna | Local, calefacción | Local, refrigeración | Calefacción residencial |
| --- | --- | --- | --- | --- | --- |
| Caso 20, Bilbao SWEC | 1 000 / 5 000 / 13 000 | 6 349 zh | 130 h | 29 h | 66 390 kWh (antes 66 416) |
| Caso 20, Helsinki TMYx | 2 000 / 17 500 / 8 500 | 7 669 zh | 197 h | 55 h | 245 804 kWh |
| Caso 20, Sevilla TMYx | 1 000 / 2 500 / 24 500 | 2 171 zh | 24 h | 28 h | 22 999 kWh |
| Caso 22, Bilbao SWEC | 1 000 / 5 000 / 13 000 | 9 858 zh | 175 h | 29 h | 84 107 kWh (antes 84 091) |
| Caso 21, Bilbao ERA5 2023 | 1 000 / 5 500 / 13 000 | 7 142 zh | 124 h | 213 h | 58 211 kWh (antes 58 197) |
| Caso 21, Bilbao ERA5 2024 | ídem | 4 357 zh | 54 h | 106 h | 54 918 kWh (antes 54 916) |
| Caso 21, Bilbao ERA5 2025 | ídem | 4 615 zh | 56 h | 226 h | 53 920 kWh (antes 53 913) |

- Los grados-día y las potencias reproducen la calibración (Bilbao SWEC 881 / 535; Bilbao ERA5 913 / 548, media de 10 años). Las tres ejecuciones del caso 20 coinciden con las de validación de la propuesta.
- Ninguna ejecución tiene errores graves.
- En el caso 21, la refrigeración del local sigue sin alcanzar la consigna 106 a 226 h al año (antes 713 a 1 233 h): los años reales de ERA5 son más cálidos que el año tipo SWEC.

## Pendiente

- El texto de una decisión consolidada sobre las fórmulas, para que el usuario lo apruebe.
- El apartado «Weather» de `99_Readme/21_Residential_Building_Multi_Year/Simulation.md` aún describe la descarga desde GitHub y la caché `01_Input/Weather_cache/`, que ya no existen; falta el permiso para corregirlo.
