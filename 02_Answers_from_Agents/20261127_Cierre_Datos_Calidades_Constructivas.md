# Cierre de los datos de las calidades constructivas

Cierre de la fase 1 (datos) de las calidades constructivas. Aplica a las tablas las respuestas 55 a 62 de `20261126b_Decisiones_Calidades_Constructivas.md`, en especial la 58C (aislamiento siempre por fuera en los demás países), y contrasta en sus textos las normas recientes de los demás países (60A). No se ha cambiado código, configuración ni modelos, y no se ha lanzado ninguna simulación. Nada se ha confirmado en git. Los números entre corchetes remiten al apartado "Fuentes".

## Resumen

- Las tablas se han regenerado en una carpeta nueva, `phase1c`. Las carpetas `phase1` y `phase1b` quedan como estaban.
- **58C.** En las 20 tipologías el aislante va ya siempre por fuera: 32 fachadas pasan a SATE, 8 techos llevan el aislante sobre el forjado y 32 suelos lo llevan bajo el forjado, como en España. Las fachadas llevan los puentes térmicos de los niveles españoles, que en la fase 1b faltaban fuera de España.
- **Paneles checos.** Su U de TABULA ya cuenta sus puentes térmicos. Sus capas se ajustan a esa U menos 0,25, y la U total vuelve a ser la de TABULA.
- **Normas recientes.** De las 36 filas de norma que usan los niveles, 26 se han comprobado en el texto de la norma o en su texto consolidado oficial y 9 en una fuente oficial secundaria. La única sin verificar, Eslovenia 2010, no cambia ningún valor. Bulgaria 2022 y Eslovenia 2022 tienen ya valores.
- **Correcciones.** El contraste ha cambiado valores de la fase 1b. Los más importantes: Suecia no tiene valores por elemento para un bloque de viviendas desde 2017 (solo una U media de 0,40), Noruega aplica los valores de TEK17 desde 2016 y Dinamarca exige 0,40 (no 0,20) al suelo sobre un local no calefactado.
- **Italia.** El decreto de 28/10/2025, en vigor desde el 3 de junio de 2026, mantiene los valores del edificio de referencia de 2015, segundo escalón. El nivel `CTE2019` no cambia. Su novedad son los puentes térmicos del edificio de referencia.
- **Niveles recientes.** Ya están dentro de la tabla de niveles de cada país, con el espesor de aislante que piden. Roma y Nápoles tienen tipología propia (`ITA_D`, `ITA_C`) en los niveles recientes (61A).
- **Coeficiente de pérdidas.** El de España no cambia. Hay una tabla nueva con el de cada tipología y nivel.
- Hay 2 preguntas, la 63 y la 64.

## Tablas

Están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/phase1c/`. Es una carpeta temporal de la sesión.

| Fichero | Cambio respecto a `phase1b` |
| --- | --- |
| Tablas españolas y de climas (`Envelope_levels.csv`, `Envelope_layers.csv`, `Envelope_materials.csv`, `Envelope_windows.csv`, `Envelope_general.csv`, `Envelope_retrofit_requirements.csv`, `Envelope_retrofit_results.csv`, `Envelope_heat_loss_coefficient.csv`, `Weather_*.csv`) y `Envelope_countries.csv`, `Envelope_country_materials.csv` | Ninguno |
| `Envelope_country_levels.csv` | Aislante por fuera; puentes térmicos, U total, conductividad equivalente y acabado de la fachada; niveles recientes con los valores de 60A; `ITA_D` y `ITA_C`; 154 filas |
| `Envelope_country_constructions.csv`, `Envelope_country_layers.csv` | Capas con el aislante por fuera; regla de los paneles checos; un juego nuevo, `CZ.Wall.ReEx.07.01+ins`; 256 juegos y 869 capas |
| `Envelope_country_retrofits.csv` | Puentes térmicos de la fachada rehabilitada; `ITA_D` y `ITA_C`; 176 filas |
| `Envelope_country_windows.csv` | La ventana de los niveles recientes; `ITA_D` y `ITA_C` |
| `Envelope_recent_requirements.csv` | Valores contrastados; columna `checked` con `verified_primary`, `verified_secondary` o `not_found`; columna `document`; Italia por zonas |
| `Envelope_recent_levels_proposal.csv` | Recalculada con 60A y 61A; ya no es una propuesta: la aplica la tabla de niveles |
| `Envelope_country_heat_loss_coefficient.csv` | Nueva: coeficiente de pérdidas de cada tipología y nivel |
| `Envelope_field_ranges.csv` | Campos nuevos de la tabla de niveles (`facade_u_target`, `facade_bridge`, `facade_finish`) |

Los guiones están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/workc/`. Las normas están en un fichero propio, `recent_regs.py`, con la fuente de cada fila, y las notas del contraste en `verify_notes.txt`. Los textos descargados están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/dl5/`.

## Aislamiento por fuera (58C)

### Capas

La regla deja todas las capas del país menos la posición del aislante:

- **Fachada.** El aislante pasa al exterior, con un revoco de 1 cm encima (SATE). Se quita el revoco exterior de la fuente, si lo tenía, y se mantienen las demás capas: la hoja exterior de ladrillo, la cámara y la hoja interior siguen ahí. Así lo hace también la fachada española de `NBE79` a `CTE2013`, que conserva su cámara y su hoja interior. El aislante conserva el material de la fuente (EPS o lana mineral).
- **Techo.** El aislante va directamente sobre el forjado, bajo la capa de compresión si la hay, como en el juego español `roof_slab_insulated`.
- **Suelo sobre el garaje.** El aislante va directamente bajo el forjado, por el lado del garaje, y se quita el yeso que la fuente ponía debajo. Es la regla de los juegos españoles: `floor_slab_insulated` lleva el aislante como primera capa y no lleva yeso.

| Elemento | Posición en la fuente | Juegos que cambian |
| --- | --- | --- |
| Fachada | en la cámara, en un panel o en un entramado | 26 |
| Fachada | por dentro | 6 |
| Techo | entre viguetas o pares | 7 |
| Techo | bajo el forjado | 1 |
| Suelo | sobre el forjado | 31 |
| Suelo | entre viguetas | 1 |

- **Entramados de madera** (Austria, Francia, Noruega). El aislante ya era casi todo el muro. Pasa a ser una capa exterior; térmicamente no cambia nada, porque el entramado no tiene masa.
- **Espesores.** Siguen siendo el menor número entero de centímetros que no supera la U de TABULA (29.1A). Con el aislante por fuera cambian muy poco: de los 88 juegos con un espesor declarado por TABULA, 13 se alejan más de 2 cm, los mismos casos que en la fase 1b.
- La columna `insulation_position` de las construcciones da la posición nueva, y la nota de cada juego dice dónde la ponía la fuente.

### Puentes térmicos

La fase 1b daba la U de las capas de los demás países sin puentes térmicos. Ahora llevan los de los niveles españoles (42A, 43A):

- **Fachada aislada:** 0,25 W/m²K.
- **`CTE2019`:** 0,05 W/m²K.
- **Fachada sin aislar:** 0,20 en `PRE1940`, 0,25 en `1940_1959` y 0,30 en `1960_1979`.
- **Fachada sin aislar a partir de `NBE79`** (por ejemplo Chipre, Grecia o el bloque cerámico de Hungría y Alemania): 0,25, el valor del nivel español de la misma época. La regla española no tenía este caso, porque en España esos niveles siempre llevan aislante.
- **Rehabilitación con fachada:** 0,25, como en España. Una rehabilitación sin medida de fachada conserva los de su nivel de partida.

El aumento se escribe como una conductividad equivalente (44A), en la capa de mayor resistencia térmica: el aislante, o la hoja principal o calibrada cuando no hay aislante o el aislante es más fino. Con esta regla el aumento nunca cae en una capa de 1 cm, que daría una conductividad sin sentido. En España la regla da lo mismo que antes, porque allí el aislante es siempre la capa de mayor resistencia.

### Paneles sándwich checos

Chequia da a sus paneles de 1960 a 1993 una U de 1,08 y 0,87 W/m²K con 6 y 8 cm de EPS. Esas U ya cuentan los puentes térmicos del panel (juntas y anclajes). Si las capas reprodujeran la U de TABULA y luego se sumaran 0,25, los puentes se contarían dos veces.

- **Regla:** cuando la U de TABULA de una construcción ya cuenta sus puentes térmicos, las capas se ajustan a esa U menos el aumento del nivel (0,25), y la U total con puentes vuelve a ser la de TABULA.
- **Resultado:** 4 cm de EPS (U de capas 0,79, total 1,04) y 6 cm (0,55, total 0,80). Quedan más cerca de los 6 y 8 cm que declara TABULA que los 3 y 4 cm de la fase 1b.
- Solo afecta a estos dos juegos (`CZ.Wall.ReEx.04.07` y `CZ.Wall.ReEx.05.02`). En el resto de TABULA los puentes van aparte, como una clase de todo el edificio, y la U de cada construcción no los cuenta.
- En sus rehabilitaciones, la resistencia de la medida de TABULA se suma a la U de las capas, sin puentes, y luego se añaden los 0,25 del SATE, como en todos los demás.

## Las demás respuestas

Comprobadas tras la regeneración:

- **55A.** Las zonas de los ficheros SWEC son las del anejo B de 2019 con la altitud de la capital: Girona `C2`, Zaragoza `C3`, Toledo `D3`, Ourense `C3`, Valencia `B3` y Granada `C3`. Los ficheros TMYx de Girona y Ourense llevan la zona de su estación (`D2` y `C3`).
- **56A.** Las capas reproducen la U de la construcción de mayor superficie de cada elemento.
- **57A.** En los elementos sin aislante se calibra la conductividad de la hoja principal o del relleno, entre 0,3 y 3 veces la del catálogo. Siguen los mismos 18 juegos que no alcanzan la U de TABULA.
- **59A.** La permeabilidad de los demás países es la de las zonas frías españolas en todas las tipologías.
- **61A.** Milán (`ITA`) lleva la zona E, Roma (`ITA_D`) la D y Nápoles (`ITA_C`) la C del decreto, solo en los niveles recientes. Hasta `CTE2006`, las tres son la tipología de TABULA. Cómo elige cada fichero de clima su tipología es la pregunta 64.

## Verificación de las normas recientes

### Cómo se ha contrastado

- **Categorías de elemento.** La fachada es el muro en contacto con el aire exterior. El techo es el forjado bajo un desván no calefactado o ventilado, cuando la norma lo distingue, porque el modelo tiene desván ventilado; si no, la cubierta. El suelo es el que da a un espacio no calefactado, o a un garaje cuando la norma lo distingue. La ventana es la de vivienda.
- **Estados.** `verified_primary`: leído en el diario oficial, en el documento de la propia norma o en su texto consolidado oficial. `verified_secondary`: leído en una fuente oficial secundaria (ministerio, agencia pública, colegio profesional de derecho público) o en una copia consolidada fiable. `not_found`: no se ha encontrado en ninguna fuente alcanzable.
- **Por fila.** Cada fila de la norma lleva un solo estado. Cuando un valor de la fila tiene una fuente más débil que los demás, la nota de la fila lo dice.

### Resultado por país

U de fachada / techo / suelo / ventana, en W/m²K. "Nivel de 2017" es la norma que toma `CTE2013`, y "nivel de 2025" la que toma `CTE2019`.

| Tipología | Norma del nivel de 2017 | U | Estado | Norma del nivel de 2025 | U | Estado | Cambio respecto a la fase 1b |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | OIB-Richtlinie 6 de 2015 [3] | 0,35 / 0,20 / 0,30 / 1,40 | primaria | OIB-Richtlinie 6 de 2019 [4] | iguales | primaria | Suelo sobre garaje 0,30 (0,40 sobre otros locales) |
| `BEL` | EPB de Flandes, desde 2016 [5] | 0,24 / 0,24 / 0,24 / 1,50 | secundaria | la misma | iguales | secundaria | Ninguno |
| `BGR` | Ordenanza n.º 7, texto de 2015 [6] | 0,28 / 0,30 / 0,50 / 1,40 | primaria | Ordenanza RD-02-20-3 de 2022 [7] | 0,26 / 0,30 / 0,50 / 1,40 | primaria | Techo de desván 0,30 (0,25 es la cubierta plana); suelo 0,50; 2022 encontrado |
| `CYP` | Decreto KDP 119/2016 [8] | 0,40 / 0,40 / 0,40 / 2,90 | secundaria | Decreto KDP 121/2020 [8] | 0,40 / 0,40 / 0,40 / 2,25 | secundaria | Ninguno; el texto oficial (cylaw.org) bloquea las descargas |
| `CZE` | Decreto 78/2013 con la ČSN 73 0540-2 [9] | 0,24 / 0,24 / 0,48 / 1,20 | secundaria | Decreto 264/2020 [9] | 0,21 / 0,21 / 0,42 / 1,05 | secundaria | Techo bajo desván (0,30 × 0,8 y × 0,7) en vez de cubierta plana |
| `DEU` | EnEV 2014 [10] | 0,28 / 0,20 / 0,35 / 1,30 | secundaria | GEG 2020 [11] | iguales | primaria | Ventana de la GEG comprobada |
| `DNK` | BR18 [12] | 0,30 / 0,20 / 0,40 / – | primaria | BR18 | iguales | primaria | Suelo 0,40 (0,20 es el de los suelos sobre el terreno); la ventana se exige por balance energético |
| `FRA` | RT 2012 [13] | sin U | secundaria | RE 2020 [13] | sin U | secundaria | Ninguno |
| `GBR` | Approved Document L1A 2013, vivienda teórica [14] | 0,18 / 0,13 / 0,13 / 1,40 | primaria | Approved Document L 2021 [15] | 0,18 / 0,11 / 0,13 / 1,20 | primaria | Ninguno |
| `GRC_B` | KENAK 2010, zona B [16] | 0,50 / 0,45 / 0,90 / 3,00 | primaria | KENAK 2017, zona B [16] | 0,45 / 0,40 / 0,80 / 2,60 | primaria | El suelo de 2010, comprobado en una fuente secundaria [17] |
| `GRC_C` | KENAK 2010, zona C [16] | 0,45 / 0,40 / 0,75 / 2,80 | primaria | KENAK 2017, zona C [16] | 0,40 / 0,35 / 0,65 / 2,40 | primaria | Igual |
| `HUN` | Decreto 7/2006 TNM, anejo 1 [18] | 0,45 / 0,30 / 0,50 / 1,60 | primaria | Su anejo 5, desde 2018 [18] | 0,24 / 0,17 / 0,26 / 1,15 | primaria | Ninguno |
| `IRL` | Technical Guidance Document L 2011 [19] | 0,21 / 0,16 / 0,21 / 1,60 | secundaria | El de 2019 [19] | 0,18 / 0,16 / 0,18 / 1,40 | secundaria | Ninguno; el techo de 0,16 solo aparece en un informe de consultoría |
| `ITA` | DM 26/06/2015, zona E [20] | 0,30 / 0,25 / 0,30 / 1,80 | primaria | DM 2015, segundo escalón, y DM 28/10/2025 [20, 21] | 0,26 / 0,22 / 0,26 / 1,40 | primaria | El DM de 2025 da los mismos valores |
| `ITA_D` | igual, zona D | 0,34 / 0,30 / 0,32 / 2,00 | primaria | igual, zona D | 0,29 / 0,26 / 0,29 / 1,80 | primaria | Nueva (61A) |
| `ITA_C` | igual, zona C | 0,38 / 0,36 / 0,40 / 2,40 | primaria | igual, zona C | 0,34 / 0,33 / 0,38 / 2,20 | primaria | Nueva (61A) |
| `NLD` | Bouwbesluit 2012, desde 2015 [22] | 0,21 / 0,16 / 0,26 / 1,65 | primaria | BENG, desde 2021 [23] | 0,21 / 0,16 / 0,25 / 1,65 | primaria | La ventana de 2021, solo como "sin cambios" |
| `NOR` | TEK10 revisado en 2016 [24] | 0,18 / 0,13 / 0,10 / 0,80 | primaria | TEK17 [24] | iguales | primaria | El nivel de 2017 ya es el de TEK17 (antes 0,15 / 1,20 de TEK10 de 2010) |
| `POL` | WT 2017 [25] | 0,23 / 0,18 / 0,25 / 1,10 | primaria | WT 2021 [25] | 0,20 / 0,15 / 0,25 / 0,90 | primaria | Ninguno |
| `SRB` | Reglamento de 2011 [26] | 0,30 / 0,30 / 0,30 / 1,50 | primaria | el mismo | iguales | primaria | Techo bajo desván 0,30 (0,15 es la cubierta plana) |
| `SWE` | BBR, apartado 9:2 [27] | solo U media 0,40 | primaria | el mismo | igual | primaria | Los valores por elemento de la fase 1b no son de un bloque de viviendas (pregunta 63) |
| `SVN` | PURES 2010 | 0,28 / 0,20 / 0,35 / 1,30 | no encontrada | PURES 2022 [28] | 0,18 / 0,15 / 0,35 / 1,00 | secundaria | 2022 encontrado |

- **Filas sin verificar.** Austria 2011, Bélgica 2014, Noruega 2010, Polonia 2014 y Eslovenia 2010 quedan `not_found`. Ninguna cambia un nivel: las cuatro primeras no las usa ningún nivel, y en Eslovenia 2010 el edificio de TABULA es igual o mejor en todos los elementos. Finlandia queda sin contrastar; solo está en la tabla para información.
- **Francia.** Ni la RT 2012 ni la RE 2020 dan una U máxima a la envolvente exterior. Limitan la demanda (Bbio) y el consumo (Cep), y dan dos garde-fous de puentes térmicos: una razón media de 0,28 W/m²K por m² habitable y 0,6 W/mK en los encuentros de forjado. No hay edificio de referencia: la RT 2012 ya no usa el Uref de la RT 2005. Por eso los dos niveles recientes de Francia son el último edificio de TABULA (2013 en adelante, construido con la RT 2012), que es lo que da la regla 60A cuando la norma no da valor.
- **Italia, decreto de 2025.** Está publicado en la Gazzetta Ufficiale n.º 283 de 5/12/2025 y se aplica desde el 3 de junio de 2026. Sus tablas 1 a 4 del edificio de referencia dan exactamente los valores del segundo escalón del decreto de 2015 en las zonas C, D y E. Lo nuevo para la envolvente es la tabla 5-bis: el edificio de referencia lleva sus propios puentes térmicos lineales. No cambia el nivel `CTE2019`.
- **Hungría.** El decreto 7/2006 fue sustituido por el 9/2023 ÉKM. El nuevo no se ha leído; el nivel de 2025 usa el anejo 5 del de 2006, que era el nivel de coste óptimo y el del edificio de consumo casi nulo.
- **Austria.** La edición de 2023 de la OIB-Richtlinie 6 no se ha leído.
- **Suelos.** Varias normas solo dan el suelo sobre el terreno o sobre el exterior (Reino Unido, Irlanda, Noruega, Chipre). Se ha tomado ese valor para el suelo sobre el garaje. Pide espesores grandes: 29 cm de lana mineral en Reino Unido y 38 cm de EPS en Noruega para llegar a 0,13 y 0,10.

## Niveles recientes

### Regla

Cada elemento de `CTE2013` toma el menor valor entre el último edificio de TABULA y la norma en vigor en 2017. `CTE2019` toma el menor entre ese valor, su propio edificio de TABULA y la norma en vigor en 2025 (60A). Dos excepciones de fecha: en Grecia y Hungría el nivel de 2017 toma la norma anterior, porque la nueva se aplica desde 2017 y 2018.

El aislante del juego de capas se engrosa hasta no superar el valor del nivel. Si el juego no tiene aislante, se le añade una capa por fuera (58C). Solo ha pasado en Chequia: el bloque cerámico aligerado de 38 cm (U 0,25) recibe 1 cm de EPS en `CTE2013` y 4 cm en `CTE2019`. La ventana toma la U del nivel cuando es menor que la de TABULA, con el factor solar de TABULA.

### Valores finales

U de fachada / techo / suelo / ventana, en W/m²K, sin puentes térmicos.

| Tipología | Último edificio de TABULA | Sus valores | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- |
| `AUT` | 2011– | 0,35 / 0,20 / 0,40 / 1,40 | 0,35 / 0,20 / 0,30 / 1,40 | 0,35 / 0,20 / 0,30 / 1,40 |
| `BEL` | 2012– | 0,23 / 0,21 / 0,22 / 1,70 | 0,23 / 0,21 / 0,22 / 1,50 | 0,23 / 0,21 / 0,22 / 1,50 |
| `BGR` | 2009– | 0,34 / 0,18 / 0,61 / 1,00 | 0,28 / 0,18 / 0,50 / 1,00 | 0,26 / 0,18 / 0,50 / 1,00 |
| `CYP` | 2014– | 0,65 / 0,60 / 0,65 / 3,20 | 0,40 / 0,40 / 0,40 / 2,90 | 0,40 / 0,40 / 0,40 / 2,25 |
| `CZE` | 2011– | 0,25 / 0,20 / 0,40 / 1,20 | 0,24 / 0,20 / 0,40 / 1,20 | 0,21 / 0,20 / 0,40 / 1,05 |
| `DEU` | 2016– | 0,28 / 0,20 / 0,35 / 1,30 | 0,28 / 0,20 / 0,35 / 1,30 | 0,28 / 0,20 / 0,35 / 1,30 |
| `DNK` | 2011– | 0,18 / 0,10 / 0,14 / 1,05 | 0,18 / 0,10 / 0,14 / 1,05 | 0,18 / 0,10 / 0,14 / 1,05 |
| `FRA` | 2013– | 0,24 / 0,12 / 0,27 / 1,40 | 0,24 / 0,12 / 0,27 / 1,40 | 0,24 / 0,12 / 0,27 / 1,40 |
| `GBR` | 2010– | 0,28 / 0,16 / 0,22 / 1,85 | 0,18 / 0,13 / 0,13 / 1,40 | 0,18 / 0,11 / 0,13 / 1,20 |
| `GRC_B` | 2011– | 0,45 / 0,45 / 0,90 / 3,00 | 0,45 / 0,45 / 0,90 / 3,00 | 0,45 / 0,40 / 0,80 / 2,60 |
| `GRC_C` | 2011– | 0,45 / 0,40 / 0,90 / 2,80 | 0,45 / 0,40 / 0,75 / 2,80 | 0,40 / 0,35 / 0,65 / 2,40 |
| `HUN` | 2006– | 0,22 / 0,25 / 0,24 / 1,50 | 0,22 / 0,25 / 0,24 / 1,50 | 0,22 / 0,17 / 0,24 / 1,15 |
| `IRL` | 2011– | 0,21 / 0,16 / 0,42 / 1,60 | 0,21 / 0,16 / 0,21 / 1,60 | 0,18 / 0,16 / 0,18 / 1,40 |
| `ITA` (Milán) | 2006– | 0,34 / 0,30 / 0,33 / 2,20 | 0,30 / 0,25 / 0,30 / 1,80 | 0,26 / 0,22 / 0,26 / 1,40 |
| `ITA_D` (Roma) | 2006– | 0,34 / 0,30 / 0,33 / 2,20 | 0,34 / 0,30 / 0,32 / 2,00 | 0,29 / 0,26 / 0,29 / 1,80 |
| `ITA_C` (Nápoles) | 2006– | 0,34 / 0,30 / 0,33 / 2,20 | 0,34 / 0,30 / 0,33 / 2,20 | 0,34 / 0,30 / 0,33 / 2,20 |
| `NLD` | 2015– | 0,21 / 0,16 / 0,27 / 1,80 | 0,21 / 0,16 / 0,26 / 1,65 | 0,21 / 0,16 / 0,25 / 1,65 |
| `NOR` | 2011– | 0,22 / 0,14 / 0,15 / 1,20 | 0,18 / 0,13 / 0,10 / 0,80 | 0,18 / 0,13 / 0,10 / 0,80 |
| `POL` | 2009– | 0,19 / 0,50 / 0,50 / 1,40 | 0,19 / 0,18 / 0,25 / 1,10 | 0,19 / 0,15 / 0,25 / 0,90 |
| `SRB` | 2012– | 0,28 / 0,15 / 0,28 / 1,50 | 0,28 / 0,15 / 0,28 / 1,50 | 0,28 / 0,15 / 0,28 / 1,50 |
| `SWE` | 1996–2005 | 0,20 / 0,13 / 0,22 / 1,97 | 0,20 / 0,13 / 0,22 / 1,97 | 0,20 / 0,13 / 0,22 / 1,97 |
| `SVN` | 2009– | 0,23 / 0,20 / 0,13 / 1,30 | 0,23 / 0,20 / 0,13 / 1,30 | 0,18 / 0,15 / 0,13 / 1,00 |

- **Ningún valor sin verificar entra en un nivel.** En todos los elementos en que la norma baja el valor de TABULA, la fila está `verified_primary` (Austria, Bulgaria, Grecia, Hungría, Italia, Países Bajos, Noruega, Polonia, Reino Unido) o `verified_secondary` (Bélgica, Chipre, Chequia, Irlanda, Eslovenia).
- **Nápoles** queda igual que el último edificio de TABULA, que ya es mejor que la zona C en todos los elementos.
- **Suecia** queda con el edificio de 1996–2005 y una ventana de 1,97 (pregunta 63). Finlandia, que toma la tipología sueca, también.
- **Austria y Alemania** quedan con el último edificio de TABULA, salvo el suelo de Austria. En Austria, `CTE2013` y `CTE2019` siguen peor que `CTE2006` en la fachada (0,35 frente a 0,26), como ya se dijo en la fase 1b.

## Coeficiente de pérdidas

### España

No cambia respecto a la fase 1b. Zona de vivienda de una planta intermedia, en W/K (el modelo actual da 58):

| Nivel | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- |
| `PRE1940` | 118,3 | 118,3 | 118,3 | 118,3 | 118,3 | 118,3 |
| `1940_1959` | 113,5 | 113,5 | 113,5 | 113,5 | 113,5 | 113,5 |
| `1960_1979` | 100,7 | 100,7 | 100,7 | 100,7 | 100,7 | 100,7 |
| `NBE79` | 62,5 | 62,5 | 62,5 | 62,5 | 62,5 | 62,5 |
| `CTE2006` | 90,0 | 90,0 | 86,4 | 79,4 | 75,9 | 72,7 |
| `CTE2013` | 90,0 | 73,1 | 66,3 | 61,0 | 59,2 | 58,9 |
| `CTE2019` | 60,5 | 60,5 | 52,6 | 50,1 | 46,9 | 44,5 |

El local comercial (sin su ventilación) va de 1 203 W/K en `PRE1940` a 221 en `CTE2019`, zona E. La tabla completa es `Envelope_heat_loss_coefficient.csv`.

### Demás países

Con las mismas superficies, la infiltración del anejo H con la permeabilidad de la época (59A) y la ventilación del nivel español de la misma época: aireación natural antes de 2006, 48 l/s por vivienda en `CTE2006` y `CTE2013` y la del modelo en `CTE2019`. La fachada lleva sus puentes térmicos.

Zona de vivienda de una planta intermedia, en W/K:

| Tipología | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` | `CTE2006` | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | 85 | 76 | 69 | 44 | 58 | 59 | 47 |
| `BEL` | 111 | 101 | 102 | 64 | 64 | 58 | 45 |
| `BGR` | 100 | 76 | 69 | 65 | 57 | 55 | 42 |
| `CYP` | 101 | 102 | 104 | 99 | 80 | 71 | 54 |
| `CZE` | 77 | 80 | 67 | 58 | 59 | 56 | 42 |
| `DEU` | 80 | 77 | 72 | 61 | 58 | 58 | 45 |
| `DNK` | 61 | 75 | 58 | 53 | 59 | 54 | 41 |
| `FRA` | 102 | 112 | 64 | 57 | 60 | 57 | 45 |
| `GBR` | 107 | 108 | 87 | 82 | 61 | 56 | 42 |
| `GRC_B` | 109 | 110 | 111 | 116 | 84 | 72 | 57 |
| `GRC_C` | 95 | 96 | 98 | 103 | 84 | 71 | 55 |
| `HUN` | 77 | 77 | 78 | 51 | 58 | 58 | 43 |
| `IRL` | 107 | 108 | 109 | 72 | 62 | 58 | 44 |
| `ITA` | 95 | 89 | 89 | 62 | 65 | 62 | 45 |
| `ITA_D` | 95 | 89 | 89 | 62 | 65 | 63 | 48 |
| `ITA_C` | 95 | 89 | 89 | 62 | 65 | 65 | 52 |
| `NLD` | 84 | 85 | 82 | 47 | 61 | 59 | 46 |
| `NOR` | 61 | 62 | 72 | 49 | 51 | 52 | 39 |
| `POL` | 97 | 81 | 77 | 42 | 56 | 54 | 40 |
| `SRB` | 82 | 82 | 90 | 57 | 72 | 59 | 46 |
| `SWE` | 57 | 58 | 54 | 44 | 61 | 61 | 48 |
| `SVN` | 108 | 109 | 110 | 60 | 56 | 56 | 41 |

Local comercial, sin su ventilación, en W/K:

| Tipología | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` | `CTE2006` | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | 826 | 727 | 645 | 361 | 325 | 344 | 249 |
| `BEL` | 1 117 | 1 011 | 1 023 | 588 | 399 | 325 | 231 |
| `BGR` | 998 | 726 | 651 | 598 | 311 | 295 | 197 |
| `CYP` | 1 012 | 1 024 | 1 036 | 983 | 577 | 471 | 325 |
| `CZE` | 737 | 774 | 621 | 525 | 340 | 304 | 189 |
| `DEU` | 770 | 735 | 676 | 552 | 322 | 322 | 227 |
| `DNK` | 556 | 719 | 527 | 462 | 335 | 279 | 184 |
| `FRA` | 1 015 | 1 129 | 586 | 515 | 346 | 318 | 223 |
| `GBR` | 1 078 | 1 090 | 849 | 796 | 365 | 306 | 196 |
| `GRC_B` | 1 094 | 1 106 | 1 117 | 1 175 | 623 | 490 | 363 |
| `GRC_C` | 945 | 956 | 968 | 1 034 | 623 | 474 | 338 |
| `HUN` | 739 | 736 | 747 | 448 | 323 | 323 | 201 |
| `IRL` | 1 073 | 1 085 | 1 097 | 679 | 372 | 328 | 211 |
| `ITA` | 939 | 873 | 873 | 569 | 404 | 367 | 231 |
| `ITA_D` | 939 | 873 | 873 | 569 | 404 | 388 | 267 |
| `ITA_C` | 939 | 873 | 873 | 569 | 404 | 404 | 310 |
| `NLD` | 813 | 825 | 798 | 399 | 358 | 333 | 239 |
| `NOR` | 556 | 568 | 686 | 427 | 245 | 259 | 164 |
| `POL` | 964 | 786 | 739 | 341 | 307 | 284 | 173 |
| `SRB` | 793 | 789 | 883 | 507 | 488 | 337 | 242 |
| `SWE` | 515 | 527 | 481 | 366 | 356 | 356 | 261 |
| `SVN` | 1 086 | 1 098 | 1 109 | 540 | 308 | 308 | 180 |

- **Rangos.** Las viviendas van de 39 a 116 W/K, dentro del rango español (44 a 118). El edificio más frío de TABULA (Grecia y Chipre antes de 1980) pierde lo mismo que el español sin aislar.
- **`NBE79` frente a `CTE2006`.** Como en España, la ventilación mecánica de 2006 (29 W/K frente a 12 de la natural) hace que `CTE2006` pierda más que `NBE79` en 14 de las 22 tipologías.
- **Puentes térmicos.** Suman unos 5 W/K por zona de vivienda en los niveles aislados (0,25 × 21 m²) y 1 W/K en `CTE2019`. En el local, unos 59 y 12 W/K.
- **Saltos que vienen de TABULA.** El aumento de Austria en `CTE2013`, el de Dinamarca y Francia en `1940_1959` y el de Noruega en `1960_1979` vienen de los edificios de TABULA, no de la regla.
- La tabla completa, con el reparto entre fachada, ventana, infiltración y ventilación, es `Envelope_country_heat_loss_coefficient.csv`. Qué entra exactamente en el H de la fórmula de potencias se decidirá en la campaña de ajuste (35A).

## Sin verificar

- **Normas sin contrastar:** las cinco filas `not_found` (Austria 2011, Bélgica 2014, Noruega 2010, Polonia 2014 y Eslovenia 2010) y Finlandia. Ninguna cambia un nivel.
- **Fuente más débil dentro de una fila:** el techo de Irlanda (0,16, solo en un informe de consultoría), la ventana neerlandesa de 2021 (citada como "sin cambios"), el suelo griego de 2010 (apuntes de la NTUA) y los valores U de la ČSN 73 0540-2 (tzb-info.cz; la norma es de pago).
- **Textos oficiales no descargables:** Chipre (cylaw.org bloquea las descargas automáticas), Irlanda (gov.ie), Eslovenia 2022 (uradni-list.si tiene la cadena de certificados rota) y Suecia anterior a 2020. Se han usado las fuentes secundarias de la tabla.
- **Factor de corrección esloveno** `XUdov` de la tabla 4 de PURES 2022: no se ha leído. Si es mayor que 1, la norma eslovena es algo menos exigente de lo que dice la tabla.
- **Normas que han cambiado después:** el decreto húngaro 9/2023 ÉKM y la OIB-Richtlinie 6 de 2023 no se han leído.
- **Suelo sobre el garaje** con el valor de suelo sobre el terreno en Reino Unido, Irlanda, Noruega y Chipre.
- Lo que la fase 1b dejó sin verificar sigue igual: las capas propuestas (41 juegos `proposed` y los espesores propuestos de otros 77), las conductividades del catálogo español en los demás países, los entramados de madera sin montantes y la altitud de Toledo.

## Incoherencias encontradas

1. **Valores de memoria de la fase 1b.** Seis filas que se citaban de memoria eran incorrectas o de otra categoría: Suecia (valores de los edificios de menos de 50 m², derogados en 2017), Noruega (el nivel de 2017 ya era el de TEK17), Dinamarca (0,20 es el suelo sobre el terreno; sobre un local no calefactado, 0,40), Bulgaria 2015 (suelo 0,50, no 0,40), Austria (el suelo sobre garaje es 0,30) y los techos de Chequia, Bulgaria y Serbia (se había tomado la cubierta plana en vez del techo bajo desván). Están corregidas.
2. **Bulgaria 2022.** La ordenanza nueva no da U máxima al suelo sobre un sótano no calefactado ni al techo bajo desván: da una resistencia de referencia (1,66 y 3,13 m²K/W). Se ha convertido a U con las resistencias superficiales (0,50 y 0,30); la nota de la fila lo dice.
3. **Puentes térmicos de fachadas sin aislar a partir de `NBE79`.** La regla española no tenía ese caso. Se ha puesto 0,25, el del nivel español de la misma época.
4. **Conductividad equivalente en capas finas.** Con la regla 44A tal cual, una capa de aislante de 1 cm (Chequia) o una rehabilitación que añade poco aislante (Austria y Hungría en `NBE79`) no pueden llevar el aumento. Se ha llevado a la capa de mayor resistencia, que en España sigue siendo el aislante.
5. **Austria** sigue con la fachada de `CTE2013` y `CTE2019` peor que la de `CTE2006` (0,35 frente a 0,26). La norma no lo corrige: su máximo por elemento es justo 0,35.
6. **Nápoles** no se distingue de TABULA: el edificio de TABULA, de la zona E, ya es mejor que lo que pide la zona C.

## Preguntas

**63. Niveles recientes de Suecia.** Desde 2017 la norma sueca (BBR) solo pide a un bloque de viviendas una U media de la envolvente de 0,40 W/m²K, sin valores por elemento. Con la regla 60A, los dos niveles recientes de Suecia, y de Finlandia que toma su tipología, quedan con el edificio de TABULA de 1996–2005: ventana de 1,97 W/m²K en un edificio de 2025.
- **A (recomendada):** tomar en los dos niveles recientes de Suecia los valores de Noruega (TEK17: 0,18 / 0,13 / 0,10 / 0,80), cuando sean menores que los de TABULA. Son de un país vecino de clima parecido y están comprobados en el texto. Añade una excepción a la regla 60A.
- **B:** aplicar la regla tal cual: el edificio de 1996–2005. Todo sale de fuentes suecas; la ventana de `CTE2019` queda muy por encima de lo que se construye hoy.
- **C:** buscar y contrastar la norma finlandesa (decreto 1010/2017) y usarla en Suecia y Finlandia. Es más cercana a Finlandia que a Suecia y retrasa el cierre de la fase 1.

**64. Cómo elige un fichero de clima italiano su zona.** La tipología de cada fichero sale hoy de su país (`Envelope_countries.csv`), y la 61A da a Roma y Nápoles tipologías propias (`ITA_D`, `ITA_C`). Hace falta decidir dónde se dice qué fichero lleva cuál. Afecta a 4 ficheros: Milán, Roma y Nápoles (TMYx) y Roma (ERA5).
- **A (recomendada):** una columna nueva, `envelope_source`, en `11_Weather_selection.csv`: `-` para tomar la del país, y `ITA_D` o `ITA_C` en los ficheros de Roma y Nápoles. Es explícita, se revisa en el mismo fichero que la zona CTE y sirve igual para Grecia (zona C). Es un campo nuevo que validar.
- **B:** reglas por región en `Envelope_countries.csv`, con el código de región del nombre del fichero (`ITA_LZ` lleva `ITA_D`, `ITA_CM` lleva `ITA_C`). No toca la selección de climas; una región no coincide siempre con una zona climática.

## Justificación para el readme

Borrador del texto que justifica las calidades constructivas en el readme del caso 20 (`99_Readme/20_Residential_Building/`), para usarlo en la fase 2. Describe lo que ve el usuario, sin detalles del código. Va en inglés, como el readme.

### Envelope quality

The model can be simulated with the envelope of a building of another period, or of a building that was retrofitted. Each simulation takes one envelope variant. The variant changes the layers of the facade, of the ceiling of the top floor (under the ventilated attic) and of the floor over the garage, the windows, the air tightness and the ventilation of the apartments. The floor between the retail unit and the apartments, the internal walls and the schedules do not change.

### The levels

There are seven new-build levels, named after the Spanish rule of each period:

- `PRE1940`, `1940_1959` and `1960_1979`: buildings without insulation, with the walls, floors and windows of each period.
- `NBE79`: buildings of 1980 to 2006, under the Spanish standard NBE-CT-79.
- `CTE2006`, `CTE2013` and `CTE2019`: buildings under the Spanish building code (CTE, basic document HE) of 2006, 2013 and 2019.

There are also 36 retrofits. Each of the four levels before the CTE can be retrofitted in three packages: windows only, windows and facade, or windows, facade and roof. Each package follows the requirements for retrofits of the CTE of 2006, 2013 or 2019. A retrofit adds only what the rule asks for: an element that already meets it is left as it is.

### Spanish weather files

A Spanish weather file takes the values of its climate zone of the CTE. The zone comes from annex B of the basic document HE of 2019, from the province and the elevation. For a SWEC file, which stands for a city, the elevation is that of the provincial capital given in annex G of the same document. For the other files it is the elevation of the weather station. The zone of each file is written in the weather selection, and the user can change it.

### Layers and thicknesses

- Each level has its own layers: solid brick before 1940, perforated brick from 1940, hollow brick cavity walls from 1960, and insulated walls from 1980.
- The thermal properties of the materials come from the Catalogue of Construction Elements of the CTE.
- The insulation is always on the outside: external insulation with a render on the facade (a ventilated cladding in `CTE2019`, as in the original model), insulation over the slab of the top floor, and insulation under the slab over the garage.
- The insulation thickness is the smallest whole number of centimetres that meets the U-value of the rule. So the U-value of each element is equal to, or a little better than, the one required.
- Windows are taken from a catalogue of frames and glazings, the first one that meets the rule.

### Thermal bridges

Thermal bridges are added to the facade as an increase of its U-value: 0.20, 0.25 and 0.30 W/m²K for the uninsulated walls of before 1940, 1940 to 1959 and 1960 to 1979; 0.25 W/m²K for insulated facades, which is the usual value of external insulation; and 0.05 W/m²K in `CTE2019`, where the code limits the thermal bridges. The increase is applied by raising the conductivity of one layer, so the thicknesses stay the same.

### Air tightness and ventilation

- Infiltration is computed with the method of annex H of the basic document HE, from the air permeability of the windows and of the opaque envelope of each period. New windows lower the infiltration.
- Before 2006, the apartments are ventilated by opening the windows. The airing is the same in all those levels, so that the total air change is 0.63 per hour with the oldest windows.
- `CTE2006` and `CTE2013` have a constant mechanical ventilation of 48 l/s per apartment, the flow of the rule of 2006 for an apartment of three bedrooms.
- `CTE2019` keeps the ventilation of the original model.

### Other countries

A weather file of another country takes the envelope of that country, not the Spanish one.

- The source is the national building typology of TABULA/EPISCOPE, a European project that describes the housing stock of each country by period. For each level, the model takes the apartment block (or the multi-family house) of the period that holds the middle year of the level.
- Countries without a TABULA typology take that of a neighbouring or similar country. The table of countries gives the choice and its reason. Portugal and Andorra take the Spanish values, with a CTE zone chosen by similar climate.
- Each element takes the layers of the construction with the largest area in the TABULA building, described from the text of TABULA. Where TABULA does not give thicknesses, they were proposed, and the table says so.
- The layers reproduce the U-value of TABULA for that construction. With insulation, its thickness is set in whole centimetres. Without insulation, the conductivity of the main layer is adjusted, within 0.3 to 3 times the catalogue value. In 18 elements the U-value of TABULA cannot be reached within that range, and the table marks them.
- As in Spain, the insulation is always on the outside. The layers of the country are kept, and only the place of the insulation changes. Thermal bridges are those of the Spanish levels. The Czech concrete sandwich panels are the exception: their U-value in TABULA already includes their thermal bridges, so the layers give that value with the bridges included.
- The retrofits of other countries use the two refurbishment levels of TABULA ("usual" and "advanced") instead of the versions of the CTE.
- Infiltration and ventilation follow the Spanish level of the same period, with the air permeability of the cold Spanish zones.

### Recent levels in other countries

The TABULA typologies end around 2010 to 2015. For the two recent levels (`CTE2013`, about 2017, and `CTE2019`, about 2025), each element takes the lowest U-value between the last TABULA building and the national rule for new buildings of that time. So a recent level is never worse than the last TABULA building, and `CTE2019` is never worse than `CTE2013`.

- The rules were checked in their official texts, or in official secondary sources (ministries, government agencies, statutory bodies). The table of requirements gives, for each rule, the document where the values were read and how they were checked.
- France has no U-value limits for the envelope, and Sweden has only a limit for the mean U-value of the whole envelope. There, the recent levels keep the last TABULA building.
- Italy has three climates: Milan takes the values of the Italian climate zone E, Rome those of zone D and Naples those of zone C, from the decree of 2015 on minimum requirements. The decree of 2025, in force from June 2026, keeps the same values.

### What is not verified

- Some layers of other countries are proposals, because TABULA gives only the type of construction or only its U-value.
- The thermal properties of the materials of other countries are those of the Spanish catalogue.
- Timber frame walls are modelled as a continuous layer of insulation, without the studs.
- A few rules could not be checked in any source. None of them changes a level, because the TABULA building is better.
- Several rules give the U-value of a floor on the ground, not over a garage. That value is used for the floor over the garage.

## Fuentes

Comprobado en esta parte (copias en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/dl5/`):

1. CTE, Documento Básico HE de 2019 (la copia de la fase 1). Anejos B y G.
2. TABULA/EPISCOPE, libros de valores y de cálculo (los de la fase 1b).
3. Austria, OIB-Richtlinie 6, edición de marzo de 2015, tabla de U. Copia de la recopilación OIB 2015: <https://www.dana.at/getmedia/cebc7fd8-2731-40b6-ae19-7bdc350ee6d9/oib-richtlinien-2015-1-6-samt-erlaeuterungen-und-begriffsbestimmungen.pdf.aspx>.
4. Austria, OIB-Richtlinie 6, edición de abril de 2019: <https://www.tirol.gv.at/fileadmin/themen/bauen-wohnen/baupolizei/downloads/OIB-RL_6/Ausgabe_2019/Richtlinie_6_12.04.19.pdf>.
5. Flandes, EPB-pedia, valores U de 2016-2017 y desde 2018: <https://www.vlaanderen.be/epb-pedia/epb-plichtig-toepassing-en-eisen/epb-eisentabellen-per-aanvraagjaar/u-waarden-huidig>.
6. Bulgaria, Ordenanza n.º 7 de 2004, texto consolidado del Ministerio (MRRB) tras DV 27/2015 y 90/2015: <https://www.mrrb.bg/static/media/ups/articles/attachments/fc16b6de9bf6a158352de2b65d78e3e4.pdf>.
7. Bulgaria, Ordenanza RD-02-20-3 de 9/11/2022, texto consolidado del MRRB a 1/3/2024, tablas 2 a 4 (sitio del ministerio, mrrb.bg).
8. Chipre, presentación de ETEK de 2019: <https://www.etek.org.cy/uploads/Genikes-Eidiseis/2019/30-12/1ec5015e3f.pdf>.
9. Chequia, decretos 78/2013 y 264/2020 (<https://www.zakonyprolidi.cz/cs/2013-78>, <https://www.zakonyprolidi.cz/cs/2020-264>) y valores UN,20 de la ČSN 73 0540-2:2011 en tzb-info: <https://www.tzb-info.cz/tabulky-a-vypocty/136-normove-hodnoty-soucinitele-prostupu-tepla-un-20-jednotlivych-konstrukci-dle-csn-73-0540-2-2011-tepelna-ochrana-budov-cast-2-pozadavky>.
10. Alemania, EnEV, anexo 1, tabla 1, texto de umwelt-online: <https://umwelt-online.de/recht/energie/enev2.htm>.
11. Alemania, GEG, anexo 1: <https://www.gesetze-im-internet.de/geg/anlage_1.html>.
12. Dinamarca, BR18, anexo 2, tabla 1: <https://bygningsreglementet.dk/media/xpbnqh5c/bilag_2.pdf>.
13. Francia, RT 2012 (arrêté de 26/10/2010) y RE 2020 (arrêté de 4/8/2021): páginas del ministerio de transición ecológica y texto de AIDA (INERIS): <https://aida.ineris.fr/reglementation/arrete-261010-relatif-caracteristiques-thermiques-exigences-performance-energetique>.
14. Reino Unido, SAP 2012 versión 9.92, apéndice R, tabla R1: <https://files.bregroup.com/SAP/SAP-2012_9-92.pdf>.
15. Reino Unido, Approved Document L, volumen 1, edición de 2021 con las enmiendas de 2023, tablas 1.1 y 4.1: <https://assets.publishing.service.gov.uk/government/uploads/system/uploads/attachment_data/file/1133079/Approved_Document_L__Conservation_of_fuel_and_power__Volume_1_Dwellings__2021_edition_incorporating_2023_amendments.pdf>.
16. Grecia, TOTEE 20701-1/2017 (la copia de la fase 1b).
17. Grecia, apuntes de la NTUA con la tabla del KENAK de 2010: <https://helios.ntua.gr/pluginfile.php/151361/mod_folder/content/0/oikod_kenak09.pdf>.
18. Hungría, decreto 7/2006 TNM, texto consolidado de 1/1/2018: <https://njt.jog.gov.hu/jogszabaly/2006-7-20-6F.9>.
19. Irlanda, presentación del Department of Housing en la SEAI Energy Show 2019: <https://www.seai.ie/publications/TGD-L-2019-Dwellings_Energy-Show-2019-Presentation.pdf>.
20. Italia, DM de 26/06/2015, apéndice A (la copia de la fase 1b).
21. Italia, DM de 28/10/2025, GU n.º 283 de 5/12/2025, copia de la región Friuli Venezia Giulia: <https://prod-energia.regione.fvg.it/export/sites/energia/documents/DM-28-ottobre-2025.pdf>.
22. Países Bajos, Staatsblad 2014, 342: <https://zoek.officielebekendmakingen.nl/vandaag/stb-2014-342.pdf>.
23. Países Bajos, Staatsblad 2019, 501: <https://www.officielebekendmakingen.nl/stb-2019-501.pdf>.
24. Noruega, TEK10 y TEK17, apartados 14-2 y 14-3: <https://dibk.no/regelverk/tek/3/14/14-2> y <https://www.dibk.no/regelverk/byggteknisk-forskrift-tek17/14/14-2>.
25. Polonia, Warunki techniczne, anexo 2, Dz.U. 2022 poz. 1225: <https://cdn.architekturaibiznes.pl/upload/filemanager/AiB/PRAWO/2_WARUNKI_TECHNICZNE/ZALACZNIKI/ZALACZNIK_2/ZALACZNIK_2_WYMAGANIA-IZOLACYJNOSCI-CIEPLNEJ-I-INNE_D20221225-2.pdf>.
26. Serbia, Pravilnik o energetskoj efikasnosti zgrada (61/2011), tabla 3.4.1.3: <https://mgsi.gov.rs/sites/default/files/Pravilnik%20o%20energetskoj%20efikasnosti%20zgrada.pdf>.
27. Suecia, BBR consolidado hasta BFS 2020:4, tabla 9:2a: <https://www.boverket.se/globalassets/publikationer/dokument/2020/konsoliderad-bbr-2011-6-tom-2020-4.pdf>.
28. Eslovenia, guía de uso de PURES-3 del Ministerio, con la tabla 6 de PURES 2022: <https://www.gov.si/assets/ministrstva/MNVP/Dokumenti/Graditev/PURES_3_Navodila_za_uporabo_GF.pdf>.
