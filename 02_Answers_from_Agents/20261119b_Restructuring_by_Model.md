# Reestructuración por modelo (19/11/2026)

Sustituye al estado descrito en `20261119_Restructuring.md`.

## Decisión del usuario

El repositorio es un proyecto pesado en el que cada modelo de EnergyPlus es una carpeta de primer nivel, con su simulación, sus resultados, sus procesos y sus scripts. Solo son comunes una carpeta de archivos climáticos genéricos, el `README.md` y los subreadmes de `99_Readme/`, uno por proceso. No hay carpeta genérica de postproceso.

## Qué se ha hecho

- `11_Input/01_Weather/ESP_Bilbao.08250_SWEC/`: archivos climáticos comunes (antes en `20_Simulation/01_Input/01_Weather/`).
- `20_Residential_Building/`: la antigua `20_Simulation/`, con `Main.R`, `02_Config/`, `03_Functions/`, `04_Scripts/`, `05_Models/Residential_Building.idf` y `90_Output/`. Su tabla de rutas apunta a `11_Input/01_Weather` para el clima.
- Eliminada `30_Postprocessing/`.
- `99_Readme/20_Residential_Building/`: documentación del modelo y sus imágenes, con la ruta del IDF actualizada.
- Actualizados `README.md`, `00_Core_Agent_Instructions/10_Project.md`, `90_Structure/Structure.md` y `999_Repository_Checks/check_repository_config.csv`.
- Comprobaciones: los checks pasan y `Rscript 20_Residential_Building/Main.R` termina sin errores.

## Pendiente

1. Código que lanza EnergyPlus y trata los resultados dentro de `20_Residential_Building/04_Scripts/`.
2. Los tres avisos de Copilot sobre `999_Repository_Checks/check_repository.py` (archivo común de la skill): decidir si se corrigen en la skill o aquí.
3. El hook común busca `12_Config/00_Libraries.txt` en la raíz; en un proyecto pesado no existe, y no instala las librerías de cada modelo. Se corrige en la skill.
4. Los checks solo comprueban una tabla de rutas; con varios modelos, solo se comprobará la de `20_Residential_Building/`.
5. Con la numeración `20`–`49` caben 30 modelos.
