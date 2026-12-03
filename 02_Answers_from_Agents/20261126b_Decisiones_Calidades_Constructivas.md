# Decisiones sobre las calidades constructivas

Respuestas del usuario a las preguntas de `20261126_Propuesta_Calidades_Constructivas.md`.

- **24A:** siete niveles de obra nueva: `PRE1940`, `1940_1959`, `1960_1979`, `NBE79`, `CTE2006`, `CTE2013` y `CTE2019`.
- **25B, modificada:** las rehabilitaciones son tres paquetes acumulativos: `W` (ventanas), `W+F` (ventanas y fachada) y `W+F+R` (ventanas, fachada y cubierta). Las demás combinaciones (solo fachada, solo cubierta, suelo) no tienen sentido práctico y no se incluyen.
- **26A:** cada simulación toma los valores de la zona CTE de su clima, y la zona se puede forzar.
- **27B:** la zona de cada clima español sale del anejo B del DB-HE (provincia y altitud) y se escribe a mano en una columna `cte_zone` de la selección de climas.
- **25.1B:** los tres paquetes se aplican a los cuatro niveles anteriores al CTE (`PRE1940`, `1940_1959`, `1960_1979` y `NBE79`), cada uno con las exigencias de reforma del CTE 2006, del 2013 y del 2019: 36 rehabilitaciones. Los edificios sin reformar se mantienen: son los siete niveles de obra nueva. En total, 43 variantes, además de `MODEL`.
- **28C:** los climas del resto de Europa toman las calidades de las normas de su propio país y época, no las españolas. Afecta a 36 países (51 años tipo en los casos 20 y 22) y a 10 de las 20 ubicaciones del caso 21.
- **29A, con redondeo:** cada época lleva sus propias capas. Los espesores (del aislante y de las demás capas) y las calidades se redondean a cifras enteras; la U resultante es la de la capa redondeada.
- **30A:** los puentes térmicos se representan con un aumento equivalente de la U de la fachada en cada nivel.
- **Aislamiento por fuera:** todas las soluciones de aislamiento, de obra nueva y de rehabilitación, van por el exterior (fachada con aislamiento exterior continuo, cubierta con el aislante sobre el forjado). Por eso el aumento de U por puentes térmicos es el de aislamiento exterior continuo (del orden de 0,2 W/m²K) en todos los niveles aislados, y el de muro sin aislar (de 0,2 a 0,3 W/m²K) en los niveles sin aislante.
- **32A:** el local comercial sigue el nivel del edificio en fachada, ventanas, suelo e infiltración, y conserva su ventilación y sus horarios. Sus fórmulas de potencia se reajustan también.
- **33A:** se implementa en cada caso, en el paso de simulación, con sus propias tablas y funciones; ninguna parte depende de otra.
- **30.1A:** las fachadas aisladas llevan SATE con revoco en las rehabilitaciones y en `NBE79`, `CTE2006` y `CTE2013`; solo `CTE2019` lleva fachada ventilada con aplacado, como el modelo actual.
- **31A:** la infiltración y la ventilación siguen la época: infiltración por el anejo H del DB-HE; ventilación natural antes de 2006 (0,63 ren/h en total), mecánica constante en `CTE2006` y `CTE2013`, y la actual en `CTE2019`. Un cambio de ventanas reduce la infiltración.
- **28.1A:** las calidades de los países europeos salen de las tipologías nacionales de TABULA/EPISCOPE, llevando sus periodos a las épocas más próximas del catálogo. Los países sin TABULA toman los valores del país vecino o más parecido que la tenga. En esos países, las rehabilitaciones usan los dos niveles de TABULA («habitual» y «avanzada») en lugar de las versiones del CTE.
- **29.1A:** los espesores se redondean a centímetros enteros, hacia arriba, para no superar la U exigida. Las conductividades y las U de las ventanas toman su valor de catálogo.
- **34A:** primero el caso 20, hasta validarlo; después se copia a los casos 21 y 22.
- **35A:** cada coeficiente de potencia se corrige con la razón entre el coeficiente de pérdidas H de la variante y el del modelo base, con un exponente por sistema ajustado en unas 60 simulaciones. La decisión consolidada de las potencias se actualizará tras el ajuste, con un texto que el usuario apruebe.
- **36A:** se corrige `Model_Documentation.md`: el coeficiente de convección fijo se aplica a 60 superficies, no a 64.

## Respuestas a los datos de la fase 1

Respuestas a las preguntas 37 a 54 de `20261126c_Datos_Calidades_Constructivas.md`.

- **37B:** los ficheros SWEC, que representan una ciudad, llevan la zona de esa ciudad (Valencia `B3`, Granada `C3`; Toledo y Ourense también la de la ciudad). Los demás ficheros llevan la zona que da la altitud de su estación.
- **38A:** los países sin tipología en TABULA toman la del país asignado en la tabla «Fuente de cada país»; Lisboa `B2`, Oporto `C1` y Andorra `E1`.
- **39C:** cada país lleva capas propias por época y elemento, no las españolas.
- **40:** para las épocas recientes de otros países (después del último edificio de TABULA) se buscan fuentes documentales alternativas antes de decidir.
- **41B:** la infiltración de otros países se calcula por el anejo H, como en España, con la permeabilidad de la época.
- **42A:** puentes térmicos de 0,05 W/m²K en `CTE2019` y 0,25 en los demás niveles aislados. Modifica la decisión «Aislamiento por fuera» para `CTE2019`.
- **43A:** puentes térmicos de 0,20 en `PRE1940`, 0,25 en `1940_1959` y 0,30 en `1960_1979`.
- **44A:** el aumento de U se escribe como conductividad equivalente del aislante, o de la hoja principal si no hay aislante; los espesores no cambian.
- **45A:** aireación constante igual en todas las variantes con ventilación natural (0,19 l/s·m²); al cambiar las ventanas baja el aire total.
- **46A:** ventilación mecánica de `CTE2006` y `CTE2013` para un piso de 3 dormitorios, 2 baños y cocina: 48 l/s constantes por vivienda.
- **47A:** se añaden dos ventanas fuera del catálogo: 1,6 W/m²K (calculada con vidrio y marco del CEC) y 1,4 W/m²K (argón, sin verificar).
- **48A:** las rehabilitaciones ponen solo lo que pide la norma; 0 cm si el elemento ya cumple.
- **49B:** el forjado entre el local y las viviendas no cambia en ningún nivel.
- **50A:** los tipos y rangos de los campos son los propuestos.
- **51A:** absorción solar 0,6 en el enfoscado antiguo y 0,4 en el revoco del SATE, con la convección exterior que calcula EnergyPlus.
- **52A:** en la rehabilitación avanzada de TABULA se toma el mejor de los dos valores cuando la publicada es peor que la habitual.
- **53A:** las rehabilitaciones según el CTE 2013 usan el más exigente entre su tabla 2.3 y el edificio de referencia.
- **54A:** `Model_Documentation.md` da las dos U de la fachada: 0,51 con la resistencia exterior normal y 0,49 con el coeficiente que fija el modelo.

## Respuestas a las capas por país y las épocas recientes

Respuestas a las preguntas 55 a 62 de `20261126d_Capas_Paises_y_Epocas_Recientes.md`.

- **55A:** los ficheros SWEC llevan la zona del anejo B de 2019 con la altitud de la capital de su anejo G: Girona `C2`, Zaragoza `C3`, Toledo `D3`, Ourense `C3`, Valencia `B3` y Granada `C3`.
- **56A:** en otros países, las capas reproducen la U de la construcción de mayor superficie de cada elemento de TABULA, no la media del edificio.
- **57A:** en los elementos sin aislante de otros países, la conductividad del relleno o de la hoja principal se calibra para dar la U de TABULA, entre 0,3 y 3 veces el valor de catálogo; si no llega, se deja en el límite y se marca. Modifica la decisión 29.1A fuera de España.
- **58C:** en otros países el aislamiento también va siempre por fuera, como en España; los puentes térmicos son los españoles (0,25 W/m²K, y 0,05 en `CTE2019`).
- **59A:** la permeabilidad de otros países es la de las zonas frías españolas en todas las tipologías.
- **60A:** en los niveles recientes de otros países, cada elemento toma el menor valor entre el último edificio de TABULA y la norma del periodo. Las normas citadas de memoria se contrastan en su texto antes de implementarlas.
- **61A:** en los niveles recientes, Milán lleva la zona E, Roma la D y Nápoles la C del decreto italiano de 2015.
- **62A:** los tipos y rangos de los campos nuevos son los propuestos.
- **Documentación:** el readme debe justificar con claridad cada elección: fuentes, reglas, valores y lo que no está verificado.

## Respuestas al cierre de los datos

Respuestas a las preguntas 63 y 64 de `20261127_Cierre_Datos_Calidades_Constructivas.md`.

- **63A:** en los dos niveles recientes de Suecia (y de Finlandia, que toma su tipología), cada elemento toma el valor de Noruega (TEK17) cuando es menor que el de TABULA. Es una excepción a la regla 60A.
- **64A:** una columna nueva `envelope_source` en `11_Weather_selection.csv` dice qué tipología lleva cada fichero: `-` para la de su país, y `ITA_D` o `ITA_C` en los ficheros de Roma y Nápoles.

Con esto quedan decididos todos los datos de la fase 1.
