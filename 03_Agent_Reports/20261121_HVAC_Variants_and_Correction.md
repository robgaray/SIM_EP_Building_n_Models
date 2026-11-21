# Variantes de climatización y corrección del diagnóstico de la refrigeración (21/11/2026)

## Corrección

En `20261120_First_Run_EnergyPlus.md` y `20261120b_First_Run_Multi_Year.md` se dijo que las viviendas se refrigeraban (unos 81 MWh al año en Bilbao) aunque su documentación dice que no tienen refrigeración. Es incorrecto:

- Los termostatos de las viviendas son solo de calefacción (`ThermostatSetpoint:SingleHeating`), así que sus sistemas ideales no refrigeran.
- La variable usada, `Zone Ideal Loads Zone Total Cooling Rate`, es el efecto sobre la zona del aire que entra, incluido el aire exterior de ventilación sin tratar. Cuando ese aire está más frío que la zona, aparece como "refrigeración de zona" aunque no haya equipo.
- La energía real de los sistemas es la del aire de impulsión (`Zone Ideal Loads Supply Air Total Heating/Cooling Energy`). En el modelo base, con el SWEC de Bilbao: calefacción 66 207 kWh (viviendas 64 495, local 1 712) y refrigeración 5 949 kWh (solo el local).

Consecuencia: el resumen anual de los casos 20, 21 y 22 (`Q_heat_kWh`, `Q_cool_kWh`) suma las variables de zona, que no son la energía de los sistemas. Queda pendiente de decisión del usuario cambiarlas por las de aire de impulsión.

## Variantes (13_HVAC_Variants)

Simuladas con EnergyPlus 26.1 y el SWEC de Bilbao, energía anual del aire de impulsión:

| Variante | Calefacción [kWh] | Refrigeración [kWh] |
| --- | --- | --- |
| Modelo base | 66 207 | 5 949 |
| 01_Heating_Unlimited | 66 152 | 0 |
| 02_Heating_Current | 66 172 | 0 |
| 03_Heating_Cooling_Unlimited | 66 274 | 16 762 |
| 04_Heating_Cooling_Limited | 66 291 | 13 665 |
| 05_Heating_Cooling_Autosized | 65 377 | 16 499 |

- La calefacción apenas cambia entre limitada (1000 W por zona) y sin límite: el límite casi nunca se alcanza.
- Dimensionado automático: unos 0,6 kW de calefacción y 1 kW de refrigeración por zona de vivienda; 5,6 kW de calefacción y 10,7 kW de refrigeración en el local. Para que no salga 0, la variante libera en los días de diseño los actuadores EMS de las consignas (puerta de grados-día e histéresis del modelo base).
- Las 5 variantes terminan sin errores severos.
