# Estado: potencias dimensionadas por presimulación (caso 20)

Fecha: 2026-12-03. Rama `ccr-8ccea19d-gt7hq5`. Sustituye, para el dimensionado de potencias, al estado de `20261127c_Estado_Fase2_Calidades_Constructivas.md` y recoge lo decidido en `20261203_Decisiones_Fase2_Calidades_Constructivas.md`.

## Qué se ha hecho

- Nuevo modo `pre_simulation` en `20_Residential_Building/02_Config/13_HVAC_Sizing.csv`, por defecto en los tres sistemas. Cada ejecución (fichero climático × variante de envolvente, `MODEL` incluido) se simula primero sin límites de potencia (`NoLimit` en los sistemas que se dimensionan), pidiendo solo las cargas horarias del aire de impulsión. La potencia de cada sistema es el percentil 99 de su carga horaria (calefacción de viviendas: mediana sobre las 56 zonas del p99 de cada zona, la misma para todas; local: su calefacción y su refrigeración), redondeada al siguiente múltiplo de 500 W, mínimo 500 W. El caudal máximo de refrigeración del local mantiene la proporción del modelo. Después se simula la ejecución con esas potencias.
- `degree_days` y `model` siguen disponibles. `degree_days` es la fórmula sin más: se ha eliminado la corrección por H (exponentes `*_h_exponent` del fichero de configuración, de sus rangos y del código). H (`H_apt_W_K`, `H_ret_W_K`) se sigue calculando y escribiendo en `annual_summary.csv` como información.
- Parámetros nuevos (con rango validado): `presimulation_percentile` (99 %), `presimulation_frequency` (`Hourly`; se admite `Timestep` u `Hourly`), `presimulation_heating_variable`, `presimulation_cooling_variable`.
- Ruta nueva `presimulation_folder` (`90_Output/04_Presimulation/`). De cada presimulación se guarda `<run>_capacities.csv` (sistema, carga p99, potencia); el modelo y los resultados de la presimulación se borran salvo con `keep_raw_output = 1` o si falla (en ese caso la ejecución no se simula y el aviso final da esa carpeta).
- `annual_summary.csv` gana las columnas `apt_heating_sizing`, `ret_heating_sizing`, `ret_cooling_sizing`.
- Funciones nuevas: `simulate_run()`, `write_presimulation_model()`, `compute_presimulation_capacities()`, `round_capacity()`. Se respeta `parallel_runs`: cada trabajador hace la presimulación y la simulación de una ejecución, una tras otra.
- Documentación actualizada: `Simulation.md`, `Envelope_Variants.md`, `Model_Documentation.md`, `README.md`, `90_Structure/Structure.md`. Decisión `20261125_HVAC_Capacities_From_Degree_Days.md` sustituida por el texto aprobado.
- La interfaz Shiny no fija los modos de dimensionado del caso 20 (solo los de `13_HVAC_Variants`): no se ha cambiado.

## Resultados

Bilbao SWEC, `MODEL`:

| | Grados-día (antes) | Presimulación |
| --- | --- | --- |
| Potencias (viviendas / calef. local / refr. local) | 1 000 / 5 000 / 13 000 W | 1 000 / 5 500 / 12 000 W (p99: 923 / 5 480 / 11 645 W) |
| Calefacción residencial | 66 390 kWh | 66 337 kWh |
| Zonas-hora de viviendas sin consigna | 6 349 (1,29 %) | 6 344 (1,29 %) |
| Horas del local sin consigna (calef. / refr.) | 130 / 29 | 116 / 69 |

Cinco climas × cinco variantes (25 ejecuciones). Potencias en W (viviendas por zona / calefacción local / refrigeración local); % de zonas-hora de viviendas bajo la consigna; horas del local bajo la consigna de calefacción y sobre la de refrigeración; energía de calefacción residencial y del local y refrigeración del local en kWh. Entre paréntesis, las potencias anteriores (grados-día con corrección por H).

| Clima | Variante | Potencias | Antes | Viv. % | Local cal. h | Local refr. h | Q cal. res. | Q cal. local | Q refr. local |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bilbao | MODEL | 1000/5500/12000 | 1000/5000/13000 | 1,29 | 116 | 69 | 66 337 | 2 362 | 6 989 |
| Bilbao | PRE1940 | 2000/15000/4000 | 2000/17000/13000 | 1,37 | 182 | 124 | 181 980 | 15 140 | 947 |
| Bilbao | NBE79 | 1000/8500/9500 | 1500/8000/13000 | 1,54 | 184 | 72 | 70 210 | 5 839 | 3 554 |
| Bilbao | CTE2019 | 1000/4000/11500 | 1000/4000/13000 | 0,55 | 90 | 59 | 47 536 | 1 127 | 7 016 |
| Bilbao | 1960_1979_W+F_CTE2019 | 1000/7000/7000 | 1000/5500/13000 | 2,09 | 196 | 99 | 55 111 | 4 637 | 2 407 |
| Burgos | MODEL | 2000/10500/9000 | 2000/12000/9000 | 0,74 | 153 | 82 | 145 251 | 9 547 | 4 924 |
| Burgos | PRE1940 | 2500/21500/4000 | 3500/41000/9000 | 3,04 | 199 | 62 | 345 123 | 36 036 | 721 |
| Burgos | NBE79 | 2000/15000/7000 | 2000/18500/9000 | 0,78 | 183 | 65 | 150 216 | 16 170 | 2 563 |
| Burgos | CTE2019 | 1500/7000/9500 | 1500/6500/9000 | 0,61 | 93 | 51 | 92 222 | 4 837 | 5 832 |
| Burgos | 1960_1979_W+F_CTE2019 | 1500/12500/5500 | 1500/11500/9000 | 2,34 | 163 | 72 | 110 312 | 11 887 | 1 988 |
| Sevilla | MODEL | 1000/1500/20500 | 1000/2500/22500 | 0,50 | 74 | 60 | 26 294 | 164 | 22 551 |
| Sevilla | PRE1940 | 1500/10500/18000 | 1500/8500/22500 | 1,42 | 148 | 67 | 78 723 | 5 698 | 12 746 |
| Sevilla | NBE79 | 1000/6000/19000 | 1000/4000/22500 | 0,51 | 109 | 62 | 27 054 | 1 688 | 17 074 |
| Sevilla | CTE2019 | 1000/1500/18000 | 1000/2000/22500 | 0,33 | 68 | 56 | 21 386 | 155 | 18 551 |
| Sevilla | 1960_1979_W+F_CTE2019 | 1000/6000/16000 | 1000/3000/22500 | 0,64 | 111 | 59 | 23 914 | 1 775 | 12 995 |
| Helsinki | MODEL | 2000/18000/8000 | 2000/17500/8500 | 1,56 | 172 | 67 | 245 802 | 23 739 | 3 181 |
| Helsinki | PRE1940 | 2000/22500/8000 | 2000/24000/8500 | 1,35 | 152 | 65 | 226 948 | 32 253 | 2 656 |
| Helsinki | NBE79 | 2000/18500/8000 | 1500/16500/8500 | 0,59 | 146 | 74 | 157 615 | 22 867 | 3 719 |
| Helsinki | CTE2019 | 1500/11000/12000 | 1500/7000/8500 | 0,96 | 82 | 68 | 136 469 | 9 527 | 9 733 |
| Helsinki | 1960_1979_W+F_advanced | 1500/13500/9500 | 1000/9500/8500 | 0,63 | 121 | 59 | 98 935 | 14 358 | 5 819 |
| Milán | MODEL | 1500/9000/22000 | 1500/7500/20000 | 0,80 | 124 | 101 | 94 796 | 6 469 | 19 315 |
| Milán | PRE1940 | 2000/16000/18500 | 2000/20000/20000 | 2,18 | 172 | 89 | 168 172 | 18 031 | 10 470 |
| Milán | NBE79 | 1500/13000/20500 | 1500/11500/20000 | 0,98 | 130 | 93 | 94 842 | 10 360 | 15 106 |
| Milán | CTE2019 | 1000/6000/22500 | 1000/4500/20000 | 1,32 | 69 | 96 | 59 986 | 2 693 | 22 773 |
| Milán | 1960_1979_W+F_advanced | 1000/9500/17000 | 1000/6500/20000 | 2,94 | 148 | 90 | 62 848 | 7 316 | 11 565 |

- Viviendas: entre 0,33 y 3,04 % de zonas-hora bajo la consigna, mediana 0,98 %. Seis ejecuciones superan el 1,5 %: las de cubierta antigua (`PRE1940` y las rehabilitaciones W+F, que no renuevan la cubierta) en Bilbao, Burgos y Milán, y Helsinki `MODEL` (1,56 %). Diagnóstico en Burgos `PRE1940` y Milán W+F: la zona mediana queda bajo la consigna un 1,0 % y un 0,6 % de sus horas, como se pretende, pero las zonas de la última planta piden mucha más calefacción y quedan bajo la consigna hasta un 18–19 % de sus horas. Es efecto de dar a todas las zonas la mediana (pregunta 69).
- Local: 68 a 199 h bajo la consigna de calefacción (antes hasta 606 h) y 50 a 124 h sobre la de refrigeración (antes hasta 592 h). La presimulación resuelve el mal servicio del local en variantes que tenía la corrección por H.
- La refrigeración del local baja mucho en los edificios antiguos (Bilbao `PRE1940`: 4 000 W frente a 12 000 W del modelo): pierden más calor por la noche.
- Una ejecución con 2 errores graves (Sevilla `1960_1979_W+F_CTE2019`), probablemente de convergencia del calentamiento inicial como en la fase 2; no se ha revisado su `eplusout.err` (se borró con `keep_raw_output = 0`).

## Tiempos

- Una ejecución sola (Bilbao `MODEL`, sin nada más en marcha): 308 s en total. Presimulación de EnergyPlus 82 s, simulación 133 s; el resto es preparación y tratamiento de resultados. Antes, sin presimulación, unos 225 s: la ejecución completa tarda unas 1,4 veces más, y el tiempo de EnergyPlus 1,6 veces. La decisión aprobada dice «about twice the time of a single simulation»; los readmes dicen «about one and a half times» (pregunta 70).
- Lote de 25 ejecuciones con 3 en paralelo: 66 min.

## Limpieza

Selecciones y `parallel_runs` restaurados (solo Bilbao, solo `MODEL`, 4). Copias de los ficheros climáticos de Burgos, Sevilla, Helsinki y Milán borradas. Series de las variantes borradas de `90_Output/`; queda solo Bilbao `MODEL`. Comprobaciones del repositorio sin fallos.

## Pendiente

- Fase 3: casos 21 y 22 (siguen con `degree_days` hasta que tengan variantes de envolvente).
- Preguntas 69 y 70.

## Preguntas

69. La calefacción de las viviendas recibe la mediana del p99 de las 56 zonas. En edificios con cubierta antigua, las zonas de la última planta quedan bajo la consigna hasta un 18–19 % de sus horas y el total de viviendas llega al 3 % (se esperaba en torno al 1 %).
    - A (recomendada): mantener la mediana, como dice la decisión aprobada. Representa un edificio con un equipo igual en todas las viviendas; el exceso queda concentrado y medible en las zonas de cubierta. No cambia nada.
    - B: dar a cada zona su propio p99. Todas las zonas quedarían cerca del 1 %; cambia la decisión y los modelos tendrían 56 potencias distintas.
    - C: usar un estadístico más alto sobre las zonas (por ejemplo el máximo o el p90 de los p99). Menos horas bajo la consigna, pero sobredimensiona la mayoría de las viviendas; cambia la decisión.

70. Tiempo de una ejecución: medido 1,4 veces (total) o 1,6 veces (EnergyPlus) el de una simulación sola; la decisión dice «about twice».
    - A (recomendada): cambiar en la decisión «about twice the time of a single simulation» por «about one and a half times the time of a single simulation», que coincide con lo medido y con los readmes. Es una edición de una frase de `04_Consolidated_Decisions/`, que necesita tu aprobación.
    - B: dejar la decisión como está; seguiría sin coincidir con los readmes.
