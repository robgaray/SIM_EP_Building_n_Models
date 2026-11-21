# HVAC variants of the residential building

`13_HVAC_Variants/` writes variants of the EnergyPlus model of the residential building (the model of case 20, described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md)) that differ only in their heating and cooling. Every zone of the model is conditioned by an ideal loads system (`ZoneHVAC:IdealLoadsAirSystem`), which supplies exactly the heat or cold that the zone needs, up to its capacity.

## What the user chooses

For each variant, and separately for the **apartments** (56 zones) and for the **retail unit**:

1. Is there **heating**? Is there **cooling**?
2. For each system that is on, how is its capacity set?
   - **Unlimited**: no limit; the system always reaches the setpoint.
   - **Manual**: limited to a capacity per zone given by the user, in W.
   - **Automatic**: sized by EnergyPlus for the design days of the model (the Bilbao winter and summer design days), with a sizing factor of 1.25 for heating and 1.15 for cooling.

The answers are given either in the table `13_HVAC_Variants/02_Config/11_Variants.csv`, one row per variant, or in the form *New variant* of the Shiny interface (see [`99_Readme/70_Shiny_Interface/Shiny_Interface.md`](../70_Shiny_Interface/Shiny_Interface.md)), which adds the row to that table.

## Example variants

The repository holds five example variants, in `13_HVAC_Variants/90_Output/` (kept in git):

| Variant | Apartments: heating | Apartments: cooling | Retail: heating | Retail: cooling |
| --- | --- | --- | --- | --- |
| `01_Heating_Unlimited` | unlimited | off | unlimited | off |
| `02_Heating_Current` | 1000 W per zone | off | 16 000 W | off |
| `03_Heating_Cooling_Unlimited` | unlimited | unlimited | unlimited | unlimited |
| `04_Heating_Cooling_Limited` | 1000 W per zone | 1000 W per zone | 16 000 W | 5000 W |
| `05_Heating_Cooling_Autosized` | automatic | automatic | automatic | automatic |

`02_Heating_Current` keeps the heating capacities of the base model, without cooling. The base model also cools the retail unit, up to 5000 W; to keep that cooling, add a variant like `02_Heating_Current` with the retail cooling on, manual, 5000 W.

## How the model is changed

Only the following is changed; the rest of the model stays as in case 20.

- **Ideal loads systems.** A system that is off gets the availability schedule `AlwaysOff` (added to the model). Unlimited sets the limit to `NoLimit`. Manual sets `LimitCapacity` with the capacity given. Automatic sets `LimitCapacity` with the capacity `Autosize`. The flow rate limits of the base model are cleared.
- **Cooling of the apartments.** The apartments of the base model only have a heating setpoint. When a variant cools them, each of their thermostats becomes a dual setpoint thermostat, with its heating setpoint and a constant cooling setpoint of 26 °C (`apartment_cooling_setpoint` in `13_HVAC_Variants/02_Config/10_Generation.csv`).
- **Automatic sizing.** The zone sizing calculation is turned on, and each conditioned zone gets a `Sizing:Zone` object. The setpoints of the base model are driven by EMS programs: a heating gate that only allows heating after several cold days, and a hysteresis that only switches the heating on below the setpoint. On their own, they would keep heating and cooling off on the design days, and EnergyPlus would size them to 0. So the variant adds an EMS program that releases those setpoints on the design days only; the rest of the year they work as in the base model.

## How to run it

```bash
Rscript 13_HVAC_Variants/Main.R
```

It writes one model per row of the table, `13_HVAC_Variants/90_Output/<variant>.idf`, in a few seconds. To simulate a variant with the code of case 20, set `model_file` in `20_Residential_Building/02_Config/05_File_paths.csv` to the path of the variant.

## Results of the examples (Bilbao, SWEC weather)

Annual energy supplied by the ideal loads systems (their supply air, so the treatment of the outdoor air included), for the residential zones and for the retail unit:

| Variant | Heating, residential [kWh] | Heating, retail [kWh] | Cooling, residential [kWh] | Cooling, retail [kWh] |
| --- | --- | --- | --- | --- |
| Base model (case 20) | 63 401 | 1 653 | 0 | 5 949 |
| `01_Heating_Unlimited` | 63 227 | 1 643 | 0 | 0 |
| `02_Heating_Current` | 63 367 | 1 652 | 0 | 0 |
| `03_Heating_Cooling_Unlimited` | 63 350 | 1 643 | 7 223 | 9 019 |
| `04_Heating_Cooling_Limited` | 63 485 | 1 653 | 7 199 | 5 964 |
| `05_Heating_Cooling_Autosized` | 62 600 | 1 664 | 7 213 | 8 654 |

The capacities sized automatically are about 0.6 kW of heating and 1 kW of cooling per apartment zone, and 5.6 kW of heating and 10.7 kW of cooling for the retail unit.
