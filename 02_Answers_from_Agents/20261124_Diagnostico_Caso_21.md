# Diagnóstico del caso 21: Sevilla, Helsinki y otros hallazgos

Ejecución de referencia: caso 21, 2023–2025, ERA5, Bilbao, Sevilla y Helsinki. Las pruebas se hicieron sobre copias, sin cambiar el repositorio. Abreviaturas: zh = zona-horas por debajo de la consigna; kWh = calefacción residencial.

## 1. Sevilla: el arranque no se estabiliza

- **Qué falla:** solo la zona `F3_APT2_S`, y solo la prueba de carga máxima de calefacción (6,47 % frente al 4 % de tolerancia). Las temperaturas sí se estabilizan.
- **Causa:** es un efecto numérico de cómo EnergyPlus hace esa prueba. Al subir la consigna de 17 a 21 °C a las 08:00 en un día suave, compara un valor residual de 80–140 W que cambia de un día a otro. La causa no es física.
- **Descartado:** la puerta de grados-día, la histéresis, el terreno y los días de diseño.
- **Días que necesita el arranque**, desde el 1 de enero de cada año 2016–2025 (el límite actual es 25):

  | Ciudad | Días necesarios | Años en el límite o por encima |
  | --- | --- | --- |
  | Sevilla | 6–27 | 2018 (25), 2020 (25), 2023 (26–27) |
  | Bilbao | 6–25 | 2022 (25) |
  | Helsinki | 9–16 | ninguno |

  En el caso 20, el TMYx de Bilbao necesita 24 días.
- **Efecto en los resultados:** despreciable. En enero de 2023 cambia un 0,02 % con 26 días y un 0,21 % con 100 días, que es un 0,07 % del año.

## 2. Helsinki: horas sin calefacción suficiente

- **Causa:** el diseño del modelo, no un fallo. Cada zona de vivienda tiene un límite de 1 000 W, que se agota con una media diaria exterior de unos −2 °C.
- **Cifras de 2023:**
  - 158 810 zona-horas, el 32 % del año. En el 99,7 % de ellas el sistema está en su límite.
  - La temperatura queda de media 2,8 K por debajo de la consigna, y como máximo 11 K.
  - En diciembre, las viviendas están de media a 15,9 °C.
- **Descartado:** la puerta de grados-día, el límite de 50 °C del aire de impulsión, las ventanas y la histéresis.
- **Por qué no llega:** el 52 % de la calefacción de enero calienta el aire de ventilación, que no tiene recuperación de calor.
- **No depende de ERA5:** el caso 20 con el TMYx de Helsinki también da 140 609 zona-horas.

Pruebas de capacidad en 2023:

| Límite por zona / local | Helsinki | Bilbao | Sevilla |
| --- | --- | --- | --- |
| 1 000 W / 16 kW (actual) | 158 810 zh; 226 209 kWh | 6 450 zh; 53 415 kWh | 2 053 zh; 18 936 kWh |
| 3 000 W / 25 kW | 2 167 zh; 258 126 kWh | 1 021 zh; 54 047 kWh | 577 zh; 19 243 kWh |
| Sin límite | 0 zh; 258 584 kWh | – | – |

Con un límite de 4 000 W / 30 kW, enero y febrero de 2024 en Helsinki (−25,1 °C) quedan bien cubiertos: solo 601 zona-horas, y ninguna más de 1 K por debajo de la consigna.

## 3. Otros hallazgos

- **Las condiciones de ventanas, toldos y persianas no se cumplen nunca.**
  - Las expresiones del programa de control (EMS) con la forma `(EMS_T > 22.0) || (@TrendMax EMS_Ttrend 6 > 22.0)` dan siempre falso. Con paréntesis alrededor de `@TrendMax`, funcionan.
  - Hay 168 expresiones así en cada uno de los 8 IDF: los de los casos 20, 21 y 22 y las 5 variantes de climatización.
  - Por eso las viviendas no ventilan nunca y las persianas no pasan de 80°.
  - Efecto de corregirlo en 2023:

    | Ciudad | Calefacción residencial | Temperatura media en agosto |
    | --- | --- | --- |
    | Bilbao | +9 % | −3,2 K |
    | Sevilla | +21 % | −3,9 K |
    | Helsinki | +1,4 % | −2,0 K |

- **Refrigeración del local:** 5 kW se quedan cortos. En Sevilla hay 2 315 h por encima de la consigna y el local llega a 37,6 °C.
- **Avisos de EnergyPlus:** son 61–63 por ejecución y casi todos inocuos. La excepción es un aviso de temperatura fuera de rango en Helsinki: ocurre en un solo paso de tiempo y no deja rastro en las series.
- **Datos de Bilbao fijos en el IDF:** las temperaturas del terreno y los días de diseño son los de Bilbao, sea cual sea el clima simulado.
- **El resumen no avisa de errores graves:** si una simulación termina bien pero tiene un error grave, como el de Sevilla, no aparece en ningún sitio.

## Preguntas

Las preguntas están en el chat, numeradas del 7 al 11.
