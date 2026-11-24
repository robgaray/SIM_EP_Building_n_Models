# Iluminación ligada a la ocupación (24/11/2026)

Decisión 8A del plan: iluminación = horario de iluminación × zona ocupada; dormitorios sin luz de 0 a 7 h; local solo abierto. Los equipos no cambian.

## Cambios

- Modelos de los casos 20, 21 y 22 (base): nuevo horario `Residential_Lighting_Private` (como `Residential_Lighting`, pero 0 de 0 a 7 h) para las 28 zonas privadas (`_W` del apartamento 1, `_E` del 2, `_N` del 3 y del 4); `Retail_Lighting` encendida de 10 a 21 h de lunes a sábado, apagada domingos, festivos y días de diseño (antes, de 9:30 a 21:30 todos los días).
- Caso 22: iluminación por zona como `Schedule:File` (`lighting_schedules.csv`): fracción de `02_Config/21_Lighting.csv` cuando la zona tiene al menos un ocupante (el local, cuando está abierto, también en festivos), 0 si no.
- Nueva salida `Zone Lights Electricity Rate` (`P_light`) en los tres casos, con su energía anual en el resumen, separada en residencial y local.
- Variantes de `13_HVAC_Variants/` regeneradas desde el nuevo modelo base.
- Caso 20: el año de referencia de las series pasa de 2023 a 2019, porque el modelo empieza el año en martes (como 2019) y 2023 empieza en domingo: las fechas de las series y los días de la semana de la simulación no coincidían. Una comprobación nueva lo detiene si vuelven a no coincidir.

## Resultados (Bilbao, SWEC)

| Caso | Calef. residencial [kWh] | Calef. local [kWh] | Refrig. local [kWh] | Iluminación residencial [kWh] | Iluminación local [kWh] |
| --- | --- | --- | --- | --- | --- |
| 20 | 64 341 | 2 447 | 5 271 | 44 799 | 22 236 |
| 22 | 82 369 | 2 926 | 5 009 | 18 450 | 21 313 |

- Caso 20: la calefacción sube (64 341 frente a 63 401 kWh en viviendas y 2 447 frente a 1 653 kWh en el local) y la refrigeración del local baja (5 271 frente a 5 949 kWh), por las menores ganancias internas de la iluminación.
- Caso 22: la iluminación residencial es el 41 % de la del caso 20, porque solo luce con gente en la zona; con menos ganancias internas, la calefacción residencial sube a 82 369 kWh.
- Comprobaciones: dormitorios sin luz de 0 a 7 h en ambos casos; local sin luz los 52 domingos, ni antes de las 10 ni después de las 21 h; en el caso 22, viviendas vacías sin luz y ninguna zona iluminada sin ocupantes.
