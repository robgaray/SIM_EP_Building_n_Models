# Primera ejecución con EnergyPlus 26.1 (20/11/2026)

## Ejecución

- EnergyPlus 26.1.0-6f2e40d102, binario oficial para Ubuntu 24.04, descargado de las releases de `NatLabRockies/EnergyPlus` (antes `NREL/EnergyPlus`) e instalado en el contenedor.
- `Rscript 20_Residential_Building/Main.R` con Bilbao SWEC: termina sin errores en 2 min 35 s (un núcleo).
- Salidas: `02_Series/ESP_Bilbao.08250_SWEC.csv` (263 MB), `.rds` (93 MB), `03_Summary/annual_summary.csv` y `03_Summary/ESP_Bilbao.08250_SWEC_eplustbl.htm`. La salida bruta se borró (`keep_raw_output = 0`).
- Serie: 52 560 pasos de 10 min, de 2022-12-31 23:10 a 2023-12-31 23:00 UTC, 682 columnas de datos. Todas las variables dentro de sus rangos.

| Variable | Columnas | Mín. | Máx. | Media |
| --- | --- | --- | --- | --- |
| T_out [C] | 1 | 0.6 | 30.6 | 14.1 |
| G_hor [W/m2] | 1 | 0 | 942 | 122 |
| T_zone [C] | 66 | 5.7 | 33.3 | 21.2 |
| Q_heat [W] | 57 | 0 | 12 772 | 65 |
| Q_cool [W] | 57 | 0 | 8 795 | 200 |
| ach_vent [ach] | 65 | 0 | 2.09 | 0.28 |
| ach_inf [ach] | 57 | 0.20 | 0.21 | 0.21 |
| f_shade [-] | 60 | 0 | 1 | 0.93 |
| slat_angle [deg] | 60 | 0 | 80 | 48 |

Resumen anual: calefacción 32 459 kWh, refrigeración 99 696 kWh, 5 934 zona-horas por debajo de la consigna de calefacción y 1 008 por encima de la de refrigeración.

## Observaciones sobre el modelo

1. **Refrigeración en viviendas.** La documentación del modelo dice que las viviendas solo tienen calefacción, pero sus `ZoneHVAC:IdealLoadsAirSystem` tienen `Cooling Limit = NoLimit` y ningún horario que desactive la refrigeración. Resultado: 81 093 kWh de refrigeración en viviendas (más que la calefacción total). Parte puede ser el tratamiento del aire exterior de ventilación hasta la temperatura de impulsión.
2. **Capacidad del local comercial.** El sistema del local limita la refrigeración a 5 000 W (`LimitFlowRateAndCapacity`), pero `Zone Ideal Loads Zone Total Cooling Rate` llega a 8 795 W. Probablemente la variable de zona no es la que limita la capacidad (la limitada es la del sistema), pero conviene revisarlo.
3. **Persianas.** `f_shade` tiene media 0.93: las protecciones solares están activas el 93 % del tiempo, también de noche.

## Volumen

Con unos 356 MB de series por clima y 2,5 min de cálculo por clima, los 102 climas ocuparían unos 36 GB y tardarían unos 70 min con 4 simulaciones a la vez.
