# Estado del diagnóstico del caso 21

## Hecho

- **7A:** el límite de días de arranque pasa de 25 a 100 en los casos 20, 21 y 22 y en las 5 variantes de climatización, que se han regenerado.
- **9A:** en cada uno de los 8 modelos había 168 condiciones del programa de control (EMS) con `@TrendMax` sin paréntesis. Ahora llevan paréntesis, y las ventanas, los toldos y las persianas funcionan como describe la documentación. En agosto, en Bilbao, las viviendas ventilan el 78 % del tiempo, con 1,9 renovaciones/h de media.
- **11A:** el resumen anual tiene las columnas `warnings`, `severe_errors` y `fatal_errors`, y la consola nombra cada ejecución que tenga errores graves.
- Ninguna ejecución tiene ya errores graves ni fatales, incluido Sevilla 2023.

## Efecto en la calefacción residencial (kWh)

| Ejecución | Antes | Después |
| --- | --- | --- |
| Caso 20 Bilbao SWEC | 64 341 | 66 416 (+3,2 %) |
| Caso 22 Bilbao SWEC | 82 369 | 84 091 (+2,1 %) |
| Caso 21 Bilbao 2023 | 53 414 | 58 197 (+9,0 %) |
| Caso 21 Sevilla 2023 | 18 936 | 22 999 (+21,5 %) |
| Caso 21 Helsinki 2023 | 226 209 | 229 372 (+1,4 %) |

La temperatura media de las viviendas en agosto baja entre 2 y 4 K: en Bilbao (caso 20) pasa de 26,0 a 22,9 °C, y en Sevilla 2023 de 34,6 a 30,7 °C.

## Pendiente

- **8 y 10:** calcular las potencias de calefacción y de refrigeración a partir de los HDD y CDD de cada clima. Hay que calibrarlas con el modelo ya corregido y proponer las fórmulas al usuario.
- **Preguntas 12–15:** separación de los repositorios (carpeta de entrada de climas, climas fuera de git, historial del repo climático, selección de descargas).
