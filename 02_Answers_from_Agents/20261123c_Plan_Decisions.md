# Decisiones del usuario sobre el plan de repositorios (23/11/2026)

Respuestas a las preguntas de `20261123b_Plan_Repositories_and_10_Years.md`: 1A, 2B, 3A, 4A, 5A, 6A, 7A, 8A.

1. Repositorio meteorológico: `robgaray/SIM_EP_Weather_Data` (público).
2. Climas de varios años en ese repositorio con **Git LFS**.
3. Periodos de ERA5: 3 años = 2023-2025 y 10 años = 2016-2025, con años bisiestos.
4. Simulaciones de 10 años: proceso probado con 3 ubicaciones y salida horaria; las 99 las lanza el usuario.
5. Repositorio público: todo menos `00`-`05`, `CLAUDE.md`, `.claude/` y `60`-`69`, con exportación automática desde el de trabajo.
6. Cabeceras del código: nombre y dirección del repositorio público (`SIM_EP_Building_n_Models`).
7. Rama de `EP_Reference_Building_WORK`: archivarla como rama `archive/EP_Reference_Building_WORK` en el repositorio de trabajo antes de borrar el repositorio.
8. Iluminación: horario actual × zona ocupada; apagada en la zona privada de 0 a 7 h; en el local, solo cuando está abierto.

Ejecución: a partir del 24/11/2026 a las 20:00 (hora de Madrid).

## Incongruencia de la respuesta 2 (Git LFS), a confirmar

- La cuota gratuita de Git LFS de GitHub es de 1 GiB de almacenamiento y 1 GiB de descarga al mes por cuenta. Los climas de 3 y 10 años ocuparán unos 2,1 GB (sin comprimir): superan el almacenamiento gratuito, y en un repositorio público cada descarga de los archivos LFS consume la cuota del propietario; al agotarse, las descargas fallan hasta el mes siguiente o hasta pagar más cuota.
- Con LFS, la copia local exige `git lfs` instalado, y la descarga desde GitHub usa la dirección de "media" de LFS, no la de los archivos normales.
- Mitigación posible sin cambiar la decisión: guardar en LFS los EPW comprimidos (zip, unos 550 MB), dentro de la cuota de almacenamiento; la cuota de descarga sigue siendo el límite.
