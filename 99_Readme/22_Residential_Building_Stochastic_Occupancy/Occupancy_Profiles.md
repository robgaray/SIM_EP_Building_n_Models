# Stochastic occupancy profiles of case 22

Case 22 is the residential building of case 20 (high-rise residential building in Bilbao, described in [`99_Readme/20_Residential_Building/Model_Documentation.md`](../20_Residential_Building/Model_Documentation.md)), with one change: the occupancy of every apartment and of the retail unit is no longer a fixed daily schedule. It is drawn at random for the whole year, apartment by apartment and occupant by occupant, as a Markov chain. No two apartments behave the same, and no two days of an apartment are the same.

This document explains how the occupancy is built, which parameters control it, how it enters the EnergyPlus model, and what comes out.

## Contents

1. [Overview](#1-overview)
2. [Households](#2-households)
3. [Calendar and types of day](#3-calendar-and-types-of-day)
4. [Vacations](#4-vacations)
5. [Occupants as a Markov chain](#5-occupants-as-a-markov-chain)
6. [Public and private zones](#6-public-and-private-zones)
7. [Retail unit](#7-retail-unit)
8. [From the profiles to EnergyPlus](#8-from-the-profiles-to-energyplus)
9. [Outputs](#9-outputs)
10. [Example results](#10-example-results)
11. [Parameters](#11-parameters)
12. [Assumptions and limitations](#12-assumptions-and-limitations)

## 1. Overview

The occupancy is built in R, in this order, when `22_Residential_Building_Stochastic_Occupancy/Main.R` runs:

1. The households: which apartments are empty, how many people live in each other apartment, and the profile of each person (student, worker, unemployed or retired). Some workers telework.
2. The calendar of the year: weekdays, weekends, public holidays, Christmas and Easter, the summer window and the school breaks.
3. The vacations of each household: 28 days a year, at least half of them as one block in summer, and the rest near holidays, Christmas and Easter.
4. The type of each day for each person: working day, telework day, free day or vacation.
5. The state of each person every 10 minutes: away, in the public zone of the apartment (kitchen and living room) or in its private zone (bedrooms). It is drawn as a Markov chain that follows, on average, a target probability for each profile, type of day and hour.
6. The occupancy of the retail unit every 10 minutes, also as a Markov chain around its opening hours.
7. One occupancy schedule per zone, written to a file that the EnergyPlus model reads.

Every random draw starts from one seed (`random_seed`). The same configuration always gives the same occupancy; another seed gives another building with the same statistics.

The time step of the profiles is the time step of the model: 10 minutes, 52 560 steps a year. Hours are local standard time, without daylight saving.

## 2. Households

The building has 28 apartments (7 floors × 4 apartments), listed in `02_Config/18_Apartment_zones.csv`.

### 2.1 Empty apartments

A share of the apartments (`empty_fraction`, 10 %) is empty all year. Their number is rounded to the nearest whole number (3 of 28), and the empty apartments are chosen at random. Their zones have no occupants, but they keep the heating, lighting and equipment of the base model (see [§12](#12-assumptions-and-limitations)).

### 2.2 Size of the households

Each occupied apartment gets between 1 and 5 occupants, drawn from `02_Config/15_Household_size.csv`. The default values are close to the households of Spain (INE, *Encuesta Continua de Hogares*), with households of 5 or more people taken as 5:

| Occupants | Probability |
| --- | --- |
| 1 | 0.27 |
| 2 | 0.31 |
| 3 | 0.20 |
| 4 | 0.16 |
| 5 | 0.06 |

### 2.3 Profiles of the occupants

Each occupant gets one profile, drawn from `02_Config/16_Occupant_profiles.csv`, independently of the other members of the household:

| Profile | Probability | Working days | Free days |
| --- | --- | --- | --- |
| student | 0.20 | School days: away in the morning, back in the afternoon | Weekends, holidays and school breaks |
| worker | 0.45 | Away during working hours, back in the evening | Weekends and holidays |
| unemployed | 0.10 | Mostly at home, with outings in the morning and afternoon | Weekends and holidays |
| retired | 0.25 | Mostly at home, with outings in the morning and evening | Weekends and holidays |

### 2.4 Telework

Each worker teleworks with probability `telework_fraction` (0.30). A teleworker works at home `telework_days_per_week` days (2) of each week, drawn at random among the working days of that week, so the telework days change from week to week. On a telework day, the worker follows the telework targets: mostly in the public zone during working hours.

## 3. Calendar and types of day

### 3.1 Calendar

The calendar of the year (`calendar_year`, 2023) is in `02_Config/14_Calendar.csv`. Each row is a period of one of four types:

| Type | Meaning | Default periods (2023) |
| --- | --- | --- |
| holiday | Public holiday: a free day for everybody | The 13 public holidays of Spain and the Basque Country: 1 and 6 January, 6, 7 and 10 April, 1 May, 25 July, 15 August, 12 October, 1 November, 6, 8 and 25 December |
| festive | Christmas or Easter: vacation days tend to fall here | 1–8 January, 1–10 April, 22–31 December |
| summer | The window of the summer block of vacations | 1 June – 30 September |
| school_break | Students have free days on working days | 1–8 January, 3–14 April, 22 June – 6 September, 22–31 December |

The year shall not be a leap year (the weather files have 365 days), and every period shall belong to it. A working day is a day from Monday to Friday that is not a holiday.

### 3.2 Types of day

Each occupant gets a type of day for every day of the year:

| Type of day | When |
| --- | --- |
| vacation | A vacation day of the household (§4). It overrides every other type. |
| free | Saturday, Sunday, a holiday, and for a student a school break |
| telework | For a teleworker, its telework days (§2.4) |
| workday | Any other working day |

In the default run, 56 % of the person-days are working days, 3 % telework days, 34 % free days and 8 % vacation days.

## 4. Vacations

Each occupied household takes `vacation_days` (28) calendar days of vacation a year. The whole household is away on those days.

### 4.1 Summer block

A share of the vacation days, drawn at random between `summer_block_min_fraction` (0.50) and `summer_block_max_fraction` (0.75), is taken as one block of consecutive days in the summer window (June to September). It is never less than half of the vacation days. The month in which the block starts is drawn with the weights `summer_weight_jun` to `summer_weight_sep` (0.10, 0.35, 0.45, 0.10), so most blocks start in July or August, and the start day is drawn at random within that month, so that the block ends before 1 October.

### 4.2 Other blocks

The remaining days are taken as blocks of `chunk_min_days` to `chunk_max_days` (1 to 5) consecutive days. For each block, a start day is drawn among the days where the block fits without touching other vacation days of the household. Each day has a weight:

- `base_day_weight` (1) for any day;
- plus `holiday_day_weight` (4) if a holiday lies within `holiday_reach_days` (2) days, to make long weekends and bridges;
- plus `festive_day_weight` (3) in the Christmas and Easter periods.

The weight of a start day is the mean weight of the days of its block. Blocks therefore gather around holidays, Christmas and Easter, but may also fall on any other day.

In the default run, 71 % of the vacation days fall in the summer window, and 39 % of the rest fall in the Christmas and Easter periods, which cover only 12 % of the days outside summer.

## 5. Occupants as a Markov chain

### 5.1 States

Each occupant is, at every 10 minute step, in one of three states:

1. away from the apartment;
2. at home, in the public zone (kitchen and living room);
3. at home, in the private zone (bedrooms).

### 5.2 Presence targets

`02_Config/17_Presence_targets.csv` gives, for each profile and type of day, and for each period of the day, the probability of each state: `p_away`, `p_public` and `p_private`. They add up to 1 in each row, and the periods of each profile and type of day cover the 24 hours. These targets are the long-run shares of time the chain aims at. For example, for a worker on a working day:

| Period [h] | p_away | p_public | p_private |
| --- | --- | --- | --- |
| 0–6 | 0.02 | 0.02 | 0.96 |
| 6–8 | 0.10 | 0.60 | 0.30 |
| 8–9 | 0.70 | 0.20 | 0.10 |
| 9–14 | 0.95 | 0.03 | 0.02 |
| 14–16 | 0.75 | 0.20 | 0.05 |
| 16–18 | 0.80 | 0.15 | 0.05 |
| 18–21 | 0.30 | 0.60 | 0.10 |
| 21–23 | 0.10 | 0.65 | 0.25 |
| 23–24 | 0.05 | 0.15 | 0.80 |

The configuration has 9 such sets: workday and free for each of the four profiles, and telework for workers.

### 5.3 The chain

At each step, an occupant in state *i* keeps it with probability

  s_i = exp(−Δt / τ_i)

where Δt is the time step (10 min) and τ_i the persistence of the state: `persistence_away_minutes` (60), `persistence_public_minutes` (30) and `persistence_private_minutes` (60). Otherwise, a new state is drawn from the targets π(t) of the profile, the type of day and the hour of the step, and may be the same state again. The probability to go from state *i* to state *j* is therefore

  P(i → j, t) = s_i · [i = j] + (1 − s_i) · π_j(t)

This is a Markov chain whose transition probabilities change with the time of day, the type of day and the profile. Its main properties:

- The share of time in each state follows the targets, smoothed and delayed by the persistence: with τ = 60 min, the chain reaches about two thirds of a change of the targets within an hour.
- The time of every arrival and departure is random, and so is the length of every stay. Two occupants with the same profile do not leave or return at the same time, and the same occupant does not keep the same timetable from day to day.
- Short absences (shopping, a walk) and moves between the public and the private zones appear naturally where the targets allow them.
- A longer persistence gives smoother profiles with longer stays; a shorter one gives profiles that stay closer to the targets but change state more often.

The first state of the year is drawn from the targets. On a vacation day, the occupant is away at every step.

## 6. Public and private zones

Each apartment of the model is split into two thermal zones along its diagonal, each with one façade. `02_Config/18_Apartment_zones.csv` says which zone is public (kitchen and living room) and which is private (bedrooms). By default, the public zone is the one with the sunnier façade:

| Apartment | Public zone | Private zone |
| --- | --- | --- |
| APT1 (south-west corner) | south (`_S`) | west (`_W`) |
| APT2 (south-east corner) | south (`_S`) | east (`_E`) |
| APT3 (north-east corner) | east (`_E`) | north (`_N`) |
| APT4 (north-west corner) | west (`_W`) | north (`_N`) |

The targets put the occupants mainly in the public zone during the day and in the private zone at night: from midnight to the morning, the private zone has probabilities of 0.95 or more for every profile, and in the evening the public zone takes over, until the move to the private zone between 23:00 and midnight.

## 7. Retail unit

The retail unit has its own Markov chain, over `retail_levels` + 1 levels (0 to 10): level *k* means *k*/10 of its design occupancy (one person per 10 m², as in case 20).

- `02_Config/19_Retail_targets.csv` gives the mean occupied fraction by type of day and hour. The defaults keep the hours and fractions of case 20: open from 10:00 to 21:00 from Monday to Saturday, with a peak of 0.8 from 17:00 to 19:00 on weekdays and 0.9 from 11:00 to 13:00 on Saturdays; closed on Sundays and, with `retail_closed_on_holidays` = 1, on holidays.
- At each step, the level is kept with probability exp(−Δt / `retail_persistence_minutes`) (30 min). Otherwise a new level is drawn from a binomial distribution with 10 trials and the target as probability, so its mean is the target.
- When the target is 0, the unit is closed and the level drops to 0 at once. At opening time, a first level is drawn at once.

## 8. From the profiles to EnergyPlus

The profiles are written into a copy of the model of case 20 (`05_Models/Residential_Building_Base.idf`), which is otherwise unchanged:

- The occupancy schedules are saved as one CSV file (`occupancy_schedules.csv`): one column per zone (56 apartment zones and the retail zone), one row per 10 minute step, after one header row. Each value is the occupied fraction of the zone.
- Each zone gets a `Schedule:File` object, `Occupancy_<zone>`, which reads its column at 10 minutes per row (`Minutes per Item` = 10), without interpolation or daylight saving.
- The `People` object of each apartment zone takes that schedule, and as number of people the size of the household (1 for an empty apartment, whose schedule is always 0). The value of the schedule is the number of occupants of the household in that zone divided by its size, so the occupants in the zone are its value times the size of the household.
- The `People` object of the retail zone takes its schedule and keeps its design occupancy (10 m² per person).
- The `RunPeriod` starts on the day of the week of 1 January of the calendar year (Sunday for 2023), so that the weekdays of the profiles and those of the other schedules of the model agree.
- The output variable `Zone People Occupant Count` is added at every time step, so the occupancy that EnergyPlus applies can be checked against the profiles.

Everything that depends on the number of people in the model follows the new schedules: the heat given off by the occupants and the outdoor air that the ideal loads systems supply per person (demand controlled ventilation by occupancy).

**Lighting.** Each zone also gets a lighting schedule, written to `lighting_schedules.csv` and read by its `Lights` object through a `Schedule:File` object `Lighting_<zone>`. The lighting of a zone of an apartment is the fraction of `02_Config/21_Lighting.csv` for its type of zone (public or private) and hour when at least one occupant is in the zone, and 0 when nobody is: empty apartments and households on vacation have no lighting. The private zone (bedrooms) is not lit from 0 to 7 h, while the occupants sleep. The retail unit is lit while it is open (its occupancy target is above 0), so not on Sundays or holidays. The equipment keeps the schedules of the base model, whatever the occupancy.

## 9. Outputs

The run of case 22 writes, in `22_Residential_Building_Stochastic_Occupancy/90_Output/` (not kept in git):

| File | Content |
| --- | --- |
| `00_Occupancy/households.csv` | One row per apartment: whether it is empty, and its number of occupants |
| `00_Occupancy/occupants.csv` | One row per occupant: apartment, profile and whether it teleworks |
| `00_Occupancy/vacations.csv` | One row per apartment and vacation day |
| `00_Occupancy/occupancy_schedules.csv` | The occupied fraction of each zone at each step, which the model reads |
| `00_Occupancy/lighting_schedules.csv` | The lighting fraction of each zone at each step, which the model reads |
| `00_Occupancy/occupancy.rds` | All of the above, plus the calendar, the type of each day of each occupant and the state of each occupant at each step, for analysis in R |
| `00_Occupancy/Residential_Building_Stochastic.idf` | The model of the case |
| `04_Figures/*.jpg` | The graphs of §10 |
| `02_Series/`, `03_Summary/` | The results of the simulations, as in case 20 (see [`99_Readme/20_Residential_Building/Simulation.md`](../20_Residential_Building/Simulation.md)), plus the column `n_occ__<zone>`, the occupants of each zone |

## 10. Example results

The figures below come from the default configuration (`random_seed` = 2023). With it, 25 apartments are occupied by 60 people: 25 workers (7 of whom telework), 16 students, 16 retired people and 3 unemployed people. Over the year, the occupants are away 37 % of the time, in the public zone 20 % and in the private zone 43 %.

### 10.1 Presence by profile

Share of the occupants of each profile at home (solid) and in the private zone (dashed), by hour, on working days (left) and free days (right). Telework and vacation days are left out.

![Presence by profile](images/presence_profiles.jpg)

### 10.2 One apartment over two weeks

Occupants of the public (black) and private (red) zones of one apartment with 2 occupants, from Monday 27 February to Sunday 12 March. Every day has a different timetable.

![One apartment](images/example_apartment.jpg)

### 10.3 Vacations

Vacation days of each household (black), with weekends (grey) and holidays (red). Empty apartments have no row of vacations. The summer blocks fall mostly in July and August, and the shorter blocks gather around Easter, the May and December holidays, and Christmas.

![Vacations](images/vacation_calendar.jpg)

### 10.4 Retail unit

Occupied fraction of the retail unit over the same two weeks. It is closed on Sundays, and its level changes at random around the targets of each hour.

![Retail unit](images/retail_occupancy.jpg)

## 11. Parameters

Every parameter is in the configuration of the case, `22_Residential_Building_Stochastic_Occupancy/02_Config/`, and is checked for type and range before the run. Changing any of them changes the occupancy at the next run.

### 11.1 `13_Occupancy.csv`

| Parameter | Default | Unit | Meaning |
| --- | --- | --- | --- |
| random_seed | 2023 | - | Seed of the random draws |
| calendar_year | 2023 | year | Year of the calendar; not a leap year |
| time_step_minutes | 10 | min | Time step of the profiles; shall be the time step of the model |
| empty_fraction | 0.10 | - | Share of empty apartments |
| telework_fraction | 0.30 | - | Share of the workers that telework |
| telework_days_per_week | 2 | day | Telework days of each teleworker per week |
| vacation_days | 28 | day | Calendar days of vacation of each household |
| summer_block_min_fraction | 0.50 | - | Minimum share of the vacation days in the summer block |
| summer_block_max_fraction | 0.75 | - | Maximum share of the vacation days in the summer block |
| summer_weight_jun … sep | 0.10, 0.35, 0.45, 0.10 | - | Weights of the month in which the summer block starts |
| chunk_min_days, chunk_max_days | 1, 5 | day | Length of the other blocks of vacation |
| base_day_weight | 1 | - | Weight of an ordinary day as start of a block |
| holiday_day_weight | 4 | - | Extra weight of a day near a holiday |
| holiday_reach_days | 2 | day | Days around a holiday that count as near it |
| festive_day_weight | 3 | - | Extra weight of a day at Christmas or Easter |
| persistence_away_minutes | 60 | min | Mean time of a stay away |
| persistence_public_minutes | 30 | min | Mean time of a stay in the public zone |
| persistence_private_minutes | 60 | min | Mean time of a stay in the private zone |
| retail_levels | 10 | - | Occupancy levels of the retail unit |
| retail_persistence_minutes | 30 | min | Mean time of a level of the retail unit |
| retail_closed_on_holidays | 1 | - | 1 if the retail unit closes on holidays |
| retail_zone | Retail | - | Zone of the retail unit in the model |

### 11.2 Tables

| File | Content |
| --- | --- |
| `14_Calendar.csv` | Holidays, Christmas and Easter, summer window and school breaks (§3) |
| `15_Household_size.csv` | Probability of each household size (§2.2) |
| `16_Occupant_profiles.csv` | Probability of each profile (§2.3) |
| `17_Presence_targets.csv` | Targets of the Markov chain by profile, type of day and period (§5.2) |
| `18_Apartment_zones.csv` | Public and private zone of each apartment (§6) |
| `19_Retail_targets.csv` | Targets of the retail unit by type of day and period (§7) |
| `20_Plots.csv` | Size and text of the graphs, and the apartment and days shown |
| `21_Lighting.csv` | Lighting fraction by type of zone (public, private, retail) and hour, applied when the zone is occupied |

## 12. Assumptions and limitations

- **Vacation days.** The request asked for "28 semanas" of vacation. 28 weeks would leave households away more than half of the year, so 28 calendar days were taken. It is the parameter `vacation_days`.
- **Independent occupants.** The occupants of a household draw their profiles and their states independently. Members of a household do not leave or return together, except on vacation days.
- **Occupancy and lighting change; equipment and setpoints do not.** Equipment and heating and cooling setpoints keep the deterministic schedules of case 20, also in empty apartments and on vacation days. The heat given off by the occupants, the outdoor air supplied per person and the lighting follow the stochastic occupancy.
- **Holidays in the model.** The holidays of the calendar shape the occupancy, but the other schedules of the model do not know them: EnergyPlus treats a holiday as the weekday it falls on.
- **Local holidays.** The calendar holds the holidays of Spain and the Basque Country for 2023, without the local holidays of Bilbao. For another year or place, `14_Calendar.csv` shall be rewritten.
- **Daylight saving.** The hours of the targets are local standard time. Daylight saving time is not applied.
- **Same calendar for every weather file.** The profiles are drawn once, for Bilbao and 2023, and used with every weather file selected.
