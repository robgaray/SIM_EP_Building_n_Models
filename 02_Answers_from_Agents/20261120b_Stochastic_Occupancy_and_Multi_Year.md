# Caso 22 (ocupación estocástica) y decisiones sobre los datos plurianuales (20/11/2026)

## Decisiones del usuario

- Datos plurianuales (`20261120_Multi_Year_Evaluation.md`): 1B (tres años reales del reanálisis ERA5 de Copernicus), 2B (Palencia y Tarragona fuera), 3A (Bilbao con la ubicación de la estación del aeropuerto), 4B (los archivos de 3 años no se suben a git; se regeneran con `12_Multi_Year_Data/Main.R`).
- `11_Input/` pasa a `11_Standard_Climate_Files/` (hecho).
- Nuevo caso 22: ocupación estocástica de viviendas y local comercial como cadena de Markov, generada en R e introducida en EnergyPlus, con un documento detallado.

## Qué se ha hecho en el caso 22

- `22_Residential_Building_Stochastic_Occupancy/`: el edificio del caso 20 (`05_Models/Residential_Building_Base.idf`) con ocupación estocástica.
- Configuración nueva: `13_Occupancy.csv` (parámetros), `14_Calendar.csv` (festivos de España y País Vasco 2023, Navidad, Semana Santa, verano y vacaciones escolares), `15_Household_size.csv`, `16_Occupant_profiles.csv`, `17_Presence_targets.csv`, `18_Apartment_zones.csv` (zona pública y privada), `19_Retail_targets.csv` y `20_Plots.csv`.
- Generación: hogares (10 % vacíos, de 1 a 5 personas), perfiles (estudiante, trabajador, desempleado, jubilado), teletrabajo, vacaciones (bloque de verano de al menos la mitad de los días y bloques cerca de festivos y Navidad/Semana Santa), tipos de día y cadenas de Markov de cada ocupante (fuera, zona pública, zona privada) y del local.
- Modelo: un `Schedule:File` por zona, número de personas de cada zona igual al tamaño del hogar, `RunPeriod` empezando en domingo (1/1/2023) y la variable `Zone People Occupant Count`.
- Documento: `99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md`, con figuras, y `Simulation.md`.

## Comprobaciones

- La generación tarda unos 5 s; la simulación con Bilbao SWEC, 3 min 37 s en total.
- El número de ocupantes que aplica EnergyPlus en cada zona coincide con los perfiles (diferencia máxima 1e-4, por el redondeo a 4 decimales). Las viviendas vacías tienen 0 ocupantes; el local llega a 43 personas.
- Resumen anual frente al caso 20: calefacción 39 077 kWh (+20 %), refrigeración 85 301 kWh (−14 %), por la menor presencia media (37,6 personas de media en las viviendas).
- Los checks del repositorio pasan.

## Supuestos a confirmar

1. "28 semanas" de vacaciones se ha tomado como 28 días naturales (`vacation_days`).
2. Los miembros de un hogar son independientes salvo en vacaciones.
3. Iluminación, equipos y consignas siguen los horarios deterministas del caso 20, también en viviendas vacías y en vacaciones.

## Pendiente

- `12_Multi_Year_Data/` y caso 21: necesitan la clave de la API de Copernicus (`CDSAPI_KEY` y `CDSAPI_URL`) en el entorno.
