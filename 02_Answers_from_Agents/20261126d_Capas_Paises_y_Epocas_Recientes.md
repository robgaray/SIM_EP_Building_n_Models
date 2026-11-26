# Capas por país y épocas recientes

Continuación de la fase 1 (datos) de las calidades constructivas. Aplica a las tablas las respuestas 37 a 54 de `20261126b_Decisiones_Calidades_Constructivas.md`, da capas propias a cada país (39C) y reúne las fuentes de las épocas recientes fuera de España (40). No se ha cambiado código, configuración ni modelos, y no se ha lanzado ninguna simulación. Los números entre corchetes remiten al apartado "Fuentes".

## Resumen

- Las tablas de la fase 1 se han regenerado con las respuestas. Están en una carpeta nueva, `phase1b`, y la carpeta `phase1` queda como estaba.
- El coeficiente de pérdidas solo cambia en `CTE2019`, que baja unos 4 W/K por zona de vivienda. `NBE79` sigue perdiendo menos calor que `CTE2006` en todas las zonas: el orden no ha cambiado.
- Con la regla de la ciudad (37B), cuatro ficheros SWEC cambian de zona: Valencia y Granada, como se decidió, y también Girona y Zaragoza. Toledo y Ourense quedan como estaban.
- Las 20 tipologías de TABULA tienen ya capas propias: 255 juegos de capas de fachada, techo y suelo. En 137 las capas y los espesores salen de la descripción de TABULA; en 77, solo el tipo de construcción; en 41 TABULA no describe nada y las capas son una propuesta.
- Al bajar a la construcción de cada elemento han aparecido dos errores en los valores de TABULA de la fase 1: los de Países Bajos estaban mal calculados en la fuente, y los techos y suelos de todos los países contaban la resistencia del desván o del sótano, que el modelo ya tiene.
- Para las épocas recientes hay norma con valores por elemento en 19 de las 20 tipologías; Francia no los da. Solo se han podido comprobar en el texto las de Alemania, Grecia e Italia; las demás se citan de memoria y hay que contrastarlas.
- Hay 8 preguntas, de la 55 a la 62.

## Tablas

Están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/phase1b/`. Es una carpeta temporal de la sesión.

| Fichero | Contenido | Filas | Cambio |
| --- | --- | --- | --- |
| `Envelope_levels.csv` | Los 7 niveles españoles por zona | 42 | Sin el forjado del local; con la U total y la conductividad equivalente de la fachada |
| `Envelope_layers.csv`, `Envelope_materials.csv`, `Envelope_windows.csv`, `Envelope_general.csv`, `Envelope_retrofit_requirements.csv` | Capas, materiales, ventanas, parámetros y exigencias de rehabilitación | 55, 25, 13, 26 y 18 | Sin cambios de valor |
| `Envelope_retrofit_results.csv` | Derivada: resultado de cada rehabilitación española | 72 | Con los puentes térmicos y la conductividad equivalente |
| `Envelope_heat_loss_coefficient.csv` | Derivada: coeficiente de pérdidas por nivel y zona | 42 | Nueva |
| `Weather_selection_case20.csv`, `Weather_selection_case21.csv`, `Weather_cte_zone_justification.csv` | Zona CTE de cada fichero | 151, 20 y 114 | Zona de la ciudad en los ficheros SWEC |
| `Envelope_countries.csv` | Fuente de cada país | 36 | Sin cambios (38A) |
| `Envelope_country_levels.csv` | Los 7 niveles de las 20 tipologías, con sus juegos de capas | 140 | Sustituye a `Envelope_tabula_levels.csv` |
| `Envelope_country_constructions.csv` | Los juegos de capas: construcción de TABULA, origen de las capas, posición del aislante, U y notas | 255 | Nueva |
| `Envelope_country_layers.csv` | Las capas de cada juego | 843 | Nueva |
| `Envelope_country_materials.csv` | Los materiales de esas capas | 29 | Nueva |
| `Envelope_country_windows.csv` | Derivada: la ventana de TABULA de cada tipología y nivel | 140 | Nueva |
| `Envelope_country_retrofits.csv` | Las dos rehabilitaciones de TABULA | 160 | Sustituye a `Envelope_tabula_retrofits.csv` |
| `Envelope_recent_requirements.csv` | Documental: exigencias de obra nueva de cada país después de TABULA | 42 | Nueva |
| `Envelope_recent_levels_proposal.csv` | Propuesta de los dos niveles recientes en otros países | 40 | Nueva |
| `Envelope_field_ranges.csv` | Tipo y rango propuestos para cada campo | 120 | Con los campos de las tablas nuevas |

Los guiones que las generan están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/workb/`, y los ficheros descargados en esta parte en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/dl3/` y `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/dl4/`.

## Cambios por las respuestas

### Zonas

La respuesta 37B da a cada fichero SWEC la zona de la ciudad que representa. Para aplicarla a todos hace falta la altitud de cada capital. Se ha tomado la que da el propio DB-HE de 2019 en la tabla a de su anejo G [1], y con ella se entra en la tabla del anejo B, como en los demás ficheros.

| Fichero SWEC | Estación | Capital | Antes | Ahora |
| --- | --- | --- | --- | --- |
| Valencia | 69 m | 13 m | `C3` | `B3` |
| Granada | 567 m | 683 m | `C4` | `C3` |
| Girona | 143 m | 70 m | `D2` | `C2` |
| Zaragoza | 263 m | 199 m | `D3` | `C3` |
| Toledo | 516 m | 629 m | `D3` | `D3` |
| Ourense | 147 m | 139 m | `C3` | `C3` |
| Palencia | 860 m, otra estación | 734 m | `D1` | `D1` |

- **Girona y Zaragoza** no estaban entre los dudosos de la fase 1. Cambian porque su estación es el aeropuerto, más alto que la ciudad. Zaragoza queda a 1 m del límite de 200 m.
- **Toledo y Ourense** no cambian con esta regla: la ciudad y la estación caen en la misma banda.
- **Otra lectura posible.** La tabla B.1 del DB-HE de 2013 [2] nombraba la zona de cada capital, y no coincide en cuatro casos: Girona `D2`, Zaragoza `D3`, Toledo `C4` y Ourense `D2`. Sus altitudes de referencia no son las de las ciudades (Ourense 327 m, Toledo 445 m, León 346 m). Se ha preferido la tabla en vigor, pero la decisión es del usuario (pregunta 55).
- Los ficheros TMYx y ERA5 llevan la zona de la altitud de su estación, como se decidió. La columna `doubtful` pasa a llamarse `near_limit`: marca los que están a menos de 25 m de un límite.

### Puentes térmicos

- **42A y 43A.** `CTE2019` lleva 0,05 W/m²K; `NBE79`, `CTE2006`, `CTE2013` y las rehabilitaciones con fachada, 0,25; `PRE1940`, `1940_1959` y `1960_1979`, 0,20, 0,25 y 0,30.
- **44A.** El aumento se escribe como una conductividad equivalente, sin tocar los espesores. Las tablas la dan como columna derivada:

| Nivel | Capa que la lleva | Conductividad de catálogo | Conductividad equivalente |
| --- | --- | --- | --- |
| `PRE1940` | Ladrillo macizo de un pie | 1,41 | 1,69 |
| `1940_1959` | Ladrillo perforado de medio pie | 0,55 | 0,69 |
| `1960_1979` | Ladrillo hueco de medio pie | 0,50 | 1,08 |
| `NBE79` | EPS de 4 cm | 0,039 | 0,084 |
| `CTE2006` | EPS de 2 a 5 cm | 0,039 | 0,071 a 0,073 |
| `CTE2013` | EPS de 2 a 14 cm | 0,039 | 0,073 a 0,096 |
| `CTE2019` | Aislante de 5 a 14 cm | 0,036 | 0,042 a 0,046 |

- En una rehabilitación con fachada, la conductividad equivalente se aplica al EPS añadido (de 0,059 a 0,091 W/mK). Una rehabilitación solo de ventanas conserva la fachada de su nivel de partida.

### Otras respuestas

- **49B.** El forjado entre el local y las viviendas sale de las tablas: conserva las capas del modelo en todos los niveles.
- **41B.** En los demás países la infiltración se calcula por el anejo H. Hace falta una permeabilidad por época que no dependa de la zona CTE: se ha puesto la de las zonas frías de España (pregunta 59).
- **52A.** En la rehabilitación avanzada de TABULA se ha tomado el valor de la habitual en los tres casos previstos: la fachada de Polonia en `PRE1940` y `1940_1959` y la ventana de Hungría en `NBE79`. La tabla los marca en la columna `limited`.
- **45A, 46A, 47A, 48A, 51A y 53A.** Eran las opciones del borrador: no cambian ningún valor.
- **50A.** Los tipos y rangos aprobados se mantienen. Las tablas nuevas traen campos nuevos (pregunta 62).

### Coeficiente de pérdidas

Suma de fachada con puentes térmicos, ventana, infiltración y ventilación de una zona de vivienda de una planta intermedia, en W/K. El modelo actual da 58.

| Nivel | α | A | B | C | D | E | Reparto en zona C: fachada / ventana / infiltración / ventilación |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `PRE1940` | 118,3 | 118,3 | 118,3 | 118,3 | 118,3 | 118,3 | 58,0 / 35,0 / 13,8 / 11,6 |
| `1940_1959` | 113,5 | 113,5 | 113,5 | 113,5 | 113,5 | 113,5 | 53,1 / 35,0 / 13,8 / 11,6 |
| `1960_1979` | 100,7 | 100,7 | 100,7 | 100,7 | 100,7 | 100,7 | 35,4 / 39,9 / 13,8 / 11,6 |
| `NBE79` | 62,5 | 62,5 | 62,5 | 62,5 | 62,5 | 62,5 | 17,0 / 23,8 / 10,1 / 11,6 |
| `CTE2006` | 90,0 | 90,0 | 86,4 | 79,4 | 75,9 | 72,7 | 18,3 / 23,8 / 8,4 / 29,0 |
| `CTE2013` | 90,0 | 73,1 | 66,3 | 61,0 | 59,2 | 58,9 | 11,0 / 12,6 / 8,4 / 29,0 |
| `CTE2019` | 60,5 | 60,5 | 52,6 | 50,1 | 46,9 | 44,5 | 7,1 / 14,0 / 4,2 / 24,8 |

- **Qué ha cambiado.** Solo `CTE2019`, por la respuesta 42A: su fachada pierde 4,2 W/K menos en todas las zonas (en zona C, de 54 a 50).
- **`NBE79` y `CTE2006`.** El orden no ha cambiado: `NBE79` (62,5) sigue por debajo de `CTE2006` en todas las zonas (de 72,7 a 90,0). También queda por debajo de `CTE2013` en α, A y B, y por encima en C, D y E. La causa es la misma que en la fase 1: la ventilación natural mueve 11,6 W/K y la mecánica de 2006, 29,0.
- **Zona α.** `CTE2006` y `CTE2013` son iguales en ella, porque el DB-HE de 2013 no mejoró sus valores orientativos.

Coeficiente de pérdidas del local, en W/K: fachada con puentes térmicos, escaparate e infiltración, sin su ventilación. Entre paréntesis, la U del suelo sobre el garaje por su superficie; el garaje no está calefactado, así que solo una parte es pérdida.

| Nivel | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- |
| `PRE1940` | 1 203 (804) | igual | igual | igual | igual | igual |
| `1940_1959` | 1 148 (623) | igual | igual | igual | igual | igual |
| `1960_1979` | 1 004 (623) | igual | igual | igual | igual | igual |
| `NBE79` | 574 (351) | igual | igual | igual | igual | igual |
| `CTE2006` | 687 (204) | 687 (204) | 647 (204) | 568 (204) | 529 (204) | 493 (204) |
| `CTE2013` | 687 (204) | 497 (204) | 420 (180) | 360 (145) | 340 (145) | 337 (132) |
| `CTE2019` | 402 (344) | 402 (344) | 314 (280) | 286 (204) | 249 (204) | 221 (204) |

La tabla completa está en `Envelope_heat_loss_coefficient.csv`. Qué entra exactamente en el H de la fórmula de potencias se decidirá en la campaña de ajuste (35A).

## Capas por país

### Fuentes

- **Libro de valores de TABULA.** El libro `tabula-values.xlsx` [3] acompaña al libro de cálculo de la fase 1. Su hoja `Tab.Building.Constr` describe cada construcción de cada tipología: tipo, descripción en inglés y en el idioma del país, espesor de aislante y U. Es la fuente principal: el edificio de cada nivel nombra sus construcciones por un código, y ese código lleva a su descripción.
- **Folletos y informes nacionales.** Se han descargado 18 folletos de tipología y 10 informes científicos [4]. Describen el tipo de construcción de cada época, pero casi nunca dan las capas: sus tablas son de medidas de rehabilitación. Han servido para Austria (intervalos de espesor del muro de ladrillo), Polonia (muro de dos ladrillos y paneles de hormigón celular de 24 cm) y Serbia (muros de ladrillo de 29 a 44 cm).
- **No consultados.** Los catálogos nacionales que citaba el encargo (IWU, ADEME, ENEA, RdSAP, Voorbeeldwoningen) no se han abierto. Países Bajos no tiene folleto en TABULA.
- **Materiales.** Se han tomado del Catálogo de Elementos Constructivos del CTE (CEC), como en España, porque es el único catálogo comprobado en el texto. Son 29 materiales; tres no están en el CEC (relleno de escoria, relleno de barro y paja, y panel de virutas de madera) y llevan un valor típico sin verificar.

### Método

1. **Edificio.** El de la fase 1: el bloque, o la casa plurifamiliar, cuyo periodo contiene el año central de cada época.
2. **Construcción.** De cada elemento (fachada, techo y suelo) se toma la construcción de mayor superficie del edificio.
3. **Capas.** Los materiales y espesores de la descripción de TABULA, en centímetros enteros. Lo que la descripción no da (a menudo el canto del forjado o el espesor de una hoja) se propone, y la tabla lo dice en su columna de notas.
4. **Con aislante.** El espesor del aislante es el menor número entero de centímetros con el que la U no supera la de TABULA, como pide la decisión 29.1A. La tabla da también el espesor que declara TABULA.
5. **Sin aislante.** No hay espesor que ajustar. Se calibra la conductividad del relleno, o de la hoja o forjado principal, para dar la U de TABULA, dentro de un margen de 0,3 a 3 veces el valor de catálogo. Es el mismo mecanismo de la respuesta 44A (pregunta 57).
6. **Techo y suelo.** La cubierta de TABULA se aplica al techo de la última planta, y su suelo al suelo sobre el garaje. Una cubierta plana se escribe sin su impermeabilización.
7. **Ventana.** La U y el factor solar de la ventana de TABULA, directamente. `Envelope_country_windows.csv` da su marco, su número de vidrios y su gas.
8. **Rehabilitaciones.** A la construcción del nivel se le suma la resistencia de la medida de TABULA. El aislante añadido, por fuera de la fachada y sobre el techo, es el menor número entero de centímetros que no supera esa U.

### Origen de las capas

| Origen | Fachada | Techo | Suelo | Total |
| --- | --- | --- | --- | --- |
| Capas y espesores en la descripción de TABULA | 50 | 44 | 43 | 137 |
| Tipo en TABULA, espesores propuestos | 21 | 29 | 20 | 70 |
| Espesor del folleto nacional | 7 | 0 | 0 | 7 |
| Propuesta: TABULA solo da la U | 11 | 10 | 20 | 41 |

- **Bien documentadas:** Chipre, Grecia, Hungría, Francia, Chequia, Bélgica y Dinamarca dan materiales y espesores.
- **Solo el tipo:** Alemania, Austria, Italia, Serbia, Bulgaria, Irlanda, Eslovenia y Reino Unido nombran la construcción ("muro de ladrillo de dos hojas", "panel sándwich de hormigón") sin espesores, o solo con el espesor total.
- **Sin descripción:** Suecia da medias del parque (encuesta BETSI), sin ninguna construcción. Países Bajos solo da la U. Polonia no describe sus cubiertas ni sus suelos. En estos casos las capas son una propuesta sin fuente, marcada como `proposed`.

### Resumen de las capas

Capas principales y U [W/m²K] de cada tipología y nivel. `=` es igual que la columna anterior. Las marcas: sin marca, capas de TABULA; `°`, tipo de TABULA o del folleto con espesores propuestos; `*`, propuesta. Los números son centímetros.

Abreviaturas: LM ladrillo macizo, LP ladrillo perforado, LH ladrillo hueco, BA bloque cerámico aligerado, HA hormigón armado, HM hormigón en masa, HL hormigón ligero, BH bloque de hormigón, HC hormigón celular, P piedra, EM entramado de madera, M madera, BV bóveda de ladrillo entre viguetas, FC forjado cerámico, LA losa alveolar, Y yeso, PY placa de yeso, esc relleno de escoria, barro relleno de barro y paja, arlita arcilla expandida, c cámara de aire. Aislantes: EPS, XPS, PUR y MW (lana mineral). Posición del aislante de fachada: ext por fuera, cám en la cámara o entre dos hojas, int por dentro.

#### Fachada

| Tipología | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` | `CTE2006` | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | LM 38°: 1,90 | LP 30°: 1,40 | HA 6 + 3 EPS cám + HA 14°: 0,96 | 10 EPS ext + BH 25°: 0,33 | EM + 14 MW cám°: 0,26 | 9 EPS ext + LP 25°: 0,34 | = |
| `BEL` | LM 30°: 2,20 | LM 9 + c + LM 19: 1,70 | = | LM 9 + c + 4 MW cám + LP 14: 0,59 | LM 9 + c + 8 MW cám + LP 14: 0,37 | LM 9 + c + 15 MW cám + LP 14: 0,23 | = |
| `BGR` | P 60: 1,40 | LM 38: 1,39 | HL 18: 0,93 | = | 9 EPS ext + LH 25°: 0,33 | = | = |
| `CYP` | LH 20: 1,39 | = | = | = | 3 EPS ext + LH 20: 0,72 | 4 EPS ext + LH 20: 0,61 | = |
| `CZE` | LM 45: 1,36 | LP 38: 1,43 | HA 6 + 3 EPS cám + HA 10: 0,99 | HA 6 + 4 EPS cám + HA 15: 0,78 | 10 EPS ext + LP 18: 0,32 | BA 38: 0,25 | = |
| `DEU` | LM 12 + c + LM 24°: 1,40 | LP 30°: 1,20 | HA 6 + 3 EPS cám + HA 14°: 0,96 | BA 30°: 0,60 | 12 EPS ext + LP 18: 0,28 | = | = |
| `DNK` | LM 12 + 6 MW int: 0,55 | LM 48: 1,20 | HC 20 + 4 MW int: 0,42 | LM 12 + 11 MW int: 0,32 | LM 12 + 16 MW int: 0,23 | LM 11 + 19 MW cám + HC 11: 0,18 | = |
| `FRA` | LM 22: 2,50 | HM 20: 3,00 | HM 23 + 4 EPS int: 0,71 | HA 16 + 10 EPS int: 0,35 | 13 EPS ext + HA 18: 0,28 | EM + 16 MW cám: 0,23 | = |
| `GBR` | LM 22°: 2,10 | = | LM 10 + c + BH 10°: 1,60 | = | LM 10 + 11 MW cám + HC 10°: 0,28 | = | = |
| `GRC_B` | LH 20: 2,20 | = | = | = | LH 10 + 4 EPS cám + LH 10: 0,61 | LH 10 + 7 EPS cám + LH 10: 0,42 | = |
| `GRC_C` | LH 10 + c + LH 10: 1,57 | = | = | LH 10 + c + LH 10: 1,61 | LH 10 + 4 EPS cám + LH 10: 0,61 | LH 10 + 7 EPS cám + LH 10: 0,42 | = |
| `HUN` | LM 51: 1,10 | LP 30: 1,37 | = | BA 30: 0,49 | 13 EPS ext + BA 30: 0,22 | = | = |
| `IRL` | LM 10 + c + BH 10: 1,78 | = | = | LM 10 + c + 5 EPS cám + BH 10: 0,54 | 14 EPS ext + HA 20: 0,26 | 18 EPS ext + HA 20*: 0,20 | = |
| `ITA` | LM 38: 1,48 | LH 12 + c + LH 8: 1,15 | LH 12 + c + LH 12: 1,10 | LH 12 + 4 MW cám + LH 20: 0,54 | 7 EPS ext + BA 30°: 0,33 | = | = |
| `NLD` | LM 10 + c + LM 10°: 1,61 | = | LM 10 + c + BH 10*: 1,45 | LM 10 + c + 9 MW cám + BH 10*: 0,36 | LM 10 + c + 13 MW cám + BH 10*: 0,26 | LM 10 + c + 17 MW cám + BH 10*: 0,21 | = |
| `NOR` | HC 25°: 0,76 | = | HC 20*: 1,11 | EM + 13 MW cám: 0,27 | EM + 32 MW cám: 0,12 | EM + 17 MW cám: 0,21 | = |
| `POL` | LM 51°: 1,55 | = | HC 24°: 1,30 | 20 EPS ext + BH 24*: 0,18 | LM 12 + 19 MW cám + LP 25°: 0,18 | = | = |
| `SRB` | LM 38°: 1,33 | LM 38°: 1,26 | LH 19°: 1,61 | LM 12 + 7 MW cám + LH 19°: 0,41 | = | 10 EPS ext + BA 25°: 0,27 | = |
| `SWE` | HC 25*: 0,58 | = | LM 12 + 9 MW cám + HA 15*: 0,39 | LM 12 + 17 MW cám + HA 15*: 0,22 | LM 12 + 19 MW cám + HA 15*: 0,20 | = | = |
| `SVN` | HM 25°: 2,80 | = | = | 5 EPS ext + HM 20: 0,62 | 15 EPS ext + LP 29: 0,22 | = | = |

#### Techo

| Tipología | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` | `CTE2006` | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | esc 8 + M 3°: 1,05 | esc 6 + HA 16°: 1,70 | 4 MW + HA 16: 0,74 | 19 EPS + HA 20: 0,19 | = | = | = |
| `BEL` | HA 15°: 3,50 | = | = | 8 MW + HA 15: 0,43 | 13 MW + HA 15: 0,28 | 13 PUR + HA 15: 0,20 | = |
| `BGR` | barro 5°: 1,97 | HA 15°: 2,10 | HC 15 + HA 14°: 0,59 | = | 22 MW + HA 15°: 0,17 | = | = |
| `CYP` | HA 15: 3,42 | = | = | = | HA 15 + 4 EPS: 0,74 | 5 XPS + HA 15: 0,55 | = |
| `CZE` | esc 8 + M 3°: 1,20 | esc 6 + M 3°: 1,30 | 6 EPS + LA 20: 0,53 | 11 MW + LA 19: 0,32 | 12 MW + HA 20: 0,30 | 19 MW + HA 20: 0,20 | = |
| `DEU` | esc 12 + M 3°: 0,80 | 2 MW + HA 16: 1,20 | 6 MW + HA 16: 0,55 | 9 MW + HA 16: 0,39 | 19 EPS + HA 20: 0,19 | = | = |
| `DNK` | 9 MW + M 3: 0,37 | M 3: 1,90 | 11 MW + HA 18: 0,33 | 20 MW + HA 18: 0,19 | = | 39 MW + HA 18: 0,10 | = |
| `FRA` | HA 20: 3,20 | = | = | 8 EPS + HA 20: 0,42 | 10 PUR + HA 20: 0,26 | 23 PUR + HA 20: 0,12 | = |
| `GBR` | 1 MW + Y 2*: 2,06 | HA 15°: 2,30 | 2 MW + HA 15°: 1,25 | 11 MW + PY 2: 0,33 | 24 MW + PY 2: 0,16 | = | = |
| `GRC_B` | HA 15: 3,05 | = | = | = | 6 XPS + HA 15: 0,47 | 7 XPS + HA 15: 0,43 | = |
| `GRC_C` | HA 15: 3,05 | = | = | = | 6 XPS + HA 15: 0,47 | 8 XPS + HA 15: 0,37 | = |
| `HUN` | M 20: 0,64 | esc 15 + HA 20: 1,13 | = | 11 MW + HA 20: 0,33 | 15 MW + PY 2: 0,25 | = | = |
| `IRL` | M 3°: 2,30 | = | = | 9 MW + M 3°: 0,37 | 17 MW + M 3°: 0,21 | 24 MW + PY 2: 0,16 | = |
| `ITA` | BV 12°: 2,60 | FC 20°: 1,65 | = | 4 MW + FC 20°: 0,69 | 12 MW + FC 20°: 0,29 | = | = |
| `NLD` | M 3°: 1,54 | = | 4 MW + LA 20°: 0,74 | 10 EPS + LA 20°: 0,34 | 16 EPS + LA 20°: 0,22 | 24 EPS + LA 20°: 0,15 | = |
| `NOR` | 13 MW + M 3: 0,27 | = | 12 MW + HA 18*: 0,30 | 19 MW + HA 18: 0,20 | 49 MW + PY 2: 0,08 | 28 MW + LA 20: 0,14 | = |
| `POL` | esc 15 + HA 15*: 0,90 | 7 MW + HA 15*: 0,49 | 11 MW + HA 15*: 0,33 | 7 MW + HA 15*: 0,49 | = | = | = |
| `SRB` | barro 15 + HA 6°: 1,16 | barro 15 + HA 6°: 1,09 | 3 MW + HA 16°: 0,92 | 12 MW + FC 20°: 0,29 | = | 22 XPS + HA 18°: 0,15 | = |
| `SWE` | 10 MW + HA 16*: 0,36 | = | 19 MW + HA 16*: 0,20 | 26 MW + HA 16*: 0,15 | 30 MW + HA 16*: 0,13 | = | = |
| `SVN` | HA 16: 1,80 | = | = | 5 MW + HA 16: 0,58 | 16 XPS + HA 18: 0,20 | = | = |

#### Suelo

| Tipología | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` | `CTE2006` | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | BV 14 + esc 10°: 0,90 | HA 16 + 2 MW: 0,93 | HA 18 + 4 EPS: 0,68 | HA 18 + 8 EPS: 0,40 | = | = | = |
| `BEL` | HM 10: 1,72 | HA 15°: 1,68 | = | HA 15 + 4 EPS: 0,68 | HA 15 + 5 EPS: 0,58 | HA 15 + 12 PUR: 0,21 | = |
| `BGR` | esc 10°: 0,61 | HA 15°: 1,89 | = | = | 5 EPS + HA 15°: 0,54 | = | = |
| `CYP` | HA 15: 2,32 | = | = | = | HA 15 + 4 EPS: 0,66 | HA 15 + 5 EPS: 0,56 | = |
| `CZE` | BV 14 + esc 10°: 0,80 | HA 15 + 1 MW: 1,44 | = | HA 20 + 2 MW: 1,04 | HA 15 + 7 EPS: 0,45 | HA 15 + 9 EPS: 0,36 | = |
| `DEU` | HM 12 + esc 6°: 1,00 | FC 20°: 2,08 | HA 18 + 3 MW: 0,83 | HA 18 + 5 EPS: 0,57 | HA 18 + 10 EPS: 0,33 | = | = |
| `DNK` | 6 MW + M 3: 0,48 | M 3: 1,64 | HA 15: 1,40 | HA 15 + 19 MW: 0,19 | 26 EPS + HA 10: 0,14 | = | = |
| `FRA` | HM 20: 2,56 | HA 20: 2,50 | = | 8 MW + HA 20: 0,41 | HA 20 + 19 MW: 0,19 | 12 XPS + HA 20: 0,25 | = |
| `GBR` | HM 15*: 1,47 | = | = | = | HA 15 + 16 EPS*: 0,22 | = | = |
| `GRC_B` | HA 15: 2,20 | = | = | HA 15: 2,13 | 6 EPS + HA 15: 0,49 | HA 15 + 3 XPS: 0,72 | = |
| `GRC_C` | HA 15: 2,20 | = | = | HA 15: 2,13 | 6 EPS + HA 15: 0,49 | HA 15 + 3 XPS: 0,72 | = |
| `HUN` | BV 12 + esc 15: 0,97 | HA 17 + 3 EPS: 0,82 | = | 5 EPS + HA 20: 0,42 | 10 EPS + HA 20: 0,24 | = | = |
| `IRL` | HM 15°: 1,47 | = | = | = | HM 15 + 6 EPS*: 0,50 | HM 15 + 8 EPS*: 0,40 | = |
| `ITA` | BV 12°: 1,87 | FC 20°: 1,30 | = | FC 20 + 3 EPS°: 0,70 | FC 20 + 10 EPS°: 0,31 | = | = |
| `NLD` | M 3*: 1,72 | = | LA 20*: 2,33 | 9 EPS + LA 20*: 0,35 | 13 EPS + LA 20*: 0,26 | = | = |
| `NOR` | arlita 10 + HA 10°: 0,90 | = | HA 15*: 2,02 | 13 MW + HA 18: 0,27 | 34 EPS + HA 10: 0,11 | 25 EPS + HA 10: 0,15 | = |
| `POL` | FC 22*: 1,80 | FC 22*: 1,50 | FC 22*: 1,30 | FC 22 + 3 EPS*: 0,70 | FC 22 + 6 EPS*: 0,46 | = | = |
| `SRB` | HM 10 + esc 8°: 0,67 | LA 20°: 1,47 | HA 16°: 1,35 | FC 20 + 7 EPS°: 0,39 | = | 13 EPS + HA 18°: 0,26 | = |
| `SWE` | 10 EPS + HA 12*: 0,33 | = | 13 EPS + HA 12*: 0,27 | 14 EPS + HA 12*: 0,25 | 17 EPS + HA 12*: 0,21 | = | = |
| `SVN` | HA 16 + 2 MW: 0,93 | = | = | = | HA 18 + 29 EPS: 0,13 | = | = |

Las tablas completas, con todas las capas, el origen de cada juego y sus notas, son `Envelope_country_constructions.csv` y `Envelope_country_layers.csv`.

### Lo que no encaja

- **Aislante distinto del declarado.** De los 88 juegos con aislante en los que TABULA declara un espesor, 63 quedan a 1 cm o menos y 75 a 2 cm o menos. Los 13 restantes se alejan más: suelos sobre el terreno, donde la U de TABULA cuenta el terreno (Dinamarca, 26 cm frente a 20), y elementos en los que TABULA usa un aislante mejor que el de catálogo.
- **Paneles sándwich.** Chequia declara 6 y 8 cm de EPS y una U de 1,08 y 0,87, que corresponde a la mitad: su U ya cuenta los puentes térmicos del panel. La regla deja 3 y 4 cm. Con el aumento por puentes térmicos, se contarían dos veces.
- **U que no se alcanza.** En 18 juegos sin aislante la conductividad calibrada sale del margen y la U queda distinta de la de TABULA. Son 16 suelos y 2 fachadas. De los suelos, 9 están sobre el terreno y su U de TABULA lo cuenta (Reino Unido da 0,45 a un suelo sin aislar; queda en 1,47), y a los otros 7 TABULA les da una U mayor de la que permiten las resistencias superficiales de un suelo sobre un espacio no calefactado. Las fachadas son las dos griegas de doble hoja con cámara, a las que TABULA da 2,20 y 2,51 y cuyas capas dan 1,57 y 1,61.
- **Sin aislante frente al catálogo.** En los 97 juegos sin aislante, la U con las conductividades del CEC difiere de la de TABULA entre −50 % y +374 %; 31 quedan a menos del 10 % y 64 a menos del 25 %. De ahí la calibración.
- **Dinamarca, antes de 1930.** TABULA describe el muro ya aislado por dentro (12 cm de ladrillo y 5 cm de aislante). Es el estado actual del parque, no el de origen.
- **Polonia.** El bloque de 1993–2002 lleva "bloques huecos" con una U de 0,18, que piden 20 cm de EPS; el de 1967–1985 lleva una cubierta media alemana; y el de 2009 en adelante, una cubierta de 0,50.
- **Noruega, 1956–1970.** El edificio tiene dos juegos de datos en TABULA. La fase 1 tomó el segundo ("estado actual", fachada de 1,11), cuyas construcciones no están en la tabla de descripciones. El primero ("como se construyó") lleva entramado de madera con 10 cm de lana mineral y una U de 0,41.

## Épocas recientes

### Fuentes por país

U de fachada / cubierta / suelo sobre espacio no calefactado / ventana, en W/m²K. La columna "Comprobado" dice cómo se ha contrastado cada fila: en el texto de la norma, en una fuente secundaria, o citada de memoria.

| Tipología | Norma hacia 2014–2019 | U | Norma desde 2020 | U | Comprobado |
| --- | --- | --- | --- | --- | --- |
| `AUT` | OIB-Richtlinie 6 de 2015: máximos por elemento | 0,35 / 0,20 / 0,40 / 1,40 | OIB-Richtlinie 6 de 2019 | iguales | De memoria |
| `BEL` | EPB de Flandes de 2016 (en 2014: 0,24 / 0,24 / 0,30 / 1,80) | 0,24 / 0,24 / 0,24 / 1,50 | La misma, con E30 y S28 desde 2021 | iguales | De memoria |
| `BGR` | Ordenanza n.º 7, modificación de 2015 (la de 2009: 0,35 / 0,28 / 0,40 / 1,70) | 0,28 / 0,25 / 0,40 / 1,40 | Ordenanza RD-02-20-3 de 2022 | no encontrados | La de 2009, secundaria [9]; la de 2015, de memoria y sin confirmar |
| `CYP` | Decreto KDP 119/2016, desde 2017 (KDP 432/2013: 0,72 / 0,63 / – / 3,23) | 0,40 / 0,40 / 0,40 / 2,90 | Decreto KDP 121/2020, edificio de consumo casi nulo | 0,40 / 0,40 / 0,40 / 2,25 | 0,40 y 2,25, secundaria [8]; el resto, de memoria |
| `CZE` | Decreto 78/2013: edificio de referencia con los valores exigidos de la ČSN 73 0540-2:2011 por 0,8 | 0,24 / 0,19 / 0,48 / 1,20 | Decreto 264/2020: por 0,7 | 0,21 / 0,17 / 0,42 / 1,05 | De memoria |
| `DEU` | EnEV 2014: edificio de referencia; n50 de 1,5 h⁻¹ con ventilación mecánica y 3,0 sin ella | 0,28 / 0,20 / 0,35 / 1,30 | GEG 2020, anexo 1: el mismo edificio de referencia | iguales | GEG en el texto [6]; ventana y EnEV, de memoria |
| `DNK` | BR15 y BR18: mínimos por elemento; estanqueidad de 1,0 l/s·m² a 50 Pa | 0,30 / 0,20 / 0,20 / – | BR18 | iguales | De memoria |
| `FRA` | RT 2012: limita Bbio y Cep, sin U por elemento; permeabilidad de 1,0 m³/h·m² a 4 Pa en vivienda colectiva | – | RE 2020, desde 2022: Bbio un 30 % menor | – | De memoria |
| `GBR` | Approved Document L1A de 2013 (Inglaterra): vivienda teórica; 5 m³/h·m² a 50 Pa | 0,18 / 0,13 / 0,13 / 1,40 | Approved Document L de 2021, desde 2022 | 0,18 / 0,11 / 0,13 / 1,20 | De memoria |
| `GRC_B` | KENAK de 2010, zona B | 0,50 / 0,45 / 0,90 / 3,00 | KENAK de 2017, zona B | 0,45 / 0,40 / 0,80 / 2,60 | En el texto [7]; el suelo de 2010, de memoria |
| `GRC_C` | KENAK de 2010, zona C | 0,45 / 0,40 / 0,75 / 2,80 | KENAK de 2017, zona C | 0,40 / 0,35 / 0,65 / 2,40 | En el texto [7]; el suelo de 2010, de memoria |
| `HUN` | Decreto 7/2006 TNM, valores de 2006, hasta 2017 | 0,45 / 0,30 / 0,50 / 1,60 | Su anejo 5, desde 2018; el edificio de consumo casi nulo lleva los mismos | 0,24 / 0,17 / 0,26 / 1,15 | De memoria |
| `IRL` | Technical Guidance Document L de 2011; 7 m³/h·m² a 50 Pa | 0,21 / 0,16 / 0,21 / 1,60 | El de 2019; 5 m³/h·m² | 0,18 / 0,16 / 0,18 / 1,40 | De memoria |
| `ITA` | DM de 26/06/2015, apéndice A: edificio de referencia, zona E, desde 2015 | 0,30 / 0,25 / 0,30 / 1,80 | El mismo, segundo escalón (2019 en edificios públicos, 2021 en todos) | 0,26 / 0,22 / 0,26 / 1,40 | En el texto [5] |
| `NLD` | Bouwbesluit 2012, desde 2015: Rc de 4,5 / 6,0 / 3,5 m²K/W | 0,21 / 0,16 / 0,26 / 1,65 | BENG, desde 2021: Rc de 4,7 / 6,3 / 3,7 | 0,21 / 0,16 / 0,25 / 1,65 | De memoria |
| `NOR` | TEK10: medidas de energía; n50 de 1,5 h⁻¹ | 0,18 / 0,13 / 0,15 / 1,20 | TEK17; n50 de 0,6 h⁻¹ | 0,18 / 0,13 / 0,10 / 0,80 | De memoria |
| `POL` | WT 2017 (WT 2014: 0,25 / 0,20 / 0,25 / 1,30) | 0,23 / 0,18 / 0,25 / 1,10 | WT 2021 | 0,20 / 0,15 / 0,25 / 0,90 | De memoria |
| `SRB` | Reglamento de eficiencia energética de 2011, desde 2012 | 0,30 / 0,15 / 0,30 / 1,50 | El mismo | iguales | De memoria |
| `SWE` | BBR, apartado 9:4: alternativa por elementos. La regla general es una U media de 0,40 | 0,18 / 0,13 / 0,15 / 1,20 | La misma | iguales | De memoria |
| `SVN` | PURES 2010 (TSG-1-004:2010) | 0,28 / 0,20 / 0,35 / 1,30 | PURES 2022 | no encontrados | De memoria |

- **Tres clases de norma.** Unas dan un edificio de referencia, que es lo que se construye para cumplir (Alemania, Italia, Reino Unido, Noruega, Chequia). Otras dan un máximo por elemento que a veces queda lejos de lo que se construye (Austria, Dinamarca). Otras no dan ninguna U (Francia, y Suecia en su regla general).
- **Italia por zonas.** El mismo decreto da la zona D (Roma), 0,34 / 0,30 / 0,32 / 2,00 y después 0,29 / 0,26 / 0,29 / 1,80, y la zona C (Nápoles), 0,38 / 0,36 / 0,40 / 2,40 y después 0,34 / 0,33 / 0,38 / 2,20. Permite dar a Roma y a Nápoles sus propios valores, que TABULA no tiene (pregunta 61).
- **Grecia.** La tipología de TABULA de 2011 en adelante ya es la del KENAK de 2010. El de 2017 da el nivel siguiente.
- **Lo que no hay.** Bulgaria desde 2022 y Eslovenia desde 2022 tienen norma nueva cuyos valores no se han encontrado. Francia no tiene U en ninguna de sus dos normas.
- **Fuentes generales.** Los informes por país de la Concerted Action EPBD, ZEBRA2020, BPIE, el EU Building Stock Observatory y los informes de coste óptimo no se han recorrido. Son el sitio donde contrastar las filas citadas de memoria.
- **Finlandia** toma la tipología de Suecia (38A). Su norma propia (decreto 1010/2017: 0,17 / 0,09 / 0,17 / 1,00) está en la tabla para información.

La tabla completa, con los periodos anteriores y las notas, es `Envelope_recent_requirements.csv`.

### Propuesta

Cada elemento de `CTE2013` tomaría el menor valor entre el último edificio de TABULA y la norma del periodo, y `CTE2019` el menor entre ese y la norma en vigor desde 2020. Así un nivel reciente nunca queda peor que el edificio que TABULA ya recoge, ni `CTE2019` peor que `CTE2013`.

U de fachada / cubierta / suelo / ventana, en W/m²K. Los valores de TABULA son los de la construcción de cada elemento (pregunta 56).

| Tipología | Último edificio de TABULA | Sus valores | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- |
| `AUT` | 2011– | 0,35 / 0,20 / 0,40 / 1,40 | 0,35 / 0,20 / 0,40 / 1,40 | 0,35 / 0,20 / 0,40 / 1,40 |
| `BEL` | 2012– | 0,23 / 0,21 / 0,22 / 1,70 | 0,23 / 0,21 / 0,22 / 1,50 | 0,23 / 0,21 / 0,22 / 1,50 |
| `BGR` | 2009– | 0,34 / 0,18 / 0,61 / 1,00 | 0,28 / 0,18 / 0,40 / 1,00 | 0,28 / 0,18 / 0,40 / 1,00 |
| `CYP` | 2014– | 0,65 / 0,60 / 0,65 / 3,20 | 0,40 / 0,40 / 0,40 / 2,90 | 0,40 / 0,40 / 0,40 / 2,25 |
| `CZE` | 2011– | 0,25 / 0,20 / 0,40 / 1,20 | 0,24 / 0,19 / 0,40 / 1,20 | 0,21 / 0,17 / 0,40 / 1,05 |
| `DEU` | 2016– | 0,28 / 0,20 / 0,35 / 1,30 | 0,28 / 0,20 / 0,35 / 1,30 | 0,28 / 0,20 / 0,35 / 1,30 |
| `DNK` | 2011– | 0,18 / 0,10 / 0,14 / 1,05 | 0,18 / 0,10 / 0,14 / 1,05 | 0,18 / 0,10 / 0,14 / 1,05 |
| `FRA` | 2013– | 0,24 / 0,12 / 0,27 / 1,40 | 0,24 / 0,12 / 0,27 / 1,40 | 0,24 / 0,12 / 0,27 / 1,40 |
| `GBR` | 2010– | 0,28 / 0,16 / 0,22 / 1,85 | 0,18 / 0,13 / 0,13 / 1,40 | 0,18 / 0,11 / 0,13 / 1,20 |
| `GRC_B` | 2011– | 0,45 / 0,45 / 0,90 / 3,00 | 0,45 / 0,45 / 0,90 / 3,00 | 0,45 / 0,40 / 0,80 / 2,60 |
| `GRC_C` | 2011– | 0,45 / 0,40 / 0,90 / 2,80 | 0,45 / 0,40 / 0,75 / 2,80 | 0,40 / 0,35 / 0,65 / 2,40 |
| `HUN` | 2006– | 0,22 / 0,25 / 0,24 / 1,50 | 0,22 / 0,25 / 0,24 / 1,50 | 0,22 / 0,17 / 0,24 / 1,15 |
| `IRL` | 2011– | 0,21 / 0,16 / 0,42 / 1,60 | 0,21 / 0,16 / 0,21 / 1,60 | 0,18 / 0,16 / 0,18 / 1,40 |
| `ITA` | 2006– | 0,34 / 0,30 / 0,33 / 2,20 | 0,30 / 0,25 / 0,30 / 1,80 | 0,26 / 0,22 / 0,26 / 1,40 |
| `NLD` | 2015– | 0,21 / 0,16 / 0,27 / 1,80 | 0,21 / 0,16 / 0,26 / 1,65 | 0,21 / 0,16 / 0,25 / 1,65 |
| `NOR` | 2011– | 0,22 / 0,14 / 0,15 / 1,20 | 0,18 / 0,13 / 0,15 / 1,20 | 0,18 / 0,13 / 0,10 / 0,80 |
| `POL` | 2009– | 0,19 / 0,50 / 0,50 / 1,40 | 0,19 / 0,18 / 0,25 / 1,10 | 0,19 / 0,15 / 0,25 / 0,90 |
| `SRB` | 2012– | 0,28 / 0,15 / 0,28 / 1,50 | 0,28 / 0,15 / 0,28 / 1,50 | 0,28 / 0,15 / 0,28 / 1,50 |
| `SWE` | 1996–2005 | 0,20 / 0,13 / 0,22 / 1,97 | 0,18 / 0,13 / 0,15 / 1,20 | 0,18 / 0,13 / 0,15 / 1,20 |
| `SVN` | 2009– | 0,23 / 0,20 / 0,13 / 1,30 | 0,23 / 0,20 / 0,13 / 1,30 | 0,23 / 0,20 / 0,13 / 1,30 |

- **Sin cambio:** Austria, Alemania, Dinamarca, Francia, Serbia y Eslovenia quedan con el último edificio de TABULA en los dos niveles, porque su norma no da nada más exigente o no da U.
- **Los que más cambian:** Reino Unido (fachada de 0,28 a 0,18), Chipre (de 0,65 a 0,40), Suecia (ventana de 1,97 a 1,20), Polonia (cubierta de 0,50 a 0,15) y Noruega (ventana de 1,20 a 0,80).
- **Capas.** Serían las del último edificio de TABULA, con los centímetros de aislante que pida la U nueva.
- **Países sin tipología.** Siguen a su tipología asignada (38A) también en los niveles recientes.
- **Infiltración.** No cambia: se calcula por el anejo H (41B). La estanqueidad de cada norma queda en la tabla para información.

La tabla, con la norma de cada celda, es `Envelope_recent_levels_proposal.csv`.

## Sin verificar

- **Normas citadas de memoria:** todas las de la tabla de épocas recientes menos las de Alemania (GEG), Grecia e Italia. La de Bulgaria de 2015 no se ha podido confirmar en ninguna fuente.
- **Capas propuestas:** los 41 juegos marcados `proposed` y los espesores propuestos de otros 77 (cantos de forjado, hojas de los muros de cámara, muros de los que TABULA solo da el tipo).
- **Materiales:** las conductividades son las del catálogo español, no las de cada país. Las tres que no están en el CEC son valores típicos.
- **Entramados de madera** (Noruega, Francia, Austria): se escriben como una capa continua de lana mineral, sin los montantes.
- **Permeabilidad por época fuera de España** y permeabilidad de las ventanas de las dos rehabilitaciones de TABULA (pregunta 59).
- **Altitud de Toledo.** El anejo G del DB-HE da 629 m a la capital; la ciudad está a unos 530 m. Las dos dan `D3`.
- **Decreto italiano de 2025.** Una fuente secundaria dice que el DM de 28/10/2025 sustituye al de 2015 desde junio de 2026. No se ha consultado.
- Lo que la fase 1 dejó sin verificar sigue igual.

## Incoherencias encontradas

1. **Países Bajos en TABULA.** En el libro de cálculo de la fase 1, la U de sus edificios es la inversa de la resistencia de la construcción, sin las resistencias superficiales (2,78 para un muro de Rc 0,36). La tabla de construcciones da el valor corregido (1,61). Las U neerlandesas de la fase 1 estaban entre un 6 % por encima y más del doble. Las tablas nuevas usan las corregidas.
2. **Techos y suelos de TABULA.** Los valores de la fase 1 eran los "efectivos" de TABULA, que suman la resistencia del desván o del sótano (0,3 m²K/W). El modelo ya tiene desván y garaje, así que se contaba dos veces. Con la U de la construcción, los techos y suelos sin aislar suben: el techo de Italia en `PRE1940` pasa de 1,46 a 2,60, y el suelo de Alemania en `1940_1959` de 1,29 a 2,10.
3. **Fachadas de TABULA.** La media de la fase 1 mezclaba otros muros: los de sótano en Suecia (0,35 en vez de 0,20 en los niveles recientes), los de escalera en Italia y los pilares y vigas de hormigón en Grecia (2,60 en vez de 2,20), que el modelo ya representa con los puentes térmicos.
4. **"Aislamiento por fuera" y 39C.** La decisión pone todo el aislante por el exterior. De los 48 juegos de fachada con aislante de las tipologías, 16 lo llevan por fuera, 26 en la cámara, en un panel o en un entramado, y 6 por dentro. Las dos decisiones chocan (pregunta 58).
5. **Conductividades de catálogo y 39C.** La decisión 29.1A fija las conductividades en su valor de catálogo. En los elementos sin aislante de otros países, el catálogo español no reproduce la U de TABULA (pregunta 57).
6. **Capitales en el DB-HE.** La tabla B.1 de 2013 y el anejo G de 2019 dan altitudes distintas a varias capitales, y zonas distintas a cuatro (pregunta 55).
7. **Los folletos no dan capas.** El encargo suponía que los folletos de TABULA describen las capas de cada edificio. Solo lo hacen en parte, y solo en algunos países.
8. **Suelos de Irlanda.** La descripción de TABULA dice 0,25 y 0,21 W/m²K y su valor es 0,50 y 0,42.
9. **Austria.** Sus máximos por elemento no cambian desde 2011, y el edificio de TABULA de 2011 en adelante los toma tal cual (fachada de 0,35). Queda peor que el de 2001–2010 (0,26), y ninguna norma lo corrige.
10. **Hungría.** La norma en vigor de 2014 a 2017 (fachada de 0,45) era menos exigente que el edificio de TABULA de 2006 en adelante (0,22).

## Preguntas

**55. Zona de los ficheros SWEC.** La respuesta 37B les da la zona de su ciudad, pero el DB-HE da dos lecturas de "la zona de la ciudad" que difieren en cuatro capitales.
- **A (recomendada):** la tabla del anejo B de 2019 con la altitud de la capital de su anejo G: Girona `C2`, Zaragoza `C3`, Toledo `D3` y Ourense `C3`. Es la norma en vigor y una sola regla. Girona y Zaragoza cambian respecto a la fase 1, y Zaragoza queda a 1 m del límite.
- **B:** la zona que la tabla B.1 de 2013 nombraba para cada capital: Girona `D2`, Zaragoza `D3`, Toledo `C4` y Ourense `D2`. Son las zonas con las que se conoce a esas capitales; la tabla está derogada y sus altitudes de referencia no son las de las ciudades.
- Se puede contestar fichero a fichero. Valencia `B3` y Granada `C3` no cambian con ninguna de las dos.

**56. Qué U de TABULA se toma.** Con capas propias hay que decidir qué valor deben reproducir. La fase 1 usó la media de todos los elementos del edificio, con la resistencia de los espacios no calefactados.
- **A (recomendada):** la U de la construcción de mayor superficie de cada elemento, como en las tablas nuevas. Es coherente con las capas, y no cuenta dos veces el desván, el garaje ni los puentes térmicos. Cambia valores que se dieron por buenos en la fase 1: suben los techos y suelos antiguos, bajan las fachadas de Suecia y se corrigen los de Países Bajos.
- **B:** la media de la fase 1, forzando el aislante o la conductividad de las capas para dar ese valor. Mantiene las cifras ya vistas; cuenta dos veces el desván y el garaje, y conserva el error de Países Bajos.

**57. Elementos sin aislante en otros países.** Depende de la 56. Con las conductividades del catálogo español, las capas de TABULA no dan la U de TABULA: la diferencia va de −50 % a +374 %.
- **A (recomendada):** calibrar la conductividad del relleno o de la hoja principal para dar la U de TABULA, entre 0,3 y 3 veces el valor de catálogo; si no llega, se deja en el límite y se marca. Los espesores son los de la fuente y la U es la publicada. Modifica la decisión 29.1A en otros países, y 18 juegos quedan sin alcanzarla.
- **B:** conductividades de catálogo, y la U que resulte. Cumple la 29.1A al pie de la letra; la U deja de ser la de TABULA en 66 de los 97 juegos por más de un 10 %.
- **C:** ajustar el espesor de la hoja principal, en centímetros enteros. Los materiales son de catálogo; los espesores dejan de ser los de la fuente.

**58. Posición del aislante en otros países.** La decisión "Aislamiento por fuera" lo pone siempre por el exterior. Las tipologías lo llevan en la cámara o en un panel en 26 fachadas, por dentro en 6 y por fuera en 16.
- **A (recomendada):** la posición de la fuente, que es lo que pide la 39C, con los puentes térmicos del nivel español de la misma época (0,25, y 0,05 en `CTE2019`). Cada país conserva su inercia y su forma de construir. Con el aislante en la cámara o por dentro, los puentes reales son mayores (del orden de 0,9 según la propuesta inicial), así que esas fachadas quedarían mejor de lo que son.
- **B:** la posición de la fuente, con un aumento mayor cuando el aislante va en la cámara o por dentro, por ejemplo 0,50. Es más realista; ese valor no tiene fuente y habría que estimarlo.
- **C:** todo por fuera, como en España. Aplica la decisión tal cual y los 0,25 valen; las capas dejan de ser las del país.

**59. Permeabilidad por época en otros países.** La respuesta 41B calcula la infiltración por el anejo H. En España la permeabilidad de las ventanas depende de la zona CTE, que los demás países no tienen.
- **A (recomendada):** los valores españoles de las zonas frías en todas las tipologías: ventanas de 100 m³/h·m² hasta 1979, 50 en `NBE79`, 27 en `CTE2006` y `CTE2013` y 9 en `CTE2019`, con la parte opaca en 29 (16 en `CTE2019`); en las rehabilitaciones, 27 en la habitual y 9 en la avanzada. Es una sola regla, y casi todos esos climas son más fríos que la zona B.
- **B:** las tipologías mediterráneas (Chipre y Grecia, y con ellas Malta y Albania) toman los valores de las zonas templadas: 50 en `CTE2006` y `CTE2013` y 27 en `CTE2019`. Se parece más a lo que se exigiría allí; añade una regla por tipología.

**60. Niveles recientes en otros países.** Depende de la 56. TABULA termina hacia 2015 y hay norma posterior en casi todos los países, la mayoría sin contrastar todavía.
- **A (recomendada):** la propuesta de "Épocas recientes": cada elemento toma el menor valor entre el último edificio de TABULA y la norma del periodo. Los dos niveles se distinguen en 11 tipologías y ninguno empeora. Antes de implementarlo habría que contrastar en el texto las normas citadas de memoria.
- **B:** lo mismo, pero solo con las normas comprobadas en el texto (Alemania, Grecia e Italia); las demás tipologías llevan el último edificio de TABULA hasta que se contrasten. No entra ningún valor sin comprobar; los dos niveles son iguales en casi todos los países.
- **C:** los dos niveles llevan el último edificio de TABULA, como proponía la fase 1. Todo sale de una fuente; los edificios de 2020 quedan con calidades de 2010 a 2015.

**61. Italia por zonas.** Solo si la 60 es A o B. TABULA solo publica la zona climática media de Italia, y el decreto de 2015 da valores por zona.
- **A (recomendada):** en los dos niveles recientes, Milán lleva la zona E, Roma la D y Nápoles la C del decreto. Está comprobado en el texto, y Roma y Nápoles dejan de llevar el aislamiento de Milán. Los niveles anteriores siguen siendo los mismos en las tres ciudades.
- **B:** las tres ciudades con la zona E. Una sola tipología italiana, como hasta ahora; Nápoles queda con una fachada de 0,26 donde la norma pide 0,34.

**62. Tipos y rangos de los campos nuevos.** Las tablas de los demás países son ficheros nuevos, y sus campos hay que aprobarlos antes de escribir el código que los lee.
- **A (recomendada):** los de `Envelope_field_ranges.csv`, con los mismos rangos que los campos españoles equivalentes: U de 0,05 a 6 W/m²K (ventanas, de 0,5 a 7), aislante de 0 a 60 cm, espesor de una capa de 1 a 80 cm, conductividad calibrada de 0,01 a 10 W/mK, permeabilidades de 0 a 100 y de 0 a 200 m³/h·m², y los textos `layers_source` (`tabula_layers`, `tabula_type`, `brochure`, `proposed`) e `insulation_position` (`external`, `core`, `internal`, `top`, `between`, `below`, `above`, `none`). Son rangos físicos amplios.
- **B:** indicar los que haya que cambiar.

## Fuentes

Comprobado en el texto original en esta parte:

1. CTE, Documento Básico HE de 2019 (la copia de la fase 1). Anejo G, tabla a: altitud de cada capital de provincia.
2. Documento Básico HE de 2013, BOE de 12 de septiembre de 2013 (la copia de la fase 1). Apéndice B, tabla B.1: zona y altitud de referencia de cada capital.
3. TABULA/EPISCOPE, libro de valores: <https://episcope.eu/fileadmin/tabula/public/calc/tabula-values.xlsx>, con fecha de 6 de septiembre de 2016. Hoja `Tab.Building.Constr`. El libro de cálculo, `tabula-calculator.xlsx`, es el de la fase 1.
4. TABULA/EPISCOPE, folletos de tipología e informes científicos de cada país, enlazados desde <https://episcope.eu/building-typology/country/>. Por ejemplo, el de Austria: <https://episcope.eu/fileadmin/tabula/public/docs/brochure/AT_TABULA_TypologyBrochure_AEA.pdf>.
5. Italia, Decreto interministeriale de 26 de junio de 2015 ("requisiti minimi"), apéndice A, tablas 1 a 4. Copia consultada: <https://www.ediltecnico.it/wp-content/uploads/2023/05/DM_requisiti_minimi_appendiceA.pdf>.
6. Alemania, Gebäudeenergiegesetz (GEG), anexo 1: <https://www.gesetze-im-internet.de/geg/anlage_1.html>.
7. Grecia, TOTEE 20701-1/2017, tablas de U máxima de edificios nuevos y de edificios existentes. Copia consultada: <https://eclass.hmu.gr/modules/document/file.php/TH200/TOTEE_20701-1_2017_TEE_1st_Edition.pdf>.

Fuentes secundarias:

8. Chipre: presentación de ETEK, <https://www.etek.org.cy/uploads/Genikes-Eidiseis/2019/30-12/1ec5015e3f.pdf>, y ficha del Banco Mundial, <https://www.worldbank.org/en/building-green/explorecountries/cyprus>.
9. Bulgaria: hoja de ruta de BUILD UP Skills, <https://build-up.ec.europa.eu/sites/default/files/bus_projects/appendix_1_roadmap_bus_bg_en_0.pdf>.

Las demás normas de la tabla de épocas recientes se citan por su nombre, de memoria, y no se han consultado.
