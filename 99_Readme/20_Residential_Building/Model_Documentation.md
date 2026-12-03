# Residential Building Bilbao — EnergyPlus Simulation Model Documentation

**Location:** Bilbao, Spain (CTE climate zone C1)
**Simulation engine:** EnergyPlus 26.1
**Model file:** `20_Residential_Building/05_Models/Residential_Building.idf`

---

## Table of Contents

1. [Overview](#1-overview)
2. [Building Geometry](#2-building-geometry)
3. [Constructions](#3-constructions)
4. [Ventilation Systems](#4-ventilation-systems)
5. [Heating & Cooling Systems](#5-heating--cooling-systems)
6. [Shading Systems](#6-shading-systems)
7. [Control Approaches](#7-control-approaches)
8. [Occupancy and Setpoint Schedules](#8-occupancy-and-setpoint-schedules)
9. [Specific Implementation Approach in EnergyPlus](#9-specific-implementation-approach-in-energyplus)
10. [Output Information](#10-output-information)
11. [Model Limitations and Assumptions](#11-model-limitations-and-assumptions)
12. [Complete Model Inventory](#12-complete-model-inventory)

---

## 1. Overview

This model represents a high-rise residential building located in Bilbao, Spain, within CTE (Código Técnico de la Edificación) climate zone C1. The building combines ground-floor retail space, seven residential floors, and an underground parking garage.

The model evaluates the thermal and energy performance of the envelope, ventilation strategy, and heating/cooling systems under realistic occupancy and control conditions. It is built as a fully parametric EnergyPlus input file: building dimensions, zoning, constructions, schedules, HVAC capacities, and control logic are all generated programmatically. Any parameter can be changed without manually re-drafting the geometry.

**Building program, bottom to top:**

| Level | Use | Conditioning |
|---|---|---|
| Underground garage | Parking | Unconditioned, mechanically ventilated |
| Ground floor | Retail premises | Heated and cooled |
| Floors 1–7 | Residential apartments (4 per floor) | Heated only |
| Attic (below roof) | Unoccupied roof void | Unconditioned, mechanically ventilated |

**Headline model statistics:**

| Metric | Value |
|---|---|
| Thermal zones | 66 |
| Opaque surfaces | 439 |
| Windows | 60 |
| Total conditioned floor area (all levels) | 4,305.6 m² |
| Building footprint | 20.75 m × 20.75 m (square) |
| Residential floors | 7 |
| Apartments per floor | 4 |

---

## 2. Building Geometry

### 2.1 Footprint and Zoning Logic

The building footprint is a 20.75 m × 20.75 m square (430.6 m² per floor), axis-aligned with one façade facing due south. A central core (5.5 m × 5.5 m, 30.25 m²) houses vertical circulation (stairs/lift) and is modeled as an unconditioned buffer zone. It does not touch any exterior façade.

Each residential floor contains four L-shaped apartments (~100 m² each), arranged symmetrically around the core, one per building corner. Each apartment is split into two thermal zones along its diagonal, so that every zone has exactly one full, uninterrupted façade (10.375 m) facing one cardinal direction. This produces eight apartment zones plus one core zone per residential floor.

The ground floor, by contrast, is a single open retail zone with no internal zoning; the core shaft continues structurally through this level but is not separately thermally zoned there.

**Typical apartment floor plan (floors 1–7):**

![Typical apartment floor plan](images/plan_apartment_floor.jpg)

**Ground floor plan (retail):**

![Ground floor plan](images/plan_ground_floor.jpg)

### 2.2 Vertical Massing

| Level | Floor-to-floor / clear height | Boundary condition (floor) |
|---|---|---|
| Garage | 3.0 m clear | Ground |
| Retail (ground floor) | 3.8 m floor-to-floor | Interzone (garage below) |
| Apartments (×7) | 2.7 m floor-to-floor, 2.4 m clear | Interzone (stacked) |
| Attic | 1.5 m at the eave, rising to the ridge | Interzone (roof below) |

**North–South section:**

![North-South section](images/section_ns.jpg)

### 2.3 Roof Geometry

The roof is a four-hip (pyramidal) roof with a 30% slope. Because the plan is square, all four hip lines converge to a single ridge point at the building's geometric center, rather than a ridge line.

The roof springs directly from the top of the seventh floor with **zero eave height** — there is no vertical attic façade at the perimeter. The sloped roof planes themselves form the entire building envelope above floor 7.

| Roof metric | Value |
|---|---|
| Ridge height above the eave | 3.11 m |
| Actual sloped roof area | 449.5 m² |
| Roof area in plan projection | 430.6 m² |
| Total building height (grade to ridge) | 25.81 m |

### 2.4 Fenestration

All façades carry a uniform 25% window-to-wall ratio (WWR), applied individually to each apartment zone's exterior wall and to each of the four retail façades. Windows are simple double-glazed units (see [§3.12](#312-windows)).

Each window is sized from its target area (wall length × wall height × 25%) rather than from fixed dimensions. Window height is set to a constant 60% of the wall's floor-to-floor height, and window width is then derived from the target area, so every wall reaches exactly 25% WWR regardless of its length. Every window is centered on its host wall both horizontally and vertically — there is no sill or head offset — which is a modeling simplification rather than a value taken from an original design drawing.

### 2.5 Solar Context

Four vertical shading planes are placed 20 m from each façade, matching the building's own ridge height. They represent a symmetrical urban context and provide a conservative, self-shaded solar exposure baseline (see [§6.1](#61-context-shading-urban-massing)).

**Isometric view — building and context shading:**

![Isometric view of building and shading](images/isometric_shading.jpg)

---

## 3. Constructions

All opaque constructions are built up from named material layers. Layer order and thermal properties represent realistic residential construction practice for the CTE C1 climate zone.

This section describes the model as it is written, which case 20 simulates as the envelope variant `MODEL`. The other envelope variants of case 20 replace the layers of the façade (§3.1), of the floor over the garage (§3.3) and of the floor between the top floor and the attic (§3.7), the windows (§3.12), the infiltration (§4.1) and the ventilation of the apartments (§4.4) with those of another period or of a retrofit. They are explained in `Envelope_Variants.md`, in this same folder.

Each construction below is documented as a single, complete table listing every layer in build-up order, together with the full thermal properties of every material — thickness, conductivity (k), density (ρ), specific heat (cp), and surface roughness. Layers are listed from the "outside" face of the assembly to the "inside" face, as noted for each element; the resulting U-value follows the table.

Solar and visible absorptance are only physically meaningful for a construction's two **exposed** faces — the outermost layer's outer surface and the innermost layer's inner surface — since these are the only surfaces that can receive incident radiation. These properties are therefore listed only for the first and last layer of each construction; buried, sandwiched layers show "—" for both.

Surface roughness is likewise only meaningful for a construction's two exposed faces, for the same reason: it feeds into the correlations EnergyPlus uses to calculate the convective heat transfer coefficient at a surface, and only an exposed surface exchanges heat by convection with an air stream. It is therefore listed only for the first and last layer of each construction, alongside solar and visible absorptance — buried layers show "—" for all three.

Where a surface's convection coefficient is fixed directly instead of calculated from roughness (the façade's outer layer, [§3.1](#31-exterior-wall--ventilated-façade)), a note flags that the value is present for completeness but not actually used by the simulation.

### 3.1 Exterior Wall — Ventilated Façade

The exterior wall follows a ventilated-cavity ("fachada ventilada") design per ISO 6946 Annex D. From the outdoors, the cladding and the ventilated air cavity are treated as thermally negligible. The insulation layer is exposed directly to a still-air-equivalent film coefficient, representing a sheltered, non-forced-convection cavity, rather than the wind-exposed exterior film normally used for exposed walls.

**Construction: `Standard_Facade_C`** — outdoor face → indoor face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Insulation | 5.0 cm | 0.036 | 30 | 1000 | Medium rough¹ | 0.20 | 0.20 |
| 2 | Brick masonry leaf | 24.0 cm | 1.33 | 1600 | 840 | — | — | — |
| 3 | Air gap | 5.0 cm | 0.29 | 1.2 | 1000 | — | — | — |
| 4 | Gypsum board lining | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |

¹ Not used by the simulation: this surface's outside-face convection coefficient is fixed directly by `SurfaceProperty:ConvectionCoefficients` rather than calculated from roughness (see [§9.2](#92-geometry-objects)). The value is listed for completeness only.

**U-value: 0.51 W/m²K** with the standard exterior surface resistance (0.04 m²K/W). With the exterior coefficient that the model fixes (7.7 W/m²K, 0.13 m²K/W), the U-value that the simulation uses is 0.49 W/m²K.

### 3.2 Roof

The roof is intentionally **uninsulated** — a waterproofing membrane over the structural concrete slab only. This reflects a design case where thermal insulation is provided at the floor below ([§3.7](#37-floor-between-top-floor-and-attic)) rather than at roof level.

**Construction: `Standard_Roof_C`** — outdoor (sky-facing) face → indoor (attic-facing) face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Waterproofing membrane | 1.0 cm | 0.19 | 1100 | 1000 | Rough | 0.85 | 0.85 |
| 2 | Structural concrete slab | 20.0 cm | 1.65 | 2300 | 1000 | Medium rough | 0.70 | 0.70 |

**U-value: 2.91 W/m²K**

### 3.3 Floor Over Garage / Under Retail

Insulation is applied to the underside of the structural slab. A suspended (drop) ceiling forms the visible finish on the garage side, separated from the slab by a service cavity. The retail-facing (upper) side carries a plain flooring finish.

**Construction: `Floor_Over_Garage`** — garage face → retail face

| # | Layer | Thickness / R-value | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Suspended ceiling tile | 1.5 cm | 0.058 | 300 | 1000 | Medium rough | 0.50 | 0.50 |
| 2 | Service cavity (unventilated air gap) | R = 0.18 m²K/W | — | — | — | — | — | — |
| 3 | Insulation | 8.0 cm | 0.035 | 30 | 1000 | — | — | — |
| 4 | Structural concrete slab | 25.0 cm | 1.65 | 2300 | 1000 | — | — | — |
| 5 | Flooring finish | 5.0 cm | 1.4 | 2000 | 1000 | Medium smooth | 0.60 | 0.60 |

**U-value: 0.325 W/m²K**

### 3.4 Floor Over Retail / Under First-Floor Apartments

Same insulated, suspended-ceiling principle as [§3.3](#33-floor-over-garage--under-retail), applied at the retail/first-floor interface. Two variants exist depending on the zone type above: apartment zones receive a timber finish ([§3.9](#39-interior-partitions--within-a-dwelling) gives the wood/air-gap detail); the core zone does not.

**Construction: `Floor_Over_Retail_Apt`** (apartment zones above) — retail face → apartment face

| # | Layer | Thickness / R-value | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Suspended ceiling tile | 1.5 cm | 0.058 | 300 | 1000 | Medium rough | 0.50 | 0.50 |
| 2 | Service cavity (unventilated air gap) | R = 0.18 m²K/W | — | — | — | — | — | — |
| 3 | Insulation | 5.0 cm | 0.035 | 30 | 1000 | — | — | — |
| 4 | Structural concrete slab | 25.0 cm | 1.65 | 2300 | 1000 | — | — | — |
| 5 | Flooring finish | 5.0 cm | 1.4 | 2000 | 1000 | — | — | — |
| 6 | Air gap | R = 0.16 m²K/W | — | — | — | — | — | — |
| 7 | Timber floor finish | 1.8 cm | 0.14 | 650 | 1600 | Medium smooth | 0.60 | 0.60 |

**U-value: 0.398 W/m²K**

**Construction: `Floor_Over_Retail_Core`** (core zone above) — retail face → core face

| # | Layer | Thickness / R-value | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Suspended ceiling tile | 1.5 cm | 0.058 | 300 | 1000 | Medium rough | 0.50 | 0.50 |
| 2 | Service cavity (unventilated air gap) | R = 0.18 m²K/W | — | — | — | — | — | — |
| 3 | Insulation | 5.0 cm | 0.035 | 30 | 1000 | — | — | — |
| 4 | Structural concrete slab | 25.0 cm | 1.65 | 2300 | 1000 | — | — | — |
| 5 | Flooring finish | 5.0 cm | 1.4 | 2000 | 1000 | Medium smooth | 0.60 | 0.60 |

**U-value: 0.450 W/m²K**

### 3.5 Interior Floor Between Residential Storeys — Apartment Zones

Apartment floors receive a timber finish over the structural build-up, at the explicit request of the design brief, and a gypsum ceiling finish on the underside — this floor carries no suspended ceiling, so the structural slab is not left exposed as the visible ceiling.

**Construction: `Interior_Floor_Apt`** — upper (floor) face → lower (ceiling) face

| # | Layer | Thickness / R-value | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Timber floor finish | 1.8 cm | 0.14 | 650 | 1600 | Medium smooth | 0.60 | 0.60 |
| 2 | Air gap | R = 0.16 m²K/W | — | — | — | — | — | — |
| 3 | Flooring screed | 5.0 cm | 1.4 | 2000 | 1000 | — | — | — |
| 4 | Impact-noise insulation | 2.0 cm | 0.045 | 60 | 1000 | — | — | — |
| 5 | Structural concrete slab | 20.0 cm | 1.65 | 2300 | 1000 | — | — | — |
| 6 | Gypsum ceiling finish | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |

**U-value: 0.89 W/m²K**

### 3.6 Interior Floor Between Residential Storeys — Core Zone

The core zone retains a conventional finish, with no timber layer, but still receives the same gypsum ceiling treatment as [§3.5](#35-interior-floor-between-residential-storeys--apartment-zones) on its underside.

**Construction: `Interior_Floor`** — upper (floor) face → lower (ceiling) face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Flooring screed | 5.0 cm | 1.4 | 2000 | 1000 | Medium smooth | 0.60 | 0.60 |
| 2 | Impact-noise insulation | 2.0 cm | 0.045 | 60 | 1000 | — | — | — |
| 3 | Structural concrete slab | 20.0 cm | 1.65 | 2300 | 1000 | — | — | — |
| 4 | Gypsum ceiling finish | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |

**U-value: 1.20 W/m²K**

### 3.7 Floor Between Top Floor and Attic

Because the roof itself is uninsulated ([§3.2](#32-roof)), the thermal boundary of the conditioned volume is placed at this floor instead. Insulation sits on the attic-facing side, protected by a walkable concrete topping above it; the floor-7-facing underside receives the same gypsum ceiling finish as [§3.5](#35-interior-floor-between-residential-storeys--apartment-zones)–3.6, since this floor also carries no suspended ceiling.

**Construction: `Attic_Insulated_Floor`** — attic (upper) face → floor-7 (lower, ceiling) face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Concrete topping (walkable finish over insulation) | 5.0 cm | 1.65 | 2300 | 1000 | Medium rough | 0.70 | 0.70 |
| 2 | Insulation | 6.0 cm | 0.036 | 30 | 1000 | — | — | — |
| 3 | Structural concrete slab | 20.0 cm | 1.65 | 2300 | 1000 | — | — | — |
| 4 | Gypsum ceiling finish | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |

**U-value: 0.49 W/m²K**

### 3.8 Interior Partitions — Between Dwellings

Full acoustic partition, used between different apartments and between an apartment and the core.

**Construction: `Interior_Acoustic_Partition`** — symmetric, no distinguished "outside" face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Gypsum board | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |
| 2 | Mineral wool | 7.0 cm | 0.04 | 40 | 1000 | — | — | — |
| 3 | Gypsum board | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |

**U-value: 0.49 W/m²K**

### 3.9 Interior Partitions — Within a Dwelling

Lighter partition, used only for the diagonal partition between the two thermal zones of the same apartment. Acoustic performance is not required here, so the mineral wool of [§3.8](#38-interior-partitions--between-dwellings) is replaced with a simple air gap.

**Construction: `Interior_Partition_AirGap`** — symmetric, no distinguished "outside" face

| # | Layer | Thickness / R-value | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Gypsum board | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |
| 2 | Air gap | R = 0.18 m²K/W | — | — | — | — | — | — |
| 3 | Gypsum board | 1.5 cm | 0.25 | 900 | 1000 | Smooth | 0.50 | 0.50 |

**U-value: 2.13 W/m²K**

### 3.10 Below-Grade Garage Slab

Uninsulated cast concrete, consistent with typical unheated below-grade parking construction. Uses a `Ground` outside boundary condition.

**Construction: `Garage_Slab_Ground`** — ground face → garage face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Cast concrete | 20.0 cm | 1.65 | 2300 | 1000 | Rough | 0.70 | 0.70 |

**U-value: 3.43 W/m²K**

### 3.11 Below-Grade Garage Wall

**Construction: `Garage_Wall_Ground`** — ground face → garage face

| # | Layer | Thickness | k (W/m·K) | ρ (kg/m³) | cp (J/kg·K) | Roughness | Solar abs. | Visible abs. |
|---|---|---|---|---|---|---|---|---|
| 1 | Cast concrete | 30.0 cm | 1.65 | 2300 | 1000 | Rough | 0.70 | 0.70 |

**U-value: 2.84 W/m²K**

### 3.12 Windows

All windows use a simplified double-glazing system, defined directly by performance properties rather than individual pane/gas-fill layers.

**Construction: `Standard_Double_Window`**

| Property | Value |
|---|---|
| U-factor | 2.0 W/m²K |
| Solar Heat Gain Coefficient (SHGC) | 0.60 |
| Visible Transmittance | 0.60 |

### 3.13 Summary Table

| Construction | U-value (W/m²K) |
|---|---|
| Exterior wall | 0.51 (0.49 with the fixed exterior coefficient of the model) |
| Roof (uninsulated) | 2.91 |
| Floor: garage / retail | 0.325 |
| Floor: retail / apartments (apartment zones) | 0.398 |
| Floor: retail / apartments (core zone) | 0.450 |
| Interior floor, apartment zones | 0.89 |
| Interior floor, core zone | 1.20 |
| Floor: top floor / attic | 0.49 |
| Partition, between dwellings | 0.49 |
| Partition, within a dwelling | 2.13 |
| Garage slab (ground) | 3.43 |
| Garage wall (ground) | 2.84 |
| Window | 2.0 |

---

## 4. Ventilation Systems

Three independent ventilation mechanisms operate in parallel, each addressing a different purpose.

### 4.1 Infiltration (All Conditioned Zones)

A constant, uncontrolled infiltration rate of **0.2 ACH** is applied to every conditioned zone (apartments and retail). This represents unintentional envelope air leakage at all times. The envelope variants of case 20 replace it by a constant flow computed from the air tightness of their façade and windows (see `Envelope_Variants.md`).

### 4.2 Passive (Free) Cooling Ventilation — Apartments Only

To manage overheating without mechanical cooling, each apartment zone has a temperature-activated natural ventilation allowance.

| Period | Maximum allowance |
|---|---|
| Daytime (07:00–23:00) | 2.0 ACH |
| Night-time / night flush (23:00–07:00) | 4.0 ACH |

This ventilation only engages when the zone air temperature exceeds 22 °C. Once triggered, it remains active for a **minimum of one hour**, even if the temperature drops back below the threshold sooner, to avoid unrealistic rapid on/off cycling. Apartments have no mechanical cooling system; this is their sole means of managing summer overheating.

### 4.3 Constant Ventilation — Unconditioned Spaces

The core, garage, and attic are each ventilated at a constant **2.0 ACH**. This reflects code-driven minimum air renewal for these unconditioned spaces (garage exhaust, roof-void cross-ventilation, stairwell venting), rather than a comfort-driven strategy.

### 4.4 Mechanical Indoor Air Quality (IAQ) Ventilation

Independent of the passive/cooling ventilation above, both apartments and the retail unit receive a base mechanical outdoor-air supply sized for indoor air quality, scaled to real-time occupancy.

| Zone type | Rate | Active period |
|---|---|---|
| Apartments | 3 L/s per person + 0.35 L/s per m², continuous background | Always, scaled by occupied fraction |
| Retail | 3.8 L/s per person + constant 0.5 ACH background | 09:30–21:30 only (30 min before/after the 10:00–21:00 trading hours); fully zero outside this window and on Sundays |

The envelope variants of case 20 before 2006 replace the outdoor air of the apartments by a constant airing of 0.19 L/s per m², and those of 2006 and 2013 by a constant mechanical flow of 0.48 L/s per m² (see `Envelope_Variants.md`). The retail unit keeps its ventilation in every variant.

---

## 5. Heating & Cooling Systems

### 5.1 Apartments — Heating Only

Each of the 56 apartment thermal zones is served by an idealized heating-only system with a capacity limit per zone. The model as written holds **1,000 W** per zone, the value for the Bilbao climate; the simulation of each case sizes it for each run ([§5.3](#53-design-rationale-for-capacity-limits)). There is no mechanical cooling in apartments; summer comfort relies on the passive ventilation strategy of [§4.2](#42-passive-free-cooling-ventilation--apartments-only).

**Heating setpoint schedule (all days):**

| Period | Setpoint |
|---|---|
| 08:00–23:00 | 21 °C |
| 23:00–08:00 | 17 °C |

The thermostat operates with a **±1 °C deadband** around whichever setpoint is currently scheduled (see [§7.1](#71-thermostat-hysteresis-deadband-control)). Heating switches on when the zone drops below setpoint − 1 °C, and switches off once it rises above setpoint + 1 °C.

### 5.2 Retail Unit — Heating and Cooling

The retail zone is served by an idealized system providing both heating and cooling, capacity-limited. The model as written holds **5,000 W heating** and **13,000 W cooling**, the values for the Bilbao climate; the simulation of each case sizes them for each run ([§5.3](#53-design-rationale-for-capacity-limits)).

**Setpoint schedule:**

| Period | Heating | Cooling |
|---|---|---|
| 09:00–21:00 (trading hours + 1 h pre-conditioning) | 21 °C | 25 °C |
| Outside trading hours / Sundays | 15 °C (protective floor) | Fully off |

The heating setpoint never drops to "off." A 15 °C floor is always maintained, preventing excessive cool-down of the space when unoccupied. Cooling, by contrast, is genuinely disabled outside trading hours — there is no cooling setback.

This reflects the different risk profile of under-heating versus unnecessary cooling in an unoccupied retail unit. Heating and cooling each operate on an independent ±1 °C hysteresis band around the currently scheduled setpoint, exactly as described for apartments in [§5.1](#51-apartments--heating-only).

### 5.3 Design Rationale for Capacity Limits

Both systems are deliberately capacity-limited, rather than left unconstrained, to represent realistic equipment sizing. Where actual demand exceeds the available capacity, the zone is simply not fully satisfied for that period.

This is expected, measurable behavior — see the "Setpoint Not Met" output variables in [§10](#10-output-information) — rather than a modeling error. It is a useful diagnostic for evaluating whether the chosen capacities are adequate for the building's envelope and climate.

A capacity that suits Bilbao is far too small in a cold climate or in an old building, and too large in a hot climate or in a well insulated one. So the simulation of each case sizes the three capacities for each run, before the model is simulated.

In case 20, by default, each run is first simulated without capacity limits (a pre-simulation), with the same weather file and the same envelope. The capacity of each system is the 99th percentile of its hourly supply-air load in that pre-simulation: for the heating of the apartments, the median over the 56 apartment zones of the percentile of each zone, given to every zone; for the retail unit, that of its heating and of its cooling. Each capacity is rounded up to the next 500 W, with a minimum of 500 W, and the run is then simulated with these capacities. So the capacities follow both the climate and the envelope variant of the run.

Cases 21 and 22, and case 20 when it is set so, size the capacities from the climate of the weather file alone. The sizing uses the annual heating degree-days (HDD) and cooling degree-days (CDD) of the weather file, both with a base temperature of 15 °C, the same as the heating gate of [§5.4](#54-heating-availability--heating-degree-day-gate). They are added up from the mean dry-bulb temperature of each day of the weather file: HDD = Σ max(0, 15 − daily mean), CDD = Σ max(0, daily mean − 15). The capacity of each system is then:

| System | Capacity before rounding [W] |
|---|---|
| Heating of each apartment zone | 33 · √HDD |
| Heating of the retail unit | 5.5 · HDD |
| Cooling of the retail unit | 550 · √CDD |

Each capacity is rounded up to the next 500 W, and is at least 500 W, as with the pre-simulation. In both ways, the maximum cooling air flow rate of the retail unit changes in proportion to its cooling capacity (1.0769 m³/s at 13,000 W, the flow that cools the supply air by 10 K at full capacity), so that the supply air leaves at the same temperature at full capacity.

The formulas were fitted on annual simulations of the model with 102 typical years of Spain and Europe, without capacity limits. They give the 99th percentile of the hourly load of each system: the capacity is exceeded in about 1 % of the hours of the year (about 88 h), mostly in the first hour after the night setback of the apartments. The square root follows the peak load, which depends on how cold or hot the climate gets more than on how long the season lasts. With these capacities, about 1 to 3 % of the zone-hours of the apartments stay below the heating setpoint in a normal year. Some examples:

| Weather file | HDD | CDD | Apartment heating, per zone | Retail heating | Retail cooling |
|---|---|---|---|---|---|
| Bilbao, SWEC | 881 | 535 | 1,000 W | 5,000 W | 13,000 W |
| Helsinki, TMYx | 3,138 | 222 | 2,000 W | 17,500 W | 8,500 W |
| Sevilla, TMYx | 389 | 1,959 | 1,000 W | 2,500 W | 24,500 W |

These formulas do not follow the envelope variants of case 20. The base temperatures, the coefficients, the exponents, the percentile of the pre-simulation and the rounding step are settings of each case, and each system can instead keep the capacity that the model gives (see the `Simulation.md` readme of each case).

### 5.4 Heating Availability — Heating Degree Day Gate

Independent of the setpoint schedules above, both apartment and retail heating are additionally gated by a building-wide heating-season check based on Heating Degree Days (HDD), base temperature 15 °C. Heating is only allowed to activate — regardless of how cold the zone itself is — when at least one of the following outdoor-weather conditions holds:

| Condition | Threshold |
|---|---|
| HDD over the last 24 hours | > 2 |
| HDD over the last 48 hours | > 3 |
| HDD > 0 on each of the previous 5 days | all five must be true |

Once any of these conditions has been met, heating remains available for **15 days** afterward even if none of them holds again in the meantime. This acts as a heating-season cutoff: during a sustained mild spell, heating stays enabled for up to 15 days on the strength of the last qualifying cold spell, then switches off if no further cold weather occurs.

This check applies only to heating; retail cooling is never gated by it. It layers on top of, rather than replaces, the ±1 °C hysteresis of [§7.1](#71-thermostat-hysteresis-deadband-control) — a zone can only call for heat if both the hysteresis condition and this outdoor-weather gate are satisfied at the same time. Implementation detail is given in [§9.6](#96-energy-management-system-ems).

---

## 6. Shading Systems

### 6.1 Context Shading (Urban Massing)

Four vertical, opaque shading planes are placed 20 m from each of the building's four façades, at the building's own overall height (25.81 m, grade to ridge). See [§2.5](#25-solar-context) for a diagram of their position.

These planes represent a symmetrical, conservative urban context — equivalent in effect to neighboring buildings of the same height on all four sides. They are given a 20% solar and visible reflectance so that reflected solar gains from the surrounding context are captured (see [§7.4](#74-solar-distribution)), rather than treating the context as perfectly absorptive.

### 6.2 Operable Window Shading

All 56 apartment windows use a three-tier operable shading system combining two independent devices: a retractable exterior awning and an interior venetian blind with adjustable slat angle. Both respond to the same trigger conditions and move together through three levels of protection.

| Level | Trigger | Exterior awning | Interior blind slats |
|---|---|---|---|
| 1 — rest | Neither condition met | Retracted (transmittance 1.0) | Slats at 45° |
| 2 — moderate | Global horizontal solar radiation > 300 W/m² | Retracted (transmittance 1.0) | Slats at 80° |
| 3 — maximum | Solar radiation > 300 W/m² **and** zone temperature > 22 °C | Deployed (transmittance 0.2) | Slats at 90° (fully closed) |

The awning stays retracted until the maximum level, so moderate sun is handled by the blind alone; the awning only deploys when the zone is also overheating, at which point it rejects solar radiation before it reaches the glass.

Both conditions carry a one-hour minimum persistence, implemented with the same `@TrendMax` mechanism used for passive ventilation ([§7.3](#73-ventilation-minimum-duration-control)): once a threshold is crossed, the condition stays true for the following hour even if the value drops back, preventing rapid cycling.

#### Exterior awning

| Property | Value |
|---|---|
| Object type | `Shading:Building:Detailed` |
| Distance from façade plane | 0.20 m |
| Size | Window opening plus a 0.20 m overhang on all four sides |
| Resulting dimensions | 4.72 m × 2.02 m (9.54 m² per window) |
| Count | 56 (one per apartment window) |
| Control | `Transmittance Schedule Name` actuated by EMS |
| Deployed transmittance | 0.2 (blocks 80% of incident radiation) |
| Retracted transmittance | 1.0 (fully transparent, no effect) |

The awning is a purely geometric shading surface: it casts shade but has no mass, conductivity, or thermal exchange with the window. A real fabric awning would also warm up and re-radiate part of that heat toward the opening.

#### Interior blind

A single shared `WindowMaterial:Blind` definition with horizontal slats, referenced by one `WindowShadingControl` per window (56 in total). The blind is deployed permanently on every window; the three levels are produced by modulating the slat angle through EMS, not by retracting the device.

| Property | Value |
|---|---|
| Slat orientation | Horizontal |
| Slat width / separation / thickness | 25 mm / 18.75 mm / 1 mm |
| Slat conductivity | 221 W/m·K |
| Slat solar transmittance | 0.0 |
| Slat solar reflectance (both sides) | 0.5 |
| Slat visible reflectance (both sides) | 0.5 |
| Infrared emissivity (both sides) | 0.9 |
| Blind-to-glass distance | 50 mm |
| Opening multipliers (4 edges) | 0.5 |
| Slat angle range | 0–180° |

Slat angles are absolute values within the 0–180° range, where 0° leaves the slats horizontal (fully open to view and daylight) and 90° closes them fully. The three levels therefore move the slats from a partly open 45°, through 80° where they are nearly closed, to fully closed at 90°.

#### Note on the trigger metric — an EnergyPlus limitation

The trigger uses **global horizontal solar radiation**, not the radiation actually striking the awning's outer face, which would be the physically correct metric for this control.

This is a deliberate workaround for a limitation of EnergyPlus, not a design preference. The output variable `Surface Outside Face Incident Solar Radiation Rate per Area` does not work for building shading surfaces — a known open defect, present since version 8.6 although it worked in earlier releases such as 8.1, classified as medium severity with no workaround available. Incident radiation is only reported for the building's own heat-transfer surfaces, not for shading surfaces.

Measuring instead on the wall behind the awning was rejected for a different reason: that reading already includes the awning's own shading effect, so deploying the awning would lower the measured radiation, which could retract it again — a control feedback loop.

Global horizontal radiation avoids both problems: it is unaffected by any window-level shading and is computed by the model itself ([§10.2](#102-custom-output-variable--global-horizontal-solar-radiation)). Its drawback is that it is orientation-independent, so all four façades switch levels simultaneously rather than each responding to its own solar exposure.

#### Development history

Reaching this configuration required ruling out two earlier approaches, documented here because the failures are specific to this model and would otherwise be repeated.

The original design specified three tiers of *window shading device* (light interior shade, reinforced interior shade, exterior shade). This is not expressible with EnergyPlus's native mechanism, which does not permit a single window to reference more than one *type* of shading device across multiple controls.

An EMS construction-switching approach (`Construction State` actuator) was tried next and abandoned after four tests: 56 windows with three tiers; the same after fixing an unrelated EMS initialization bug; a single window; and a single window with only two states and minimal logic. All four produced the same `Access violation` crash immediately after the start of simulation, ruling out scale, state count, and program complexity as causes.

The working solution splits the problem across two mechanisms that do not compete for the same window control slot: the exterior device became a shading *surface* with EMS-actuated transmittance, and the interior device a blind with EMS-actuated slat angle.

---

## 7. Control Approaches

### 7.1 Thermostat Hysteresis (Deadband) Control

Both apartment heating and retail heating/cooling are controlled with a **±1 °C hysteresis band** around the applicable scheduled setpoint, rather than continuous idealized setpoint tracking.

Once a system switches on, it remains on until the zone temperature crosses the *opposite* threshold, avoiding unrealistic instantaneous on/off cycling exactly at the setpoint. Retail heating and cooling maintain independent on/off states, since the two systems can be triggered by different conditions at different times.

### 7.2 Heating-Season Gating by Heating Degree Days

Heating availability across the whole building follows a rolling, weather-based heating-season rule, detailed in [§5.4](#54-heating-availability--heating-degree-day-gate): heating can only turn on when recent outdoor conditions have been cold enough by one of three HDD-based tests, and stays enabled for 15 days after the last time any test was satisfied. This is a single, building-wide calculation — HDD depends only on outdoor temperature, not on any individual zone's condition — applied uniformly as an additional gate on top of every zone's own thermostat hysteresis.

### 7.3 Ventilation Minimum-Duration Control

The temperature-triggered passive ventilation strategy ([§4.2](#42-passive-free-cooling-ventilation--apartments-only)) is subject to a **minimum one-hour persistence rule**. Once triggered by the zone exceeding 22 °C, it remains active for at least one hour even if the temperature falls back below the threshold in the meantime.

This reflects realistic operable-window behavior — occupants do not open and close windows every few minutes — and avoids numerically driven rapid cycling.

### 7.4 Solar Distribution

The model uses EnergyPlus's `FullExteriorWithReflections` solar distribution algorithm. Solar radiation reflected from the four context shading planes ([§6.1](#61-context-shading-urban-massing)) — not just the direct shadowing they cast — contributes to the incident solar radiation reaching the building's façades and windows.

### 7.5 Demand-Controlled Ventilation

Both apartment and retail mechanical IAQ ventilation ([§4.4](#44-mechanical-indoor-air-quality-iaq-ventilation)) scale their per-person outdoor air component in real time, according to each zone's actual, schedule-driven occupancy, rather than assuming constant full occupancy.

---

## 8. Occupancy and Setpoint Schedules

### 8.1 Residential Occupancy

| Day type | Period | Occupied fraction |
|---|---|---|
| Weekdays | 00:00–07:00 | 100% |
| | 07:00–09:00 | 80% |
| | 09:00–17:00 | 30% |
| | 17:00–22:00 | 80% |
| | 22:00–24:00 | 100% |
| Weekends | 00:00–09:00 | 100% |
| | 09:00–20:00 | 70% |
| | 20:00–24:00 | 100% |

Weekend occupancy never drops below 70%, reflecting a residential population more likely to be home during the day than on weekdays. This weekday profile is also applied to design days and any unclassified ("holiday-type") days, so that sizing-period simulations are not run with an unrealistic, fully-unoccupied assumption.

### 8.2 Retail Occupancy

| Day | Period | Occupied fraction |
|---|---|---|
| Monday–Friday | 10:00–17:00 | 60% |
| | 17:00–19:00 | 80% |
| | 19:00–21:00 | 60% |
| Saturday | 10:00–11:00 | 60% |
| | 11:00–13:00 | 90% (peak) |
| | 13:00–14:00 | 60% |
| | 14:00–21:00 | 30% |
| Sunday | — | Closed all day |

### 8.3 Internal Loads

| Zone type | Lighting | Equipment |
|---|---|---|
| Apartments | 8 W/m² | 4.5 W/m² |
| Retail | 15 W/m² | 8 W/m² |

Occupant density is 1.5 persons per 50 m² apartment zone (residential) and one person per 10 m² (retail), consistent with the occupancy fractions above.

**Lighting follows the occupancy; equipment does not.** Lighting is only on when its zone is occupied:

| Zone | Lighting schedule | Profile (fraction of the design power) |
|---|---|---|
| Apartment, public zone (kitchen and living room) | `Residential_Lighting` | 0.05 from 00:00 to 07:00, 0.4 to 09:00, 0.1 to 18:00, 0.7 to 23:00, 0.1 to 24:00 |
| Apartment, private zone (bedrooms) | `Residential_Lighting_Private` | Off from 00:00 to 07:00, while the occupants sleep; then as the public zone |
| Retail | `Retail_Lighting` | 1.0 from 10:00 to 21:00 from Monday to Saturday, the opening hours of the retail unit; off on Sundays, holidays and design days |

The private zone of each apartment is the zone with the less sunny façade: `_W` for apartment 1, `_E` for apartment 2 and `_N` for apartments 3 and 4. The equipment keeps its schedules (`Residential_Equipment`, `Retail_Equipment`) whatever the occupancy, as appliances such as refrigerators run all the time. In case 22, where the occupancy of every zone is stochastic, the lighting of each zone is also switched off whenever the zone has no occupant (see [`99_Readme/22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md`](../22_Residential_Building_Stochastic_Occupancy/Occupancy_Profiles.md)).

### 8.4 Setpoint Schedules

See [§5.1](#51-apartments--heating-only) and [§5.2](#52-retail-unit--heating-and-cooling) for the full heating and cooling setpoint time profiles.

---

## 9. Specific Implementation Approach in EnergyPlus

This section documents *how* the design intent of §[§2](#2-building-geometry)–8 is realized in EnergyPlus input syntax: which objects are used, how each is parameterized, and what auxiliary elements each mechanism requires.

### 9.1 Simulation Configuration

| Setting | Object / Field | Value |
|---|---|---|
| Reporting/calculation timestep | `Timestep` | 6 per hour (10-minute resolution) |
| Vertex convention | `GlobalGeometryRules` | Lower-left corner start; counter-clockwise entry (viewed from outside); World coordinate system |
| Solar distribution | `Building`, field *Solar Distribution* | `FullExteriorWithReflections` |
| Zone/system sizing | `SimulationControl` | Disabled; the model relies entirely on user-specified capacities ([§5](#5-heating--cooling-systems)), not autosizing |

### 9.2 Geometry Objects

`Zone` objects (66 total) define each thermal zone, with volume and floor area left as `autocalculate` and derived directly from the enclosing surface geometry.

`BuildingSurface:Detailed` objects (439 total) define every opaque surface: floors, ceilings, walls, and the four sloped roof planes. Roof surfaces are declared as `Roof` type with three vertices each, forming the four triangular faces of the hip roof that converge at the central ridge point.

`FenestrationSurface:Detailed` objects (60 total) define each window, referencing its host wall via *Building Surface Name*. Each is sized to the target 25% WWR by direct construction of its four vertices, rather than via a window-to-wall-ratio generator command, so that irregular host-wall shapes are handled consistently.

Interzone surface pairs (floor/ceiling and partition pairs) use the `Surface` outside boundary condition. Each half of the pair explicitly cross-references its counterpart by name, using a construction with the material layer order reversed — per EnergyPlus's requirement that a construction's layers be read from the "outside" (the side away from the zone that owns the surface) inward.

`SurfaceProperty:ConvectionCoefficients` overrides the outside-face convection coefficient on every apartment and retail exterior wall (60 surfaces: 56 apartment walls and 4 retail walls), fixing it at 7.7 W/m²K to represent the sheltered, still-air-equivalent condition of the ventilated façade cavity discussed in [§3.1](#31-exterior-wall--ventilated-façade), instead of the wind-exposed correlation EnergyPlus would otherwise apply outdoors. Only the first convection coefficient field is used on each surface; the object's second, optional override is left blank.

### 9.3 Ventilation Objects

`ZoneInfiltration:DesignFlowRate` ([§4.1](#41-infiltration-all-conditioned-zones)) is defined once per conditioned zone, using the `Air Changes/Hour` calculation method at a constant 0.2 ACH on an always-active schedule.

`ZoneVentilation:DesignFlowRate` ([§4.2](#42-passive-free-cooling-ventilation--apartments-only), [§4.3](#43-constant-ventilation--unconditioned-spaces)) gives each apartment two objects — day and night profiles — of `Natural` ventilation type. The *Minimum Indoor Temperature Schedule Name* field points to a per-zone schedule that is itself overwritten every timestep by an Energy Management System actuator ([§9.6](#96-energy-management-system-ems)), implementing the one-hour minimum-persistence rule of [§7.3](#73-ventilation-minimum-duration-control). Core, garage, and attic each use a single, unconditional 2.0 ACH object with no temperature gating.

`DesignSpecification:OutdoorAir` ([§4.4](#44-mechanical-indoor-air-quality-iaq-ventilation)) provides one object per zone type (`OA_Residential`, `OA_Retail`), using the `Sum` calculation method to combine a per-person component with a per-area or air-change-rate component. It is referenced from each zone's `ZoneHVAC:IdealLoadsAirSystem` ([§9.4](#94-heatingcooling-system-objects)). The retail specification's *Outdoor Air Schedule Name* field is the mechanism that zeroes the entire outdoor-air calculation outside trading hours.

`OutdoorAir:Node` provides one dedicated node per zone with mechanical ventilation (57 total), serving as the *Outdoor Air Inlet Node Name* for that zone's Ideal Loads system. A single shared node across zones was considered and rejected: an outdoor-air boundary node's air properties are identical everywhere in principle, since they derive from the weather file rather than a physical duct. Sharing one node across many pieces of zone equipment would nonetheless corrupt EnergyPlus's per-zone airflow bookkeeping and reporting, since the solver associates flow through a node with a single owning path.

### 9.4 Heating/Cooling System Objects

`ZoneHVAC:IdealLoadsAirSystem` provides one object per apartment zone (heating-only, `Heating Limit = LimitCapacity`, capacity 1000 W for Bilbao) and one for retail. The retail object uses `Heating Limit = LimitCapacity` at 5,000 W and `Cooling Limit = LimitFlowRateAndCapacity` at 13,000 W (the Bilbao values), with an explicit, non-autosized maximum cooling air flow rate of 1.0769 m³/s. The capacities and that flow rate are the fields that the sizing for each climate changes ([§5.3](#53-design-rationale-for-capacity-limits)). This is required because EnergyPlus's Ideal Loads initialization routine rejects a capacity-only cooling limit when demand-controlled outdoor air is also configured on the same system.

`ZoneHVAC:EquipmentConnections` is defined once per zone with HVAC. Each requires **four distinct, uniquely-named nodes**: the zone air inlet (supply) node, the zone air node, and a zone return air node, in addition to the equipment's own outdoor air node above.

Unlike the outdoor-air node, these node types are a hard EnergyPlus requirement to be zone-unique. Sharing a supply, air, or return node between two zones would break the fundamental per-zone air heat balance the whole model is built on. A previously-encountered runtime error ("invalid recirculation node") was traced directly to leaving the zone return air node blank; every zone equipment configuration now supplies one explicitly, even though it does not correspond to a real physical return-air duct — Ideal Loads systems recirculate zone air internally and do not require an external return path.

`ZoneControl:Thermostat` is defined once per zone with HVAC. The *Control Type Schedule Name* field's numeric value has a fixed meaning in EnergyPlus, independent of which object is placed in the corresponding "Control 1" slot: a value of 1 always means single-heating control, and 4 always means dual-setpoint control. Apartments (single-heating) use a schedule permanently equal to 1. The retail zone (dual-setpoint) uses a dedicated schedule permanently equal to 4 — using the apartment schedule for retail as well was an early implementation error, since EnergyPlus validates the schedule's numeric value against the specific control object referenced, not merely its presence.

`ThermostatSetpoint:SingleHeating` and `ThermostatSetpoint:DualSetpoint` reference per-zone schedules ([§9.6](#96-energy-management-system-ems)) whose values are actively overwritten every timestep by EMS, to implement the ±1 °C hysteresis logic of [§7.1](#71-thermostat-hysteresis-deadband-control), rather than being static schedules read directly.

### 9.5 Shading Objects

`Shading:Building:Detailed` defines the four vertical rectangular planes of [§6.1](#61-context-shading-urban-massing). Each is paired with a `ShadingProperty:Reflectance` object specifying 20% diffuse solar and visible reflectance on the unglazed (fully opaque) surface.

Window shading ([§6.2](#62-operable-window-shading)) is designed around three alternate `Construction` objects per apartment window — one per tier — each combining the standard glazing with a `WindowMaterial:Shade` layer. The base (unshaded) construction remains the window's *declared* construction in `FenestrationSurface:Detailed`; EnergyPlus does not permit a window to directly declare a construction that already includes a shading device, so the three shaded constructions would only ever be reached at runtime, through EMS.

The EMS objects that would perform this switching (§9.6) are not currently active in the model, for the reasons given in [§6.2](#62-operable-window-shading); the `Construction` and `WindowMaterial:Shade` objects themselves remain defined, unreferenced by any active control logic, ready for reuse once a working switching mechanism is found.

### 9.6 Energy Management System (EMS)

EMS — the EnergyPlus Runtime Language, "Erl" — implements control behavior that cannot be expressed with EnergyPlus's built-in scheduling and setpoint objects alone: minimum-duration ventilation logic ([§7.3](#73-ventilation-minimum-duration-control)), thermostat hysteresis ([§7.1](#71-thermostat-hysteresis-deadband-control)), the heating-season HDD gate ([§7.2](#72-heating-season-gating-by-heating-degree-days), [§5.4](#54-heating-availability--heating-degree-day-gate)), and a custom output variable ([§10.2](#102-custom-output-variable--global-horizontal-solar-radiation)). The three-tier window shading of [§6.2](#62-operable-window-shading) is designed to work the same way but is not currently active.

**Core mechanism — schedule actuation.** Rather than referencing a fixed value directly, every setpoint or threshold that needs runtime logic is defined as its own small `Schedule:Compact`. An `EnergyManagementSystem:Actuator` (Actuated Component Type `Schedule:Compact`, Control Type `Schedule Value`) overwrites that schedule's value every timestep from within an Erl program.

This pattern avoids depending on any EnergyPlus feature more exotic than schedule actuation, which is broadly supported and stable. Window shading is the one exception: since no schedule can switch which physical shading device a window uses, that mechanism instead actuates the window's *construction* directly, described separately below.

**Auxiliary elements required, by mechanism:**

| Mechanism | Sensors | Trend variables | Actuators | Global variables | Programs |
|---|---|---|---|---|---|
| Ventilation 1-hour persistence, per apartment zone | Zone Mean Air Temperature | 1 (30-timestep / 1-hour window) | 1 (ventilation setpoint schedule) | — | 1 |
| Thermostat hysteresis, per apartment zone | Zone Mean Air Temperature (shared with the above) | — | 1 (heating setpoint schedule) | 1 (on/off state) | 1 |
| Thermostat hysteresis, retail | Zone Mean Air Temperature; schedule value of the real heating/cooling setpoint schedules | — | 2 (heating and cooling setpoint schedules) | 2 (independent heating/cooling on/off states) | 1 |
| Heating-season HDD gate ([§5.4](#54-heating-availability--heating-degree-day-gate)), building-wide, single instance | Site Outdoor Air Drybulb Temperature | 2 (5-day raw HDD log; 15-day trigger log) | — | 10 (raw signal, 5 daily/window sums, trigger flag, final gate flag) | 1 |
| Window shading, per apartment window — **not currently active**, see [§6.2](#62-operable-window-shading) | Zone Mean Air Temperature (shared with thermostat hysteresis); incident solar radiation on the host wall | 1 (30-timestep / 1-hour solar radiation window) | 1 (window construction state) | — (state is stateless — recomputed fresh from current sensor and trend values every timestep) | 1 |
| Exterior awning, per apartment window | Zone Mean Air Temperature (shared); global horizontal radiation trend (shared) | — (uses the shared 1-hour trends) | 1 (awning transmittance schedule) | — | 1 |
| Interior blind, per apartment window | Zone Mean Air Temperature (shared); global horizontal radiation trend (shared) | — (uses the shared 1-hour trends) | 2 (shading control status and slat angle) | — | 1 |
| Global horizontal solar radiation output ([§10.2](#102-custom-output-variable--global-horizontal-solar-radiation)) | Site diffuse and direct-normal solar radiation; solar altitude angle | — | — | 3 (intermediate and final results) | 1 |

`EnergyManagementSystem:ConstructionIndexVariable` is the object that would give each of a window's three shaded constructions ([§9.5](#95-shading-objects)) a numeric index for Erl to assign to the window's construction actuator, in a working version of the shading mechanism. Unlike a `GlobalVariable`, a construction index variable is populated automatically by EnergyPlus itself when the model is read and needs no explicit initialization, which rules out the same uninitialized-variable failure mode found and fixed elsewhere in this model — but does not by itself identify which part of the mechanism is actually responsible for the crash in [§6.2](#62-operable-window-shading).

As designed, each window's shading program would re-evaluate its tier every timestep from current conditions alone, with no persistent on/off state of its own: exterior shade if the host zone is warm and solar radiation is high (either right now or at any point in the last hour, via the same one-hour trend logic as [§7.3](#73-ventilation-minimum-duration-control)); the reinforced interior shade if solar radiation alone is high; the base interior shade otherwise.

`EnergyManagementSystem:TrendVariable` implements both the one-hour ventilation persistence rule of [§7.3](#73-ventilation-minimum-duration-control) and the HDD gate of [§5.4](#54-heating-availability--heating-degree-day-gate), at very different scales. Each apartment's temperature sensor is logged over a 6-timestep (1-hour) window for ventilation; the building-wide outdoor-temperature-derived signal is logged over a 720-timestep (5-day) window to support the 24h/48h/5-day HDD tests, and a second, separate trend logs the resulting daily trigger flag over 2,160 timesteps (15 days) to implement the "stays enabled for 15 days" persistence rule.

The built-in `@TrendMax` function tests "has this condition been true at any point in the window." `@TrendSum`, used only for the HDD calculation, sums the logged values instead, which — divided by the number of timesteps per day — converts a rolling sum of instantaneous degree readings into degree-days for any window length.

Because the daily HDD gate depends on values computed earlier in the same timestep, its program is listed **first** in the thermostat manager's program list ([§9.4](#94-heatingcooling-system-objects)), ensuring it runs before any zone's hysteresis program tries to read the resulting availability flag.

**`EnergyManagementSystem:GlobalVariable` initialization.** EMS global variables in EnergyPlus do **not** default to zero — they begin genuinely uninitialized, and reading an uninitialized variable is a fatal, simulation-terminating condition.

All 71 global variables in the model are explicitly set to zero by dedicated initialization programs, called once per environment at the `BeginNewEnvironment` calling point, before any other EMS program can read them.

This requirement was discovered during model validation, after an otherwise-passing input file crashed during the very first simulation timestep. It is now treated as a standing rule for any future global variable added to the model.

**Program calling points.** All recurring control programs run at `BeginTimestepBeforePredictor`, ensuring that actuated schedule values are updated before EnergyPlus's zone-level heat balance predictor step uses them for that timestep.

### 9.7 Internal Loads and Schedule Objects

`People`, `Lights`, and `ElectricEquipment` provide one triplet per zone with internal gains (apartments and retail), referencing the occupancy schedules of [§8](#8-occupancy-and-setpoint-schedules) and the load densities of [§8.3](#83-internal-loads).

`Schedule:Compact` provides 130 schedule objects supporting the model in total: occupancy, lighting/equipment, setpoints (both the "real," design-intent schedules and the EMS-actuated "effective" schedules of [§9.6](#96-energy-management-system-ems)), ventilation availability windows, and the numeric Control Type Schedules of [§9.4](#94-heatingcooling-system-objects).

---

## 10. Output Information

### 10.1 Standard Output Variables

The following variables are requested at the model's native 10-minute timestep resolution, rather than pre-aggregated to hourly, so that the effect of the hysteresis and minimum-duration control logic of [§7](#7-control-approaches) can be inspected directly in the results.

| Variable | Purpose |
|---|---|
| Zone Mean Air Temperature | Verify each zone is held within its intended hysteresis band |
| Zone Heating Setpoint Not Met Time / Zone Cooling Setpoint Not Met Time | Diagnose whether the capacity limits of [§5](#5-heating--cooling-systems) are adequate |
| Zone Ideal Loads Zone Total Heating Rate / Total Cooling Rate | Instantaneous delivered heating/cooling power, confirming it never exceeds the configured capacity limit |
| Zone Ventilation Current Density Air Change Rate | Confirm passive ventilation activates and persists as intended |
| Zone Infiltration Current Density Air Change Rate | Confirm the constant 0.2 ACH infiltration rate |
| Enclosure Windows Total Transmitted Solar Radiation Rate | Relate solar gains to cooling demand and shading performance |
| Surface Window Blind Slat Angle | Verify the interior blind moves through its three angle levels as intended |
| Surface Shading Device Is On Time Fraction | Confirm the blind is deployed on every window |
| Surface Window Transmitted Solar Radiation Rate | Measure the combined effect of both shading devices on solar gains |
| Site Outdoor Air Drybulb Temperature | Weather context for interpreting all other results |

### 10.2 Custom Output Variable — Global Horizontal Solar Radiation

EnergyPlus does not natively report global horizontal solar irradiance as a single output variable — only direct-normal and diffuse-horizontal components are available separately. An `EnergyManagementSystem:OutputVariable` is defined to compute and expose it:

**Global Horizontal = Diffuse Horizontal + (Direct Normal × sin(Solar Altitude Angle))**

This is implemented as a small Erl program: three sequential `SET` statements convert the solar altitude angle to radians, compute its sine, then combine the two radiation components. A single inline expression was not used, since the Runtime Language's built-in trigonometric functions take a single variable or constant as their argument, and do not support inline arithmetic expressions within the function call itself.

### 10.3 Reporting Configuration

`OutputControl:Table:Style` is set to produce comma-separated and HTML summary tables, with energy results expressed in kWh rather than the EnergyPlus-native Joules, for direct usability without post-processing unit conversion.

---

## 11. Model Limitations and Assumptions

| Limitation | Implication |
|---|---|
| Shading trigger uses global horizontal radiation, not radiation on the awning ([§6.2](#62-operable-window-shading)) | Forced by an EnergyPlus defect: incident solar radiation is not reported for shading surfaces. Because the metric is orientation-independent, all four façades change shading level simultaneously instead of each responding to its own solar exposure |
| Exterior awning is a geometric shading surface, not a thermal device | It casts shade but has no mass, conductivity, or radiative exchange with the window; a real fabric awning would warm up and re-radiate part of that heat toward the opening |
| The three shading levels rarely all occur within one season | Validated over two diagnostic weeks: in May the zone never exceeds 22 °C so only levels 1 and 2 occur, while in July it almost always does when sunny, so the model jumps between levels 1 and 3. All three levels are reachable across a full year, but the intermediate level is inactive in summer |
| No mechanical cooling in apartments | Summer comfort depends entirely on passive ventilation ([§4.2](#42-passive-free-cooling-ventilation--apartments-only)) and envelope performance; uncontrolled overheating will be reported where passive ventilation alone is insufficient, by design |
| Idealized (Ideal Loads) HVAC delivery | Heating/cooling are capacity-limited idealized air systems, not named equipment; no part-load efficiency curves, distribution losses, or cycling beyond the explicit hysteresis of [§7.1](#71-thermostat-hysteresis-deadband-control) are represented |
| No sizing-run-based autosizing | HVAC capacities are fixed values for each run, sized from an annual pre-simulation without capacity limits (case 20) or from the degree-days of the weather file, rather than by an EnergyPlus design-day sizing run, and ventilation rates are user-specified fixed values ([§5.3](#53-design-rationale-for-capacity-limits)); design-day results should be read with this in mind |
| Simplified glazing and construction properties | Windows use the `WindowMaterial:SimpleGlazingSystem` model (U/SHGC/VT only); opaque material properties are typical/generic values, not certified manufacturer data |
| Weather file elevation discrepancy | `Site:Location` states 42 m (the verified real elevation of Bilbao Airport); the specific EPW file used embeds a different value. EnergyPlus automatically uses the weather file's own data, and the discrepancy is understood to originate there rather than in the model |

---

## 12. Complete Model Inventory

This section lists every zone, construction, and auxiliary EMS element in the model, for reference alongside the descriptive sections above.

### 12.1 Zones (66 total)

| Level | Zones |
|---|---|
| Garage | `Garage` (1 zone, full footprint) |
| Retail | `Retail` (1 zone, full footprint) |
| Floors 1–7 | 9 zones per floor: `F{n}_APT1_S`, `F{n}_APT1_W`, `F{n}_APT2_S`, `F{n}_APT2_E`, `F{n}_APT3_E`, `F{n}_APT3_N`, `F{n}_APT4_N`, `F{n}_APT4_W`, `F{n}_CORE` (n = 1–7; 63 zones total) |
| Attic | `Attic` (1 zone, full footprint) |

### 12.2 Constructions (22 total)

Full layer-by-layer build-ups and material properties for each active construction are given in [§3](#3-constructions).

| Construction | Used for |
|---|---|
| `Standard_Facade_C` | Exterior walls (all levels) |
| `Standard_Roof_C` | Roof (4 sloped planes) |
| `Floor_Over_Garage` / `_Inv` | Floor between garage and retail |
| `Garage_Slab_Ground` | Garage slab (ground contact) |
| `Garage_Wall_Ground` | Garage perimeter wall (ground contact) |
| `Interior_Acoustic_Partition` | Partitions between apartments / apartment–core |
| `Interior_Partition_AirGap` | Partitions within the same apartment |
| `Interior_Floor` / `_Inv` | Interior floors, core zones |
| `Interior_Floor_Apt` / `_Inv` | Interior floors, apartment zones |
| `Attic_Insulated_Floor` / `_Inv` | Floor between floor 7 and the attic |
| `Floor_Over_Retail_Apt` / `_Inv` | Floor between retail and first-floor apartments |
| `Floor_Over_Retail_Core` / `_Inv` | Floor between retail and first-floor core |
| `Standard_Double_Window` | All windows (active) |
| `Window_Interior_Base` / `Window_Interior_Reinforced` / `Window_Exterior` | Shading tier constructions ([§6.2](#62-operable-window-shading), [§9.5](#95-shading-objects)); defined but not currently referenced by any active control logic |

### 12.3 Materials

| Category | Count |
|---|---|
| Opaque materials (`Material`) | 21 |
| Air gap materials (`Material:AirGap`) | 3 |
| Window glazing systems (`WindowMaterial:SimpleGlazingSystem`) | 1 |

### 12.4 Schedules

130 `Schedule:Compact` objects in total, spanning: occupancy profiles ([§8.1](#81-residential-occupancy), [§8.2](#82-retail-occupancy)), internal load profiles, "real" design-intent setpoints, EMS-actuated effective setpoints ([§9.6](#96-energy-management-system-ems)), ventilation availability windows, and numeric thermostat Control Type schedules ([§9.4](#94-heatingcooling-system-objects)).

### 12.5 Nodes

| Node type | Count | Purpose |
|---|---|---|
| Zone air inlet (supply) node | 57 | One per zone with HVAC ([§9.4](#94-heatingcooling-system-objects)) |
| Zone air node | 57 | One per zone with HVAC ([§9.4](#94-heatingcooling-system-objects)) |
| Zone return air node | 57 | One per zone with HVAC — required to avoid the "invalid recirculation node" error ([§9.4](#94-heatingcooling-system-objects)) |
| Outdoor air node | 57 | One per zone with mechanical ventilation ([§9.3](#93-ventilation-objects)) |

### 12.6 Energy Management System Elements

| Element type | Count |
|---|---|
| `EnergyManagementSystem:Sensor` | 64 |
| `EnergyManagementSystem:Actuator` | 282 |
| `EnergyManagementSystem:TrendVariable` | 59 |
| `EnergyManagementSystem:GlobalVariable` | 71 |
| `EnergyManagementSystem:Program` | 229 |
| `EnergyManagementSystem:OutputVariable` | 1 ([§10.2](#102-custom-output-variable--global-horizontal-solar-radiation)) |
| `EnergyManagementSystem:ProgramCallingManager` | 5 |

### 12.7 HVAC and Ventilation Object Counts

| Object type | Count |
|---|---|
| `ZoneHVAC:IdealLoadsAirSystem` | 57 (56 apartments + 1 retail) |
| `ZoneVentilation:DesignFlowRate` | 121 |
| `ZoneInfiltration:DesignFlowRate` | 57 |
| `Shading:Building:Detailed` | 4 |
