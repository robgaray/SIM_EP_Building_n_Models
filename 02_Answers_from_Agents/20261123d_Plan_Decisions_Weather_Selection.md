# Corrección del usuario: qué climas se guardan (23/11/2026)

Sustituye a la respuesta 2 de `20261123c_Plan_Decisions.md` en lo que se guarda en `SIM_EP_Weather_Data`.

## Decisión

- **1 año (típico):** se guardan todos los climas actuales (101 TMYx y el SWEC de Bilbao, 175 MB).
- **3 años (2023-2025):** no se guardan. Se extraen, cuando se usan, de los archivos de 10 años.
- **10 años (2016-2025, ERA5):** se guardan 20 ubicaciones con diversidad climática, 10 en España y 10 en el resto de Europa, con Bilbao incluida. Unos 16 MB cada una, unos 320 MB en total (unos 80 MB en zip), en Git LFS: caben en el almacenamiento gratuito de 1 GiB.

## Propuesta de las 20 ubicaciones (a confirmar)

España (zonas climáticas del CTE muy distintas):

| Ciudad | Clima |
| --- | --- |
| Bilbao | Atlántico templado y húmedo (C1) |
| A Coruña | Atlántico, inviernos suaves (C1) |
| Barcelona | Mediterráneo húmedo (C2) |
| Valencia | Mediterráneo cálido (B3) |
| Sevilla | Continental-mediterráneo, veranos muy calurosos (B4) |
| Almería | Semiárido cálido (A4) |
| Las Palmas de Gran Canaria | Subtropical, sin invierno (α3) |
| Madrid | Continental de meseta (D3) |
| Zaragoza | Continental seco y ventoso (D3) |
| Burgos | Frío de meseta alta (E1) |

Europa (climas de Köppen distintos):

| Ciudad | Clima |
| --- | --- |
| Lisboa | Mediterráneo atlántico (Csa) |
| Atenas | Mediterráneo cálido y seco (Csa) |
| Roma | Mediterráneo (Csa) |
| París | Oceánico (Cfb) |
| Londres | Oceánico (Cfb) |
| Múnich | Centroeuropeo de altitud (Cfb/Dfb) |
| Varsovia | Continental húmedo (Dfb) |
| Bucarest | Continental de veranos cálidos (Dfa) |
| Helsinki | Boreal (Dfb) |
| Reikiavik | Subpolar oceánico (Cfc) |

## Consecuencias

- Las simulaciones de 3 y 10 años (caso 21) solo son posibles para esas 20 ubicaciones; el año típico, para las 101.
- `12_Multi_Year_Data` descargará 2016-2025 solo para las 20 ubicaciones de su configuración, y escribirá los EPW de 10 años. El caso 21 recortará 2023-2025 de ellos cuando el periodo elegido sea de 3 años.
- `50_Weather_Analysis` comparará los 10 años y sus últimos 3 con el año típico, para las 20 ubicaciones.
- Los EPW de 2021-2023 descargados el 20/11 (99 ubicaciones, en otra sesión) dejan de usarse.

## Confirmación

El usuario confirma la lista de las 20 ubicaciones (23/11/2026).

## Nombre del repositorio meteorológico

El usuario ha creado el repositorio meteorológico como `robgaray/SIM_Reference_Climate` (24/11/2026). Sustituye al nombre `SIM_EP_Weather_Data` de la respuesta 1 de `20261123c_Plan_Decisions.md`. La copia local que busca el código es, por tanto, el directorio `SIM_Reference_Climate/` junto al directorio del repositorio de simulación.
