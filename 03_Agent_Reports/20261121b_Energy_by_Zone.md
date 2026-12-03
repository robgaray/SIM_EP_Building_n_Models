# Energía de climatización separada por zona residencial y local (21/11/2026)

Sustituye a las cifras de `20261121_HVAC_Variants_and_Correction.md`, que sumaban también los días de diseño (un 2 % más de calefacción).

## Cambios

- Los modelos de los casos 20 y 21 (y el 22, mediante `add_to_model`) informan ahora de `Zone Ideal Loads Supply Air Total Heating Rate` (`Q_heat`) y `... Cooling Rate` (`Q_cool`), la energía real de los sistemas ideales. Las variables de zona se mantienen en las series como `Q_heat_zone` y `Q_cool_zone`, fuera del resumen.
- El resumen anual de los casos 20, 21 y 22 da cada total por separado para la zona residencial y el local (`retail_pattern = ^RETAIL` en `10_Simulation.csv`): `Q_heat_residential_kWh`, `Q_heat_retail_kWh`, `Q_cool_residential_kWh`, `Q_cool_retail_kWh` y las horas fuera de consigna de cada grupo.
- Las variantes de `13_HVAC_Variants/` se han regenerado con las nuevas salidas.

## Resultados (Bilbao, SWEC)

| Modelo | Calefacción residencial [kWh] | Calefacción local [kWh] | Refrigeración residencial [kWh] | Refrigeración local [kWh] |
| --- | --- | --- | --- | --- |
| Caso 20 (modelo base) | 63 401 | 1 653 | 0 | 5 949 |
| Caso 22 (ocupación estocástica) | 68 649 | 1 748 | 0 | 5 911 |
| 01_Heating_Unlimited | 63 227 | 1 643 | 0 | 0 |
| 02_Heating_Current | 63 367 | 1 652 | 0 | 0 |
| 03_Heating_Cooling_Unlimited | 63 350 | 1 643 | 7 223 | 9 019 |
| 04_Heating_Cooling_Limited | 63 485 | 1 653 | 7 199 | 5 964 |
| 05_Heating_Cooling_Autosized | 62 600 | 1 664 | 7 213 | 8 654 |

Horas fuera de consigna del caso 20: 5 922 zona-horas bajo la consigna de calefacción en las viviendas y 12 en el local; 1 008 zona-horas sobre la de refrigeración en el local.

El caso 22 necesita un 8 % más de calefacción residencial que el 20, porque con la ocupación estocástica hay menos gente en casa (menos ganancias internas).
