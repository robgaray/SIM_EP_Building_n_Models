# Propuesta de potencias por HDD/CDD

Propuesta para las decisiones 8 y 10 de `20261125_Decisiones_Diagnostico_Caso_21.md`: calcular la potencia de calefacción de las viviendas, la de calefacción del local y la de refrigeración del local a partir de los grados-día de cada fichero de clima, redondeadas a 0,5 kW.

La calibración se hizo con unas 150 simulaciones de EnergyPlus 26.1 sobre copias del modelo del caso 20, fuera del repositorio. La copia reproduce el resumen del caso 20 con Bilbao SWEC (66 415,5 kWh y 6 368,8 zona-horas sin alcanzar la consigna).

## Propuesta

Una sola temperatura base de 15 °C, la misma de la puerta de calefacción del EMS:

| Sistema | Fórmula (W) | R² | Error típico | Error máximo |
| --- | --- | --- | --- | --- |
| Calefacción, por zona de vivienda | 33 · √HDD15 | 0,953 | 93 W | 263 W (Andorra) |
| Calefacción del local | 5,5 · HDD15 | 0,901 | 1,5 kW | 5,4 kW (Andorra) |
| Refrigeración del local | 550 · √CDD15 | 0,870 | 2,2 kW | 9,0 kW (Malta) |

- HDD15 y CDD15 son los grados-día anuales con la temperatura media de cada día del EPW.
- El resultado se redondea hacia arriba al siguiente 0,5 kW, con un mínimo de 0,5 kW.
- Los coeficientes de mínimos cuadrados son 32,9, 5,46 y 558; se proponen redondeados.

| Clima | Hoy (viv. / local cal. / local ref.) | Con la fórmula |
| --- | --- | --- |
| Bilbao SWEC | 1,0 / 16 / 5 kW | 1,0 / 5,0 / 13,0 kW |
| Helsinki TMYx | 1,0 / 16 / 5 kW | 2,0 / 17,5 / 8,5 kW |
| Sevilla TMYx | 1,0 / 16 / 5 kW | 1,0 / 2,5 / 24,5 kW |

## Método

1. Simulación anual de los 102 años tipo del catálogo (51 españoles y 51 europeos) sin límite de potencia.
2. Potencia necesaria: percentil 99 de la potencia horaria del aire de impulsión (se supera 88 h al año). En viviendas, la mediana de las 56 zonas. El máximo no se usa: es el pico de arranque tras la bajada nocturna, de 1,3 a 1,8 veces el p99. El p99 es el nivel que ya tiene Bilbao: sus 1 000 W quedan entre el p99 (923 W) y el p99,6 (1 080 W).
3. Indicadores del EPW: HDD y CDD con bases de 10 a 26 °C y temperaturas de diseño del 99,6 % y del 0,4 %.
4. Barrido de capacidad en Bilbao, Helsinki y Sevilla; tres simulaciones ERA5 de 10 años sin límite; 25 simulaciones de validación.

## Comparación de fórmulas

R² sobre los 102 climas, contra el p99:

| Sistema | Propuesta | Lineal a + b·DD15 | Base 18 °C | Temperatura de diseño |
| --- | --- | --- | --- | --- |
| Viviendas | 33·√HDD15: 0,953 | 0,894 | 0,868 | 0,918 (99,6 %); 0,946 (99 %) |
| Local, calefacción | 5,5·HDD15: 0,901 | 0,905 | 0,842 | 0,858; 0,873 |
| Local, refrigeración | 550·√CDD15: 0,870 | 0,815 | 0,866 | 0,537 (0,4 %) |

- La raíz: los grados-día suman duración e intensidad del invierno, y la punta solo depende de la intensidad. El exponente libre que mejor ajusta en viviendas es 0,50.
- La base 15 en refrigeración: el local tiene muchas ganancias internas y parte de la carga es latente.
- Los climas marítimos fríos quedan sobredimensionados (Reikiavik, Andorra) y los continentales algo cortos (Berlín, Bucarest). En refrigeración quedan cortas las costas húmedas (Malta, Palma, Tirana, Nápoles).

En los 102 climas, las viviendas quedan en 0,5 kW (5 climas), 1,0 (26), 1,5 (51) y 2,0 (20). La calefacción del local va de 0,5 a 19,5 kW (mediana 8,0) y la refrigeración de 0,5 a 27,5 kW (mediana 15,5).

## ERA5 de 10 años

Con la media de 2016–2025, las fórmulas ajustadas con años tipo valen: Helsinki 2,0 / 18,5 / 9,0 kW, Bilbao 1,0 / 5,5 / 13,0 kW, Sevilla 1,0 / 2,5 / 24,5 kW. El p99 de un año suelto varía mucho y no sigue a los HDD de ese año. Bilbao ERA5 queda en el borde (997 W antes de redondear).

## Validación

«zh» = zona-horas de vivienda sin alcanzar la consigna (490 560 al año). «h» = horas del local.

| Clima | Potencias (kW) | Viviendas | Local, calefacción | Local, refrigeración |
| --- | --- | --- | --- | --- |
| Bilbao SWEC, hoy | 1,0 / 16 / 5 | 6 369 zh | 15 h | 723 h (+3,3 K) |
| Bilbao SWEC | 1,0 / 5,0 / 13,0 | 6 349 zh | 130 h (1,9 K) | 29 h (+1,0 K) |
| Helsinki, hoy | 1,0 / 16 / 5 | 141 252 zh, 28,8 % (11,3 K) | 326 h | 398 h |
| Helsinki | 2,0 / 17,5 / 8,5 | 7 669 zh, 1,6 % (3,2 K) | 197 h | 55 h |
| Sevilla, hoy | 1,0 / 16 / 5 | 2 176 zh | 1 h | 1 993 h (+11,0 K) |
| Sevilla | 1,0 / 2,5 / 24,5 | 2 171 zh | 24 h | 28 h (+0,9 K) |
| Berlín | 1,5 / 11,0 / 12,5 | 12 722 zh, 2,6 % (4,0 K) | 360 h (4,5 K) | 65 h |
| Tirana | 1,5 / 5,5 / 20,0 | 2 402 zh | 172 h | 407 h (+3,7 K) |
| Helsinki 2016 ERA5 | 2,0 / 18,5 / 9,0 | 19 963 zh, 4,1 % (7,9 K) | 314 h | 22 h |

- Queda una saturación del 1 al 3 % de las zona-horas en un año normal, como hoy en Bilbao; el 73 % en la primera hora tras la bajada nocturna.
- La energía cambia donde hoy el límite ahoga: calefacción residencial de Helsinki +11 %; refrigeración del local en Sevilla de 10 780 a 27 585 kWh.

## Implementación propuesta

- Un fichero nuevo de parámetros en cada caso (`13_HVAC_Sizing.csv` o el siguiente número libre), con rangos y fila en la tabla de rutas: temperaturas base, modo por sistema (`degree_days` o `model`), coeficiente y exponente por sistema, y `capacity_step` = 500 W.
- Potencia = máx(paso, techo(coeficiente · DD^exponente / paso) · paso). Sin factor de seguridad aparte.
- El caudal máximo de refrigeración del local mantiene la proporción del modelo base (0,4142 m³/s por 5 000 W).
- Tres funciones en cada caso: `compute_degree_days`, `compute_hvac_capacities` y `set_hvac_capacities`. Un modelo por clima en `90_Output`.
- `annual_summary.csv` gana las columnas `hdd`, `cdd`, `apt_heating_capacity_W`, `ret_heating_capacity_W` y `ret_cooling_capacity_W`.
- Documentación de los tres casos, de las variantes y `README.md`, con permiso.

## Preguntas

**16. Criterio de dimensionado.** Qué parte de la carga cubre la potencia; fija los coeficientes.
- **A (recomendada):** percentil 99, coeficientes 33 / 5,5 / 550. Mantiene Bilbao en 1,0 kW por vivienda y deja una saturación del 1–3 %, que da valor a las series de referencia.
- **B:** percentil 99,6, coeficientes 38 / 6,2 / 615. Bilbao pasa a 1,5 kW y Helsinki a 2,5 kW; casi no queda saturación.

**17. Indicador y forma.**
- **A (recomendada):** HDD15 y CDD15, raíz en viviendas y refrigeración, lineal en la calefacción del local. Es lo pedido y ajusta igual o mejor.
- **B:** todo lineal, a + b·grados-día. Más convencional, ajusta peor en viviendas y refrigeración.
- **C:** temperaturas de diseño. No mejora la calefacción, es mucho peor en refrigeración y se aparta de lo decidido.

**18. Sentido del redondeo a 0,5 kW.**
- **A (recomendada):** hacia arriba, con mínimo de 0,5 kW. La fórmula es un mínimo garantizado.
- **B:** al más próximo. La mitad de los climas queda por debajo de la fórmula, hasta un 25 % en viviendas.
- **C:** hacia arriba con paso de 0,25 kW solo en viviendas. Se aparta de los 0,5 kW, pero evita saltos del 33 % por un 2 % de grados-día.

**19. Caso 21: años de los grados-día.**
- **A (recomendada):** media de todos los años completos del fichero. La potencia no cambia con `first_year` y `last_year`.
- **B:** solo los años simulados. La potencia depende del periodo.
- **C:** año a año. Una simulación por año y potencias que saltan; no es realista.

**20. Activación y variantes.**
- **A (recomendada):** un parámetro por sistema (`degree_days` o `model`), por defecto `degree_days`. Para simular una variante de `13_HVAC_Variants` se pone `model`.
- **B:** un único interruptor para los tres sistemas. No permite mezclar.
- **C:** una opción `degree_days` en `11_Variants.csv`. Las variantes quedan atadas a un clima y el cálculo se duplica.

**21. Valores de Bilbao en los IDF base.**
- **A (recomendada):** poner 1 000 / 5 000 / 13 000 W (y el caudal en proporción) en los tres IDF base y regenerar las variantes `02` y `04`. El IDF solo da lo mismo que el código con Bilbao SWEC.
- **B:** dejar los IDF como están y que el código los sobrescriba.

## Observaciones

- El caso 22 no se ha calibrado aparte; conviene una ejecución de comprobación al implementar.
- Con 100 días de arranque, Las Palmas TMYx da 3 errores graves de convergencia y Segovia TMYx 2 sin límite. No dependen de las potencias; el resumen los muestra.
