# Shiny interface

`70_Shiny_Interface/` is a web interface, built with Shiny, from which every process of the repository can be configured and run without a terminal. It runs the main scripts of the parts exactly as they would be run from a terminal; it does no calculation of its own.

## How to start it

Install R with the packages `shiny` and `DT`, then, from the root of the repository:

```bash
Rscript 70_Shiny_Interface/Shiny_Interface.R
```

and open <http://127.0.0.1:8050> in a browser. From RStudio, with the project of the repository open, `source(file.path("70_Shiny_Interface", "Shiny_Interface.R"))` opens the browser by itself. The address, the port and the refresh time are in `70_Shiny_Interface/02_Config/10_Interface.csv`.

## What it shows

One tab per part of the repository, as listed in `70_Shiny_Interface/02_Config/11_Parts.csv`:

| Tab | Part | Main script |
| --- | --- | --- |
| 13 HVAC variants | `13_HVAC_Variants/` | `Main.R` |
| 20 Residential building | `20_Residential_Building/` | `Main.R` |
| 21 Multi-year | `21_Residential_Building_Multi_Year/` | `Main.R` |
| 22 Stochastic occupancy | `22_Residential_Building_Stochastic_Occupancy/` | `Main.R` |

In each tab:

- **Run** starts the main script of the part in the background. The status (not run, running, finished, failed) and the last lines of its log are refreshed every two seconds. The full log is kept in `70_Shiny_Interface/90_Output/<part>.log`. A part that is running cannot be started again until it ends.
- **Configuration** lists the files of the `02_Config/` folder of the part. The selected one is shown as text, can be edited, and **Save** writes it back. The part checks its configuration when it runs, and stops with a message if a value is not valid.
- **Outputs** lists the files of the `90_Output/` folder of the part, with their size and date, and a search box. The selected file is previewed: images as images, CSV files as a table, and other text files as text.
- **New variant** (tab 13 only) asks, for the apartments and for the retail unit, whether there is heating and cooling, and whether each capacity is unlimited, manual (with its capacity per zone in W) or automatic. **Add the variant** adds it to `13_HVAC_Variants/02_Config/11_Variants.csv`; **Run** then writes its model.
- **Envelope variants** (tab 20 only) lists the envelope variants of the residential building, with a box ticked for each one that is simulated. **Save the choice** writes the choice into the column `run` of `20_Residential_Building/02_Config/14_Envelope_variants.csv`; **Run** then simulates each selected weather file with each selected variant. The same file can also be edited as text in **Configuration**. The variants are explained in `99_Readme/20_Residential_Building/Envelope_Variants.md`.

![Run and log](run_and_log.png)

![New HVAC variant](new_variant_form.png)

![Outputs and preview](outputs_preview.png)

## Notes

- The interface listens on `127.0.0.1` by default, so it can only be opened from the same computer.
- The long runs (the simulations of several weather files) keep running if the browser is closed, as long as the interface is running.
