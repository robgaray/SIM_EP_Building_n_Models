# Configuration and data

## Configuration files

Every value that the code needs and a user could want to change lives in a configuration file of `12_Config/` (see "Hardcoded values" in `03_Code_Style.md`). The self-contained folders (examples and reports, auxiliary scripts and validation tools) are the one exception: each keeps its own configuration files in its own `02_Config` (see "Self-contained folders" in `02_Repository_Structure.md`). The list of R libraries, `12_Config/00_Libraries.txt`, holds one package per line and is read both by the initiation script and by the SessionStart hook, so that the list is kept in one place only.

All configuration files shall be properly structured, with general descriptions, block headers, and parameter labels and units. General descriptions, block headers, and parameter labels and units shall be preceded by a comment sign (`#`). General descriptions and blocks shall be separated by a dashed line:

```text
# -------------------------------------------------------------
```

The header shall be a 1-2 line header with the file name and the type of configuration file.

Every parameter shall be defined as follows:

```text
parameter,value,unit
```

For example:

```text
max_gap,7200,s
```

If a table is required, it shall be defined with a row of units under its header:

```text
var1,var2,...,varN
unit1,unit2,...,unitN
val1,val2,...,valN
...
```

For example:

```text
magnitude,lim_low,lim_high
-,-,-
temp,-10,35
RH,0,100
```

Every parameter that has no physical unit (identifiers, text codes, booleans, dimensionless counts or fractions) shall still have its `unit` field filled in explicitly (for example `-`, `-(boolean 0/1)` or `-(count)`) rather than left blank, so that a missing value is never ambiguous between "no unit" and "unit not yet documented".

## File reading

When a configuration file is read:

- Rows starting with `#` shall be skipped.
- Units shall be skipped: the `unit` field of each parameter and the unit row of each table.

## Time series

When the data of a project are time series:

- Every table of the analysis holds its time in a column named `time`, of class `POSIXct`, in UTC. Local time is used only to group by hour of the day or by day of the week, with the time zone read from `12_Config/`.
- The time step of the analysis is read from `12_Config/`. The data are brought to that regular step once, in preprocessing.
- Gaps are filled by interpolation only up to the maximum gap length of `12_Config/`. Longer gaps stay empty.
- The preprocessing keeps track of which values were filled, so that an estimation can treat them as missing observations instead of as measurements.

## Variables and units

The table of variables of `12_Config/` is the single list of the variables of the analysis: the name in the source, the short name used in the code, the magnitude, the unit in the source and the unit in the analysis. The code never keeps its own list of names, magnitudes or units.

Short names follow one pattern per kind of variable, which "Variables and units" in `10_Project.md` gives.

Each variable has one unit inside the analysis, given by the table. Conversions from the units of the sources are done once, when the data are loaded, and nowhere else.

## Data validation

All reads shall be verified for type of data and range. This applies to configuration files and to data tables. The ranges are read from `12_Config/`.

All validation errors shall stop the code execution and send an error message to the console.

When a read is found that is not verified this way, a detailed report of the pending verifications shall be written in `03_Agent_Reports/`.

### New kinds of files

When the user brings a new kind of file (data or configuration), the agent does not write the code that reads it, or its validation, straight away. First:

1. It inspects the file and identifies each field: its name, its type (number, integer, text code, boolean, time) and its observed range or values.
2. It proposes, for each field, the type and the range or the allowed values that the validation will check. A range is a plausible physical or logical limit, wider than the observed one, so that valid data are never rejected.
3. It asks the user to validate the proposal, in the format of "Questions to the user" in `06_Agent_Conversations.md`.

Only the types and ranges that the user approves are written to the configuration. When the file is private (see "Private data" in `02_Repository_Structure.md`), the agent cannot inspect it, and asks the user to describe its fields instead.
