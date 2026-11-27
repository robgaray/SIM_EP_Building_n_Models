# Envelope variants of the residential building

This readme explains the envelope variants of the residential building of `20_Residential_Building/`: what they are, how to choose them, where their values come from, and what is not verified. How to run the simulation is explained in `Simulation.md`, and the model itself in `Model_Documentation.md`, both in this same folder.

## What an envelope variant is

The model of `20_Residential_Building/05_Models/` is a building of today, with the insulation and the windows of a recent building in Bilbao. An envelope variant simulates the same building with the envelope of a building of another period, or of an old building that was retrofitted. So the same building, in the same climate, can give the data of a building of 1930, of 1975 or of 2020.

A variant changes these parts of the building:

- The layers of the facades, of the ceiling of the top floor (under the ventilated attic) and of the floor over the garage.
- The windows: their thermal transmittance (U-value) and their solar heat gain coefficient.
- The outer surface of the facades: its colour (solar absorptance), its roughness and how the wind cools it.
- The air tightness of the envelope, and so the infiltration of every zone with a facade.
- The ventilation of the apartments.

A variant does not change the geometry, the internal walls and floors, the floor between the retail unit and the apartments, the roof over the attic, the shading, the schedules, the occupancy, the internal gains or the control of the heating and cooling. The retail unit takes the facade, the windows, the floor over the garage and the air tightness of the variant, but it keeps its own ventilation and its own schedules.

The heating and cooling capacities follow the envelope too: an old building, which loses more heat, gets more heating (see "Heating and cooling capacities" below).

## How to choose the variants

The variants are listed in `20_Residential_Building/02_Config/14_Envelope_variants.csv`, one per row. The model is simulated once with each selected weather file and each selected variant: write 1 in the column `run` of each variant to simulate. With 3 weather files and 4 variants, there are 12 runs. At first only `MODEL` is selected, so the results are the same as without variants.

There are 68 variants:

- `MODEL`: the model as it is written. Its runs keep the name of the weather file, as before.
- Seven new-build levels: `PRE1940`, `1940_1959`, `1960_1979`, `NBE79`, `CTE2006`, `CTE2013` and `CTE2019`.
- 36 Spanish retrofits, named `<starting level>_<package>_<version of the CTE>`, for example `1960_1979_W+F_CTE2019`.
- 24 retrofits of other countries, named `<starting level>_<package>_<refurbishment>`, for example `1960_1979_W+F_usual`.

Each row gives the level (or the starting level of a retrofit), the package of a retrofit and the standard it complies with. The user can add other rows with other names, as long as they combine these values.

The runs of a variant are named `<weather file>__<variant>`, for example `ESP_Bilbao.08250_SWEC__CTE2006`. That name is given to the model simulated, to the series and to the row of the annual summary.

Some pairs of weather file and variant are not simulated, and the console says why:

- A retrofit to a version of the CTE applies only to the weather files that take the Spanish levels (Spain, Portugal and Andorra). A retrofit of TABULA (`usual` or `advanced`) applies only to the weather files of the other countries.
- A weather file whose envelope source is not known can only be simulated with `MODEL`. This happens when its country is not in the table of countries, or when it takes the Spanish levels and has no CTE zone in the weather selection.

## Which values a weather file takes

The envelope of a building depends on the rules of its country and, in Spain, on its climate zone. So each weather file takes the values of its own place:

- A Spanish weather file takes the Spanish levels of its climate zone of the CTE (the Spanish building code).
- A weather file of another country takes the levels of the national typology of that country (see "Other countries" below). Portugal and Andorra, which have no typology of their own, take the Spanish levels with a climate zone of similar climate.
- The country of a weather file is given by the first three letters of its name.

Two columns of the weather selection, `20_Residential_Building/02_Config/11_Weather_selection.csv`, set this, and the user can change them:

- `cte_zone`: the climate zone of the CTE of a weather file that takes the Spanish levels, for example `C1` for Bilbao. The letter is the winter zone (`alpha`, `A` to `E`), which sets the values of the envelope; the number is the summer zone, which the envelope does not use. It is `-` for the other files.
- `envelope_source`: `-` to take the typology of the country of the file, or the name of another typology. It is used for Rome (`ITA_D`) and Naples (`ITA_C`), whose recent levels follow other Italian climate zones than Milan.

### The CTE zone of each Spanish weather file

The zone comes from table a of annex B of the basic document HE of the CTE of 2019, which gives the zone of each province by elevation. The elevation used is:

- for a SWEC file, which stands for a city, the elevation of the capital of its province, given in annex G of the same document. For example, Girona `C2`, Zaragoza `C3`, Toledo `D3`, Ourense `C3`, Valencia `B3` and Granada `C3`.
- for the other files (TMYx), the elevation of the weather station, from the station list of the NOAA. For example, the TMYx files of Girona and Ourense take `D2` and `C3`.

The elevation written in the header of the weather files is not used, as it is wrong in many of them. Lisbon takes `B2`, Porto `C1` and Andorra `E1`, by similar climate. The zone of each file, with its province, its elevation and where the elevation comes from, is in `99_Readme/20_Residential_Building/Envelope_Sources/CTE_zones.csv`.

## The levels

There are seven new-build levels. Each one stands for the buildings of a period, and is named after the Spanish rule of that period:

| Level | Period | What it stands for |
| --- | --- | --- |
| `PRE1940` | Before 1940 | Load-bearing walls of solid brick of one foot, ceilings of steel joists and brick vaults, wooden windows with single glazing |
| `1940_1959` | 1940 to 1959 | Walls of perforated brick of half a foot, one-way slabs with ceramic blocks, wooden windows with single glazing |
| `1960_1979` | 1960 to 1979 | Cavity walls of hollow brick, without insulation, the same slabs, metal windows with single glazing |
| `NBE79` | 1980 to 2006 | The first Spanish rule on insulation (NBE-CT-79): 4 cm of insulation in the facade and over the top floor, 2 cm under the floor over the garage, double glazing in metal frames with thermal break |
| `CTE2006` | 2007 to 2013 | The building code of 2006 (CTE, basic document HE), with mechanical ventilation |
| `CTE2013` | 2014 to 2019 | The building code of 2013 |
| `CTE2019` | From 2020 | The building code of 2019, with the ventilated facade and the ventilation of the original model |

The levels before the CTE have the same envelope in every zone, as their rules did not ask much more in cold zones. The three CTE levels change with the winter zone, as the code does.

Thermal transmittance (U-value) of each element, in W/m²K, with the thermal bridges of the facade included, as the model computes it from its layers:

| Level | Zone | Facade | Ceiling of the top floor | Floor over the garage | Window | Solar heat gain coefficient of the window |
| --- | --- | --- | --- | --- | --- | --- |
| `PRE1940` | all | 2.76 | 2.78 | 1.87 | 5.00 | 0.69 |
| `1940_1959` | all | 2.53 | 1.94 | 1.45 | 5.00 | 0.69 |
| `1960_1979` | all | 1.69 | 1.94 | 1.45 | 5.70 | 0.72 |
| `NBE79` | all | 0.81 | 0.60 | 0.81 | 3.40 | 0.63 |
| `CTE2006` | α, A | 1.16 | 0.48 | 0.47 | 3.80 | 0.64 |
| `CTE2006` | B | 0.99 | 0.42 | 0.47 | 3.80 | 0.64 |
| `CTE2006` | C | 0.87 | 0.38 | 0.47 | 3.40 | 0.63 |
| `CTE2006` | D | 0.87 | 0.38 | 0.47 | 2.90 | 0.63 |
| `CTE2006` | E | 0.78 | 0.34 | 0.47 | 2.70 | 0.62 |
| `CTE2013` | α | 1.16 | 0.48 | 0.47 | 3.80 | 0.64 |
| `CTE2013` | A | 0.72 | 0.42 | 0.47 | 2.70 | 0.62 |
| `CTE2013` | B | 0.63 | 0.31 | 0.42 | 2.00 | 0.52 |
| `CTE2013` | C | 0.52 | 0.22 | 0.34 | 1.80 | 0.52 |
| `CTE2013` | D | 0.50 | 0.22 | 0.34 | 1.60 | 0.52 |
| `CTE2013` | E | 0.49 | 0.18 | 0.31 | 1.60 | 0.52 |
| `CTE2019` | α, A | 0.54 | 0.48 (α), 0.42 (A) | 0.80 | 2.70 | 0.62 |
| `CTE2019` | B | 0.40 | 0.31 | 0.65 | 2.00 | 0.52 |
| `CTE2019` | C | 0.34 | 0.22 | 0.47 | 2.00 | 0.52 |
| `CTE2019` | D | 0.32 | 0.22 | 0.47 | 1.60 | 0.52 |
| `CTE2019` | E | 0.27 | 0.18 | 0.47 | 1.40 | 0.51 |
| `MODEL` | (Bilbao, C) | 0.49 | 0.49 | 0.33 | 2.00 | 0.60 |

The U-values of the facade, the ceiling and the floor are computed with the standard surface resistances of the Spanish guide DA DB-HE/1: 0.17 m²K/W in total for a facade (0.26 behind the ventilated cladding of `CTE2019`), 0.20 for the ceiling under the ventilated attic and 0.34 for the floor over the unheated garage.

### Why `NBE79` loses less heat than `CTE2006`

In some zones `NBE79` loses less heat than `CTE2006`, although it is the older level. This is intended, and it comes from the rules themselves:

- The CTE of 2006 brought mechanical ventilation, with a constant flow of 48 l/s per apartment. That is much more outdoor air than the airing of the older buildings, which is the same in every level before 2006 (see "Air tightness and ventilation" below).
- In the mild zones (α, A and B), the facade limit of the CTE of 2006 (0.94 and 0.82 W/m²K) needs only 2 or 3 cm of insulation, less than the 4 cm that this model gives to `NBE79`.
- Both levels have the same thermal bridges, 0.25 W/m²K.

So an apartment zone of `NBE79` has a heat loss coefficient of 62 W/K in every zone, and one of `CTE2006` from 90 W/K (α) to 73 W/K (E). From `CTE2013` on, the insulation is thick enough to make up for the ventilation in the cold zones.

## Retrofits

A retrofit starts from one of the four levels before the CTE (`PRE1940`, `1940_1959`, `1960_1979` and `NBE79`) and renews some of its elements. There are three packages, each one adding to the one before:

- `W`: new windows.
- `W+F`: new windows and insulation outside the facade.
- `W+F+R`: new windows, insulation outside the facade and insulation over the ceiling of the top floor.

Other combinations (the facade alone, the roof alone, the floor over the garage) are not offered, as they are uncommon in practice. The floor over the garage is never renewed.

In Spain, each package follows the requirements of the CTE of 2006, of 2013 or of 2019 for the elements of an existing building that are renewed (`20_Residential_Building/02_Config/20_Envelope_retrofit_requirements.csv`). So there are 4 starting levels × 3 packages × 3 versions = 36 Spanish retrofits.

- A retrofit adds only what the rule asks for. The insulation added is the smallest whole number of centimetres that meets the U-value limit of the element, without its thermal bridges. An element that already meets the limit is left as it is. So some retrofits give the same building: for example, the facade of `NBE79` already meets the limit in many zones.
- The CTE of 2006 asked only big renovations to meet the values of new buildings. The retrofits of 2006 take those values.
- The CTE of 2013 gives limits for single elements (its table 2.3), and asks a renovation of more than 25 % of the envelope not to exceed the demand of a reference building with the values of 2006. The retrofits of 2013 take the stricter of the two, element by element. So they are often equal to those of 2006.
- The CTE of 2019 gives the limits of its table 3.1.1.a for the elements that are renewed.
- The new window is the double-glazed window of the catalogue with the highest U-value that meets the limit of the window, with the air permeability of the class asked by the rule of that version and zone.
- The insulation of the facade is expanded polystyrene (EPS) under a render of 1 cm: an external thermal insulation composite system (ETICS). The old render stays under it. A facade that already has such a system of EPS (`NBE79`) gets its insulation made thicker instead. A renewed facade gets the thermal bridges of an insulated facade (0.25 W/m²K) and the finish of an ETICS.
- The insulation of the ceiling of the top floor goes over the slab, on the side of the attic.
- A retrofit keeps the ventilation of its starting level.

## Layers and thicknesses

- Each level has its own layers. The layers of each element are in `20_Residential_Building/02_Config/17_Envelope_layers.csv`, and their materials in `16_Envelope_materials.csv`.
- The thermal properties of the materials come from the Catalogue of Construction Elements of the CTE (Catálogo de Elementos Constructivos, IETcc, version 6.3 of 2010). The catalogue gives masonry and slabs as a resistance for a thickness, so their conductivity is that thickness divided by that resistance. The levels `CTE2006` to `CTE2019` keep the brick leaf, the air gap, the lining and the slabs of the original model, with their own properties.
- The insulation is always on the outside: an ETICS on the facade (the ventilated cladding of the original model in `CTE2019`), insulation over the slab of the top floor, and insulation under the slab over the garage. This keeps the slab edges and the pillars inside the insulation, which matches the small thermal bridges taken for insulated facades.
- The insulation thickness is the smallest whole number of centimetres that meets the U-value of the rule. So each element is equal to, or a little better than, what the rule asks.
- In the CTE levels, the U-values of new buildings come from the rule of each version: table 2.2 of the CTE of 2006 (the limits of each zone), the indicative values of appendix E of the CTE of 2013 and those of annex E of the CTE of 2019. The NBE-CT-79 gives limits by element; the 4 cm of `NBE79` meet them.

## Thermal bridges

Thermal bridges are the parts of the facade that lose more heat than the wall: the edges of the floor slabs, the pillars, and the frames of the windows. The model has no surface for them. They are added to the facade as an increase of its U-value:

| Facade | Increase of the U-value [W/m²K] |
| --- | --- |
| `PRE1940` (uninsulated) | 0.20 |
| `1940_1959` (uninsulated) | 0.25 |
| `1960_1979` (uninsulated) | 0.30 |
| Insulated facades (`NBE79`, `CTE2006`, `CTE2013`, retrofits of the facade) | 0.25 |
| `CTE2019` | 0.05 |

- For insulated facades, the value of 0.25 comes from the atlas of the Spanish guide DA DB-HE/3, with the measures of an apartment zone of the model (21 m² of facade, 10.4 m of slab edge, 5.4 m of pillars and one window). With the insulation outside, the slab edges and the pillars almost disappear, and the edge of the window remains. The reference building of the Spanish certification procedures gives the same order (0.23 W/m²K).
- `CTE2019` takes 0.05, as its limits of annex E assume that the thermal bridges are treated, and the atlas gives 0.04 when the insulation reaches the window frame.
- The values of the uninsulated facades are an estimate, within 0.20 to 0.30, without a published source.
- The increase is applied by raising the conductivity of one layer, the one with the largest thermal resistance (the insulation, or the brick when there is none). So the thicknesses, and the thermal mass, stay the same. When a retrofit adds insulation next to a thin insulation, the two layers share the increase.

## Facade finish

The outer surface of a facade exchanges heat with the sun and the wind:

- Uninsulated facades (render of cement or lime): solar absorptance 0.6, rough surface.
- ETICS (`NBE79`, `CTE2006`, `CTE2013` and the retrofits of the facade): solar absorptance 0.4, medium rough surface, a light colour.
- `CTE2019` keeps the ventilated facade of the original model: solar absorptance 0.2 and the fixed exterior convection coefficient of 7.7 W/m²K, which stands for the still air behind the cladding.

Every facade that is not ventilated loses the fixed convection coefficient of the model: EnergyPlus then computes the convection with the wind.

## Windows

The Spanish windows come from a catalogue of frames and glazings (`20_Residential_Building/02_Config/18_Envelope_windows.csv`). Their U-values and solar factors are those of the tables of the Catalogue of Construction Elements of the CTE, with 20 % of frame. The model takes the U-value of the whole window and its solar heat gain coefficient, computed as 0.8 · solar factor of the glazing + 0.2 · 0.04 · U-value of the frame · 0.8 (the frame absorbs 80 % of the sun).

Two windows are not in the catalogue, as it does not go below 1.8 W/m²K:

- 1.6 W/m²K: double glazing 4-15-4 with an emissivity of 0.03 and a PVC frame of three chambers, computed with the values of glazing and frame of the catalogue.
- 1.4 W/m²K: the same with argon and a PVC frame of five chambers, a typical value of manufacturers, not verified.

## Air tightness and ventilation

### Infiltration

The infiltration of each zone with a facade is computed with the method of annex H of the basic document HE of the CTE of 2019:

- The air flow at 50 Pa is 0.629 · (Co · Ao + Ch · Ah), in m³/h, with Ao and Ah the areas of the opaque facade and of the windows of the zone, and Co and Ch their air permeabilities at 100 Pa, in m³/h·m².
- The mean infiltration is that flow divided by 20. It is constant all year.

| Level | Opaque part, Co | Windows, Ch | Infiltration of an apartment zone |
| --- | --- | --- | --- |
| `PRE1940` to `1960_1979` | 29 | 100 (windows without class) | 41 m³/h (0.30 air changes per hour) |
| `NBE79` | 29 | 50 (class 1) | 30 m³/h (0.22) |
| `CTE2006`, `CTE2013` | 29 | 50 in zones α to B, 27 in C to E (class 2) | 30 or 25 m³/h (0.22 or 0.19) |
| `CTE2019` | 16 | 27 in zones α to B, 9 in C to E (class 3 and 4) | 17 or 13 m³/h (0.12 or 0.09) |
| `MODEL` | - | - | 0.20 air changes per hour |

The permeabilities are those of the Spanish certification procedures: 29 m³/h·m² for the opaque part of an existing building and 16 for a new one, and the classes of the windows. A retrofit with new windows takes the class of its rule, so its infiltration goes down. The air changes are given on the volume of an apartment zone of the model (135 m³, with the height from floor to floor).

### Ventilation of the apartments

| Level | Ventilation | Outdoor air of an apartment zone |
| --- | --- | --- |
| `PRE1940` to `NBE79` and their retrofits | Natural, by opening the windows | 0.19 l/s per m² of floor, constant (9.5 l/s per zone) |
| `CTE2006`, `CTE2013` | Mechanical, constant flow | 0.48 l/s per m² of floor, constant (48 l/s per apartment) |
| `CTE2019`, `MODEL` | That of the original model | 3 l/s per person present plus 0.35 l/s per m² |

- Before 2006 the apartments had no mechanical ventilation. The Spanish certification procedures take 0.63 air changes per hour in total for these buildings. The airing is set so that, with the oldest windows, airing and infiltration give 0.63 air changes per hour over the clear height of 2.4 m. The airing is then kept the same in every level before 2006: with better windows, the total air goes down.
- The CTE of 2006 (basic document HS3) asks the ventilation of each room. For an apartment of three bedrooms, two bathrooms and a kitchen, the extraction asks 48 l/s, more than the supply (32 l/s), so 48 l/s is taken, constant. The CTE of 2013 kept the same rule.
- In the model, this outdoor air goes through the ideal loads system of each zone, which heats it, as the outdoor air of the original model does. The free cooling by opening the windows in summer does not change.

## Retail unit

The retail unit follows the level of the building in its facade, windows, finish, floor over the garage and air tightness. It keeps its ventilation and its schedules. The floor between the retail unit and the apartments keeps the layers of the model in every level, as an older building with a renovated shop would have.

## Other countries

A weather file of another country takes the envelope of that country, not the Spanish one.

- The source is the national building typology of TABULA/EPISCOPE, a European project that describes the housing stock of each country by period (the workbooks `tabula-calculator.xlsx` and `tabula-values.xlsx`, and the national brochures). For each level, the model takes the apartment block (or the multi-family house, when the country has no block) of the period that holds the middle year of the level: 1920, 1950, 1970, 1993, 2010, 2017 and 2025.
- There are 22 typologies: 19 countries, the climate zones B and C of Greece, and the climate zones D and C of Italy for Rome and Naples. 17 countries of the weather files have no typology. They take that of a neighbouring or similar country, given with its reason in `20_Residential_Building/02_Config/21_Envelope_countries.csv`.
- Each element takes the layers of the construction with the largest area in the TABULA building, described from the text of TABULA (`23_Envelope_country_constructions.csv` and `24_Envelope_country_layers.csv`). Where TABULA does not give thicknesses, they were proposed, and the table says so.
- The layers reproduce the U-value of TABULA for that construction. With insulation, its thickness is set in whole centimetres. Without insulation, the conductivity of the main layer or of the fill is adjusted to give the U-value, within 0.3 and 3 times the value of the catalogue. In 18 elements the U-value of TABULA cannot be reached within that range, and the table marks them.
- As in Spain, the insulation is always outside: the layers of the country are kept, and only the place of the insulation changes. The thermal bridges are those of the Spanish levels: 0.25 W/m²K for an insulated facade (0.05 in `CTE2019`), and 0.20, 0.25 and 0.30 W/m²K for an uninsulated facade of `PRE1940`, `1940_1959` and `1960_1979`; an uninsulated facade of a later level takes 0.25. The Czech concrete sandwich panels are the exception: their U-value in TABULA already includes their thermal bridges, so their layers give that U-value less 0.25, and the total is that of TABULA.
- The windows take the U-value and the solar factor of the main window of the TABULA building (`99_Readme/20_Residential_Building/Envelope_Sources/Country_windows.csv`), with 20 % of frame: the solar heat gain coefficient is 0.8 · solar factor + 0.03.
- The air permeabilities are those of the cold Spanish zones of the same period, as most of these climates are colder than zone B. The ventilation is that of the Spanish level of the same period.
- The retrofits of other countries use the two refurbishment levels of TABULA, `usual` and `advanced`, instead of the versions of the CTE: 4 starting levels × 3 packages × 2 refurbishments = 24 retrofits. Each one takes the U-value of TABULA for the facade and the roof after the refurbishment, and the new window. The insulation added follows the same rule as in Spain. Where TABULA gives the advanced refurbishment worse than the usual one in an element (the facade of Poland in `PRE1940` and `1940_1959`, and the window of Hungary in `NBE79`), the advanced one takes the value of the usual one. The new windows take a permeability of 27 m³/h·m² in the usual refurbishment and 9 in the advanced one.

### Recent levels in other countries

The TABULA typologies end around 2010 to 2015. For the two recent levels (`CTE2013`, about 2017, and `CTE2019`, about 2025), each element takes the lowest U-value between the last TABULA building and the national rule for new buildings of that time. So a recent level is never worse than the last TABULA building, and `CTE2019` is never worse than `CTE2013`. The insulation is made thicker until the layers meet that value.

- The rules were checked in their official texts, or in official secondary sources (ministries, government agencies, statutory bodies). `99_Readme/20_Residential_Building/Envelope_Sources/Recent_requirements.csv` gives, for each rule, its values, the document where they were read and how they were checked. `Recent_levels.csv`, in the same folder, gives the values of each recent level and where each one comes from.
- France has no U-value limits for the envelope, only limits of demand and consumption. Its recent levels keep the last TABULA building, built under the rule of 2012.
- Sweden gives only a limit for the mean U-value of the whole envelope. Its two recent levels, and those of Finland, which takes its typology, take the values of Norway (TEK17: 0.18, 0.13, 0.10 and 0.80 W/m²K for facade, roof, floor and window) where they are lower than those of TABULA. Norway is a neighbouring country of similar climate, and its values were checked in the text of its rule.
- Italy has several climate zones. Milan takes the values of zone E, Rome those of zone D and Naples those of zone C, from the decree of 26 June 2015 on minimum requirements. The decree of 28 October 2025, in force from June 2026, keeps the same values.
- In Greece and Hungary the level of 2017 takes the rule before the one of 2017 or 2018, as the new one applied only from then.
- Several rules give the U-value of a floor on the ground, not of a floor over an unheated garage (United Kingdom, Ireland, Norway, Cyprus). That value is used for the floor over the garage.

## Heat loss coefficient

The heat loss coefficient H tells how much heat a zone loses to the outdoor air per kelvin of difference between inside and outside, in W/K. The run computes it for the model of each run, and gives it in the annual summary:

- `H_apt_W_K`: an apartment zone of an intermediate floor. It adds the facade (with its thermal bridges), the window, the infiltration and the ventilation with every occupant present.
- `H_ret_W_K`: the retail unit, with its facade, its windows and its infiltration. Its ventilation is not counted, as no variant changes it, nor the floor over the unheated garage.

| Level | α | A | B | C | D | E |
| --- | --- | --- | --- | --- | --- | --- |
| `PRE1940` | 118 | 118 | 118 | 118 | 118 | 118 |
| `1940_1959` | 113 | 113 | 113 | 113 | 113 | 113 |
| `1960_1979` | 101 | 101 | 101 | 101 | 101 | 101 |
| `NBE79` | 62 | 62 | 62 | 62 | 62 | 62 |
| `CTE2006` | 90 | 90 | 86 | 79 | 76 | 73 |
| `CTE2013` | 90 | 73 | 66 | 61 | 59 | 59 |
| `CTE2019` | 62 | 62 | 54 | 52 | 49 | 46 |

These are the values of an apartment zone, in W/K. The model as it is written (`MODEL`) gives 60 W/K for an apartment zone and 382 W/K for the retail unit. The retail unit goes from 1 202 W/K in `PRE1940` to 221 W/K in `CTE2019`, zone E. In the other countries an apartment zone goes from about 40 to 116 W/K.

## Heating and cooling capacities

The heating and cooling capacities of each run are sized for the climate of its weather file from its degree-days, as `Simulation.md` explains. Those formulas were fitted with the envelope of the model. An old building loses about twice as much heat, so it needs about twice as much heating. So each formula is multiplied by a correction for the envelope:

capacity = formula of the degree-days · (H / H_base) ^ exponent

H is the heat loss coefficient of the run (`H_apt_W_K` for the heating of each apartment zone, `H_ret_W_K` for the retail unit), and H_base that of the model as it is written. With `MODEL` the ratio is 1, so its capacities do not change. The result is then rounded up to the next 500 W, as before.

| System | Exponent | How well it fits |
| --- | --- | --- |
| Heating of each apartment zone | 1.01 | Good: the error is within ±23 %, and the typical error is about 9 % |
| Heating of the retail unit | 1.09 | Poor: errors up to 3 times in mild climates |
| Cooling of the retail unit | 0 (no correction) | The envelope has no clear effect on the peak cooling load |

The exponents were fitted on 60 annual simulations without capacity limits: 12 climates (six Spanish ones, from Las Palmas to Burgos, and Helsinki, Berlin, Paris, Rome, Athens and Warsaw), each with the model as it is written and four variants spread over the levels, the retrofits and the countries. For each run and each system, the load that is exceeded in only 1 % of the hours of the year (the 99th percentile, as for the formulas of the degree-days) was compared with that of the model in the same climate.

- The heating of the apartments follows H almost in proportion. So the share of zone-hours below the setpoint stays close to that of the model.
- The heating of the retail unit has its peak in the morning, when it heats up from its night setback. In a mild climate the model needs little heating there (2.5 kW in Sevilla), while an old envelope needs 7 to 12 kW. A single exponent cannot follow both mild and cold climates: in Sevilla it gives about a third of the heating that the old variants need, so their retail unit stays below its setpoint more often.
- The cooling of the retail unit depends little on the envelope: an old envelope lets more heat out at night but also lets more sun in through its windows. The correction is left out (exponent 0).

A check with 35 runs (Bilbao, Burgos, Sevilla, Helsinki and Milan, with the model and six variants) gave these results with the corrected capacities:

- Apartments: between 0.3 and 2.9 % of the zone-hours below the heating setpoint, as with the model in the same climates (0.5 to 1.6 %). The heating of the apartments goes down from `PRE1940` to `CTE2019`, apart from the effect of the mechanical ventilation explained above.
- Retail unit: up to about 600 hours below the heating setpoint in some variants (the model has 50 to 200), mostly in mild climates and in well insulated variants of cold climates. In Helsinki, the well insulated variants of the retail unit also stay above the cooling setpoint for up to about 600 hours, as its cooling is not corrected. So the retail unit of a variant is less well served than that of the model.

The exponents are settings of `20_Residential_Building/02_Config/13_HVAC_Sizing.csv` (`apt_heating_h_exponent`, `ret_heating_h_exponent`, `ret_cooling_h_exponent`), with the heat capacity of the air used for H (`air_heat_capacity`).

## What is not verified

- The elevation limits of annex B of the CTE were read from the position of the labels of a chart. The zones of the files near a limit (marked in `CTE_zones.csv`) may be one step off.
- The air permeability of 100 m³/h·m² of a window without class, and the division of the flow at 50 Pa by 20.
- The window of 1.4 W/m²K (not in the catalogue) and that of 1.6 W/m²K (computed).
- The density of the EPS, and the brick vaults of `PRE1940`.
- The thermal bridges of the three uninsulated levels.
- The solar absorptances and the roughness of the finishes.
- The program of the apartment (three bedrooms, two bathrooms and a kitchen) that sets the mechanical ventilation.
- The assignment of a typology to the 17 countries without one, and the CTE zones of Lisbon, Porto and Andorra.
- The climate zones of Greece taken for Athens and Tirana.
- Some layers of other countries are proposals, because TABULA gives only the type of construction or only its U-value.
- The thermal properties of the materials of other countries are those of the Spanish catalogue.
- Timber frame walls are modelled as a continuous layer of insulation, without the studs.
- A few rules of other countries could not be checked in any source (Austria 2011, Belgium 2014, Norway 2010, Poland 2014 and Slovenia 2010). None of them changes a level, because the TABULA building is equal or better. Finland was not checked, as it takes the values of Sweden.
- Some values were read in a source weaker than the rest of their rule: the roof of Ireland, the window of the Netherlands of 2021, the floor of Greece of 2010 and the values of the Czech standard ČSN 73 0540-2. The official texts of Cyprus, Ireland, Slovenia of 2022 and Sweden before 2020 could not be downloaded, and official secondary sources were used.
- The correction factor of the Slovenian rule of 2022, the Hungarian decree 9/2023 and the Austrian guideline OIB 6 of 2023 were not read.

## Sources

Spain:

1. CTE, basic document HE, version of 2019 with the changes up to 2022: <https://www.codigotecnico.org/pdf/Documentos/HE/DBHE.pdf>. Tables 3.1.1.a, 3.1.3.a and 3.2; annexes B, E, G and H.
2. Basic document HE of 2013, Orden FOM/1635/2013, BOE of 12 September 2013: <https://www.boe.es/boe/dias/2013/09/12/pdfs/BOE-A-2013-9511.pdf>. Tables 2.3, 2.4, E.1 and E.2; section 2.2.2.1; appendices B and D.
3. Basic document HE of 2006: <https://www.codigotecnico.org/pdf/Documentos/HE/DBAnteriores/DBHE_200602.pdf>. Section HE1: section 1.1, tables 2.1 and 2.2, section 2.3.
4. Condiciones técnicas de los procedimientos para la evaluación de la eficiencia energética de los edificios, Ministerio para la Transición Ecológica and Ministerio de Fomento, February 2020. Table 14 (0.63 air changes per hour, permeabilities by class of window), tables 29 and 35.
5. NBE-CT-79, Real Decreto 2429/1979, BOE of 22 October 1979: <https://www.boe.es/boe/dias/1979/10/22/pdfs/A24524-24550.pdf>. Table 2.
6. CTE, basic document HS, section HS3, versions of 2006 (<https://www.codigotecnico.org/pdf/Documentos/HS/DBAnteriores/DBHS_200603.pdf>) and 2017 (<https://www.codigotecnico.org/pdf/Documentos/HS/DBAnteriores/DBHS_201707.pdf>). Table 2.1.
7. Catálogo de Elementos Constructivos del CTE, Instituto Eduardo Torroja, version 6.3, March 2010: <https://www.codigotecnico.org/pdf/Programas/CEC/CAT-EC-v06.3_marzo_10.pdf>. Sections 3 (materials) and 4.3 (windows).
8. Documento de Apoyo DA DB-HE/1, calculation of the characteristic parameters of the envelope: <https://www.codigotecnico.org/pdf/Documentos/HE/DA_DB-HE-1_Calculo_de_parametros_caracteristicos_de_la_envolvente.pdf>. Tables 1, 2, 6 and 10.
9. Documento de Apoyo DA DB-HE/3, thermal bridges: <https://www.codigotecnico.org/pdf/Documentos/HE/DA-DB-HE-3_Puentes_termicos.pdf>. Atlas, sections 5.2 to 5.7.
10. NOAA, station list of the Integrated Surface Database: <https://www.ncei.noaa.gov/pub/data/noaa/isd-history.csv>.

TABULA/EPISCOPE:

11. Calculation workbook with the buildings of every typology: <https://episcope.eu/fileadmin/tabula/public/calc/tabula-calculator.xlsx>. Sheet `Calc.Set.Building`.
12. Values workbook, 6 September 2016: <https://episcope.eu/fileadmin/tabula/public/calc/tabula-values.xlsx>. Sheet `Tab.Building.Constr`.
13. National typology brochures and scientific reports, linked from <https://episcope.eu/building-typology/country/>. For example, Spain (Instituto Valenciano de la Edificación): <https://episcope.eu/fileadmin/tabula/public/docs/brochure/ES_TABULA_TypologyBrochure_IVE.pdf>.

Rules of other countries (the document of each value is in `Envelope_Sources/Recent_requirements.csv`):

14. Austria, OIB-Richtlinie 6, editions of 2015 and 2019.
15. Belgium (Flanders), EPB requirements from 2016: <https://www.vlaanderen.be/epb-pedia/epb-plichtig-toepassing-en-eisen/epb-eisentabellen-per-aanvraagjaar/u-waarden-huidig>.
16. Bulgaria, Ordinance n.º 7 of 2004 (text of 2015) and Ordinance RD-02-20-3 of 2022.
17. Cyprus, decrees KDP 119/2016 and 121/2020, through a presentation of ETEK: <https://www.etek.org.cy/uploads/Genikes-Eidiseis/2019/30-12/1ec5015e3f.pdf>.
18. Czech Republic, decrees 78/2013 and 264/2020, and standard ČSN 73 0540-2:2011.
19. Germany, EnEV 2014 and GEG, annex 1: <https://www.gesetze-im-internet.de/geg/anlage_1.html>.
20. Denmark, BR18, annex 2: <https://bygningsreglementet.dk/media/xpbnqh5c/bilag_2.pdf>.
21. France, RT 2012 and RE 2020.
22. United Kingdom, SAP 2012 (appendix R) and Approved Document L of 2021.
23. Greece, KENAK 2010 and TOTEE 20701-1/2017.
24. Hungary, decree 7/2006 TNM, consolidated text of 2018: <https://njt.jog.gov.hu/jogszabaly/2006-7-20-6F.9>.
25. Ireland, Technical Guidance Document L of 2011 and 2019.
26. Italy, decrees of 26 June 2015 (appendix A) and of 28 October 2025.
27. Netherlands, Staatsblad 2014, 342 and 2019, 501.
28. Norway, TEK10 and TEK17, sections 14-2 and 14-3: <https://www.dibk.no/regelverk/byggteknisk-forskrift-tek17/14/14-2>.
29. Poland, Warunki techniczne, annex 2 (Dz.U. 2022 poz. 1225).
30. Serbia, Pravilnik o energetskoj efikasnosti zgrada (61/2011).
31. Sweden, BBR up to BFS 2020:4, table 9:2a.
32. Slovenia, PURES 2010 and PURES 2022.
