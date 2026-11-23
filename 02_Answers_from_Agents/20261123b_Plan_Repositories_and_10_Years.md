# Plan: repositorios de trabajo, público y meteorológico, y simulaciones de 1, 3 y 10 años (23/11/2026)

Estado: plan pendiente de las respuestas del usuario. No se ejecuta nada antes del 24/11/2026 a las 20:00 (hora de Madrid).

## Lo que entiendo

1. **Repositorio de trabajo (privado).** `robgaray/SIM_EP_Building_n_Models` pasa a llamarse `robgaray/SIM_EP_Building_n_Models_work`. Aquí sigue todo el trabajo, con las instrucciones de agentes, las respuestas y los informes.
2. **Repositorio público.** Más adelante se crea uno nuevo `robgaray/SIM_EP_Building_n_Models` (sin `_work`), con la versión pública del trabajo.
3. **Repositorio meteorológico (público).** Uno nuevo con todos los archivos climáticos, para no duplicarlos entre repositorios. El código los busca en una copia local, un directorio con el nombre de ese repositorio junto al directorio de simulación (`../<repo_meteo>/`), y si no la hay, en el repositorio en GitHub.
4. **Borrado.** Se borra `robgaray/EP_Reference_Building_WORK` (interpreto que "el otro repositorio" es ese).
5. **Decisión A** de la comparación: llevar a nuestro proceso ERA5 las mejoras de la rama de WORK (años bisiestos, códigos de lluvia, `Treat Weather as Actual`, temperaturas del terreno).
6. **Tres periodos** para las 99 ubicaciones, todos de la misma familia de fuentes: 1 año (año típico TMYx, casos 20 y 22), 3 años y 10 años (ERA5 de Copernicus).
7. **Iluminación ligada a la ocupación.** La carga de iluminación solo se da cuando hay ocupación; el resto de cargas (equipos) se mantienen con independencia de la ocupación.
8. **Plazo:** todos los repositorios terminados y publicados en dos semanas, hasta el 07/12/2026.

## Incongruencias y riesgos detectados

1. **"El otro repositorio".** En el texto, el que se borra y "se reemplaza por uno nuevo que será SIM_EP_Building_n_Models (sin work)" parece el actual, que se renombra; pero un repositorio renombrado no se borra. Lo interpreto como dos acciones: renombrar este a `_work` y borrar `EP_Reference_Building_WORK`. A confirmar.
2. **Pérdida de trabajo al borrar WORK.** Su rama `claude/repository-access-m5wpru` no está en su main ni aquí: EPW de Bilbao 2016-2025 y 2022-2025 (NASA POWER), su proceso, sus tests y `Mathematical_Reference.md`. Hay que guardarla antes de borrar (por ejemplo, como rama o carpeta de archivo en el repositorio de trabajo).
3. **Nombre en las cabeceras del código.** Todo el código dice "Part of the SIM_EP_Building_n_Models repository" con su dirección, y los checks lo exigen igual al nombre de `10_Project.md`. Tras renombrar, el repositorio de trabajo se llama `_work`, pero el código se publicará en `SIM_EP_Building_n_Models`. Propuesta: las cabeceras mantienen el nombre público; `10_Project.md` distingue nombre del proyecto (público) y repositorio de trabajo.
4. **Archivos plurianuales en git.** La decisión 4B dejaba los EPW de 3 años fuera de git. Si van al repositorio meteorológico público, sí se guardan. Tamaño estimado: TMYx 175 MB, 3 años unos 480 MB, 10 años unos 1,6 GB; en total unos 2,3 GB. GitHub recomienda repositorios por debajo de 1 GB y limita los archivos a 100 MB (la regla del proyecto, a 50 MB). Hace falta comprimir (zip por ubicación, unos 4 veces menos), Git LFS o publicar los plurianuales como "releases"/Zenodo.
5. **Años de los periodos.** Ahora 3 años = 2021-2023. Si 10 años = 2016-2025 (los últimos completos), los 3 años lógicos serían 2023-2025, dentro de los 10. Y 2016, 2020 y 2024 son bisiestos: los 10 años necesitan el soporte de bisiestos de la decisión A (hoy el proceso los rechaza).
6. **Volumen de las simulaciones de 10 años.** Una simulación de 1 año a 10 min da unos 356 MB de series; 10 años, unos 3,6 GB por ubicación, unos 350 GB para las 99 (3 años: unos 110 GB). El tiempo, con 4 núcleos: unas 10 h para las 99 de 10 años. Hay que decidir si se simulan las 99 o solo se deja el proceso listo, y si las series de 10 años se guardan horarias o con menos variables (como hace WORK).
7. **Licencias de los datos para el repositorio público.** ERA5 (licencia de productos Copernicus) permite redistribuir con atribución. Los TMYx de climate.onebuilding.org se ofrecen libremente, pero hay que comprobar sus condiciones de redistribución antes de publicarlos en otro repositorio; si no lo permiten, el repositorio meteorológico daría solo el proceso de descarga de los TMYx.
8. **Contenido del repositorio público.** Hay que decidir qué no se publica: `00`-`05` (instrucciones de agentes, respuestas en castellano, informes), `CLAUDE.md`, `.claude/`, `999_Repository_Checks/`, `60`-`69`.
9. **Dónde vive el proceso `12_Multi_Year_Data`.** Si los archivos van al repositorio meteorológico, el proceso que los genera (con la clave de Copernicus) debería ir con ellos, y `50_Weather_Analysis` también. Las simulaciones solo leerían los archivos.
10. **Operaciones que solo puede hacer el usuario.** Renombrar, borrar y crear repositorios en GitHub. Tras renombrar, esta sesión y las siguientes deben abrirse sobre el repositorio renombrado; conviene fusionar antes la PR #1.
11. **La clave de Copernicus** solo está en las sesiones nuevas del entorno; esta sesión no la tiene. Las descargas de 10 años se harán en una sesión con la clave.
12. **Caso 21 con 3 y 10 años.** O un único caso 21 con el periodo como parámetro, o un caso 23 para 10 años. Propuesta: un único caso 21, con el periodo en la configuración.

13. **Iluminación en el modelo actual.** La iluminación de las viviendas sigue un horario fijo (0,05 de 0 a 7 h, 0,4 de 7 a 9 h, 0,1 de 9 a 18 h, 0,7 de 18 a 23 h y 0,1 de 23 a 24 h), igual en todas las zonas y días, y la del local está encendida de 9:30 a 21:30 todos los días, también los domingos y festivos en que está cerrado. En el caso 20 la ocupación de las viviendas nunca baja de 0,3, así que "solo con ocupación" no cambiaría nada si no se define más.
14. **Qué es "haber ocupación".** En el caso 22, la zona privada está ocupada toda la noche (gente durmiendo): con la regla literal, las luces de los dormitorios estarían encendidas toda la noche. Hace falta una regla más fina (ocupación despierta, o franja horaria, o luz natural).
15. **Viviendas vacías y vacaciones.** Con la regla, su iluminación será 0; sus equipos seguirán encendidos (frigorífico, etc.), como pide la instrucción.

## Preguntas

1. **Nombre del repositorio meteorológico.**
   - A (recomendada): `SIM_EP_Weather_Data`, para que se vea que acompaña al proyecto.
   - B: otro nombre.
2. **Almacenamiento de los plurianuales en el repositorio meteorológico.**
   - A (recomendada): un zip por ubicación y periodo en el repositorio (unos 550 MB en total); el código descomprime en una caché local.
   - B: Git LFS (cuotas de GitHub para LFS).
   - C: solo los TMYx en el repositorio; los plurianuales como archivos de "releases" de GitHub o en Zenodo, con DOI.
3. **Periodos de ERA5.**
   - A (recomendada): 3 años = 2023-2025 y 10 años = 2016-2025, con bisiestos.
   - B: mantener 3 años = 2021-2023 y 10 años = 2014-2023.
4. **Simulaciones de 10 años para las 99 ubicaciones.**
   - A (recomendada): dejar el proceso listo y probado con 3 ubicaciones; el usuario lanza las 99 en su equipo. Series de 10 años con salida horaria.
   - B: ejecutar las 99 aquí (unos 350 GB a 10 min, que no caben; habría que guardar solo el resumen anual).
5. **Contenido del repositorio público.**
   - A (recomendada): todo menos `00`-`05`, `CLAUDE.md`, `.claude/`, `60`-`69` y las respuestas e informes de agentes; con una exportación automática desde el de trabajo.
   - B: copia completa del de trabajo.
6. **Cabeceras del código.**
   - A (recomendada): nombre y dirección del repositorio público (`SIM_EP_Building_n_Models`) en todas las cabeceras.
   - B: nombre del repositorio de trabajo.
7. **Rama de WORK antes de borrarlo.**
   - A (recomendada): copiarla como rama `archive/EP_Reference_Building_WORK` en el repositorio de trabajo, y tomar de ella las mejoras de la decisión A.
   - B: no conservarla.

8. **Regla de la iluminación** (casos 20, 21 y 22 y variantes 13).
   - A (recomendada): iluminación = horario actual de iluminación × (zona ocupada: 1 si hay al menos un ocupante, 0 si no), salvo en la zona privada entre las 0 y las 7 h, donde se considera que duermen (iluminación 0). En el local, la iluminación solo cuando está abierto (ocupación > 0). En el caso 20, la ocupación determinista no cambia el resultado salvo en el local (cerrado domingos).
   - B: iluminación proporcional a la fracción de ocupación de la zona (ocupantes / ocupantes de la vivienda) × horario actual.
   - C: la regla literal, iluminación encendida siempre que haya ocupantes, también de noche.

## Plan de dos semanas (24/11 - 07/12/2026)

| Fechas | Fase | Tareas | Quién |
| --- | --- | --- | --- |
| 24/11 (20:00) | 0. Arranque | Respuestas a las preguntas. Fusionar la PR #1. Archivar la rama de WORK en este repositorio. | Usuario y agente |
| 24-25/11 | 1. GitHub | Renombrar este repositorio a `_work`; crear el repositorio meteorológico vacío (público); abrir las sesiones nuevas sobre ellos. | Usuario |
| 25-27/11 | 2. Proceso ERA5 | Mejoras de la decisión A en el proceso ERA5 (bisiestos, lluvia, terreno, `Treat Weather as Actual`); periodos de 3 y 10 años; pruebas con 3 ubicaciones. | Agente |
| 27-29/11 | 3. Datos | Descarga de ERA5 2016-2025 para las 99 ubicaciones (sesión con la clave); EPW de 3 y 10 años; análisis `50_` ampliado a los dos periodos; comprobación de licencias. | Agente |
| 29/11-01/12 | 4. Repositorio meteorológico | Mover `11_`, `12_` y `50_` a él, con README, licencias, cita y catálogo único; publicarlo. | Agente; publicación, usuario |
| 01-03/12 | 5. Repositorio de trabajo | Iluminación ligada a la ocupación (casos 20, 21, 22 y variantes 13); búsqueda de los climas (copia local `../<repo_meteo>/` o descarga y caché); caso 21 con periodo de 3 o 10 años y salida horaria para 10 años; casos 20 y 22, variantes 13 e interfaz Shiny adaptados; pruebas de extremo a extremo. | Agente |
| 03-05/12 | 6. Repositorio público | Script de exportación de la versión pública; documentación en inglés revisada; licencia y cita; primera exportación a `SIM_EP_Building_n_Models`. | Agente; creación del repositorio, usuario |
| 05-07/12 | 7. Revisión y publicación | Revisión completa (código, documentación, enlaces entre repositorios); correcciones; publicación final; borrado de `EP_Reference_Building_WORK`. | Usuario y agente |

Hitos: 27/11 proceso ERA5 de 10 años probado; 01/12 repositorio meteorológico publicado; 05/12 repositorio público exportado; 07/12 todo publicado.
