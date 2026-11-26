# Decisiones sobre las calidades constructivas

Respuestas del usuario a las preguntas de `20261126_Propuesta_Calidades_Constructivas.md`.

- **24A:** siete niveles de obra nueva: `PRE1940`, `1940_1959`, `1960_1979`, `NBE79`, `CTE2006`, `CTE2013` y `CTE2019`.
- **25B, modificada:** las rehabilitaciones son tres paquetes acumulativos: `W` (ventanas), `W+F` (ventanas y fachada) y `W+F+R` (ventanas, fachada y cubierta). Las demás combinaciones (solo fachada, solo cubierta, suelo) no tienen sentido práctico y no se incluyen.
- **26A:** cada simulación toma los valores de la zona CTE de su clima, y la zona se puede forzar.
- **27B:** la zona de cada clima español sale del anejo B del DB-HE (provincia y altitud) y se escribe a mano en una columna `cte_zone` de la selección de climas.
- **25.1B:** los tres paquetes se aplican a los cuatro niveles anteriores al CTE (`PRE1940`, `1940_1959`, `1960_1979` y `NBE79`), cada uno con las exigencias de reforma del CTE 2006, del 2013 y del 2019: 36 rehabilitaciones. Los edificios sin reformar se mantienen: son los siete niveles de obra nueva. En total, 43 variantes, además de `MODEL`.
- **28C:** los climas del resto de Europa toman las calidades de las normas de su propio país y época, no las españolas. Afecta a 36 países (51 años tipo en los casos 20 y 22) y a 10 de las 20 ubicaciones del caso 21.
- **29A, con redondeo:** cada época lleva sus propias capas. Los espesores (del aislante y de las demás capas) y las calidades se redondean a cifras enteras; la U resultante es la de la capa redondeada.

Pendiente: las preguntas 28.1, 29.1 y 30 a 36.
