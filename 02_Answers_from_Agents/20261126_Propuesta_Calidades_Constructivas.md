# Propuesta de calidades constructivas

Propuesta para ampliar el modelo del edificio residencial con varias calidades de envolvente: edificios anteriores a la NBE-CT-79, de la NBE-CT-79, de las tres versiones del CTE, y rehabilitaciones de los antiguos según lo que cada versión del CTE exige a los edificios existentes. Es solo una propuesta: no se ha cambiado código, configuración ni modelos. Los números entre corchetes remiten al apartado "Fuentes".

## Resumen

- El modelo actual equivale a un edificio de entre el CTE 2006 y el CTE 2013 en zona C, con ventanas del nivel de 2019 y sin puentes térmicos. No cumple el CTE 2019 de obra nueva.
- Se proponen 7 niveles de obra nueva y 9 rehabilitaciones. Cada variante es un nivel de partida, unas medidas (ventanas, fachada, cubierta, suelo) y la versión del CTE que se quiere cumplir.
- Desde la NBE-CT-79 los valores dependen de la zona climática. Se propone calcular la zona de cada fichero de clima con las severidades climáticas del propio CTE, que valen también para los climas de fuera de España.
- El aire pesa tanto como los muros: hoy el 58 % de las pérdidas de una zona de vivienda son ventilación e infiltración. La propuesta cambia también la permeabilidad y la ventilación con la época, y añade los puentes térmicos.
- Las potencias por HDD/CDD dejan de valer con otra envolvente. En cinco simulaciones de prueba en Bilbao, la potencia necesaria por zona de vivienda va de 718 W (CTE 2019) a 2 106 W (1940–1959), frente a los 923 W del modelo. Esa potencia sigue bien al coeficiente de pérdidas de la zona, así que se propone corregir la fórmula con él.
- Se propone implementarlo en cada caso, al escribir el modelo de cada clima, como ya se hace con las potencias. La variante `MODEL` deja el modelo como está y reproduce los resultados de hoy.
- Hay 12 preguntas, de la 24 a la 35.

## Estado actual

Valores del modelo `20_Residential_Building/05_Models/Residential_Building.idf`, comparados con lo que pide cada versión del CTE en la zona C, la de Bilbao.

| Elemento | Modelo | CTE 2006 [3] | CTE 2013 [2] | CTE 2019 [1] |
| --- | --- | --- | --- | --- |
| Fachada: 5 cm de aislante por fuera, ladrillo de 24 cm, cámara y yeso. U [W/m²K] | 0,51 | 0,73 | 0,29 orientativo; 0,75 máximo | 0,29 orientativo; 0,49 límite |
| Techo de la última planta, bajo el desván ventilado, con 6 cm de aislante. U | 0,49 | 0,41 | 0,23 orientativo; 0,50 máximo | 0,23 orientativo; 0,40 límite |
| Cubierta sobre el desván, sin aislar. U | 2,91 | fuera de la envolvente | – | – |
| Suelo del local sobre el garaje, con 8 cm. U | 0,325 | 0,50 | 0,36 orientativo; 0,50 máximo | 0,48 orientativo; 0,70 límite |
| Forjado entre el local y las viviendas, con 5 cm. U | 0,40 | – | 0,95 | 0,95 |
| Ventanas, 25 % de cada fachada. U / factor solar | 2,0 / 0,60 | 2,9 a 4,3 según la orientación | 1,6–2,0 orientativo; 3,1 máximo | 2,0 orientativo; 2,1 límite |
| Infiltración | 0,2 ren/h constantes, sin efecto del viento (n50 ≈ 4 h⁻¹) | ventanas de clase 2 | ventanas de clase 2 | ventanas de clase 3; n50 ≤ 3,7 h⁻¹ para la compacidad del edificio |
| Ventilación de las viviendas | mecánica, 0,55 ren/h de media, según la ocupación, sin recuperación de calor | mecánica (HS3 de 2006) | igual | mecánica (HS3 de 2017) |
| Puentes térmicos | no hay | en el edificio de referencia | igual | dentro de K |
| K global de la envolvente [W/m²K] | 0,73 sin puentes térmicos | – | – | 0,69 obra nueva; 0,80 reforma |

Otras cosas que importan para la propuesta:

- **El aire domina.** Una zona de vivienda de una planta intermedia pierde unos 58 W/K: 11 por la fachada, 14 por la ventana, 9 por la infiltración y 25 por la ventilación mecánica. El 58 % es aire.
- **La envolvente es la misma en todos los climas.** Burgos, Sevilla y Helsinki se simulan hoy con el aislamiento de Bilbao.
- **La fachada es ventilada.** El modelo fija el coeficiente de convección exterior de las fachadas en 7,7 W/m²K y da a su cara exterior una absorción solar de 0,2, como si un aplacado la protegiera. En una fachada de ladrillo o de mortero, sin aplacado, esos dos valores no valen.
- **No hay masa interior añadida** (muebles), ni marcos de ventana aparte: la ventana es un vidrio simplificado con su U y su factor solar.
- **La temperatura del terreno es fija**, de 18 a 21 °C, en todos los climas. Solo afecta al garaje.

## Niveles de obra nueva

Cada nivel representa cómo se construía un bloque de viviendas en una época. Los cuatro primeros no dependen de la zona; los tres del CTE, sí.

| Nivel | Época | Norma | Construcción típica |
| --- | --- | --- | --- |
| `PRE1940` | antes de 1940 | ninguna | Muro de carga de ladrillo macizo de un pie, forjados de madera o de viguetas metálicas, ventana de madera con vidrio simple |
| `1940_1959` | 1940–1959 | ninguna | Estructura de hormigón, fachada de una hoja de medio pie, cubierta sin aislar, ventana de madera o de acero con vidrio simple |
| `1960_1979` | 1960–1979 | ninguna térmica | Fachada de dos hojas con cámara sin aislante, ventana corredera de aluminio con vidrio simple, cajas de persiana sin aislar |
| `NBE79` | 1980–2006 | NBE-CT-79 | Dos hojas con 4 cm de aislante en la cámara, cubierta con 4 cm, ventana metálica con vidrio doble 4-6-4 |
| `CTE2006` | 2007–2013 | DB-HE 2006, DB-HS3 2006 | Aislante en la cámara según la zona, vidrio doble, ventilación mecánica |
| `CTE2013` | 2014–2019 | DB-HE 2013 | Más aislante, a menudo por el exterior, vidrio bajo emisivo |
| `CTE2019` | desde 2020 | DB-HE 2019, DB-HS3 2017 | Aislamiento continuo, ventanas de clase 3, estanqueidad exigida |

La modificación del DB-HE de 2022 no cambia los límites de la envolvente (añade la sección HE6 y retoca otras), así que no hace falta un nivel aparte.

### Niveles sin zona

Valores propuestos, iguales en todos los climas. Salen de las fichas de bloque en altura de TABULA para España [7]; entre paréntesis, el valor de la ficha.

| Parámetro | `PRE1940` | `1940_1959` | `1960_1979` | `NBE79` |
| --- | --- | --- | --- | --- |
| U de la fachada [W/m²K] | 2,5 (2,56) | 2,3 (2,27) | 1,35 (1,33) | 0,60 (0,58) |
| U del techo de la última planta | 3,0 (3,08–4,17) | 1,9 (1,37–1,92) | 1,9 (1,92) | 0,60 (0,60) |
| U del suelo sobre el garaje y del forjado sobre el local | 1,9 (1,68–1,92) | 1,3 (1,27) | 1,7 (1,72) | 1,0 |
| U de la ventana | 5,3 (5,35) | 5,0 (4,72 de madera; 5,7 de acero) | 5,7 (5,70) | 3,4 (3,37) |
| Factor solar de la ventana | 0,82 | 0,82 | 0,82 | 0,75 |
| Permeabilidad de la ventana a 100 Pa [m³/h·m²] | 100, sin clasificar | 100 | 100 | 50, clase 1 |
| Ventilación | natural | natural | natural | natural |

La NBE-CT-79 sí distinguía zonas, pero sus máximos por elemento (fachadas pesadas de 1,8 a 1,4 W/m²K y cubiertas de 1,4 a 0,7 según la zona [6]) quedan muy por encima de lo que se construyó para cumplir su coeficiente global KG. Por eso se propone el valor típico de TABULA en todas las zonas. El suelo de `NBE79` no sale de TABULA, cuya ficha no lo aísla (2,20): se propone el máximo de la norma para un forjado sobre espacio abierto, 1,0.

### Niveles del CTE por zona

Valores por zona de invierno. `CTE2006` usa los valores límite de su tabla 2.2, que son los del edificio de referencia [3] [4]. `CTE2013` y `CTE2019` no fijan una U: limitan la demanda o el coeficiente K, y dan valores orientativos para cumplirlos en su apéndice E [2] y su anejo E [1]. Son los que se proponen.

| Nivel | Parámetro | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `CTE2006` | U de la fachada | 0,94 | 0,94 | 0,82 | 0,73 | 0,66 | 0,57 |
| | U del techo de la última planta | 0,50 | 0,50 | 0,45 | 0,41 | 0,38 | 0,35 |
| | U del suelo sobre el garaje | 0,53 | 0,53 | 0,52 | 0,50 | 0,49 | 0,48 |
| | U de la ventana | 3,3 | 3,3 | 3,3 | 3,3 | 3,0 | 2,9 |
| | Permeabilidad de la ventana | 50 | 50 | 50 | 27 | 27 | 27 |
| `CTE2013` | U de la fachada | 0,94 | 0,50 | 0,38 | 0,29 | 0,27 | 0,25 |
| | U del techo de la última planta | 0,50 | 0,47 | 0,33 | 0,23 | 0,22 | 0,19 |
| | U del suelo sobre el garaje | 0,53 | 0,53 | 0,46 | 0,36 | 0,34 | 0,31 |
| | U de la ventana | 3,3 | 2,7 | 2,0 | 1,8 | 1,7 | 1,6 |
| | Permeabilidad de la ventana | 50 | 50 | 50 | 27 | 27 | 27 |
| `CTE2019` | U de la fachada | 0,56 | 0,50 | 0,38 | 0,29 | 0,27 | 0,23 |
| | U del techo de la última planta | 0,50 | 0,44 | 0,33 | 0,23 | 0,22 | 0,19 |
| | U del suelo sobre el garaje | 0,80 | 0,80 | 0,69 | 0,48 | 0,48 | 0,48 |
| | U de la ventana | 2,7 | 2,7 | 2,0 | 2,0 | 1,6 | 1,5 |
| | Permeabilidad de la ventana | 27 | 27 | 27 | 9 | 9 | 9 |

- La versión de 2006 no tenía zona α; se le dan los valores de la zona A.
- En la ventana de `CTE2006`, la norma da un límite por orientación (en zona C, con un 21–30 % de huecos: 2,9 al norte, 3,3 al este y al oeste y 4,3 al sur). Se propone la media de las cuatro fachadas, con un máximo de 3,3, porque en 2007 ya no se ponía vidrio simple. En `CTE2013` se propone el centro del intervalo de captación solar media, con el mismo máximo.
- El factor solar propuesto es 0,70 en `CTE2006` y 0,60 en `CTE2013` y `CTE2019`. En la zona de verano 4 baja a 0,55, el valor de referencia que da la versión de 2013 para las fachadas soleadas. Es el único efecto de la zona de verano.
- El techo de la última planta da a un desván muy ventilado, así que se le aplica el valor de las cubiertas.

### Infiltración

Se propone calcular la infiltración de cada variante con la fórmula del anejo H del DB-HE [1], que da el n50 del edificio a partir de la permeabilidad de sus ventanas y de sus fachadas: n50 = 0,629 · (Co · Ao + Ch · Ah) / V. Co vale 29 m³/h·m² en un edificio existente y 16 en uno nuevo o con la permeabilidad mejorada, y aquí se toma 16 solo en `CTE2019`; Ch es la permeabilidad de la ventana de las tablas anteriores. La infiltración media se toma como n50 / 20.

Con las superficies del modelo:

| Fachada y ventana | n50 [h⁻¹] | Infiltración [ren/h] | Niveles |
| --- | --- | --- | --- |
| Existente, ventana sin clasificar | 6,9 | 0,34 | `PRE1940`, `1940_1959`, `1960_1979` |
| Existente, ventana de clase 1 | 5,0 | 0,25 | `NBE79`; `CTE2006` y `CTE2013` en α, A y B |
| Existente, ventana de clase 2 | 4,2 | 0,21 | `CTE2006` y `CTE2013` en C, D y E |
| Existente, ventana nueva de clase 3 | 3,5 | 0,18 | rehabilitación de ventanas al CTE 2019 |
| Nueva, ventana de clase 2 | 2,8 | 0,14 | `CTE2019` en α, A y B |
| Nueva, ventana de clase 3 | 2,1 | 0,10 | `CTE2019` en C, D y E |

Las 0,2 ren/h del modelo actual corresponden a la tercera fila. El valor de 100 m³/h·m² para una ventana sin clasificar es una hipótesis, porque la norma solo da valores a las clases 1 a 4 [4]. Las medidas en viviendas españolas dan medias de 6 a 7 h⁻¹, con mucha dispersión y sin una tendencia clara con el año de construcción [8]; la fórmula da ese orden en los edificios existentes.

### Ventilación

- **Antes de 2006** no había ventilación mecánica en las viviendas. Se propone que el aire total, entre la infiltración y la aireación por las ventanas por la mañana, sea de 0,63 ren/h, que es el valor por defecto de los procedimientos de certificación [4].
- **`CTE2006` y `CTE2013`**: ventilación mecánica de caudal constante, según el DB-HS3 de 2006 [9].
- **`CTE2019`**: la ventilación actual del modelo, según la ocupación, que se parece a los caudales reducidos del DB-HS3 de 2017 [9].

La ventilación nocturna de verano (4 ren/h) y las protecciones solares de las viviendas se mantienen en todos los niveles: abrir las ventanas y bajar las persianas no depende de la época.

### Puentes térmicos

El modelo no los tiene. Con la geometría de una zona de vivienda (10,4 m de frente de forjado, 11,9 m de contorno de ventana y dos pilares) y las transmitancias lineales del edificio de referencia del CTE [4], suman unos 19 W/K: casi el doble de lo que pierde la propia fachada de la zona en el modelo actual. Repartidos en la fachada, equivalen a subir su U en:

- unos 0,9 W/m²K cuando el aislante va en la cámara y se interrumpe en forjados y pilares (`NBE79`, `CTE2006`);
- unos 0,2 W/m²K con aislamiento continuo por el exterior (`CTE2019`, rehabilitación con SATE);
- de 0,2 a 0,3 W/m²K en las fachadas sin aislante, donde el forjado y el pilar no pierden mucho más que el muro.

Son órdenes de magnitud. Los valores definitivos se fijarían en el diseño, con el documento de apoyo DA DB-HE/3.

## Rehabilitaciones

Una rehabilitación es un nivel de partida, una o varias medidas y la versión del CTE que se cumple. Cada medida sustituye los valores de sus elementos por los que esa versión exige a un edificio existente en la zona; lo demás queda como en el nivel de partida.

| Medida | Qué cambia |
| --- | --- |
| `W`, ventanas | U, factor solar y permeabilidad de la ventana; con ella baja la infiltración |
| `F`, fachada | Aislamiento por el exterior (SATE) hasta la U exigida; los puentes térmicos bajan a unos 0,2 W/m²K |
| `R`, cubierta | Aislante sobre el techo de la última planta |
| `S`, suelo | Aislante bajo el forjado del local y sobre el garaje |

Lo que cada versión exige a un elemento que se sustituye o se modifica:

| Versión | Elemento | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CTE 2006 [3] | todos | como en obra nueva, tabla anterior | | | | | |
| CTE 2013 [2] | fachada | 1,35 | 1,25 | 1,00 | 0,75 | 0,60 | 0,55 |
| | cubierta y suelo | 1,20 | 0,80 | 0,65 | 0,50 | 0,40 | 0,35 |
| | ventana | 5,7 | 5,7 | 4,2 | 3,1 | 2,7 | 2,5 |
| | permeabilidad de la ventana | 50 | 50 | 50 | 27 | 27 | 27 |
| CTE 2019 [1] | fachada y suelo al exterior | 0,80 | 0,70 | 0,56 | 0,49 | 0,41 | 0,37 |
| | cubierta | 0,55 | 0,50 | 0,44 | 0,40 | 0,35 | 0,33 |
| | suelo sobre espacio no habitable | 0,90 | 0,80 | 0,75 | 0,70 | 0,65 | 0,59 |
| | ventana | 3,2 | 2,7 | 2,3 | 2,1 | 1,8 | 1,8 |
| | permeabilidad de la ventana | 27 | 27 | 27 | 9 | 9 | 9 |

- **CTE 2006**: solo obligaba a las reformas de más del 25 % de los cerramientos en edificios de más de 1 000 m², con los valores de obra nueva. Una reforma menor no tenía exigencia.
- **CTE 2013**: la tabla vale para elementos sueltos. Si se renueva más del 25 % de la envolvente, la demanda no puede superar la del edificio de referencia, que tiene los valores de 2006; en una rehabilitación completa se proponen, por tanto, los valores de `CTE2006`.
- **CTE 2019**: la tabla vale para los elementos que se tocan. Si se renueva más del 25 % de la envolvente, además el K global no puede superar un límite de reforma (0,80 W/m²K en zona C para este edificio). La validación comprobaría que la rehabilitación completa lo cumple.

En la práctica, las rehabilitaciones con ayudas van más allá de estos límites (TABULA propone SATE de 6 a 10 cm, con U de 0,2 a 0,3 [7]). La propuesta usa el límite de la norma, que es lo pedido.

### Rehabilitaciones propuestas

| Variante | Qué representa |
| --- | --- |
| `1960_1979+W@CTE2006` | Cambio de ventanas hacia 2010 |
| `1960_1979+W@CTE2019` | Cambio de ventanas actual |
| `1960_1979+F@CTE2019` | Solo fachada con SATE |
| `1960_1979+R@CTE2019` | Solo cubierta |
| `1960_1979+FRW@CTE2013` | Rehabilitación completa de 2014 a 2019 |
| `1960_1979+FRW@CTE2019` | Rehabilitación completa actual |
| `1940_1959+FRW@CTE2019` | Rehabilitación completa del edificio más antiguo con estructura de hormigón |
| `NBE79+W@CTE2019` | Cambio de ventanas en un edificio con algo de aislante |
| `NBE79+FRW@CTE2019` | Rehabilitación completa de un edificio de la NBE-CT-79 |

Con los 7 niveles de obra nueva son 16 variantes, además de `MODEL`. El usuario podría escribir cualquier otra combinación en la tabla de variantes.

## Zona de cada clima

El anejo B del DB-HE da la zona por provincia y altitud [1] [2]. Para un fichero de clima hay un camino más directo: el documento de climas de referencia del CTE [5] define la zona a partir de dos índices que se calculan con el propio clima.

- **Severidad de invierno**: SCI = a·GD + b·n/N + c·GD² + d·(n/N)² + e, con GD los grados-día de octubre a mayo en base 20 y n/N la fracción de horas de sol. Zonas: α hasta 0; A hasta 0,23; B hasta 0,5; C hasta 0,93; D hasta 1,51; E por encima.
- **Severidad de verano**: SCV = a·GD + b·GD² + c, con GD los grados-día de junio a septiembre en base 20. Zonas: 1 hasta 0,5; 2 hasta 0,83; 3 hasta 1,38; 4 por encima.

Comprobación con los dos ficheros de Bilbao del repositorio, con las horas de sol contadas como las horas con radiación directa de más de 120 W/m²:

| Fichero | GD invierno | n/N | SCI | SCV | Zona |
| --- | --- | --- | --- | --- | --- |
| `ESP_Bilbao.08250_SWEC` | 2 060 | 0,36 | 0,82 | 0,29 | C1 |
| `ESP_PV_Bilbao.AP.080250_ERA5.2016-2025` | 2 050 | 0,70 | 0,64 | 0,12 | C1 |

Los dos dan C1, la zona oficial de Bilbao. Hay dos avisos:

- La fracción de horas de sol del fichero ERA5 (0,70) no es creíble para Bilbao. No cambia la zona aquí, pero puede cambiarla en un clima cercano a un límite.
- El camino de la tabla tampoco es seguro: la cabecera del fichero SWEC de Bilbao da 298 m de altitud, y con ella el anejo B daría D1 (en Bizkaia, D1 desde 250 m).

Por eso se propone calcular la zona y poder forzarla en la selección de climas, y comparar las zonas calculadas de los 100 ficheros españoles con las del anejo B antes de usarlas.

Fuera de España, la misma fórmula da una zona equivalente. Todo lo que sea más frío que Burgos queda en E: una estimación rápida da D para París y Londres y E para Berlín y Helsinki.

## Flujo de decisión

### De una simulación

Cómo recibe su envolvente cada simulación, con las opciones recomendadas.

```mermaid
flowchart TD
  A["Fichero de clima seleccionado"] --> B["Grados-día y severidades SCI y SCV del fichero"]
  B --> C{"¿Zona forzada en la selección de climas?"}
  C -- sí --> D["Zona escrita por el usuario"]
  C -- no --> E["Zona por severidad: letra α–E y número 1–4"]
  D --> F["Variante de envolvente seleccionada"]
  E --> F
  F --> G{"¿Variante MODEL?"}
  G -- sí --> H["Modelo base sin cambios"]
  G -- no --> I["Nivel de partida: sus valores para la zona"]
  I --> J{"¿Lleva rehabilitación?"}
  J -- sí --> K["Cada medida pone en sus elementos los valores de la versión del CTE de destino, para la zona"]
  J -- no --> L["Juego de valores: U, factor solar, permeabilidad, puentes térmicos, ventilación"]
  K --> L
  L --> M["Construcciones: capas del nivel, con el espesor de aislante que da cada U"]
  L --> N["Infiltración: n50 del anejo H"]
  L --> O["Ventilación de la época"]
  M --> P["Coeficiente de pérdidas H de las viviendas y del local"]
  N --> P
  O --> P
  P --> Q["Potencias: fórmula de HDD y CDD corregida con H"]
  H --> R["Potencias: fórmula de HDD y CDD actual"]
  Q --> S["Modelo de la simulación: un clima y una variante"]
  R --> S
  S --> T["EnergyPlus"]
  T --> U["Series y fila del resumen anual"]
```

### De las decisiones

Orden en que conviene decidir, con el número de cada pregunta. Una flecha indica que la segunda decisión depende de la primera.

```mermaid
flowchart TD
  Q24["24. Niveles de obra nueva"] --> Q25["25. Rehabilitaciones"]
  Q24 --> Q26{"26. ¿Valores según la zona del clima?"}
  Q26 -- sí --> Q27["27. Cómo se asigna la zona en España"]
  Q27 --> Q28["28. Climas del resto de Europa"]
  Q26 -- "no, zona fija" --> X["27 y 28 no hacen falta"]
  Q24 --> Q29["29. Capas de cada época o solo U"]
  Q29 --> Q30["30. Puentes térmicos"]
  Q24 --> Q31["31. Infiltración y ventilación"]
  Q24 --> Q32["32. Local comercial"]
  Q25 --> Q33["33. Dónde se implementa"]
  Q26 --> Q33
  Q33 --> Q34["34. Casos y orden"]
  Q30 --> Q35["35. Potencias"]
  Q31 --> Q35
  Q32 --> Q35
```

1. **Qué se simula** (24 y 25): los niveles y las rehabilitaciones fijan el tamaño de todo lo demás.
2. **Con qué valores** (26, 27 y 28): si los valores siguen a la zona del clima, hay que decidir cómo se asigna la zona, en España y fuera.
3. **Cómo se escribe en el modelo** (29 a 32): capas, puentes térmicos, aire y local comercial. De ellas depende cuánto cambia el coeficiente de pérdidas.
4. **Dónde vive el código** (33 y 34).
5. **Cómo se dimensiona** (35): depende de las cuatro anteriores, porque usa el coeficiente de pérdidas de cada variante.

## Implementación

Como los valores dependen de la zona del clima, la envolvente no se puede escribir una sola vez por variante: hay que escribirla para cada clima, igual que hoy las potencias.

| Opción | Cómo funciona | A favor | En contra |
| --- | --- | --- | --- |
| A. En cada caso | El paso de simulación de cada caso escribe el modelo de cada clima y cada variante, antes de fijar las potencias | Sigue el patrón de las potencias; ninguna parte depende de otra; una sola ejecución | El código y las tablas se copian en cada caso |
| B. Parte nueva `14_Envelope_Variants` | Escribe un modelo por variante y zona, como `13_HVAC_Variants`, y cada caso elige el suyo | El código está una vez | Dos ejecuciones; los casos leerían la salida de otra parte, que la regla de `10_Project.md` no permite hoy; 16 variantes × 6 zonas × 3 modelos base |
| C. Matriz de ejecuciones | Un fichero con una fila por clima y variante | Control total | 151 × 16 filas que mantener |

Con la opción A, cada caso tendría:

- **Configuración nueva**: una tabla de niveles (valores por nivel y zona), una de exigencias de rehabilitación (por versión y zona), una de capas (las construcciones de cada nivel) y una de variantes (nivel de partida, medidas, versión y `run`). Sus campos y rangos se propondrían al usuario antes de escribir el código que las lee.
- **Selección**: se simulan los climas con `run` = 1 por las variantes con `run` = 1. De inicio, solo Bilbao con `MODEL`, como hoy.
- **Columna nueva** `cte_zone` en `11_Weather_selection.csv`: `auto` o una zona escrita a mano.

Efectos:

- **Número de simulaciones.** Los 151 climas del caso 20 por 16 variantes son 2 416 simulaciones: unas 25 h con 4 a la vez y, con las series completas, unos 860 GB. No es para lanzarlo entero; la selección por `run` en las dos tablas lo acota.
- **Nombres de las salidas.** Los modelos, las series y las carpetas pasan a llamarse `<clima>__<variante>`. Con `MODEL` se conservaría el nombre actual.
- **`annual_summary.csv`.** Una fila por clima y variante. Columnas nuevas: la variante, la zona, SCI y SCV, las U de fachada, techo, suelo y ventana, el factor solar, la infiltración y el coeficiente de pérdidas H de una zona de vivienda y del local. Hacen falta dos letras nuevas para los nombres cortos (`U_` y `H_`), que hoy no están en `10_Project.md`.
- **Interfaz Shiny.** La pestaña de configuración ya edita cualquier fichero de `02_Config`, así que funciona sin cambios. Se podría añadir un formulario "Nueva variante de envolvente", como el de las variantes de climatización.
- **`13_HVAC_Variants`.** No cambia. Sus variantes siguen saliendo del modelo base.
- **Documentación y comprobaciones.** Un documento nuevo en `99_Readme/`, cambios en `README.md`, en `Model_Documentation.md` y en `90_Structure/Structure.md`, con permiso, y las tablas nuevas en `check_repository_config.csv`.

## Potencias

La decisión en vigor dimensiona con 33·√HDD, 5,5·HDD y 550·√CDD, ajustados con la envolvente actual. Para ver cuánto se rompe, se hicieron cinco simulaciones de prueba con Bilbao SWEC, fuera del repositorio, con la calefacción sin límite. Solo cambian la fachada, el techo, las ventanas y la infiltración; no llevan puentes térmicos y mantienen la ventilación del modelo.

| Envolvente de prueba | Fachada / ventana / infiltración | Calefacción de las viviendas | p99 por zona | H estimado | p99 del modelo × razón de H | Local: p99 de calefacción |
| --- | --- | --- | --- | --- | --- | --- |
| CTE 2019, zona C | 0,29 / 2,0 / 0,10 | 43 453 kWh, 16 kWh/m² | 718 W | 49 W/K | 779 W (+8 %) | 2,8 kW |
| Modelo actual | 0,51 / 2,0 / 0,20 | 66 268 kWh, 24 kWh/m² | 923 W | 58 W/K | – | 5,5 kW |
| 1960–1979 con ventanas del CTE 2019 | 1,34 / 2,1 / 0,16 | 107 906 kWh, 39 kWh/m² | 1 373 W | 75 W/K | 1 181 W (−14 %) | 8,1 kW |
| 1960–1979 | 1,34 / 5,7 / 0,40 | 172 367 kWh, 62 kWh/m² | 1 858 W | 111 W/K | 1 751 W (−6 %) | 13,3 kW |
| 1940–1959 | 2,27 / 5,0 / 0,50 | 214 531 kWh, 77 kWh/m² | 2 106 W | 130 W/K | 2 055 W (−2 %) | 16,5 kW |

- El modelo actual reproduce la calibración (923 W).
- Con 1 000 W por zona, que es lo que da hoy la fórmula en Bilbao, un edificio de 1960–1979 tendría la mitad de la potencia que necesita.
- La potencia necesaria de las viviendas es casi proporcional al coeficiente de pérdidas H de la zona (fachada, ventana, infiltración y ventilación): el error está entre −14 % y +8 % en este clima.
- En el local la calefacción cambia aún más (de 2,8 a 16,5 kW) y sigue al coeficiente de pérdidas sin la ventilación, porque su punta es el arranque de la mañana. La refrigeración cambia menos y al revés: baja de unos 12 a unos 8 kW con la envolvente antigua, que deja escapar el calor.

Propuesta: multiplicar cada coeficiente de la fórmula por la razón entre el H de la variante y el del modelo base, elevada a un exponente por sistema. El código calcularía H con las superficies del modelo y los valores de la variante. Los exponentes se ajustarían con una campaña de unas 60 simulaciones sin límite (5 variantes por 12 climas) y se validarían con otras distintas. Con `MODEL` la razón vale 1 y las potencias son las de hoy.

Esto cambia la decisión de `04_Consolidated_Decisions/20261125_HVAC_Capacities_From_Degree_Days.md`. Su texto nuevo se propondría, para aprobarlo, cuando la campaña dé los exponentes.

## Validación

1. **Sin regresión.** `MODEL` da el mismo resumen que hoy en los tres casos (caso 20 con Bilbao SWEC: 66 390 kWh, 6 349 zona-horas).
2. **Construcciones.** La U que EnergyPlus calcula para cada construcción escrita coincide con la de la tabla, con un 2 % de margen, en cada nivel y zona.
3. **Zonas.** Las zonas calculadas de los 100 ficheros españoles se comparan con las del anejo B; cada diferencia se revisa y, si hace falta, se fuerza.
4. **Orden y nivel de la demanda.** La calefacción baja de `PRE1940` a `CTE2019`, y cada rehabilitación queda entre su nivel de partida y el nivel de destino. `CTE2013` se compara con su límite de demanda (20 + 1 000/S kWh/m² en zona C) y la rehabilitación completa al CTE 2019 con su K de reforma. `NBE79` y `CTE2006` pueden quedar cerca: la ventilación mecánica y los puentes térmicos de 2006 compensan parte de su aislamiento.
5. **Potencias.** Con climas y variantes que no entraron en el ajuste, las viviendas quedan sin alcanzar la consigna entre el 1 y el 3 % de las zona-horas, que es el criterio de la decisión en vigor.
6. **EnergyPlus.** Ninguna simulación con errores graves; los avisos se cuentan como hoy.
7. **Rangos de las series.** Las potencias de calefacción suben hasta el doble o más; los rangos de `12_Output_variables.csv` que queden cortos se propondrían al usuario.
8. **Comprobaciones del repositorio** sin avisos.

Fases propuestas: diseño de las tablas y de las capas, con la comparación de zonas (sin simular); implementación en el caso 20 con las validaciones 1 y 2; campaña de potencias; validación 3 a 7 y documentación; copia a los casos 21 y 22.

## Preguntas

**24. Niveles de obra nueva.** Hay que fijar qué épocas cubre el catálogo. Cada nivel añade tablas, capas y simulaciones de ajuste.
- **A (recomendada):** los siete: `PRE1940`, `1940_1959`, `1960_1979`, `NBE79`, `CTE2006`, `CTE2013` y `CTE2019`. Cubre todo lo pedido, y un nivel más cuesta poco una vez hecho el mecanismo. `PRE1940` usaría la geometría actual (8 plantas, garaje, 25 % de huecos), que no es la de un edificio de esa época.
- **B:** seis, sin `PRE1940`. Evita ese anacronismo; se pierde el muro macizo, que es el de más inercia.
- **C:** los siete y un nivel `CTE2019_PLUS`, tipo Passivhaus, con recuperación de calor. Añade el extremo eficiente; ninguna norma española lo exige y obliga a modelar el recuperador.

**25. Rehabilitaciones.** Cualquier combinación de nivel, medidas y versión se podrá escribir en la tabla de variantes, pero solo las de la lista inicial se validan y entran en el ajuste de las potencias.
- **A (recomendada):** las nueve de "Rehabilitaciones propuestas". Cubre las parciales habituales (ventanas, fachada, cubierta) y las completas, con 16 variantes en total.
- **B:** solo las cuatro completas. Menos simulaciones; deja fuera las parciales, que la solicitud pide.
- **C:** la matriz completa: cada nivel anterior a 2006 con cada medida y cada versión, unas 60 variantes. Máxima variedad; el ajuste y la validación serían unas cuatro veces más largos.

**26. Valores según la zona.** Desde la NBE-CT-79 las exigencias dependen de la zona climática, y el edificio se simula con climas de todas las zonas.
- **A (recomendada):** cada simulación toma los valores de la zona de su clima, y la zona se puede forzar. Es lo que la norma exigiría en cada sitio, y forzando la zona se obtiene también la opción B. La consecuencia es que un mismo nivel es un edificio distinto en cada clima.
- **B:** una zona fija para todos los climas, por ejemplo la C del modelo. El edificio es el mismo en todas partes y solo cambia el clima, pero Burgos y Sevilla llevarían el aislamiento de Bilbao. Las preguntas 27 y 28 no harían falta.

**27. Zona de los climas españoles.** Solo si la 26 es A. Hay que decidir de dónde sale la zona de cada fichero.
- **A (recomendada):** de las severidades SCI y SCV calculadas con el fichero, con una columna `cte_zone` en la selección de climas para forzarla. Es automático y dio C1 con los dos ficheros de Bilbao. El riesgo son las horas de sol de los ficheros ERA5, poco fiables; la comparación con el anejo B lo vigila.
- **B:** del anejo B, escrita a mano en `cte_zone` para cada fichero. Es la zona oficial; son unos 110 ficheros entre los tres casos, y la altitud de las cabeceras no sirve (298 m en Bilbao SWEC).
- **C:** de los grados-día en base 15 que ya se calculan, con umbrales propios. Es lo más simple, pero no es el método del CTE y la zona de verano necesitaría otra regla.

**28. Climas del resto de Europa.** Solo si la 26 es A. Hay 51 años tipo europeos en los casos 20 y 22, y 10 de las 20 ubicaciones del caso 21.
- **A (recomendada):** el catálogo español, con la zona equivalente por severidad; lo más frío que la zona E usa la E. Un solo catálogo y la misma regla para todos. El resultado es un edificio español trasladado: en Helsinki, la zona E queda por debajo de la práctica local, y los niveles antiguos no llevan aislante en ningún clima.
- **B:** las variantes solo se simulan con climas españoles; los europeos, solo con `MODEL`. Sin traslados; se pierde la mitad del caso 21.
- **C:** las normas de cada país y época. Es lo más realista y un trabajo muy grande (unos 30 países por 6 épocas); no se recomienda ahora.

**29. Construcciones.** Hay que decidir cómo se escribe cada nivel en el modelo.
- **A (recomendada):** las capas de cada época, con el espesor de aislante que da la U del nivel y de la zona, y sin los valores de fachada ventilada donde no la hay. Cambian la U, la inercia y la posición del aislante, que es lo que da forma a las series. Pide una tabla de capas y más validación.
- **B:** las capas actuales, cambiando solo espesores y los valores de la ventana. Es rápido, pero todos los niveles comparten la inercia y la fachada ventilada, y sin aislante la fachada actual se queda en 1,5 W/m²K: para llegar a 2,3 habría que cambiar también el ladrillo.

**30. Puentes térmicos.** El modelo no los tiene, y en una fachada con el aislante en la cámara pueden pesar más que el propio muro. Con la 29 B solo valen las opciones A y B.
- **A (recomendada):** un aumento equivalente de la U de la fachada por nivel. Es simple y recoge por qué aislar por fuera rinde más que rellenar la cámara. No representa la temperatura de cada puente.
- **B:** no incluirlos, como hoy. `NBE79` y `CTE2006` perderían del orden de un 30 % menos de calor que un edificio real, y habría menos diferencia entre aislar por dentro y por fuera.
- **C:** superficies propias para frentes de forjado y pilares. Es lo más fiel; cambia la geometría de las 60 fachadas y de sus ventanas.

**31. Infiltración y ventilación.** Hoy el 58 % de las pérdidas de una zona de vivienda son aire, así que esta decisión pesa tanto como las U.
- **A (recomendada):** las dos según la época: infiltración por el anejo H y ventilación natural antes de 2006 (0,63 ren/h en total), mecánica constante en `CTE2006` y `CTE2013`, y la actual en `CTE2019`. Es lo realista, y un cambio de ventanas reduce la infiltración. Hay que modelar y validar dos formas de ventilar nuevas.
- **B:** infiltración según la época y la ventilación mecánica actual en todos los niveles. Más simple; un edificio de 1960 tendría ventilación mecánica y cerca de 0,9 ren/h en total, y su calefacción saldría alta.
- **C:** todo como hoy. Solo cambian muros y ventanas: aísla el efecto de la transmisión y es lo menos realista.

**32. Local comercial.** Comparte fachada con el edificio y sus dos sistemas se dimensionan aparte.
- **A (recomendada):** sigue el nivel del edificio en fachada, ventanas, suelo e infiltración, y conserva su ventilación y sus horarios. El edificio es coherente. Su calefacción necesaria pasa de 5,5 a 16,5 kW en la prueba de 1940–1959, así que sus fórmulas también se reajustan.
- **B:** se queda como en el modelo base en todas las variantes. Menos cambios y solo se reajustan las viviendas; el edificio mezcla dos épocas, aunque un local reformado en un edificio antiguo también existe.

**33. Dónde se implementa.** Depende de la 25 y la 26: con valores por zona, el modelo se escribe para cada clima.
- **A (recomendada):** en cada caso, en el paso de simulación, con sus tablas y funciones. Sigue el patrón de las potencias y ninguna parte depende de otra. El código y las tablas se copian en cada caso.
- **B:** una parte nueva `14_Envelope_Variants` que escribe los modelos y que los casos leen. El código está una vez; hay dos ejecuciones y habría que cambiar la regla de `10_Project.md` de que las partes no comparten nada salvo los climas.
- **C:** un fichero con una fila por clima y variante. Control total; un fichero muy largo que mantener.

**34. Casos y orden.** Depende de la 33.
- **A (recomendada):** primero el caso 20, hasta validarlo; después se copia a los casos 21 y 22. Cada corrección se hace una sola vez. Los casos 21 y 22 tardan más en tener variantes.
- **B:** los tres casos a la vez. Todo disponible antes; cada corrección de la validación se hace tres veces.
- **C:** solo el caso 20. Es lo que menos código pide; los años reales y la ocupación estocástica se quedan con la envolvente actual.

**35. Potencias.** Depende de la 30, la 31 y la 32. Las fórmulas en vigor valen para la envolvente actual; en las pruebas de Bilbao la potencia necesaria por zona va de 718 a 2 106 W.
- **A (recomendada):** corregir cada coeficiente con la razón del coeficiente de pérdidas H de la variante al del modelo base, con un exponente por sistema ajustado en unas 60 simulaciones. Vale para cualquier variante y zona, y `MODEL` conserva las potencias de hoy. Hay que cambiar el texto de la decisión consolidada, que se propondría tras el ajuste.
- **B:** una tabla de tres coeficientes por variante, cada uno con su ajuste (unas 190 simulaciones, y otras 12 por cada variante nueva). Es lo más preciso para cada variante; no cubre las que añada el usuario, y con valores por zona una variante no es un único edificio.
- **C:** que EnergyPlus dimensione con días de diseño, como la variante 05 de `13_HVAC_Variants`. Sin ajuste; abandona el criterio del percentil 99 y la decisión en vigor, y necesita los días de diseño de cada clima.
- **D:** dejar las potencias como hoy. Las variantes antiguas no alcanzarían la consigna buena parte del invierno; solo serviría para representar edificios mal calefactados.

## Fuentes

1. CTE, Documento Básico HE, versión de 2019 con las modificaciones hasta el 14 de junio de 2022: <https://www.codigotecnico.org/pdf/Documentos/HE/DBHE.pdf>. Tablas 3.1.1.a, 3.1.1.b, 3.1.2, 3.1.3.a, 3.1.3.b y 3.2; anejos B, E y H. Versión con comentarios: <https://www.codigotecnico.org/pdf/Documentos/HE/DccHE.pdf>.
2. Documento Básico HE de 2013, Orden FOM/1635/2013, BOE de 12 de septiembre de 2013: <https://www.boe.es/boe/dias/2013/09/12/pdfs/BOE-A-2013-9511.pdf>. Sección HE1, tablas 2.1, 2.3, 2.4 y 2.5 y apartado 2.2.2.1; apéndices B y E.
3. Documento Básico HE de 2006, Real Decreto 314/2006, BOE de 28 de marzo de 2006, sección HE1, tabla 2.2. Sus valores se han tomado del edificio de referencia de la fuente 4 (tablas 23 a 32), que los reproduce, y de la fuente 10. El ámbito de aplicación a las reformas se cita de memoria y se contrastaría con el BOE en el diseño.
4. Condiciones técnicas de los procedimientos para la evaluación de la eficiencia energética de los edificios, Ministerio para la Transición Ecológica y Ministerio de Fomento, febrero de 2020. Copia consultada: <https://www.certificadosenergeticos.com/wp-content/uploads/2020/03/1-Condiciones_tecnicas_procedimientos_para_evaluacion_eficiencia_energetica.pdf>. Renovación de aire por defecto (0,63 ren/h), permeabilidad de fachadas y de ventanas por clase, edificio de referencia y puentes térmicos (tabla 29).
5. Documento descriptivo climas de referencia, Ministerio de Fomento, febrero de 2017: <https://www.codigotecnico.org/pdf/Documentos/HE/20170202-DOC-DB-HE-0-Climas%20de%20referencia.pdf>. Apéndice B: severidades climáticas e intervalos de las zonas.
6. NBE-CT-79, Real Decreto 2429/1979, BOE de 22 de octubre de 1979: <https://www.boe.es/boe/dias/1979/10/22/pdfs/A24524-24550.pdf>. Transcripción: <https://w3.ual.es/Depar/proyectosingenieria/descargas/Normas_Edificacion/NBE-CT-79.pdf>. Artículos 4, 5, 13 y 20. Las tablas son imágenes en las dos copias; los valores de la tabla 2 se han contrastado con una fuente secundaria.
7. TABULA/EPISCOPE, Catálogo de tipología edificatoria residencial, ámbito España, Instituto Valenciano de la Edificación: <https://episcope.eu/fileadmin/tabula/public/docs/brochure/ES_TABULA_TypologyBrochure_IVE.pdf>. Fichas de bloque en altura ES.ME.AB.01 a 06 y tabla de soluciones constructivas por época.
8. Feijó-Muñoz y otros (2019), "Airtightness of residential buildings in the Continental area of Spain", Building and Environment 148: <https://repositorioinstitucional.ceu.es/bitstream/10637/14600/1/Airtightness_Feijo_et_al_Buil_Env_2019.pdf>. Y la tesis de I. Poza-Casado, Universidad de Valladolid, 2021, con 401 viviendas.
9. CTE, Documento Básico HS, sección HS3, versiones de 2006 y de 2017 (Orden FOM/588/2017). Citado de memoria; los caudales se tomarían del texto en el diseño.
10. Rockwool, "CTE Plus", con los valores de 2006 por zona y las ventanas habituales en bloque: <https://www.rockwool.com/syssiteassets/rw-es/herramientas/biblioteca-de-documentos/normativa-de-la-edificacion-nacional/cte-plus.pdf>.

No se han consultado todavía el Catálogo de Elementos Constructivos del CTE (IETcc), del que saldrían las capas de cada época, ni el documento de apoyo DA DB-HE/3, del que saldrían los puentes térmicos. Se usarían en la fase de diseño.
