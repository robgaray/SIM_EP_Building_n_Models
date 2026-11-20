# Evaluación: datos climáticos plurianuales (3 años) para el modelo 21 (20/11/2026)

## Lo que hay en la fuente actual

- climate.onebuilding.org solo publica años típicos (TMYx), no años reales (AMY). Para cada estación hay hasta cinco versiones, construidas con distintos periodos de registros horarios de NOAA ISD: `TMYx` (todo el registro), `2004-2018`, `2007-2021`, `2009-2023` y `2011-2025`.
- De las 101 estaciones seleccionadas:
  - 82 tienen los cuatro periodos.
  - 17 tienen `2007-2021`, `2009-2023` y `2011-2025` (les falta `2004-2018`).
  - 2 (Palencia y Tarragona) solo tienen `TMYx` de todo el registro. Hay estaciones cercanas con los tres periodos (Valladolid, a 47 km; Reus aeropuerto, a 12 km).
- El SWEC de Bilbao no tiene versiones plurianuales; se usaría el TMYx del aeropuerto de Bilbao.

## Opciones

### A. Tres años típicos encadenados, misma fuente (recomendada)

Para cada estación, se encadenan sus TMYx `2007-2021`, `2009-2023` y `2011-2025` en un único EPW de 3 años, etiquetados 2021, 2022 y 2023 (ninguno bisiesto, como los TMYx).

- Misma fuente y misma estación que `11_Standard_Climate_Files/`; nada se genera desde otros servicios: solo se copian las filas horarias y se cambia el año.
- Cubre 99 de las 101 estaciones; Palencia y Tarragona, con la estación cercana.
- Limitación: no son tres años reales consecutivos, sino tres años típicos de periodos solapados. Se parecen entre sí más que tres años reales, y en el cambio de año hay un salto (como el que ya hay entre los meses de un TMY).

### B. Tres años reales (AMY) de reanálisis ERA5 (Copernicus)

- Años reales consecutivos, para cualquier punto de Europa.
- Otra fuente: ERA5 es un reanálisis, no medidas de estación. Requiere una cuenta y una clave de la API de Copernicus en los secretos del entorno, y un proceso propio para convertir sus variables a EPW (radiación directa y difusa, humedad, nubosidad).

### C. Tres años reales desde NOAA ISD (la base de TMYx)

- Mismos registros de estación que TMYx, pero ISD no da radiación solar en casi ninguna estación europea: habría que calcularla con un modelo. Eso es generar datos, que queda fuera de la regla del proyecto.

## Propuesta de estructura

- `11_Standard_Climate_Files/`: lo que antes era `11_Input/01_Weather/` (ya movido).
- `12_Multi_Year_Data/`: parte propia con `Main.R`, `02_Config/` (estaciones y periodos), `03_Functions/`, `04_Scripts/` (descarga de los TMYx y montaje de los EPW de 3 años), `01_Input/` (descargas, fuera de git) y `90_Output/` (los EPW de 3 años, su `.ddy`/`.stat` y su catálogo).
- `21_Residential_Building_Multi_Year/`: el mismo edificio que el 20, con un `RunPeriod` de 1/1/2021 a 31/12/2023, el mismo código adaptado a 3 años y los climas de `12_Multi_Year_Data/`.

## Volumen

- Un EPW de 3 años ocupa unos 4,8 MB: unos 490 MB para 101 estaciones.
- Cada simulación de 3 años tardará unos 8 min y dará cerca de 1 GB de series (fuera de git).
