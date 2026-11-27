# Estado de la fase 2 de las calidades constructivas

Resumen de la fase 2 (implementación en el caso 20, ajuste de potencias, validación y documentación) del plan de calidades constructivas. Aplica las decisiones 24 a 64 de `20261126b_Decisiones_Calidades_Constructivas.md`. Sustituye como estado a `20261127b_Estado_Calidades_Constructivas.md`, que queda como estaba.

## Hecho

- **Configuración del caso 20.** Las tablas de la fase 1c son ya ficheros de configuración: `14_Envelope_variants.csv` (selección con `run`; solo `MODEL` activa), `15_Envelope_general.csv`, `16_` a `20_` (España), `21_` a `26_` (otros países) y `27_Envelope_field_ranges.csv` (tipos y rangos aprobados en 50A y 62A). `11_Weather_selection.csv` tiene `cte_zone` y `envelope_source`. Las tablas solo documentales (normas recientes, niveles recientes, ventanas de TABULA, zonas CTE) están en `99_Readme/20_Residential_Building/Envelope_Sources/`.
- **Tablas derivadas.** No se guardan: el código calcula las U, las rehabilitaciones y el coeficiente H. Las U de los 42 niveles españoles, las 72 rehabilitaciones españolas y los 154 niveles de otros países reproducen las del borrador. En 13 de las 176 rehabilitaciones de otros países el aislante difiere en 1 cm, porque el borrador redondeaba la U antes de calcular el espesor; el código aplica la regla exacta (la menor cifra entera de centímetros que no supera el límite).
- **Código.** Un guion nuevo, `03_envelope_variants.R`, forma la matriz clima × variante y escribe el modelo de cada ejecución; los guiones de simulación y resultados pasan a ser `04_` y `05_`. Funciones nuevas, una por fichero: `read_idf_fields`, `compute_zone_geometry`, `validate_config_table`, `validate_envelope_tables`, `resolve_envelope_source`, `build_layer_set`, `add_layer_insulation`, `apply_thermal_bridge`, `build_envelope_variant`, `write_envelope_variant` y `compute_heat_loss_coefficients`. `compute_hvac_capacities` lleva la corrección por H.
- **Nombres.** Cada ejecución se llama `<clima>__<variante>`; `MODEL` conserva el nombre del clima. `annual_summary.csv` gana `weather`, `envelope_variant`, `cte_zone`, `envelope_source`, `H_apt_W_K` y `H_ret_W_K`.
- **Pares que no aplican.** Una rehabilitación del CTE solo se aplica a climas con los niveles españoles, y una de TABULA (`usual`, `advanced`) solo a los demás; un clima sin fuente conocida solo se simula con `MODEL`. Esos pares se saltan y la consola dice por qué (pregunta 67).
- **Interfaz Shiny.** Ya editaba cualquier fichero de `02_Config` como texto, así que funcionaba sin cambios. Se ha añadido en la pestaña del caso 20 una lista de variantes con casillas y un botón que escribe la columna `run`.
- **Documentación.** Readme nuevo `99_Readme/20_Residential_Building/Envelope_Variants.md` con la justificación de cada elección, sus fuentes y lo no verificado; actualizados `Simulation.md`, `Model_Documentation.md`, `Shiny_Interface.md`, `README.md` y `90_Structure/Structure.md`.

## Ajuste de las potencias (35A)

60 simulaciones anuales sin límite de potencia: 12 climas (Bilbao, Sevilla, Burgos, Madrid, Almería, Las Palmas, Helsinki, Berlín, París, Roma, Atenas y Varsovia), cada uno con `MODEL` y 4 variantes repartidas entre niveles, rehabilitaciones españolas y de TABULA. Se compara el percentil 99 de la carga horaria de cada sistema con el de `MODEL` en el mismo clima.

| Sistema | Exponente | R² (log) | Error típico (log) | Peor caso |
| --- | --- | --- | --- | --- |
| Calefacción de cada zona de vivienda | 1,01 | 0,94 | 0,09 | ±23 % |
| Calefacción del local | 1,09 | 0,56 | 0,41 | Sevilla: se queda en un tercio de lo necesario |
| Refrigeración del local | 0 (sin corrección) | ajuste −0,36 con R² < 0 | 0,38 sin corrección | −18 % sin corrección |

- La vivienda sigue a H casi en proporción.
- El local tiene su punta de calefacción en el arranque de la mañana. En clima suave el modelo apenas la necesita (1,2 kW de p99 en Sevilla) y una envolvente antigua necesita 7 a 12 kW: un exponente único no sirve. Una forma aditiva, potencia = fórmula + k·(H − H_base) con k = 14,7 K, ajusta mucho mejor (error típico 0,16, peor caso −30 %) (pregunta 65).
- La refrigeración del local no muestra relación clara con H. Se deja sin corrección.

Los exponentes están en `13_HVAC_Sizing.csv`. Con `MODEL` la razón es 1 y las potencias son las de hoy.

## Validación

- **(a) Sin regresión.** `MODEL` con Bilbao SWEC escribe un modelo idéntico byte a byte al anterior y da el mismo resumen: 66 390 kWh de calefacción residencial y 6 349 zona-horas sin atender.
- **(b) U de las construcciones.** En 30 ejecuciones con variantes, la U sin películas que da EnergyPlus (resumen de envolvente de `eplustbl.htm`) para fachada, techo, suelo y ventana coincide con la de las tablas con un error máximo del 0,31 % (redondeo del informe); el factor solar, con 0,002.
- **(c) Variantes con potencias corregidas.** 35 ejecuciones: 5 climas (Bilbao, Burgos, Sevilla, Helsinki, Milán) × `MODEL` y 6 variantes. Ninguna falla; una (Sevilla, `1960_1979_W+F_CTE2019`) tiene 3 errores graves de convergencia del calentamiento previo, el mismo aviso que ya daba el modelo en climas suaves.

Zona-horas de vivienda bajo consigna, en % (y calefacción residencial en MWh):

| Variante | Bilbao | Burgos | Sevilla | Helsinki (SWE) | Milán (ITA) |
| --- | --- | --- | --- | --- | --- |
| `MODEL` | 1,29 (66) | 0,74 (145) | 0,50 (26) | 1,56 (246) | 0,80 (95) |
| `PRE1940` | 1,37 (182) | 0,69 (349) | 1,42 (79) | 1,35 (227) | 2,18 (168) |
| `1960_1979` | 0,86 (145) | 0,77 (283) | 1,03 (62) | 0,77 (209) | 1,42 (152) |
| `NBE79` | 0,47 (71) | 0,78 (150) | 0,51 (27) | 1,43 (157) | 0,98 (95) |
| `CTE2013` | 1,27 (69) | 1,05 (141) | 0,76 (34) | 0,72 (202) | 0,83 (98) |
| `CTE2019` | 0,55 (48) | 0,61 (92) | 0,33 (21) | 0,96 (137) | 1,32 (60) |
| `1960_1979_W+F_CTE2019` / `_advanced` | 2,10 (55) | 2,34 (110) | 0,64 (24) | 2,87 (98) | 2,94 (63) |

- Viviendas: de 0,3 a 2,9 %, como `MODEL` en los mismos climas (0,5 a 1,6 %). Varias quedan por debajo del 1 %, también `MODEL`: el redondeo a 500 W ya lo daba antes.
- Orden de la calefacción: baja de `PRE1940` a `CTE2019` en todos los climas. `NBE79` pierde menos que `CTE2006` por diseño (ventilación mecánica de 48 l/s): en Bilbao, `NBE79` 71 MWh y `CTE2006` 104 MWh (ejecución aparte). En Helsinki (tipología sueca) `CTE2013` gasta más que `NBE79` (202 frente a 157 MWh) por la misma razón.
- Local: hasta unas 600 h bajo la consigna de calefacción (el modelo tiene de 50 a 200) en climas suaves y en variantes muy aisladas de climas fríos; en Helsinki las variantes aisladas superan además la consigna de refrigeración hasta unas 600 h, porque la refrigeración no se corrige (preguntas 65 y 66).
- **(d) Tiempo.** Una ejecución sola (Bilbao, `CTE2006`), de principio a fin: 225 s. Las 35 con 3 a la vez: 67 min (unos 1,9 min por ejecución).

## Lo que queda

- Fase 3: copiar lo validado a los casos 21 y 22.
- Las preguntas 65 a 67 y la aprobación de los textos de decisión propuestos.

## Incoherencias encontradas

1. **Rehabilitaciones de otros países.** 13 de 176 difieren en 1 cm del borrador (redondeo de la U en el borrador). Se aplica la regla exacta.
2. **Aislante de techo de otros países.** El borrador calculaba con λ 0,036 pero declaraba lana mineral (0,04). Se usa `Attic_Slab_Insulation` (0,036) del catálogo español en todos los países, que reproduce los valores del borrador.
3. **Rangos.** `bridge_etics` tenía 0–50 en el borrador (errata); se ha puesto 0–1, como `facade_bridge`. `envelope_source` solo admitía `ITA_D`/`ITA_C`; se acepta cualquier tipología con niveles, comprobada contra la tabla.
4. **Parámetros generales.** Se han quitado de la configuración los que el código no usa (altura libre, aire total natural, permeabilidades de referencia, caudal por vivienda, fracción y absorción del marco, coeficiente de convección ventilada); su derivación queda en los comentarios y en el readme. Se han añadido `ventilated_roughness`, `layer_thermal_absorptance`, `layer_solar_absorptance`, `layer_roughness` y los nombres de los objetos del modelo; no estaban en la lista aprobada.
5. **Ventilación del modelo en H.** H usa la ventilación con todos los ocupantes presentes (26,5 W/K); la fase 1 usaba la media (24,8). H del modelo: 59,8 W/K (58 en la fase 1).
6. **Borradores.** Las cabeceras de bloque de varias tablas estaban todas antes de la cabecera; se han reordenado al convertirlas.
7. **Decisión de potencias.** Dice que la saturación prevista es del 1–3 %; con el modelo base ya hay climas por debajo del 1 % (Sevilla 0,5, Burgos 0,7).

## Preguntas

**65. Forma de la corrección de la calefacción del local.** La 35A fija potencia = fórmula · (H/H_base)^n. En el local no ajusta: en Sevilla da un tercio de lo necesario y en climas fríos sobra.
- **A (recomendada):** forma aditiva para la calefacción del local: potencia = fórmula + k·(H − H_base), con k ≈ 15 K ajustado en las mismas 60 simulaciones. Error típico 0,16 frente a 0,41. Cambia la 35A y la decisión de potencias; es un cambio pequeño en el código.
- **B:** mantener la 35A con n = 1,09. Sin cambios; el local de las variantes antiguas en clima suave queda mal atendido (hasta unas 300 h más bajo consigna).
- **C:** forma aditiva también en las viviendas (k ≈ 17 K, error típico 0,11 frente a 0,09). No mejora las viviendas; solo daría una regla única.

**66. Refrigeración del local.** El ajuste no muestra relación con H y se ha dejado sin corrección, pero en Helsinki las variantes aisladas quedan hasta 600 h por encima de la consigna.
- **A (recomendada):** unas 15 simulaciones más sin límite en climas fríos con variantes aisladas, y decidir con ellas. Es poco tiempo (unos 30 min) y evita fijar una regla con pocos datos.
- **B:** dejarla sin corrección. Sin trabajo; el local de variantes aisladas en climas fríos se sobrecalienta algo.
- **C:** usar el exponente ajustado (−0,36). Mejora esos casos; en el ajuste empeora otros (hasta +56 % de error).

**67. Rehabilitaciones que no aplican al clima.** Hoy una rehabilitación del CTE con un clima extranjero (o de TABULA con uno español) no se simula.
- **A (recomendada):** dejarlo así. Cada rehabilitación sigue la norma de su país; la consola lo dice.
- **B:** equivalencias: `CTE2006` y `CTE2013` → `usual`, `CTE2019` → `advanced` fuera de España. Toda variante se simula en todo clima; la equivalencia es de criterio propio.

## Textos de decisión propuestos

Para `04_Consolidated_Decisions/20261125_HVAC_Capacities_From_Degree_Days.md` (añadir al final; pendiente de la 65):

> In case 20, the capacity of each system also follows the envelope variant simulated: before the round-up, the degree-day formula is multiplied by (H / H_base)^n, where H is the heat loss coefficient that the code computes from the model of the run and H_base that of the model as it is written (apartment zone: facade with its thermal bridges, window, infiltration and outdoor air with every occupant present; retail unit: facade, windows and infiltration, without its ventilation and the floor over the garage). The exponents, fitted on the 99th percentile of the hourly load of 60 annual runs without capacity limits (12 climates, the model and four variants in each), are n = 1.01 for the heating of each apartment zone, 1.09 for the heating of the retail unit and 0 for its cooling, which shows no clear relation with H. With the variant `MODEL` the ratio is 1 and the capacities are exactly those of the degree-days. Cases 21 and 22 apply the same correction when they get envelope variants.

Decisión nueva propuesta, `04_Consolidated_Decisions/20261127_Envelope_Variants.md`:

> Case 20 is simulated with every selected weather file and every selected envelope variant (`14_Envelope_variants.csv`); by default only `MODEL`, the model as it is written, whose runs keep the name of the weather file and give the same results as before. The other runs are named `<weather file>__<variant>`. A Spanish weather file takes the Spanish level of the winter zone of its `cte_zone`; a weather file of another country takes the TABULA typology of its country or of its `envelope_source`. A retrofit to a version of the CTE applies only to the weather files with the Spanish levels, and a retrofit of TABULA only to the others; the other pairs are not simulated. Retrofits add only what the rule asks (whole centimetres, nothing when the element already complies). The insulation is always outside. Thermal bridges are an equivalent conductivity of the layer of largest resistance. `NBE79` losing less heat than `CTE2006` is intended: it comes from the mechanical ventilation of 2006. The derived values (U-values, retrofits, H) are computed by the code, not stored.

## Texto propuesto para `10_Project.md`

En "Variables and units", la lista de letras iniciales:

> Short names start with a letter for the magnitude: `T_` temperatures, `Q_` heat flows, `P_` electric power, `G_` solar irradiance, `H_` heat loss coefficients, `t_` times, `ach_` air change rates, `f_` fractions.

En "Folders", tras la frase de `20_Residential_Building/`:

> Case 20 can also be simulated with envelope variants (levels of other periods and retrofits, with Spanish or TABULA values), configured in its `02_Config/14_Envelope_variants.csv` to `27_Envelope_field_ranges.csv`; the tables that document their sources are in `99_Readme/20_Residential_Building/Envelope_Sources/`.
