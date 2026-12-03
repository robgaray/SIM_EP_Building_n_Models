# Decisiones sobre las potencias por HDD/CDD

Respuesta del usuario a las preguntas 16 a 21 de `20261125c_Propuesta_Potencias_HDD_CDD.md`: todas A.

- **16A:** percentil 99 de la carga horaria; coeficientes 33 / 5,5 / 550.
- **17A:** HDD15 y CDD15; raíz en la calefacción de las viviendas y en la refrigeración del local, lineal en la calefacción del local.
- **18A:** redondeo hacia arriba al siguiente 0,5 kW, con un mínimo de 0,5 kW.
- **19A:** en el caso 21, media anual de todos los años completos del fichero de clima.
- **20A:** un parámetro por sistema (`degree_days` o `model`), por defecto `degree_days`; `13_HVAC_Variants` no cambia.
- **21A:** los IDF base pasan a 1 000 / 5 000 / 13 000 W, con el caudal de refrigeración en proporción, y se regeneran las variantes `02` y `04`.

También A en la pregunta pendiente de las listas de climas: se recuperan las listas completas, todas desactivadas salvo Bilbao (unos 100 TMYx en los casos 20 y 22, las 20 ubicaciones ERA5 en el caso 21).
