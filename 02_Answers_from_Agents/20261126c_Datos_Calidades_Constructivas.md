# Datos de las calidades constructivas

Fase 1 del plan de calidades constructivas: solo datos. Este documento presenta, para validarlos, las tablas que usaría la implementación, de dónde sale cada valor y lo que queda por decidir. Sigue las decisiones de `20261126b_Decisiones_Calidades_Constructivas.md`. No se ha cambiado código, configuración ni modelos, y no se ha lanzado ninguna simulación. Los números entre corchetes remiten al apartado "Fuentes".

## Resumen

- Hay 14 tablas en borrador, con el formato de los ficheros de configuración, fuera del repositorio. Se copiarían a cada caso al implementar.
- La zona CTE de los 110 ficheros españoles sale del anejo B del DB-HE de 2019, con la provincia y la altitud real de la estación. Siete ficheros quedan marcados como dudosos, y los tres de Portugal y Andorra se asignan por analogía.
- Los siete niveles tienen ya capas, espesores en centímetros enteros, ventana de catálogo, permeabilidad, ventilación y puentes térmicos, por zona de invierno. Las 36 rehabilitaciones salen de una tabla de exigencias por versión y zona.
- Los 36 países tienen fuente: 19 con tipología propia de TABULA, 15 con la de un país vecino y 2 (Portugal y Andorra) con el catálogo español.
- Los caudales del DB-HS3 de 2006 y de 2017, la tabla 2 de la NBE-CT-79 y las tablas del DB-HE de 2006 se han comprobado en los textos originales.
- Hay un resultado que conviene mirar antes de seguir: con las decisiones tomadas, `NBE79` pierde menos calor que `CTE2006` (apartado "Coeficiente de pérdidas").
- Hay 18 preguntas, de la 37 a la 54.

## Tablas

Están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/phase1/`. Es una carpeta temporal de la sesión: si se valida, las tablas pasan al repositorio en la implementación.

| Fichero | Contenido | Filas |
| --- | --- | --- |
| `Envelope_levels.csv` | Los 7 niveles por zona de invierno: capas, espesor de aislante, U, puentes térmicos, acabado, ventana, permeabilidad y ventilación | 42 |
| `Envelope_layers.csv` | Las capas de cada juego de capas, de fuera a dentro | 55 |
| `Envelope_materials.csv` | Los materiales: conductividad, densidad, calor específico y fuente | 25 |
| `Envelope_windows.csv` | El catálogo de ventanas: marco, vidrio, U y factor solar | 13 |
| `Envelope_general.csv` | Parámetros generales: resistencias superficiales, infiltración, ventilación, acabados y capas de las rehabilitaciones | 26 |
| `Envelope_retrofit_requirements.csv` | Lo que cada versión del CTE exige a un elemento que se rehabilita, por zona | 18 |
| `Envelope_retrofit_results.csv` | Tabla derivada: aislante añadido y U de cada rehabilitación, por nivel de partida, versión y zona | 72 |
| `Envelope_countries.csv` | La fuente de cada país | 36 |
| `Envelope_tabula_levels.csv` | Los niveles de las 20 tipologías de TABULA | 140 |
| `Envelope_tabula_retrofits.csv` | Las dos rehabilitaciones de TABULA de cada tipología y nivel de partida | 160 |
| `Weather_selection_case20.csv`, `Weather_selection_case21.csv` | Borrador de `11_Weather_selection.csv` con la columna `cte_zone` | 151 y 20 |
| `Weather_cte_zone_justification.csv` | Tabla derivada: provincia, estación, altitud y zona de cada fichero | 114 |
| `Envelope_field_ranges.csv` | Tipo y rango de validación propuestos para cada campo | 94 |

Los guiones que las generan están en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/work/`, y los textos descargados en `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/dl/` y `/tmp/claude-0/-home-user/058623e2-6d7e-51c5-808b-4d1465f74ea1/scratchpad/envelope/dl2/`.

## Zona de cada clima español

### Método

- **Tabla.** Se usa la tabla a del anejo B del DB-HE de 2019 [1]. En el PDF es un gráfico: los límites de altitud de cada zona se han reconstruido con la posición de cada etiqueta en la página. Todas las filas cierran, con un error menor que media columna.
- **No es la tabla de 2013.** La tabla B.1 de 2013 [2] difiere al menos en seis provincias: Araba (D1 hasta 600 m, antes 500), Castellón y Tarragona (B3 hasta 100 m, antes 50), Salamanca (D2 hasta 850 m, antes 800), Segovia (D2 hasta 1 050 m, antes 1 000) y Navarra (D2 hasta 350 m, antes 300). Se ha usado la de 2019.
- **Altitud.** Se toma de la lista de estaciones de NOAA [12], por el número de estación del nombre del fichero. Las cabeceras de los ficheros SWEC no sirven: dan 312 m en Burgos (898 reales), 82 m en Soria (1 082), 82 m en Teruel (902), 664 m en Ávila (1 132) o 298 m en Bilbao (42). Las de los ficheros TMYx coinciden con las de NOAA.
- **Formato.** La zona se escribe con la letra de invierno y el número de verano: `C1`, `D3`. La zona α se escribe `alpha3`, porque los ficheros de configuración van en caracteres sencillos.
- **Uso.** Solo la letra de invierno cambia los valores de las tablas. El número de verano no tiene efecto en esta propuesta.

### Zonas propuestas

Los nombres son los de la ciudad de cada fichero. El asterisco marca los dudosos.

| Zona | SWEC | TMYx | ERA5 (caso 21) |
| --- | --- | --- | --- |
| `alpha3` | Las Palmas, Tenerife | Las Palmas, Santa Cruz de Tenerife | Las Palmas |
| `A3` | Málaga, Melilla | Cádiz, Málaga | – |
| `A4` | Almería, Huelva | Almería, Huelva | Almería |
| `B2` | – | Lisboa* | Lisboa* |
| `B3` | Castellón, Ceuta, Murcia, Palma, Tarragona | Palma, Tarragona, Murcia, Castellón, Valencia | Valencia |
| `B4` | Alicante, Córdoba, Sevilla | Córdoba, Sevilla, Alicante | Sevilla |
| `C1` | Bilbao, A Coruña, Pontevedra, Santander | Santander, A Coruña, Pontevedra, Bilbao, Oporto* | Bilbao, A Coruña |
| `C2` | Barcelona | Barcelona | Barcelona |
| `C3` | Ourense*, Valencia* | Granada, Ourense* | – |
| `C4` | Badajoz, Cáceres, Granada*, Jaén | Jaén, Badajoz, Cáceres | – |
| `D1` | Lugo, Oviedo, Palencia*, Pamplona, San Sebastián, Vitoria | Oviedo, Palencia, Lugo, Pamplona, San Sebastián, Vitoria | – |
| `D2` | Cuenca, Girona, Huesca, Logroño, Salamanca, Segovia, Teruel, Valladolid, Zamora | Huesca, Teruel, Salamanca, Segovia, Valladolid, Zamora, Cuenca, Girona, Logroño | – |
| `D3` | Albacete, Guadalajara, Lleida, Madrid, Toledo*, Zaragoza | Zaragoza, Albacete, Ciudad Real, Guadalajara, Toledo*, Lleida, Madrid | Madrid, Zaragoza |
| `E1` | Ávila, Burgos, León, Soria | Ávila, Burgos, León, Soria, Andorra la Vella* | Burgos |

La tabla completa, con la provincia, la estación y las dos altitudes de cada fichero, está en `Weather_cte_zone_justification.csv`.

### Ficheros dudosos

| Fichero | Zona propuesta | Motivo | Alternativa |
| --- | --- | --- | --- |
| `ESP_Valencia.082840_SWEC` | `C3` | La estación es el aeropuerto de Manises, a 69 m; el límite de B3 está en 50 m | `B3`, la de la ciudad |
| `ESP_Granada.084190_SWEC` | `C4` | La estación es el aeropuerto, a 567 m; el límite está en 600 m | `C3`, la de la ciudad |
| `ESP_Toledo.082720_SWEC` y `ESP_CM_Toledo.082720_TMYx.2009-2023` | `D3` | La estación está a 516 m, 16 m por encima del límite de 500 m | `C4` |
| `ESP_Orense.080480_SWEC` y `ESP_GA_Orense.080480_TMYx.2009-2023` | `C3` | La estación está a 147 m, 3 m por debajo del límite de 150 m | `C2` |
| `ESP_Palencia.080720_SWEC` | `D1` | El número de estación lo usa desde 2017 otra estación a 860 m, que sería `E1`; las coordenadas del fichero son las de la ciudad, a 750 m | `E1` |

Los ficheros SWEC son años sintéticos de las capitales de provincia. Por eso, en Valencia y en Granada, la altitud de la estación da una zona distinta de la que tiene la ciudad.

Otros dos ficheros SWEC llevan en la cabecera las coordenadas de otro sitio (San Javier en el de Murcia, Tortosa en el de Tarragona). La zona es la misma en los dos casos.

### Portugal y Andorra

No tienen tipología de TABULA ni provincia en el anejo B, y su único vecino con datos es España, así que toman el catálogo español y necesitan una zona. Las severidades climáticas calculadas con los ficheros TMYx no sirven para asignarla: dan una letra más cálida que la oficial en casi todas las ciudades españolas (Sevilla sale A4 y Lleida C4). Se propone por analogía con los grados-día en base 15 de las ciudades españolas:

| Fichero | HDD / CDD | Parecido a | Zona |
| --- | --- | --- | --- |
| Lisboa (TMYx y ERA5) | 340 / 1 151 | Invierno entre Huelva (340, A4) y Alicante (353, B4); verano más suave que los dos | `B2` |
| Oporto | 522 / 667 | A Coruña (550 / 537, C1) | `C1` |
| Andorra la Vella | 3 287 / 85 | Más frío que Burgos (1 828); provincia de Lleida por encima de 600 m | `E1` |

## Niveles de obra nueva

### Capas

Cada nivel tiene un juego de capas por elemento. Los cuatro niveles anteriores al CTE usan materiales del Catálogo de Elementos Constructivos (CEC) [7] y siguen las soluciones de las fichas de bloque de TABULA para España [11]. Los tres del CTE usan las capas del modelo actual, y solo cambian el espesor del aislante y el acabado.

| Nivel | Fachada, de fuera a dentro | U capas | Techo de la última planta, del desván a la vivienda | U capas |
| --- | --- | --- | --- | --- |
| `PRE1940` | Enfoscado 2 cm, ladrillo macizo de un pie 24 cm, yeso 2 cm | 2,56 | Bóveda de ladrillo entre viguetas 12 cm, yeso 2 cm | 2,78 |
| `1940_1959` | Enfoscado 2 cm, ladrillo perforado de medio pie 12 cm, yeso 2 cm | 2,28 | Forjado de bovedilla cerámica 25 cm, yeso 2 cm | 1,94 |
| `1960_1979` | Enfoscado 2 cm, ladrillo hueco de medio pie 12 cm, cámara 3 cm, tabique 4 cm, yeso 2 cm | 1,39 | Como `1940_1959` | 1,94 |
| `NBE79` | Revoco 1 cm, EPS 4 cm, ladrillo perforado 12 cm, cámara 2 cm, tabicón 7 cm, yeso 2 cm | 0,56 | Capa de hormigón 5 cm, aislante 4 cm, forjado cerámico 25 cm, yeso 2 cm | 0,60 |
| `CTE2006`, `CTE2013` | Revoco 1 cm, EPS según la zona, y las capas del modelo: ladrillo 24 cm, cámara 5 cm, placa de yeso 1,5 cm | por zona | Las del modelo: capa de hormigón 5 cm, aislante según la zona, losa 20 cm, yeso 1,5 cm | por zona |
| `CTE2019` | Las del modelo: aislante según la zona tras el aplacado ventilado, ladrillo 24 cm, cámara 5 cm, placa de yeso 1,5 cm | por zona | Como `CTE2006` | por zona |

| Nivel | Suelo sobre el garaje, de abajo a arriba | U capas | Forjado entre el local y las viviendas | U capas |
| --- | --- | --- | --- | --- |
| `PRE1940` | Yeso 2 cm, bóveda de ladrillo 12 cm, mortero 2 cm, baldosa 2 cm | 1,87 | El mismo | 1,87 |
| `1940_1959`, `1960_1979` | Yeso 2 cm, forjado cerámico 25 cm, mortero 2 cm, baldosa 2 cm | 1,45 | El mismo | 1,45 |
| `NBE79` | Aislante 2 cm, forjado cerámico 25 cm, mortero 2 cm, baldosa 2 cm | 0,81 | El de `1960_1979`, sin aislar | 1,45 |
| `CTE2006` | Las del modelo, con aislante según la zona | por zona | Las del modelo, sin aislante | 1,04 |
| `CTE2013`, `CTE2019` | Las del modelo, con aislante según la zona | por zona | Las del modelo, con aislante según la zona | por zona |

Notas:

- **U de las capas.** Es la del elemento sin puentes térmicos, con las resistencias superficiales del DA DB-HE/1 [8]: 0,17 m²K/W en fachadas, 0,26 detrás de una cámara muy ventilada, 0,20 en el techo bajo el desván y 0,34 en los suelos sobre espacios no calefactados. El documento del modelo calcula todas sus U con 0,17, así que sus cifras no coinciden del todo con estas.
- **Niveles sin zona.** Su U es la de sus capas redondeadas. Quedan cerca de las fichas de TABULA: fachada 2,56 / 2,27 / 1,33 / 0,58 y cubierta 0,60 en `NBE79`.
- **Bóveda de ladrillo.** El CEC no tiene el forjado de viguetas metálicas y revoltón de `PRE1940`. Se asimila a una fábrica de ladrillo macizo de medio pie. Es una aproximación.
- **`NBE79` con el aislante por fuera.** La ficha de TABULA lo lleva en la cámara. Aquí va por el exterior, por la decisión "Aislamiento por fuera".
- **Suelo de `NBE79`.** Sigue la propuesta aprobada (U máxima de 1,0, que pide 2 cm). La ficha de TABULA de esa época no aísla el suelo (2,20).
- **Forjado del local.** En los niveles antiguos lleva baldosa también en las viviendas de la primera planta. Los forjados entre viviendas y los tabiques no cambian en ningún nivel (pregunta 49).

### Materiales

| Material | λ [W/mK] | ρ [kg/m³] | cp [J/kgK] | Fuente |
| --- | --- | --- | --- | --- |
| Revoco y mortero de cemento | 1,30 | 1 900 | 1 000 | CEC 3.5 |
| Fábrica de ladrillo macizo de un pie | 1,41 | 2 140 | 1 000 | CEC 3.17.1: R = 0,17 con 24 cm |
| Fábrica de ladrillo perforado de medio pie | 0,55 | 1 020 | 1 000 | CEC 3.17.1: R = 0,21 con 11,5 cm |
| Fábrica de ladrillo hueco de medio pie | 0,50 | 920 | 1 000 | CEC 3.17.1: R = 0,23 con 11,5 cm |
| Tabicón de ladrillo hueco doble, 7 cm | 0,44 | 930 | 1 000 | CEC 3.17.1: R = 0,16 |
| Tabique de ladrillo hueco sencillo, 4 cm | 0,44 | 1 000 | 1 000 | CEC 3.17.1: R = 0,09 |
| Cámara de aire vertical sin ventilar | R = 0,17 m²K/W | – | – | DA DB-HE/1, tabla 2 |
| Enlucido de yeso | 0,57 | 1 150 | 1 000 | CEC 3.7 |
| EPS del aislamiento exterior | 0,039 | 20 | 1 450 | CEC 3.8.1, valor recomendado; la densidad es una hipótesis |
| Bóveda de ladrillo entre viguetas | 0,96 | 2 170 | 1 000 | CEC 3.17.1, ladrillo macizo de medio pie; aproximación |
| Forjado de bovedilla cerámica, 25 cm | 0,89 | 1 220 | 1 000 | CEC 3.18.1: R = 0,28 |
| Baldosa cerámica | 1,00 | 2 000 | 800 | CEC 3.14 |
| Materiales del modelo (13) | los del modelo | | | Modelo actual |

El CEC da las fábricas y los forjados como una resistencia para un espesor. La conductividad de la tabla es ese espesor dividido por esa resistencia. Los espesores de medio pie (11,5 cm) se redondean a 12 cm.

Los aislantes del modelo (0,036 W/mK en la fachada y el techo, 0,035 en los suelos) se mantienen. Están dentro del intervalo del CEC para la lana mineral (0,031 a 0,050), que no da un valor único.

### Valores por zona

Espesor del aislante y U de las capas en los tres niveles del CTE. El espesor es el menor número entero de centímetros con el que la U no supera la exigida.

| Nivel | Elemento | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CTE2006` | Fachada | 2 cm / 0,91 | 2 cm / 0,91 | 3 cm / 0,74 | 4 cm / 0,62 | 4 cm / 0,62 | 5 cm / 0,53 |
| `CTE2013` | Fachada | 2 cm / 0,91 | 6 cm / 0,47 | 8 cm / 0,38 | 12 cm / 0,27 | 13 cm / 0,25 | 14 cm / 0,24 |
| `CTE2019` | Fachada | 5 cm / 0,49 | 5 cm / 0,49 | 8 cm / 0,35 | 10 cm / 0,29 | 11 cm / 0,27 | 14 cm / 0,22 |
| `CTE2006` | Techo | 6 cm / 0,48 | 6 cm / 0,48 | 7 cm / 0,42 | 8 cm / 0,38 | 8 cm / 0,38 | 9 cm / 0,34 |
| `CTE2013` | Techo | 6 cm / 0,48 | 7 cm / 0,42 | 10 cm / 0,31 | 15 cm / 0,22 | 15 cm / 0,22 | 18 cm / 0,18 |
| `CTE2019` | Techo | 6 cm / 0,48 | 7 cm / 0,42 | 10 cm / 0,31 | 15 cm / 0,22 | 15 cm / 0,22 | 18 cm / 0,18 |
| `CTE2006` | Suelo sobre el garaje | 4 cm / 0,47 | 4 cm / 0,47 | 4 cm / 0,47 | 4 cm / 0,47 | 4 cm / 0,47 | 4 cm / 0,47 |
| `CTE2013` | Suelo sobre el garaje | 4 cm / 0,47 | 4 cm / 0,47 | 5 cm / 0,42 | 7 cm / 0,34 | 7 cm / 0,34 | 8 cm / 0,31 |
| `CTE2019` | Suelo sobre el garaje | 1 cm / 0,80 | 1 cm / 0,80 | 2 cm / 0,65 | 4 cm / 0,47 | 4 cm / 0,47 | 4 cm / 0,47 |
| `CTE2013`, `CTE2019` | Forjado del local | 0 cm / 1,04 | 0 cm / 1,04 | 0 cm / 1,04 | 1 cm / 0,80 | 1 cm / 0,80 | 2 cm / 0,65 |

Las U exigidas son las de la propuesta, comprobadas en los textos: tablas 2.2 del DB-HE de 2006 [3], tabla E.1 del de 2013 [2] y anejo E del de 2019 [1]. El forjado del local sigue el límite de las particiones entre unidades de distinto uso (tabla 2.4 de 2013 y tabla 3.2 de 2019).

El redondeo hacia arriba produce saltos. En `CTE2019`, zona α, 4 cm darían 0,561 frente a 0,56, y se ponen 5 cm.

### Ventanas

La decisión 29.1A pide una ventana de catálogo. El catálogo propuesto tiene 13 ventanas: las 11 primeras salen de las tablas de huecos del CEC, con un 20 % de marco.

| Ventana | Marco y vidrio | U [W/m²K] | Factor solar | Fuente |
| --- | --- | --- | --- | --- |
| `wood_single` | Madera, vidrio sencillo | 5,0 | 0,69 | CEC 4.3.1.1.4 |
| `metal_single` | Metálico sin rotura de puente térmico, vidrio sencillo | 5,7 | 0,72 | CEC 4.3.1.1.1 |
| `metal_double_6` | Metálico sin rotura, doble 4-6-4 | 3,8 | 0,64 | CEC 4.3.1.1.1 |
| `metal_tb4_double_6` | Metálico con rotura de 4 a 12 mm, doble 4-6-4 | 3,4 | 0,63 | CEC 4.3.1.1.2 |
| `metal_tb4_double_12` | Metálico con rotura de 4 a 12 mm, doble 4-12-4 | 3,1 | 0,63 | CEC 4.3.1.1.2 |
| `metal_tb12_double_12` | Metálico con rotura de más de 12 mm, doble 4-12-4 | 2,9 | 0,63 | CEC 4.3.1.1.3 |
| `pvc2_double_12` | PVC de dos cámaras, doble 4-12-4 | 2,7 | 0,62 | CEC 4.3.1.1.5 |
| `metal_tb12_lowe_12` | Metálico con rotura de más de 12 mm, doble bajo emisivo 4-12-4 | 2,3 | 0,52 | CEC 4.3.1.1.3 |
| `pvc2_lowe_12` | PVC de dos cámaras, doble bajo emisivo 4-12-4 | 2,1 | 0,52 | CEC 4.3.1.1.5 |
| `pvc3_lowe_12` | PVC de tres cámaras, doble bajo emisivo 4-12-4 | 2,0 | 0,52 | CEC 4.3.1.1.6 |
| `pvc3_lowe_15` | PVC de tres cámaras, doble bajo emisivo 4-15-4 | 1,8 | 0,52 | CEC 4.3.1.1.6 |
| `pvc3_lowe03_15` | PVC de tres cámaras, doble con emisividad hasta 0,03 | 1,6 | 0,52 | Calculada con el vidrio y el marco del CEC; no está tabulada |
| `pvc5_lowe03_argon` | PVC de cinco cámaras, doble con emisividad hasta 0,03 y argón | 1,4 | 0,51 | No está en el CEC, que es de 2010; valor típico de fabricante, sin verificar |

- **Factor solar.** Es el del hueco completo, con el marco: 0,8 por el factor solar del vidrio, más la parte del marco. Reproduce los valores del CEC. Sustituye a los de la propuesta (0,82, 0,75, 0,70 y 0,60), que eran del vidrio solo. El modelo describe la ventana sin marco, así que le corresponde el del hueco.
- **Regla.** Cada nivel y zona lleva la ventana de doble vidrio con la U más alta que no supera la exigida. Los niveles antiguos llevan la de su época.

| Nivel | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- |
| `PRE1940`, `1940_1959` | 5,0 | 5,0 | 5,0 | 5,0 | 5,0 | 5,0 |
| `1960_1979` | 5,7 | 5,7 | 5,7 | 5,7 | 5,7 | 5,7 |
| `NBE79` | 3,4 | 3,4 | 3,4 | 3,4 | 3,4 | 3,4 |
| `CTE2006` | 3,8 | 3,8 | 3,8 | 3,4 | 2,9 | 2,7 |
| `CTE2013` | 3,8 | 2,7 | 2,0 | 1,8 | 1,6 | 1,6 |
| `CTE2019` | 2,7 | 2,7 | 2,0 | 2,0 | 1,6 | 1,4 |

- En `CTE2006` la U exigida es la media de las cuatro fachadas de la tabla 2.2, con un 21–30 % de huecos (5,2 / 5,2 / 4,4 / 3,45 / 2,95 / 2,93). En la zona E, la tabla 2.1 limita además el marco a 3,1, lo que descarta el metálico.
- La propuesta ponía un tope de 3,3 en `CTE2006`. Con ventanas de catálogo, las zonas α, A y B llevan 3,8 (marco metálico sin rotura y doble vidrio), que cumple.
- En `CTE2013` la U exigida es el centro del intervalo de captación media de la tabla E.2.

### Infiltración

El anejo H del DB-HE [1] da n50 = 0,629 · (Co · Ao + Ch · Ah) / V, con Co la permeabilidad de la parte opaca (29 m³/h·m² en un edificio existente y 16 en uno nuevo) y Ch la de las ventanas a 100 Pa. La fórmula y los valores se han comprobado en el texto, y los de las clases de ventana en [4].

| Nivel o caso | Co | Ch | n50 [h⁻¹] | Infiltración por zona de vivienda | En el modelo [ren/h] |
| --- | --- | --- | --- | --- | --- |
| `PRE1940`, `1940_1959`, `1960_1979` | 29 | 100 | 6,9 | 41 m³/h | 0,31 |
| `NBE79`; `CTE2006` y `CTE2013` en α, A y B | 29 | 50 | 5,0 | 30 m³/h | 0,22 |
| `CTE2006` y `CTE2013` en C, D y E | 29 | 27 | 4,2 | 25 m³/h | 0,19 |
| Ventanas nuevas de clase 3 en un edificio existente | 29 | 9 | 3,5 | 21 m³/h | 0,16 |
| `CTE2019` en α, A y B | 16 | 27 | 2,8 | 17 m³/h | 0,12 |
| `CTE2019` en C, D y E | 16 | 9 | 2,1 | 13 m³/h | 0,09 |

- **El caudal no depende del volumen.** El caudal a 50 Pa sale solo de las superficies. Las tablas guardan Co y Ch, y el código calcularía el caudal de cada zona con sus superficies. Así vale también para el local comercial.
- **Dos volúmenes.** El n50 se refiere al volumen interior, con 2,4 m de altura libre. El modelo calcula el volumen de cada zona con los 2,7 m de planta a planta, así que sus renovaciones por hora son menores. La propuesta daba la columna de 2,4 m (0,34 a 0,10) como si fuera la del modelo.
- **Hipótesis.** El valor de 100 m³/h·m² para una ventana sin clasificar y la división por 20 para pasar de 50 Pa a condiciones normales no salen de ninguna norma.

### Ventilación

Los caudales del DB-HS3 se han comprobado en los dos textos [6].

- **DB-HS3 de 2006, tabla 2.1:** 5 l/s por ocupante en dormitorios, 3 l/s por ocupante en salas de estar y comedores, 15 l/s por baño o aseo y 2 l/s por m² útil de cocina. La propuesta lo citaba de memoria; es correcto.
- **DB-HS3 de 2017, tabla 2.1:** en una vivienda de 3 o más dormitorios, 8 l/s en el dormitorio principal, 4 en cada uno de los demás y 10 en la sala; en los locales húmedos, 33 l/s en total y 8 por local.

Para aplicarlos hace falta el programa de la vivienda, que el modelo no tiene (son dos zonas de 50 m²). Se propone una vivienda de 3 dormitorios, 2 baños y una cocina de 9 m²:

| Nivel | Tipo | Caudal por vivienda | Por superficie | En el modelo [ren/h] |
| --- | --- | --- | --- | --- |
| `PRE1940` a `NBE79` | Natural, aireación por las ventanas | 19 l/s | 0,19 l/s·m² | 0,26 |
| `CTE2006`, `CTE2013` | Mecánica de caudal constante | 48 l/s | 0,48 l/s·m² | 0,64 |
| `CTE2019` | La del modelo, según la ocupación | 44 l/s con ocupación completa | – | 0,59 como máximo |

- **Mecánica.** Con el HS3 de 2006 la admisión pide 32 l/s (4 ocupantes) y la extracción 48 l/s (dos baños y la cocina). Manda la extracción. El HS3 de 2017 pediría 33 l/s; el modelo actual da 44 l/s con la vivienda ocupada, algo más.
- **Natural.** La decisión 31A fija 0,63 ren/h en total. Se propone que ese total sea el del edificio con ventanas sin clasificar, y que la aireación que resulta (0,63 ren/h del volumen interior menos la infiltración de 41 m³/h, es decir 34 m³/h por zona) se mantenga igual en todas las variantes con ventilación natural. Así, al cambiar las ventanas, el aire total baja: 0,56 ren/h del modelo sin clasificar, 0,48 en `NBE79` y 0,41 con ventanas de clase 3 (pregunta 45).
- `CTE2013` usa los caudales de 2006 porque el HS3 no cambió hasta 2017.

### Puentes térmicos

Con las medidas de una zona de vivienda del modelo: 21,0 m² de fachada opaca, 10,4 m de frente de forjado, 5,4 m de pilares y una ventana de 4,3 × 1,6 m. El modelo mide las fachadas de planta a planta y hasta la esquina, así que corresponden las transmitancias lineales en dimensiones exteriores.

| Caso | Frente de forjado | Pilares | Jambas | Dintel o caja de persiana | Alféizar | Suma | Aumento de U |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Aislamiento exterior, sin continuidad con la carpintería | 0,01 | 0,01 | 0,43 | 0,70 | 0,16 | 5,3 W/K | 0,25 |
| Aislamiento exterior, con continuidad hasta la carpintería | 0,00 | 0,00 | 0,02 | 0,09 | 0,08 | 0,8 W/K | 0,04 |
| `PRE1940`, estimación propia | – | – | 0,2 | 0,2 | 0,2 | 2,4 W/K | 0,11 |
| `1940_1959`, estimación propia | 0,15 | 0,15 | 0,2 | 0,28 | 0,2 | 5,1 W/K | 0,24 |
| `1960_1979`, estimación propia | 0,45 | 0,44 | 0,3 | 0,55 | 0,2 | 11,3 W/K | 0,54 |

- **Aislamiento exterior.** Las dos primeras filas salen del atlas del DA DB-HE/3 [9]: con el aislante por fuera, el frente de forjado y los pilares casi desaparecen, y queda el contorno de la ventana. El edificio de referencia [4] da 0,40 W/mK para todo el contorno, que son 0,23 W/m²K. Confirma el orden de 0,2 de la decisión.
- **Muros sin aislar.** El atlas no llega a muros de más de 0,73 W/m²K. Las tres últimas filas son estimaciones propias, sin fuente: la diferencia de U entre el puente y el muro por la altura del puente.

Valores escritos en el borrador, que siguen la decisión "Aislamiento por fuera":

| Nivel | Aumento de U [W/m²K] | Justificación |
| --- | --- | --- |
| `PRE1940` | 0,20 | Extremo bajo del intervalo decidido; muro de carga sin frentes de forjado de hormigón. La estimación da 0,11 |
| `1940_1959` | 0,25 | Centro del intervalo. La estimación da 0,24 |
| `1960_1979` | 0,30 | Extremo alto. La estimación da 0,54: en una fachada de dos hojas, el frente de forjado pierde mucho más que el muro |
| `NBE79`, `CTE2006`, `CTE2013` y rehabilitaciones con fachada | 0,25 | Atlas, sin continuidad con la carpintería |
| `CTE2019` | 0,25 | El de los demás niveles aislados, por la decisión. El atlas da 0,04 si el aislante llega a la carpintería (pregunta 42) |

Una rehabilitación que solo cambia ventanas conserva el valor de su nivel de partida.

### Acabado exterior

La decisión 30.1A deja la fachada ventilada solo en `CTE2019`. En las demás no valen el coeficiente de convección fijo ni la absorción solar de 0,2. Se propone:

| Acabado | Niveles | Absorción solar | Rugosidad | Convección exterior |
| --- | --- | --- | --- | --- |
| `render_old`, enfoscado pintado | `PRE1940`, `1940_1959`, `1960_1979` | 0,6 | `Rough` | El algoritmo de EnergyPlus, con el viento |
| `etics_render`, revoco de un SATE | `NBE79`, `CTE2006`, `CTE2013` y rehabilitaciones con fachada | 0,4 | `MediumRough` | El algoritmo de EnergyPlus, con el viento |
| `ventilated`, aplacado ventilado | `CTE2019` | 0,2 | – | 7,7 W/m²K fijos, como el modelo |

Las absorciones son valores típicos de un color medio y de uno claro (la tabla de colores de [4] da 0,55 al beige medio y de 0,35 a 0,40 al beige y al gris claros). Son una propuesta sin norma detrás.

### Coeficiente de pérdidas

Suma de fachada con puentes térmicos, ventana, infiltración y ventilación de una zona de vivienda de una planta intermedia, con los valores del borrador. El modelo actual da 58 W/K.

| Nivel | Zona A | Zona C | Zona E | Reparto en zona C: fachada / ventana / infiltración / ventilación |
| --- | --- | --- | --- | --- |
| `PRE1940` | 118 | 118 | 118 | 58 / 35 / 14 / 12 |
| `1940_1959` | 114 | 114 | 114 | 53 / 35 / 14 / 12 |
| `1960_1979` | 101 | 101 | 101 | 35 / 40 / 14 / 12 |
| `NBE79` | 62 | 62 | 62 | 17 / 24 / 10 / 12 |
| `CTE2006` | 90 | 79 | 73 | 18 / 24 / 8 / 29 |
| `CTE2013` | 73 | 61 | 59 | 11 / 13 / 8 / 29 |
| `CTE2019` | 65 | 54 | 49 | 11 / 14 / 4 / 25 |

`NBE79` queda por debajo de `CTE2006` en todas las zonas, y parecido a `CTE2013`. Son dos efectos de las decisiones tomadas:

- **El aislante por fuera.** `NBE79` lleva sus 4 cm por el exterior, con puentes térmicos de 0,25 W/m²K. Con el aislante en la cámara, como se construyó, serían del orden de 0,8.
- **La ventilación.** La natural mueve 0,26 ren/h y la mecánica de 2006, 0,64.

El resultado es que la calefacción no bajaría de forma ordenada de un nivel al siguiente. La propuesta ya avisaba de que `NBE79` y `CTE2006` podían quedar cerca. Depende de las preguntas 45 y 46.

## Rehabilitaciones

### Exigencias

Lo que cada versión pide al elemento que se rehabilita, y la ventana que se pone.

| Versión | Elemento | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CTE 2006 [3] | Fachada | 0,94 | 0,94 | 0,82 | 0,73 | 0,66 | 0,57 |
| | Techo | 0,50 | 0,50 | 0,45 | 0,41 | 0,38 | 0,35 |
| | Ventana, U máxima y U instalada | 5,2 → 3,8 | 5,2 → 3,8 | 4,4 → 3,8 | 3,45 → 3,4 | 2,95 → 2,9 | 2,93 → 2,7 |
| CTE 2013 [2] | Fachada | 0,94 | 0,94 | 0,82 | 0,73 | 0,60 | 0,55 |
| | Techo | 0,50 | 0,50 | 0,45 | 0,41 | 0,38 | 0,35 |
| | Ventana | 5,2 → 3,8 | 5,2 → 3,8 | 4,2 → 3,8 | 3,1 → 3,1 | 2,7 → 2,7 | 2,5 → 2,3 |
| CTE 2019 [1] | Fachada | 0,80 | 0,70 | 0,56 | 0,49 | 0,41 | 0,37 |
| | Techo | 0,55 | 0,50 | 0,44 | 0,40 | 0,35 | 0,33 |
| | Ventana | 3,2 → 3,1 | 2,7 → 2,7 | 2,3 → 2,3 | 2,1 → 2,1 | 1,8 → 1,8 | 1,8 → 1,8 |

- **CTE 2006.** Solo obligaba a las reformas de más del 25 % de los cerramientos en edificios de más de 1 000 m² útiles, con los valores de obra nueva. Se ha comprobado en el apartado 1.1 de la sección HE1 [3]. Las ventanas son el 17 % de la envolvente de este edificio, así que el paquete `W` no tenía exigencia en 2006: se le pone la ventana de obra nueva de 2006.
- **CTE 2013.** La tabla 2.3 vale para elementos sueltos. Si se renueva más del 25 % de la envolvente, la demanda no puede superar la del edificio de referencia, que tiene los valores de 2006 (apartado 2.2.2.1 [2]). Ventanas y fachada juntas son el 69 %. Se toma el más exigente de los dos, y por eso las rehabilitaciones de 2013 casi coinciden con las de 2006: solo cambian la fachada en D y E y las ventanas de C, D y E (pregunta 53).
- **CTE 2019.** Tabla 3.1.1.a. Si se renueva más del 25 %, además el K global tiene un límite de reforma, que se comprobaría en la validación.
- **Permeabilidad de las ventanas nuevas:** 50 m³/h·m² en α, A y B y 27 en C, D y E con las versiones de 2006 y 2013; 27 y 9 con la de 2019. La parte opaca queda en 29, de edificio existente.

### Aislante añadido

Centímetros de EPS que se añaden por fuera de la fachada y de aislante sobre el techo de la última planta (fachada / techo). La capa nueva se pone sobre la construcción existente, que se conserva entera.

| Nivel de partida | Versión | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `PRE1940` | CTE2006 | 3 / 6 | 3 / 6 | 4 / 7 | 4 / 8 | 5 / 9 | 6 / 9 |
| `PRE1940` | CTE2013 | 3 / 6 | 3 / 6 | 4 / 7 | 4 / 8 | 5 / 9 | 6 / 9 |
| `PRE1940` | CTE2019 | 4 / 6 | 5 / 6 | 6 / 7 | 7 / 8 | 8 / 9 | 9 / 10 |
| `1940_1959` | CTE2006 | 3 / 6 | 3 / 6 | 4 / 7 | 4 / 7 | 5 / 8 | 6 / 9 |
| `1940_1959` | CTE2013 | 3 / 6 | 3 / 6 | 4 / 7 | 4 / 7 | 5 / 8 | 6 / 9 |
| `1940_1959` | CTE2019 | 4 / 5 | 4 / 6 | 6 / 7 | 7 / 8 | 8 / 9 | 9 / 10 |
| `1960_1979` | CTE2006 | 2 / 6 | 2 / 6 | 2 / 7 | 3 / 7 | 4 / 8 | 4 / 9 |
| `1960_1979` | CTE2013 | 2 / 6 | 2 / 6 | 2 / 7 | 3 / 7 | 4 / 8 | 5 / 9 |
| `1960_1979` | CTE2019 | 3 / 5 | 3 / 6 | 5 / 7 | 6 / 8 | 7 / 9 | 8 / 10 |
| `NBE79` | CTE2006 | 0 / 2 | 0 / 2 | 0 / 3 | 0 / 3 | 0 / 4 | 0 / 5 |
| `NBE79` | CTE2013 | 0 / 2 | 0 / 2 | 0 / 3 | 0 / 3 | 0 / 4 | 1 / 5 |
| `NBE79` | CTE2019 | 0 / 1 | 0 / 2 | 1 / 3 | 1 / 4 | 3 / 5 | 4 / 5 |

- **`NBE79` ya cumple.** Su fachada (0,56) cumple la exigencia en 13 de las 18 combinaciones de versión y zona. En ellas, `NBE79+W+F` es igual que `NBE79+W` (pregunta 48).
- **Espesores pequeños.** En las zonas templadas salen 2 o 3 cm, que no se ponen en una obra real. Son los que pide la norma.
- La tabla completa, con la U y el n50 de cada caso, está en `Envelope_retrofit_results.csv`.

## Otros países

### Fuente de cada país

La hoja `Calc.Set.Building` del libro `tabula-calculator.xlsx` [10] tiene los edificios de 20 países, con las U de cada elemento, el factor solar, la infiltración y dos variantes de rehabilitación. De los 36 países de los climas, 19 están entre ellos.

| País | Fuente | Motivo |
| --- | --- | --- |
| AUT, BEL, BGR, CYP, CZE, DNK, FRA, DEU, HUN, IRL, NLD, NOR, POL, SRB, SVN, SWE | La suya | Tipología nacional de TABULA |
| GRC | `GRC_B` | TABULA de Grecia, zona climática B, la de Atenas |
| ITA | `ITA` | TABULA de Italia, zona climática media, la única publicada |
| GBR | `GBR` | TABULA del Reino Unido, que solo cubre Inglaterra |
| ALB | `GRC_C` | Grecia, zona C (norte): país vecino y de invierno parecido al de Tirana |
| BIH, MNE, MKD | `SRB` | Serbia: mismas normas de construcción hasta 1991 |
| HRV | `SVN` | Eslovenia: vecino, mismas normas hasta 1991 |
| SVK | `CZE` | Chequia: vecino, mismas normas hasta 1992 |
| EST, LVA, LTU | `POL` | Polonia: la tipología más próxima con vivienda de grandes paneles de la misma época |
| FIN | `SWE` | Suecia: vecino, clima y normas parecidos |
| ISL | `NOR` | Noruega: la tipología nórdica más próxima |
| LUX | `DEU` | Alemania: vecino, clima y normas parecidos |
| CHE | `AUT` | Austria: vecino, clima alpino |
| ROU | `BGR` | Bulgaria: vecino, clima y vivienda parecidos |
| MLT | `CYP` | Chipre: isla mediterránea de clima parecido |
| PRT, AND | `ESP` | Catálogo español, con la zona por analogía |

Las asignaciones de los 17 países sin tipología son de criterio, no salen de ninguna fuente (pregunta 38).

### Niveles

Para cada nivel se toma el edificio cuyo periodo contiene el año central de la época: 1920, 1950, 1970, 1993, 2010, 2017 y 2025. Si ninguno lo contiene, el más próximo. Se prefiere el bloque (AB) y, si la tipología no tiene uno de ese periodo, la casa plurifamiliar (MFH). Chipre, Grecia y Suecia solo tienen MFH. Los valores son los del estado original (variante 1), ponderados con las superficies del edificio.

U de fachada / U de cubierta / U de ventana / infiltración [ren/h]:

| Tipología | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` | `CTE2006` | `CTE2013` | `CTE2019` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `AUT` | 1,90 / 0,80 / 2,20 / 0,20 | 1,40 / 1,13 / 2,30 / 0,20 | 1,10 / 0,90 / 2,60 / 0,20 | 0,35 / 0,19 / 1,40 / 0,20 | 0,26 / 0,16 / 1,40 / 0,20 | 0,35 / 0,20 / 1,40 / 0,10 | 0,35 / 0,20 / 1,40 / 0,10 |
| `BEL` | 2,20 / 3,50 / 5,00 / 0,40 | 1,70 / 3,50 / 5,00 / 0,40 | 1,70 / 3,50 / 5,00 / 0,40 | 0,60 / 0,45 / 3,50 / 0,20 | 0,40 / 0,30 / 2,00 / 0,20 | 0,23 / 0,21 / 1,70 / 0,20 | 0,23 / 0,21 / 1,70 / 0,20 |
| `BGR` | 1,45 / 1,24 / 5,88 / 0,20 | 1,39 / 1,29 / 2,32 / 0,20 | 0,93 / 0,59 / 2,60 / 0,20 | 0,93 / 0,59 / 2,60 / 0,20 | 0,34 / 0,18 / 1,00 / 0,20 | 0,34 / 0,18 / 1,00 / 0,20 | 0,34 / 0,18 / 1,00 / 0,20 |
| `CYP` | 1,39 / 3,42 / 6,10 / 0,40 | 1,39 / 3,42 / 6,10 / 0,40 | 1,39 / 3,42 / 6,10 / 0,40 | 1,39 / 3,42 / 6,10 / 0,40 | 0,82 / 0,77 / 3,20 / 0,20 | 0,65 / 0,60 / 3,20 / 0,10 | 0,65 / 0,60 / 3,20 / 0,10 |
| `CZE` | 1,56 / 1,20 / 2,70 / 0,40 | 1,43 / 0,94 / 2,80 / 0,40 | 1,08 / 0,58 / 2,80 / 0,40 | 0,87 / 0,35 / 2,80 / 0,40 | 0,33 / 0,32 / 1,40 / 0,40 | 0,25 / 0,20 / 1,20 / 0,40 | 0,25 / 0,20 / 1,20 / 0,40 |
| `DEU` | 1,40 / 0,65 / 3,00 / 0,20 | 1,20 / 1,08 / 3,00 / 0,20 | 1,10 / 0,51 / 3,00 / 0,20 | 0,60 / 0,36 / 3,00 / 0,20 | 0,28 / 0,20 / 1,30 / 0,20 | 0,29 / 0,25 / 1,10 / 0,20 | 0,29 / 0,25 / 1,10 / 0,20 |
| `DNK` | 0,62 / 0,38 / 2,70 / 0,40 | 1,20 / 1,90 / 2,80 / 0,40 | 0,51 / 0,33 / 2,70 / 0,20 | 0,34 / 0,19 / 2,70 / 0,10 | 0,24 / 0,19 / 1,60 / 0,10 | 0,18 / 0,10 / 1,05 / 0,10 | 0,18 / 0,10 / 1,05 / 0,10 |
| `FRA` | 2,50 / 3,20 / 2,80 / 0,40 | 3,00 / 2,72 / 2,60 / 0,10 | 0,78 / 3,20 / 2,60 / 0,20 | 0,38 / 0,43 / 3,30 / 0,40 | 0,29 / 0,28 / 1,60 / 0,10 | 0,24 / 0,12 / 1,40 / 0,10 | 0,24 / 0,12 / 1,40 / 0,10 |
| `GBR` | 2,10 / 2,30 / 4,80 / 0,20 | 2,10 / 2,30 / 4,80 / 0,20 | 1,60 / 1,50 / 3,10 / 0,20 | 1,60 / 0,35 / 3,10 / 0,10 | 0,28 / 0,16 / 1,85 / 0,10 | 0,28 / 0,16 / 1,85 / 0,10 | 0,28 / 0,16 / 1,85 / 0,10 |
| `GRC_B` | 2,60 / 3,05 / 4,70 / 0,40 | 2,60 / 3,05 / 4,70 / 0,40 | 2,60 / 3,05 / 4,70 / 0,40 | 2,43 / 3,05 / 6,10 / 0,40 | 0,70 / 0,50 / 4,10 / 0,40 | 0,45 / 0,45 / 3,00 / 0,10 | 0,45 / 0,45 / 3,00 / 0,10 |
| `GRC_C` | 2,58 / 3,05 / 4,70 / 0,40 | 2,58 / 3,05 / 4,70 / 0,40 | 2,58 / 3,05 / 4,70 / 0,40 | 2,86 / 3,05 / 6,10 / 0,20 | 0,70 / 0,50 / 4,10 / 0,40 | 0,44 / 0,40 / 2,80 / 0,10 | 0,44 / 0,40 / 2,80 / 0,10 |
| `HUN` | 0,97 / 0,54 / 3,50 / 0,40 | 1,37 / 0,84 / 2,50 / 0,40 | 1,37 / 0,84 / 2,50 / 0,40 | 0,49 / 0,34 / 2,00 / 0,10 | 0,22 / 0,25 / 1,50 / 0,10 | 0,22 / 0,25 / 1,50 / 0,10 | 0,22 / 0,25 / 1,50 / 0,10 |
| `IRL` | 1,90 / 2,30 / 5,70 / 0,40 | 1,90 / 2,30 / 5,70 / 0,40 | 1,90 / 2,30 / 5,70 / 0,40 | 0,66 / 0,40 / 4,80 / 0,20 | 0,27 / 0,22 / 2,00 / 0,20 | 0,21 / 0,16 / 1,30 / 0,20 | 0,21 / 0,16 / 1,30 / 0,20 |
| `ITA` | 1,20 / 1,46 / 4,90 / 0,40 | 1,34 / 1,10 / 4,90 / 0,40 | 1,04 / 1,10 / 4,90 / 0,40 | 0,57 / 0,57 / 3,40 / 0,20 | 0,33 / 0,28 / 2,20 / 0,10 | 0,33 / 0,28 / 2,20 / 0,10 | 0,33 / 0,28 / 2,20 / 0,10 |
| `NLD` | 2,78 / 2,56 / 3,27 / 0,40 | 2,78 / 2,56 / 3,27 / 0,40 | 2,33 / 1,16 / 3,60 / 0,40 | 0,40 / 0,40 / 2,10 / 0,40 | 0,29 / 0,25 / 1,80 / 0,40 | 0,22 / 0,17 / 1,80 / 0,40 | 0,22 / 0,17 / 1,80 / 0,40 |
| `NOR` | 0,76 / 0,28 / 2,20 / 0,20 | 0,76 / 0,28 / 2,20 / 0,20 | 1,11 / 0,31 / 2,50 / 0,20 | 0,29 / 0,20 / 2,40 / 0,20 | 0,12 / 0,08 / 0,83 / 0,20 | 0,22 / 0,14 / 1,20 / 0,20 | 0,22 / 0,14 / 1,20 / 0,20 |
| `POL` | 1,55 / 0,90 / 5,00 / 0,40 | 1,55 / 0,50 / 2,60 / 0,20 | 1,30 / 0,33 / 2,60 / 0,20 | 0,18 / 0,50 / 1,60 / 0,20 | 0,19 / 0,50 / 1,40 / 0,40 | 0,19 / 0,50 / 1,40 / 0,40 | 0,19 / 0,50 / 1,40 / 0,40 |
| `SRB` | 1,19 / 0,86 / 3,50 / 0,40 | 1,14 / 0,82 / 3,50 / 0,40 | 1,30 / 1,07 / 3,50 / 0,40 | 0,47 / 0,31 / 3,00 / 0,20 | 0,47 / 0,31 / 3,00 / 0,20 | 0,29 / 0,15 / 1,50 / 0,10 | 0,29 / 0,15 / 1,50 / 0,10 |
| `SWE` | 0,62 / 0,36 / 2,22 / 0,40 | 0,62 / 0,36 / 2,22 / 0,40 | 0,50 / 0,20 / 2,22 / 0,40 | 0,36 / 0,15 / 1,80 / 0,20 | 0,35 / 0,13 / 1,97 / 0,20 | 0,35 / 0,13 / 1,97 / 0,20 | 0,35 / 0,13 / 1,97 / 0,20 |
| `SVN` | 2,80 / 1,80 / 2,80 / 0,40 | 2,80 / 1,17 / 2,80 / 0,40 | 2,80 / 1,17 / 2,80 / 0,40 | 0,62 / 0,56 / 2,80 / 0,40 | 0,27 / 0,20 / 1,10 / 0,20 | 0,27 / 0,20 / 1,10 / 0,20 | 0,27 / 0,20 / 1,10 / 0,20 |

El código del edificio de TABULA, su periodo, la U del suelo y el factor solar de cada celda están en `Envelope_tabula_levels.csv`.

### Rehabilitaciones

Las dos variantes de rehabilitación de TABULA, "habitual" (variante 2) y "avanzada" (variante 3), del edificio de cada nivel de partida. Los paquetes `W`, `W+F` y `W+F+R` toman de ellas la ventana, la fachada y la cubierta, como en España. Son 4 niveles de partida por 3 paquetes por 2 variantes: 24 rehabilitaciones en estos países, frente a 36 en España.

Ejemplo, con el nivel de partida `1960_1979`. U de fachada / U de cubierta / U de ventana / infiltración:

| Tipología | Habitual | Avanzada |
| --- | --- | --- |
| `AUT` | 0,20 / 0,22 / 1,40 / 0,20 | 0,14 / 0,12 / 1,30 / 0,20 |
| `BEL` | 0,29 / 0,30 / 2,00 / 0,20 | 0,18 / 0,15 / 1,60 / 0,10 |
| `BGR` | 0,31 / 0,26 / 1,40 / 0,10 | 0,31 / 0,26 / 0,80 / 0,05 |
| `CYP` | 0,83 / 0,79 / 3,20 / 0,20 | 0,59 / 0,57 / 2,80 / 0,10 |
| `CZE` | 0,29 / 0,24 / 1,10 / 0,20 | 0,25 / 0,15 / 0,80 / 0,10 |
| `DEU` | 0,23 / 0,19 / 1,30 / 0,20 | 0,13 / 0,09 / 0,80 / 0,10 |
| `DNK` | 0,34 / 0,12 / 1,40 / 0,20 | 0,33 / 0,09 / 0,90 / 0,20 |
| `FRA` | 0,20 / 0,22 / 1,40 / 0,10 | 0,16 / 0,22 / 1,00 / 0,05 |
| `GBR` | 0,44 / 0,12 / 3,10 / 0,10 | 0,44 / 0,12 / 1,60 / 0,10 |
| `GRC_B` | 0,68 / 0,39 / 3,00 / 0,10 | 0,68 / 0,39 / 2,60 / 0,10 |
| `GRC_C` | 0,38 / 0,35 / 2,60 / 0,10 | 0,38 / 0,35 / 2,30 / 0,10 |
| `HUN` | 0,50 / 0,25 / 1,60 / 0,10 | 0,21 / 0,13 / 1,00 / 0,10 |
| `IRL` | 0,38 / 0,38 / 2,00 / 0,20 | 0,19 / 0,22 / 1,30 / 0,20 |
| `ITA` | 0,31 / 0,27 / 2,00 / 0,10 | 0,24 / 0,21 / 1,70 / 0,10 |
| `NLD` | 0,25 / 0,23 / 1,80 / 0,40 | 0,18 / 0,15 / 1,00 / 0,10 |
| `NOR` | 1,11 / 0,31 / 1,00 / 0,20 | 0,16 / 0,31 / 1,00 / 0,20 |
| `POL` | 0,21 / 0,11 / 1,50 / 0,10 | 0,19 / 0,09 / 1,20 / 0,05 |
| `SRB` | 0,82 / 0,19 / 1,50 / 0,20 | 0,64 / 0,15 / 1,00 / 0,10 |
| `SWE` | 0,38 / 0,10 / 0,90 / 0,20 | 0,18 / 0,05 / 0,76 / 0,20 |
| `SVN` | 0,24 / 0,19 / 1,10 / 0,20 | 0,19 / 0,15 / 0,75 / 0,10 |

La tabla completa está en `Envelope_tabula_retrofits.csv`.

### Cómo se escribirían en el modelo

TABULA da U, no capas. Se propone (pregunta 39):

- **Capas.** Las del nivel español de la misma época, con los centímetros enteros de aislante que hacen que la U no supere la de TABULA. Si la U de TABULA es mayor que la del juego español sin aislante, se deja el juego español, que queda algo mejor. Los espesores que resultan están en las tablas, como columnas derivadas.
- **Ventana.** La U de TABULA, directamente. El factor solar del hueco es 0,8 por el del vidrio más 0,03, como en el catálogo español.
- **Infiltración.** La de TABULA en ren/h, sobre un volumen de la superficie por 2,5 m, que es el de su método (pregunta 41).
- **Ventilación, puentes térmicos y acabado.** Los del nivel español de la misma época. TABULA no describe el sistema de ventilación, y sus puentes térmicos son una clase aplicada a toda la envolvente.

### Límites de los datos

- **Épocas recientes.** TABULA se cerró entre 2012 y 2016. En casi todos los países, `CTE2013` y `CTE2019` caen en el mismo edificio y tienen los mismos valores. En 7 tipologías también coincide `CTE2006` (pregunta 40).
- **Suecia** no tiene edificios posteriores a 2005: sus tres niveles recientes, y los de Finlandia, son de 1996–2005.
- **Irlanda** no tiene bloques anteriores a 1950: `PRE1940` usa el de 1950–1966.
- **Italia** solo publica la zona climática media (la del norte). Roma y Nápoles llevarían esos valores.
- **Reino Unido.** Edimburgo llevaría los valores de Inglaterra.
- **Valores que no ordenan.** Están tal como se publican: Austria y Noruega tienen el edificio de 2011 en adelante peor que el de 2001–2010; Polonia da 0,18 a la fachada de 1993–2002; Dinamarca da 0,62 a la de antes de 1930.
- **Avanzada peor que habitual.** En tres casos la variante avanzada es peor en un elemento: la fachada de Polonia en `PRE1940` y `1940_1959` (0,22 frente a 0,19) y la ventana de Hungría en `NBE79` (1,00 frente a 0,79) (pregunta 52).
- **Ventanas antiguas mejores que en España.** Austria, Dinamarca, Noruega y Suecia dan de 2,2 a 2,8 a las ventanas de antes de 1960, porque sus tipologías las consideran ya dobles.

## Local comercial

Por la decisión 32A, el local sigue el nivel del edificio:

- **Fachada y ventanas:** las del nivel, con sus puentes térmicos y su acabado. El escaparate lleva la misma ventana de catálogo que las viviendas.
- **Suelo sobre el garaje y forjado con las viviendas:** los del nivel.
- **Infiltración:** los mismos Co y Ch, con las superficies del local. Va de 464 m³/h (0,28 ren/h) con ventanas sin clasificar a 141 m³/h (0,09) en `CTE2019`, frente a los 327 m³/h (0,2) de hoy.
- **Ventilación y horarios:** no cambian.

## Tipo y rango de los campos

Propuesta de validación de cada campo, como pide "New kinds of files". La lista completa, campo a campo, está en `Envelope_field_ranges.csv`.

| Campo | Tipo | Rango o valores |
| --- | --- | --- |
| `level`, `start_level` | texto | Los 7 niveles; como nivel de partida, los 4 primeros |
| `zone` | texto | `alpha`, `A`, `B`, `C`, `D`, `E` |
| `cte_zone` | texto | Letra y número (`alpha1` a `E4`) o `-` |
| `version` | texto | `CTE2006`, `CTE2013`, `CTE2019` |
| `refurbishment` | texto | `usual`, `advanced` |
| Juegos de capas, materiales y ventanas | texto | Un nombre que exista en su tabla |
| `element` | texto | `facade`, `roof`, `floor` |
| `role` | texto | `finish`, `insulation`, `main`, `cavity`, `lining` |
| `facade_finish` | texto | `render_old`, `etics_render`, `ventilated` |
| `ventilation` | texto | `natural`, `mechanical_constant`, `model` |
| Rugosidad | texto | Las seis de EnergyPlus, de `VeryRough` a `VerySmooth` |
| Espesor de aislante | entero | 0 a 40 cm |
| Espesor de una capa | número | 0 a 60 cm, o `-` sin masa |
| U de fachada, techo y suelo | número | 0,05 a 6 W/m²K |
| U de ventana, de marco y de vidrio | número | 0,5 (0,4 el vidrio) a 7 W/m²K |
| Factor solar del vidrio y del hueco | número | 0,1 a 0,9 |
| Aumento de U por puentes térmicos | número | 0 a 1 W/m²K |
| Permeabilidad de la parte opaca | número | 0 a 100 m³/h·m² |
| Permeabilidad de las ventanas | número | 0 a 200 m³/h·m² |
| Caudal de ventilación | número | 0 a 2 l/s·m² |
| Infiltración de TABULA | número | 0 a 2 ren/h |
| Conductividad | número | 0,01 a 5 W/mK |
| Densidad | número | 1 a 3 000 kg/m³ |
| Calor específico | número | 100 a 3 000 J/kgK |
| Resistencia de una capa sin masa | número | 0,01 a 1 m²K/W |
| Resistencias superficiales | número | 0 a 1 m²K/W |
| Absorción solar, fracción de marco | número | 0 a 1 |
| Altura libre | número | 2 a 4 m |
| Divisor de n50 | número | 1 a 50 |
| Aire total con ventilación natural | número | 0 a 3 ren/h |
| Caudal mecánico por vivienda | número | 0 a 200 l/s |
| Años del periodo de TABULA | entero | 1800 a 2100, o `-` |
| `adjustable` | entero | 0 o 1 |
| `position` | entero | 1 a 10 |

Las tablas `Envelope_retrofit_results.csv` y `Weather_cte_zone_justification.csv`, y las columnas de U de `Envelope_levels.csv`, son derivadas: el código las calcularía, y no se leen.

## Fuentes

Comprobado en el texto original en esta fase:

1. CTE, Documento Básico HE, versión de 2019 con las modificaciones hasta 2022: <https://www.codigotecnico.org/pdf/Documentos/HE/DBHE.pdf>. Tablas 3.1.1.a, 3.1.3.a y 3.2; anejos B, E y H.
2. Documento Básico HE de 2013, BOE de 12 de septiembre de 2013: <https://www.boe.es/boe/dias/2013/09/12/pdfs/BOE-A-2013-9511.pdf>. Tablas 2.3, 2.4, E.1 y E.2; apartado 2.2.2.1; apéndice D.
3. Documento Básico HE de 2006: <https://www.codigotecnico.org/pdf/Documentos/HE/DBAnteriores/DBHE_200602.pdf>. Sección HE1: apartado 1.1, tablas 2.1 y 2.2 de las doce zonas y apartado 2.3. La propuesta lo citaba por fuentes secundarias.
4. Condiciones técnicas de los procedimientos para la evaluación de la eficiencia energética de los edificios, febrero de 2020 (la copia de la propuesta). Tabla 14 (0,63 ren/h, Co y Ch por clase de ventana), tablas 29 y 35.
5. NBE-CT-79, BOE de 22 de octubre de 1979: <https://www.boe.es/boe/dias/1979/10/22/pdfs/A24524-24550.pdf>. La tabla 2 es una imagen; se ha leído en la página 24526 del BOE y en el facsímil de la transcripción de la Universidad de Almería. Valores máximos en W/m²°C para las zonas V y W, X, Y y Z: cubiertas 1,40 / 1,20 / 0,90 / 0,70; fachadas pesadas 1,80 / 1,60 / 1,40 / 1,40; fachadas ligeras 1,20; forjados sobre espacio abierto 1,00 / 0,90 / 0,80 / 0,70; paredes con locales no calefactados 2,00 / 1,80 / 1,60 / 1,60; suelos o techos con locales no calefactados – / 1,40 / 1,20 / 1,20. Coinciden con los de la propuesta.
6. CTE, Documento Básico HS, sección HS3: versión de 2006, <https://www.codigotecnico.org/pdf/Documentos/HS/DBAnteriores/DBHS_200603.pdf>, y versión de 2017, <https://www.codigotecnico.org/pdf/Documentos/HS/DBAnteriores/DBHS_201707.pdf>. Tabla 2.1 de cada una.
7. Catálogo de Elementos Constructivos del CTE, Instituto Eduardo Torroja, versión 6.3, marzo de 2010: <https://www.codigotecnico.org/pdf/Programas/CEC/CAT-EC-v06.3_marzo_10.pdf>. Apartados 3 (materiales) y 4.3 (huecos).
8. Documento de Apoyo DA DB-HE/1, cálculo de parámetros característicos de la envolvente: <https://www.codigotecnico.org/pdf/Documentos/HE/DA_DB-HE-1_Calculo_de_parametros_caracteristicos_de_la_envolvente.pdf>. Tablas 1, 2, 6 y 10.
9. Documento de Apoyo DA DB-HE/3, puentes térmicos: <https://www.codigotecnico.org/pdf/Documentos/HE/DA-DB-HE-3_Puentes_termicos.pdf>. Atlas, apartados 5.2 a 5.7.
10. TABULA/EPISCOPE, libro de cálculo con los edificios de todas las tipologías: <https://episcope.eu/fileadmin/tabula/public/calc/tabula-calculator.xlsx>. Hoja `Calc.Set.Building`.
11. TABULA/EPISCOPE, catálogo de tipología edificatoria residencial de España, Instituto Valenciano de la Edificación (la copia de la propuesta). Fichas ES.ME.AB.02 a 05.
12. NOAA, lista de estaciones de la Integrated Surface Database: <https://www.ncei.noaa.gov/pub/data/noaa/isd-history.csv>.

Sin verificar, o hipótesis propias:

- Los límites de altitud del anejo B, reconstruidos con la posición de las etiquetas de un gráfico.
- La permeabilidad de 100 m³/h·m² de una ventana sin clasificar y la división de n50 por 20.
- La ventana de 1,4 W/m²K (no está en el CEC) y la de 1,6 (calculada).
- La densidad del EPS, y la bóveda de ladrillo de `PRE1940`.
- Los puentes térmicos de los tres niveles sin aislar.
- Las absorciones solares y las rugosidades de los acabados. Las rugosidades de EnergyPlus se citan de memoria.
- El programa de la vivienda (3 dormitorios, 2 baños y cocina de 9 m²).
- La fórmula del factor solar del hueco con los vidrios de TABULA.
- Las zonas de Lisboa, Oporto y Andorra, y la fuente de los 17 países sin tipología.
- Las zonas climáticas de Grecia que corresponden a Atenas y a Tirana.

## Incoherencias encontradas

1. **Infiltración de la propuesta.** Daba las renovaciones por hora sobre el volumen de 2,4 m de altura como si fueran las del modelo, que usa 2,7 m. Las 0,2 ren/h del modelo actual equivalen a un n50 de 4,5 h⁻¹, no de 4.
2. **Cabeceras de los ficheros SWEC.** La altitud está mal en muchos, y las coordenadas en dos. El catálogo de climas de SIM_Reference_Climate (`00_Weather_files.csv`) recoge esas altitudes. Si el modelo las usa (la presión del aire), conviene saberlo.
3. **Anejo B.** La propuesta citaba las tablas de 2013 y de 2019 como si fueran la misma. Difieren al menos en seis provincias.
4. **Factor solar.** Los de la propuesta eran del vidrio; los del catálogo son del hueco con marco, más bajos. `CTE2019` en zona C queda en 2,0 / 0,52, frente al 2,0 / 0,60 del modelo.
5. **Valores de la propuesta que cambian al poner capas reales:** suelos de `1940_1959` y `1960_1979` (1,45 en vez de 1,3 y 1,7), suelo de `NBE79` (0,81 en vez de 1,0), ventana de `PRE1940` (5,0 en vez de 5,3) y ventana de `CTE2006` en α, A y B (3,8 en vez de 3,3).
6. **Zona de verano.** La propuesta bajaba el factor solar en la zona 4. Con ventanas de catálogo no hace falta, y el número de verano no cambia nada.
7. **`NBE79` mejor que `CTE2006`.** Explicado en "Coeficiente de pérdidas".
8. **Rehabilitaciones repetidas.** Las de 2006 y 2013 casi coinciden, y `NBE79+W+F` coincide con `NBE79+W` en la mayoría de las zonas.
9. **`Model_Documentation.md`.** Da 0,51 W/m²K a la fachada, calculada con la resistencia exterior normal (0,04). El modelo fija el coeficiente exterior en 7,7 W/m²K (0,13), con lo que la U real es 0,49 (pregunta 54).

## Preguntas

**37. Zonas dudosas.** Siete ficheros tienen la estación cerca de un límite de altitud, o en un aeropuerto que no está en la zona de la ciudad.
- **A (recomendada):** la zona que da la altitud de la estación, como dice la decisión 27B: Valencia SWEC `C3`, Granada SWEC `C4`, Toledo `D3`, Ourense `C3` y Palencia SWEC `D1`. Es una regla única. Valencia y Granada SWEC llevan una zona distinta de la de su ciudad.
- **B:** en los ficheros SWEC, la zona de la capital que representan: Valencia `B3` y Granada `C3`. Es más fiel a lo que esos ficheros son; rompe la regla de la altitud de la estación.
- Se puede contestar fichero a fichero. La zona de Toledo (`D3` o `C4`) y la de Ourense (`C3` o `C2`) se deciden aparte.

**38. Países sin tipología.** Diecisiete países no están en TABULA y toman la de otro. La asignación es de criterio.
- **A (recomendada):** la tabla de "Fuente de cada país", con Lisboa en `B2`, Oporto en `C1` y Andorra en `E1`. Cubre los 36 países con 20 tipologías.
- **B:** cambiar alguna asignación. Alternativas razonables: Albania con Serbia, Luxemburgo con Bélgica, Suiza con Alemania, Rumanía con Hungría, Malta con Italia, o los países bálticos con Suecia.

**39. Capas en otros países.** TABULA da la U de cada elemento, pero no sus capas.
- **A (recomendada):** las capas del nivel español de la misma época, con los centímetros enteros de aislante que hacen que la U no supere la de TABULA. Mantiene la regla de los centímetros y da inercias creíbles. Un muro alemán de 1930 queda como un muro español con 2 cm de aislante, que no es lo que hay allí.
- **B:** las capas españolas, cambiando la conductividad de la hoja principal para dar la U exacta de TABULA. La U es la publicada; los materiales dejan de ser de catálogo.
- **C:** capas propias de cada país. Es lo más fiel y un trabajo muy grande: 20 tipologías por 7 épocas por 4 elementos.

**40. Épocas recientes en otros países.** TABULA termina hacia 2015: `CTE2013` y `CTE2019` caen en el mismo edificio en casi todos los países.
- **A (recomendada):** los dos niveles llevan el último edificio de TABULA. Es lo que hay en la fuente. En estos países los dos niveles son iguales, y los edificios de 2020 en adelante quedan con calidades de 2010 a 2015.
- **B:** `CTE2019` lleva la variante mejorada (la 2) del último edificio. Los distingue, pero esa variante no existe en Irlanda ni en Países Bajos, y en varios países es un estándar casi pasivo que ninguna norma exige.
- **C:** no ofrecer `CTE2019` fuera de España. Evita inventar; se pierde el nivel más reciente en 34 países.

**41. Infiltración y ventilación en otros países.** Depende de la 39.
- **A (recomendada):** la infiltración de TABULA de cada edificio y de cada rehabilitación, y la ventilación del nivel español de la misma época. Usa lo que TABULA tiene. Su infiltración es una clase gruesa (0,05, 0,1, 0,2 o 0,4 ren/h), y Países Bajos da 0,4 a todos los edificios.
- **B:** la infiltración por el anejo H, como en España, con la permeabilidad de la época. Es coherente con España; ignora el dato del país.

**42. Puentes térmicos de `CTE2019`.** La decisión "Aislamiento por fuera" pone del orden de 0,2 W/m²K en todos los niveles aislados. El borrador lleva 0,25.
- **A (recomendada):** 0,05 en `CTE2019` y 0,25 en los demás niveles aislados. El anejo E, de donde salen sus U, presupone los puentes térmicos tratados, y el atlas da 0,04 cuando el aislante llega a la carpintería. Cambia la decisión.
- **B:** 0,25 también en `CTE2019`, como está decidido. Un edificio de 2020 perdería por los puentes casi tanto como por la fachada (0,25 frente a 0,29 en zona C), y es probable que no cumpla el K límite.

**43. Puentes térmicos de los niveles sin aislar.** La decisión da un intervalo de 0,2 a 0,3 W/m²K. La estimación con las medidas del modelo sale de 0,11 a 0,54.
- **A (recomendada):** 0,20 en `PRE1940`, 0,25 en `1940_1959` y 0,30 en `1960_1979`, dentro del intervalo decidido. Las estimaciones no tienen fuente. `1960_1979` quedaría mejor de lo que es.
- **B:** las estimaciones, redondeadas: 0,10, 0,25 y 0,55. Recogen que una fachada de dos hojas pierde mucho por los frentes de forjado; son cálculos propios sin contrastar.

**44. Cómo se escribe el aumento de U.** El modelo necesita una construcción cuya U sea la de las capas más el aumento.
- **A (recomendada):** una conductividad equivalente en la capa de aislante, o en la hoja principal si no hay aislante, sin tocar los espesores. Los espesores siguen siendo los de la tabla y la inercia casi no cambia. El material del modelo deja de tener la conductividad de catálogo.
- **B:** menos espesor de aislante. Es directo; rompe los centímetros enteros.
- **C:** superficies propias para los puentes. Es lo más fiel; se descartó en la pregunta 30.

**45. Ventilación natural.** La decisión 31A fija 0,63 ren/h en total antes de 2006 y dice que un cambio de ventanas reduce la infiltración. Las dos cosas a la vez piden una regla.
- **A (recomendada):** una aireación constante e igual en todas las variantes con ventilación natural (0,19 l/s·m²), la que da 0,63 en total con ventanas sin clasificar. Al cambiar las ventanas baja el aire total. `NBE79` queda en 0,48 ren/h del modelo, muy por debajo de la mecánica de `CTE2006`.
- **B:** el total siempre en 0,63: la aireación compensa lo que baja la infiltración. Es el valor de los procedimientos de certificación en todos los casos; cambiar las ventanas no ahorraría aire.
- **C:** la misma cantidad de aire, concentrada en una hora por la mañana. Es más real; añade una punta de calefacción a las 8 h que complica el ajuste de las potencias.

**46. Ventilación mecánica de `CTE2006` y `CTE2013`.** El DB-HS3 de 2006 pide caudales por estancia, y el modelo no tiene estancias.
- **A (recomendada):** vivienda de 3 dormitorios, 2 baños y cocina de 9 m²: 48 l/s constantes por vivienda (0,64 ren/h del modelo). Es el programa normal de un piso de 100 m². Es más aire que el modelo actual (0,59 como máximo).
- **B:** un solo baño: 33 l/s (0,44 ren/h). Acerca `CTE2006` a `NBE79`; un piso de 100 m² con un baño es poco habitual desde 2007.
- **C:** la ventilación actual del modelo también en `CTE2006` y `CTE2013`. No hay que modelar un tipo nuevo; contradice la decisión 31A.

**47. Ventanas por debajo de 1,8 W/m²K.** El CEC es de 2010 y no baja de 1,8. Las zonas D y E de `CTE2013` y `CTE2019` piden de 1,5 a 1,7.
- **A (recomendada):** añadir dos ventanas: una de 1,6, calculada con vidrio y marco del CEC, y otra de 1,4 con argón, valor de fabricante sin verificar. Cumplen los valores orientativos. Dos de las 13 ventanas no son del catálogo.
- **B:** solo el CEC: esas zonas llevan la de 1,8. Todo sale del catálogo; se superan los valores orientativos, aunque se cumple el límite de 2019 (1,8).

**48. Rehabilitaciones que ya cumplen.** La fachada de `NBE79` cumple la exigencia en 13 de 18 casos, y en zonas templadas las demás piden 2 o 3 cm.
- **A (recomendada):** lo que pide la norma, sin más: 0 cm si ya cumple. Es lo pedido. Varias de las 36 rehabilitaciones salen iguales entre sí.
- **B:** un espesor mínimo cuando el paquete incluye el elemento, por ejemplo 4 cm en fachada y en techo. No hay variantes repetidas y se parece a una obra real; va más allá de la norma.

**49. Elementos interiores.** Los forjados entre viviendas y los tabiques no son envolvente. El forjado entre el local y las viviendas separa dos zonas calefactadas con horarios distintos.
- **A (recomendada):** el forjado del local sigue el nivel (sin aislar en los antiguos), y los forjados entre viviendas y los tabiques quedan como en el modelo. Es coherente con la decisión 32A. La inercia interior es la misma en todos los niveles.
- **B:** el forjado del local tampoco cambia. Menos construcciones que tocar; un edificio de 1950 tendría 5 cm de aislante sobre el local.
- **C:** capas de época también en forjados y tabiques. Cambia la inercia; es más trabajo y más validación.

**50. Tipos y rangos.** Hay que aprobar el tipo y el rango de cada campo antes de escribir el código que lee las tablas.
- **A (recomendada):** los de "Tipo y rango de los campos" y de `Envelope_field_ranges.csv`. Son rangos físicos amplios, que no rechazan datos válidos.
- **B:** indicar los que haya que cambiar.

**51. Acabado exterior.** Sin fachada ventilada hacen falta una absorción solar y una convección exterior.
- **A (recomendada):** absorción de 0,6 en el enfoscado antiguo y de 0,4 en el revoco del SATE, y la convección que calcula EnergyPlus con el viento. Distingue un color medio de uno claro. Con viento la fachada pierde más que hoy, y los niveles antiguos ganan más sol.
- **B:** 0,5 en los dos. Una variable menos; no distingue.
- **C:** mantener los valores del modelo (0,2 y 7,7 W/m²K) en todos los niveles. Aísla el efecto de las capas; contradice la decisión 30.1A.

**52. Valores de TABULA que no ordenan.** En tres casos la rehabilitación avanzada es peor que la habitual en un elemento.
- **A (recomendada):** en la avanzada, tomar el mejor de los dos valores. La avanzada nunca queda peor. Se retocan tres datos publicados.
- **B:** dejarlos como se publican. Fiel a la fuente; una rehabilitación avanzada con peor fachada que la habitual.

**53. Rehabilitaciones según el CTE 2013.** Su tabla 2.3 vale para elementos sueltos; por encima del 25 % de la envolvente manda el edificio de referencia, con valores de 2006.
- **A (recomendada):** el más exigente de los dos en todos los paquetes. Es lo que pedía la norma a una obra de fachada. Las rehabilitaciones de 2013 casi repiten las de 2006.
- **B:** solo la tabla 2.3 (fachada de 1,35 a 0,55). Las tres versiones se distinguen más; ignora la regla del 25 %, y en zonas templadas la fachada casi no se aísla.
- **C:** quitar una de las dos versiones. De 36 rehabilitaciones a 24; cambia la decisión 25.1B.

**54. `Model_Documentation.md`.** Da 0,51 W/m²K a la fachada del modelo, y con el coeficiente exterior que el modelo fija son 0,49. Es un fichero protegido.
- **A (recomendada):** corregirlo junto con el cambio ya aprobado en la 36A, explicando las dos cifras. Un solo cambio en el documento.
- **B:** dejarlo. La cifra del documento seguiría sin ser la del modelo.
