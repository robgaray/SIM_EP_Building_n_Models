# Analysis of the weather files

`50_Weather_Analysis/` compares the multi-year weather files of `12_Multi_Year_Data/` (three real years of the ERA5 reanalysis, 2021 to 2023) with the typical year (TMYx) of the same station in `11_Standard_Climate_Files/`. It shows, month by month, how far the real years are from the typical year, and how much they differ from each other.

## What is compared

For each of the 99 locations and each month:

- **Temperature**: the hourly dry bulb temperature [°C]. All the hours of the month form its distribution.
- **Solar radiation**: the daily global horizontal irradiation [kWh/m²], the sum of the hourly global horizontal radiation of each day. Daily sums are compared instead of hourly values, so that the night hours, which are always 0, do not weigh on the distribution.

Each distribution is described by its percentiles: by default 5, 10, 25, 50 (the median), 75, 90 and 95. They are computed for:

- the typical year (`TMYx`);
- each year of the multi-year file (`2021`, `2022`, `2023`);
- all the years of the multi-year file together (`all_years`).

The difference of each percentile of the multi-year file with that of the typical year (ERA5 − TMYx) shows whether a month of the real years was warmer or colder, or sunnier or cloudier, than the typical month, and whether the difference is in the usual days (median) or in the extremes (low and high percentiles).

The two files of each location are paired by their station: the multi-year file `<station>_ERA5.2021-2023` with the typical file `<station>_TMYx.2009-2023`. The values of the multi-year file are those of the ERA5 grid cell nearest to the station (about 25 km wide), and those of the typical year come from the measurements of the station, so part of the differences comes from the place they stand for (see [`99_Readme/12_Multi_Year_Data/Multi_Year_Data.md`](../12_Multi_Year_Data/Multi_Year_Data.md)).

## How to run it

The multi-year weather files shall be built first (`Rscript 12_Multi_Year_Data/Main.R`). Then, from the root of the repository:

```bash
Rscript 50_Weather_Analysis/Weather_Analysis.R
```

It takes a few minutes for the 99 locations, and needs only R.

## Configuration

In `50_Weather_Analysis/02_Config/`:

- `10_Analysis.csv`: the percentiles compared, the two percentiles of the band of the graphs (10 and 90), and the valid ranges of the temperature and of the radiation of the weather files.
- `11_Plots.csv`: the size, text and axes of the graphs.

## Results

In `50_Weather_Analysis/90_Output/`, not kept in git:

| File | Content |
| --- | --- |
| `01_Tables/monthly_percentiles.csv` | One row per location, variable, source, month and percentile, with its value |
| `01_Tables/monthly_differences.csv` | The same for the multi-year sources, with the value of the typical year and the difference (ERA5 − TMYx) |
| `01_Tables/summary_by_month.csv` | For each variable, source, month and percentile, the mean, median, minimum and maximum of the differences of all the locations |
| `02_Figures/locations/<name>.jpg` | One graph per location: the monthly median (solid line) and the band from the 10th to the 90th percentile of the temperature (left) and of the daily irradiation (right), for the typical year (black, dashed band) and each real year (red, green and blue, dotted bands) |
| `02_Figures/summary_temperature_P50.jpg`, `_P10.jpg`, `_P90.jpg` | For each month, the differences of all the locations (all ERA5 years minus TMYx) for the median, the 10th and the 90th percentile of the temperature, as boxes |
| `02_Figures/summary_irradiation_P50.jpg` | The same for the median of the daily irradiation |

## How to read the results

- A difference of the median close to 0 in a month means that the usual days of the real years are like those of the typical year.
- A larger difference of the 10th percentile than of the median means that the real years had colder (or cloudier) days than the typical year, and not just a shift of every day.
- The spread between the three real years of one location shows the variability from year to year that a typical year leaves out. That variability is what case 21 brings to the simulations.
