# Reestructuración del repositorio (19/11/2026)

## Respuestas del usuario

"2B resto": proyecto pesado; el resto, opciones recomendadas:

1. Tipo: generador de datos de referencia por simulación (modelos EnergyPlus generados con LLM + clima, para probar validación automática de modelos).
2. Pesado, con dos partes: `20_Simulation/` y `30_Postprocessing/`.
3. IDF a `20_Simulation/05_Models/01_Residential_Building/`, clima a `20_Simulation/01_Input/01_Weather/`, documentación e imágenes a `99_Readme/01_Residential_Building/`.
4. Solo estructura e instrucciones; el código que lanza EnergyPlus queda pendiente.
5. Resultados no se suben a git.
6. Sin datos privados.
7. Nombre `SIM_EP_Building_n_Models`, dirección `https://github.com/robgaray/SIM_EP_Building_n_Models`, `SIM_EP_Building_n_Models.Rproj` creado, título del README actualizado.
8. La documentación ahora cita el nombre y la ruta reales del IDF.
9. Reglas propias: EnergyPlus 26.1 y documentación por modelo en `99_Readme/NN_Name/`.

## Qué se ha hecho

- Copiados los archivos comunes: `CLAUDE.md`, `00_Core_Agent_Instructions/01`–`08`, `.claude/` (settings y hook), `.gitignore`, `999_Repository_Checks/`.
- Escrito `00_Core_Agent_Instructions/10_Project.md`.
- Creadas las carpetas `01`–`04` de agentes, `90_Structure/Structure.md` y las dos partes, cada una con `Main.R`, `02_Config/`, `03_Functions/`, `04_Scripts/01_initiation.R` y `90_Output/` (con `.gitignore`). Las rutas de las tablas son relativas a la raíz; cada parte se ejecuta con `Rscript 20_Simulation/Main.R` o `Rscript 30_Postprocessing/Main.R`.
- Archivos movidos con `git mv`, conservando su historial.
- `999_Repository_Checks/check_repository_config.csv` adaptado a las carpetas de las dos partes.
- Comprobaciones: los checks pasan; ambos `Main.R` terminan sin errores (R 4.3.3).

## Pendiente

- Código de `20_Simulation/04_Scripts/` que lance EnergyPlus para cada combinación modelo × clima (tabla de combinaciones y ruta del ejecutable en `02_Config/`), y código de `30_Postprocessing/`.
- Los checks solo leen una tabla de rutas (`paths_table` admite un único valor): se comprueba la de `20_Simulation/`, no la de `30_Postprocessing/`.
- El hook común busca `12_Config/00_Libraries.txt` en la raíz, que en un proyecto pesado no existe: en sesiones en la nube avisa y no instala las librerías de las partes. Requiere un cambio en los archivos comunes (en la skill), no en este repositorio.
- Confirmar si `30_Postprocessing/` es la segunda parte deseada o debe tener otro nombre o función.
