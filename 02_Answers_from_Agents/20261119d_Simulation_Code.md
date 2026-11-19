# Código de simulación de 20_Residential_Building (19/11/2026)

## Decisiones del usuario

- Propuesta de configuración (`20261119c_Simulation_Configuration_Proposal.md`): opción A en todo menos la 3.
- Pregunta 3: guardar las series en CSV y RDS con la resolución de salida de EnergyPlus (10 min), ignoradas en git.
- Avisos de Copilot (2B): corregidos en `check_repository.py` y resueltos en la PR.

## Qué se ha hecho

- Configuración:
  - `10_Simulation.csv`: `energyplus_executable` (energyplus), `energyplus_version` (26.1), `parallel_runs` (4), `keep_raw_output` (0) y `reference_year` (2023, nuevo: año que se da al año típico para fechar las series; se comprueba que no sea bisiesto).
  - `11_Weather_selection.csv`: los 102 climas, solo Bilbao SWEC con `run = 1`.
  - `12_Output_variables.csv`: las 13 variables del modelo con nombre corto, unidad de EnergyPlus, rango y columna `summary` (energy, time, none) para el resumen anual.
- Scripts: `02_weather_selection.R`, `03_simulation.R` (EnergyPlus en paralelo con `parallel::mclapply`) y `04_results.R`.
- Funciones: `check_energyplus`, `run_energyplus`, `read_energyplus_csv`, `select_output_variables`, `validate_series`, `summarise_series`, `select_weather_runs`, `validate_output_variables`.
- Salidas en `90_Output/` (ignoradas en git): `02_Series/<clima>.csv` y `.rds`, `03_Summary/annual_summary.csv` y `03_Summary/<clima>_eplustbl.htm`, y `01_Raw/` solo si `keep_raw_output = 1` o si la ejecución falla.
- Documentación: `99_Readme/20_Residential_Building/Simulation.md`, `README.md`, `90_Structure/Structure.md` y "Variables and units" de `10_Project.md`.

## Comprobaciones

- EnergyPlus no se pudo instalar en el contenedor (los binarios de las releases no son accesibles y la compilación desde el código fuente fue denegada por los permisos del entorno).
- La cadena completa se probó con un sustituto de EnergyPlus que escribe un `eplusout.csv` con el formato real (días de diseño antes del año, variables sin unidad con `[]`, un medidor que se descarta). Resultado: 52 560 pasos de 10 min, hora en UTC según la zona horaria del clima, totales anuales iguales al cálculo a mano, salida bruta borrada y CSV/RDS ignorados por git.
- Los checks del repositorio pasan.

## Pendiente

1. Ejecutar con EnergyPlus 26.1 real (`Rscript 20_Residential_Building/Main.R`) y revisar: que `--readvars` genere todas las columnas, los rangos de `12_Output_variables.csv` y el tiempo de cálculo.
2. El hook común sigue buscando `12_Config/00_Libraries.txt` en la raíz (problema de la skill).
3. Los checks solo comprueban una tabla de rutas por repositorio.
