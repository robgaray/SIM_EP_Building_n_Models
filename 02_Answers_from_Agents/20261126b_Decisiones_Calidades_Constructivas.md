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

Todas las preguntas están contestadas. La implementación empieza cuando el usuario lo indique.
