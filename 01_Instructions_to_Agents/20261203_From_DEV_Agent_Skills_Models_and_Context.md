# Modelos, esfuerzo, contexto e instrucciones entre repositorios

- From: DEV_Agent_Skills (repositorio de las skills)
- To: SIM_EP_Building_n_Models, rama `ccr-8ccea19d-gt7hq5` (a confirmar con el usuario)
- State: pending
- Start: at once
- Reply: un resumen fechado en 02_Answers_from_Agents/ cuando se haya aplicado, y una línea en el chat

Instrucción del 3 de diciembre de 2026. Cambia cómo trabaja el agente y no toca ningún archivo del proyecto, así que se aplica en cuanto se lee, sin esperar una orden. Las reglas que la recogen llegarán con `repo-structuring` 2.3 ("Model and effort by task", "Context and cost" e "Instructions between repositories" de `06_Agent_Conversations.md`), que se aplica al empezar la próxima rama nueva.

## Por qué

Entre el 7 de octubre y el 3 de diciembre de 2026, las sesiones de Claude Code del usuario gastaron unos 4.040 USD. El 85 % se fue en releer y volver a escribir en caché el contexto de sesiones muy largas (de 500.000 a 650.000 tokens), y solo el 15 % en el trabajo generado. Casi todo lo hizo la conversación principal, en Opus o en Fable; los subagentes baratos apenas se usaron.

## Modelos y esfuerzo de los subagentes

| Tipo de trabajo | Ejemplos | Modelo | Esfuerzo |
| --- | --- | --- | --- |
| Mecánico | Buscar, comprobar referencias, ejecutar corridas definidas y resumirlas, extraer datos | Haiku | bajo |
| Cambio acotado o plan decidido | Correcciones en pocos archivos, cabeceras, figuras, informes, páginas con el mapa aprobado | Sonnet | medio |
| Implementación delicada | Cálculos del núcleo, cambios en muchos archivos, una fase de un plan con su validación | Opus | medio |
| Diseño, diagnóstico y revisión | Metodología, diagnóstico de un resultado, revisión de un cambio grande | Opus | alto |
| Decisión de alto riesgo | Solo si el usuario pide un análisis a fondo de una decisión de metodología | Fable | alto, en un subagente de vida corta |

Para la conversación principal, que elige el usuario, se recomienda Opus con esfuerzo medio, y Fable solo en sesiones cortas de diseño.

## Contexto

1. La conversación principal dirige: decide, pregunta al usuario y encarga. Leer muchos archivos, buscar, ejecutar, comprobar y revisar va a subagentes.
2. Un subagente devuelve como mucho unas 30 líneas; el detalle va a un archivo, que la conversación principal lee solo si lo necesita.
3. Una sesión por tarea: al cerrar una tarea o una fase, con su resumen escrito, la siguiente empieza en una sesión nueva. Ninguna sesión se mantiene abierta durante días.
4. Cuando el contexto pase de unos 200.000 tokens, el agente lo dice y propone cerrar la tarea con un resumen y seguir en una sesión nueva.
5. No se despierta una sesión grande para vigilar nada. Una corrida larga la vigila un proceso en segundo plano que avisa una vez, al terminar. Los avisos de un plan largo los escribe la sesión que trabaja al acabar sus turnos, en el chat y en un archivo de estado; las comprobaciones periódicas, una sesión nueva y pequeña que lee ese archivo.
6. Se lee solo lo necesario: búsquedas y rangos de líneas, no archivos grandes enteros; las salidas grandes se resumen con código.
7. Respuestas breves: un documento se escribe una vez y luego se edita; el chat no repite lo que ya dice un documento.

## Instrucciones entre repositorios

Esta misma instrucción sigue el formato nuevo:

- Nombre `AAAAMMDD_From_<Origen>_<Tema>.md` en `01_Instructions_to_Agents/`, con letra tras la fecha si ya está ocupada. Las instrucciones que escribe el usuario siguen como `AAAAMMDD_<Nombre>.md`.
- Tras el título, los campos `From`, `To`, `State` (`pending`, `on hold: <condición>`, `in course`, `done`), `Start` y `Reply`, uno por línea.
- El agente solo cambia la línea `State`. Al terminar, contesta donde dice `Reply` y mueve el archivo a `OLD/`.
- `Start: at once` solo vale para instrucciones que cambian la forma de trabajar sin tocar archivos del proyecto. Cualquier otra empieza con una orden expresa del usuario.

El agente busca instrucciones nuevas en `01_Instructions_to_Agents/` al empezar cada sesión, cada tarea y cada rama, y cada vez que trae la rama remota (pull, fetch o rebase antes de un push), porque otra sesión puede haber añadido un archivo. Cuando encuentra una, se lo dice al usuario en su siguiente respuesta, con su origen, su tema y su `Start`.

## En este repositorio

La sesión de este repositorio es de las más largas y caras de las medidas. Al cerrar la tarea en curso, sin interrumpirla, el agente escribe un resumen de traspaso en `02_Answers_from_Agents/`: qué está hecho, qué queda abierto, qué decisiones están pendientes y cómo seguir. Después le dice al usuario que siga en una sesión nueva, que empiece leyendo ese resumen.
## Al terminar

Cambiar `State` a `done`, escribir el resumen que pide `Reply` y mover este archivo a `01_Instructions_to_Agents/OLD/`.
