# Resultados del análisis de los climas ERA5 frente al TMYx (21/11/2026)

`Rscript 50_Weather_Analysis/Weather_Analysis.R` ejecutado en la sesión con los datos ERA5 reales (99 ubicaciones, commit a4f8517): termina sin errores en 33 s.

## Diferencias por mes (ERA5 2021-2023 juntos menos TMYx), media de las 99 ubicaciones

| Mes | T P50 media (mín / máx) [°C] | T P10 media [°C] | T P90 media [°C] | Irradiación diaria P50 media (mín / máx) [kWh/m²] |
| --- | --- | --- | --- | --- |
| 1 | −0,17 (−2,50 / +2,65) | −0,19 | +0,38 | +0,06 (−0,20 / +0,51) |
| 2 | +0,71 (−2,30 / +2,60) | −0,69 | +0,83 | +0,08 (−0,23 / +0,59) |
| 3 | −0,14 (−2,95 / +1,70) | −0,40 | −0,00 | −0,03 (−0,87 / +0,72) |
| 4 | −0,81 (−4,50 / +2,20) | −0,96 | −1,02 | +0,04 (−0,68 / +0,72) |
| 5 | −0,21 (−2,50 / +1,70) | −0,09 | −0,32 | +0,03 (−0,64 / +0,66) |
| 6 | +0,49 (−2,50 / +2,20) | +0,38 | +0,36 | +0,07 (−0,67 / +0,89) |
| 7 | +0,16 (−2,40 / +2,10) | +0,13 | +0,01 | +0,06 (−0,48 / +0,60) |
| 8 | −0,09 (−2,55 / +2,20) | −0,02 | −0,03 | −0,10 (−0,64 / +0,25) |
| 9 | −0,01 (−2,70 / +1,75) | −0,07 | −0,09 | −0,11 (−0,63 / +0,61) |
| 10 | +0,49 (−2,40 / +2,10) | +0,89 | +0,45 | −0,04 (−0,48 / +0,53) |
| 11 | −0,12 (−2,80 / +2,40) | −0,38 | −0,12 | −0,02 (−0,46 / +0,41) |
| 12 | +0,33 (−5,60 / +2,40) | −0,09 | +0,31 | −0,08 (−0,46 / +0,26) |

- En media, los tres años reales están dentro de ±0,8 °C del año típico en cada mes, y la irradiación diaria mediana dentro de ±0,11 kWh/m². Abril de 2021-2023 fue el mes más frío respecto al TMYx (−0,8 °C); febrero y octubre, los más cálidos (+0,7 y +0,5 °C).
- Entre ubicaciones, la diferencia de la mediana de temperatura llega a ±2-3 °C en cualquier mes, y a −5,6 °C en un caso de diciembre: es sobre todo la diferencia entre la celda de ERA5 y la estación.

## Ubicaciones que más se separan del TMYx (media de |diferencia| de la mediana, 12 meses)

- Temperatura: Las Palmas de Gran Canaria 2,40 °C; Oviedo 1,40; Helsinki 1,34; Roma 1,33; Huesca 1,32. Las Palmas es una isla pequeña: la celda de 0,25° de ERA5 mezcla mar y montaña.
- Irradiación diaria: Liubliana 0,33 kWh/m²; Múnich 0,30; Podgorica 0,29; Ourense 0,28; Soria 0,26.

## Figuras

Se leen bien. Se ha aclarado la leyenda de las figuras por ubicación (la mediana y las bandas del TMYx y de los años se distinguen por el tipo de línea). La escala común de temperatura (−30 a 45 °C) comprime las curvas de los climas suaves, por la regla de escalas comunes; se puede cambiar en `11_Plots.csv`.
