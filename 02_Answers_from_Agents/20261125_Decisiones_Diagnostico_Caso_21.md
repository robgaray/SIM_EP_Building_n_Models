# Decisiones sobre el diagnóstico del caso 21

Respuesta del usuario: "8 y 10, plantear esto como un cálculo en base a hdd/cdd, resto A".

- 7A: subir `Maximum Number of Warmup Days` a 100 en todos los modelos (casos 20, 21 y 22 y variantes de climatización).
- 8 y 10: la potencia máxima de calefacción (pisos y local) y de refrigeración (local) se calcula para cada clima a partir de sus grados-día de calefacción (HDD) y de refrigeración (CDD). Las fórmulas y sus coeficientes se proponen al usuario tras calibrarlos con simulaciones sin límite.
- 9A: corregir los paréntesis de las expresiones EMS con `@TrendMax` en los 8 modelos y regenerar las variantes.
- 11A: el resumen de resultados cuenta los avisos y los errores graves de cada simulación.
- Rangos de validación del catálogo de los TMYx en SIM_Reference_Climate: aceptados tal como están.

## Orden de trabajo

1. 7A, 9A y 11A, porque cambian las cargas del modelo.
2. Diseño y calibración del cálculo por HDD/CDD con el modelo ya corregido, y propuesta al usuario.
3. Implementación del cálculo y validación.
