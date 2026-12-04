# Decisiones sobre la fase 2 de las calidades constructivas

Respuestas del usuario a las preguntas 65 a 68 de `20261127c_Estado_Fase2_Calidades_Constructivas.md`, hechas una a una.

- **65:** ninguna de las opciones propuestas. La potencia se obtiene de forma explícita al generar cada modelo.
- **65.1A:** cada ejecución (clima y variante, `MODEL` incluida) hace antes una simulación sin límite de potencia. La potencia de cada sistema es el percentil 99 de su carga horaria del aire de impulsión, redondeado hacia arriba a 500 W, con un mínimo de 500 W. En viviendas, la mediana de las 56 zonas, igual para todas. Modo nuevo `pre_simulation`, por defecto; `degree_days` y `model` siguen disponibles. La corrección por H desaparece; H queda en el resumen como dato.
- **66:** resuelta por la 65.1A.
- **67A:** cada rehabilitación solo se simula con los climas de su país (CTE con climas españoles, TABULA con los demás).
- **68A:** aprobados los textos exactos de:
  - la decisión consolidada de las potencias, reescrita (casos 21 y 22 con `degree_days` hasta la fase 3);
  - la decisión consolidada nueva `20261127_Envelope_Variants.md`;
  - los dos cambios de `10_Project.md` (inicial `H_` y frase de las variantes del caso 20).

La decisión de las potencias se escribe junto con el código del modo `pre_simulation`.

## Preguntas de la validación del dimensionado por presimulación

Preguntas de `20261203b_Estado_Prediseno_Potencias.md`.

- **69A:** se mantiene la mediana de las 56 zonas para la calefacción de todas las viviendas. El déficit de la última planta en los edificios con cubierta antigua (hasta un 19 % de sus horas, hasta un 3 % del total de viviendas) se documenta como problema conocido («Known issues» del `README.md` y `Simulation.md` del caso 20).
- **70B:** la decisión consolidada de las potencias sigue diciendo «about twice the time of a single simulation». Los readmes dan lo medido, unas 1,4–1,6 veces («about one and a half times»).

## Publicación

- **B2A:** la versión 0.4 se publica con el README tal como está: aviso de fase alfa, historial detallado de versiones y «Known issues». Choca con las reglas 2.x de documentación, que este repositorio todavía no tiene; se adaptará en su transición a 2.x, según lo que se decida en `DEV_Agent_Skills` (instrucción del 3 de diciembre sobre repositorios públicos y de trabajo).
