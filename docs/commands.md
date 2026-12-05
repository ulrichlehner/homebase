# Commands

All commands read the configuration from `.env` (see the [README](../README.md#start)). Add `-d` for debug logging.

## Readings CSV

`./homebase csv` keeps `<DATA_DIR>/<meterId>_readings.csv` up to date from the portal. Run it whenever you like.

- **First run**: downloads the complete history.
- **Later runs**: re-fetch the last 7 days (`--overlap`), because the portal corrects values later. New rows are appended.
- **Self-healing**: each run checks every day for the expected number of quarter hours and re-fetches incomplete days. It also looks for data older than the first row. Then it rewrites the combined file.
- **Safe writes**: malformed lines are skipped with a warning. Writes are atomic, so an interrupted run leaves the previous file. Re-loading a range overwrites the same rows.
- **Request size**: `--chunk-days` (default 366) sets how many days one portal request covers.

The file has one row per quarter hour: local and UTC start time, kWh, kW and a substitute-value flag. The raw exports of every run stay in `<DATA_DIR>/csv/`.

## Charts

| Command | Result |
| :-- | :-- |
| **`./homebase render`** | `current.png`: the running week plus the two before, from `<meterId>_all.csv`. |
| **`./homebase render --archive`** | Adds the chart of each finished week as `<meterId>_<monday>-<sunday>.png`. |
| **`./homebase render --all`** | Redraws every weekly chart and `current.png`. Takes about a minute. |

Use `--all` after the renderer changed, or after gaps in the data were filled. All charts live at the top level of `DATA_DIR`. An `archive/` subfolder still works, but is not needed.

Before a chart is replaced for the first time, the original goes to `DATA_DIR/original_charts/`. It is never overwritten again. This folder is the backup of the old charts and the input of `reconstruct`. Never delete it. Files there with a name suffix (for example `_rendered-2026-09-25`) are kept but ignored.

## Reconstruct lost history from chart PNGs

Readings before 2023-09-01 were only in an old database that was lost. The weekly charts it rendered survive.

`./homebase reconstruct` reads every chart PNG and writes `<meterId>_reconstructed_6h.csv`. It prefers `original_charts/` once that exists. The file has the four 6-hour sums per day before the portal readings start.

Every row is marked as reconstructed:

- **`source`** is always `chart_ocr`.
- **`method`** says how the value was found. `label`: printed value read by OCR and checked against the bar height. `sum`: derived from the printed daily total. `height`: estimated from the bar height only.
- **`note`** explains it in words.
- **Blocks** run from 00:15 to 06:15, 06:15 to 12:15, and so on, as the charts were drawn. `start_local` and `end_local` state it. Weeks with a DST switch are flagged.
- **Gaps**: days missing in the old database are missing here too.

The script checks itself against the real readings where charts and portal data overlap (from September 2023). It logs the agreement.

### Manual corrections

The OCR cannot verify some labels, typically small bars whose label overlaps the daily total. A person can read them and record them in `<DATA_DIR>/<meterId>_reconstructed_corrections.csv`. Columns: `start_local;kwh;read_by;note`, with `start_local` as in the output file.

The script picks that file up by itself. The affected rows get `method=manual`. To find candidates, run `./homebase reconstruct -d` and look for "no readable label".

## Split 6-hour values into quarter hours

Home Assistant keeps hourly statistics. The reconstructed blocks start at a quarter past, so they do not line up with full hours. `./homebase disaggregate` splits every block into its quarter hours. It writes `<meterId>_reconstructed_15min.csv`. `reconstruct` runs it automatically.

- **Weights**: a typical profile of the household. It is the median kWh of each quarter hour per season and day type (workday, or weekend and Austrian public holiday).
- **Profile window**: fixed to the portal readings from 2023-09-01 to 2026-08-31 (`--profile-from`, `--profile-to`). New readings never change the estimates. The same inputs give a byte-identical file.
- **Totals**: every block keeps its exact total, rounded to Wh with the largest remainder. Only the shape inside a block is estimated.
- **Marking**: rows keep `source=chart_ocr` and get `method=profile`. The note names the block and the profile.

Each run first backtests the method. It takes measured days from a test season (March to August 2024 by default, `--backtest-from`, `--backtest-to`). It sums them into blocks, splits them again and compares with the real hourly values. The hourly error is about 31 to 32 % of the consumption, against 36 % for a plain uniform split. The profile gives a believable daily shape, not the real peaks. `./homebase disaggregate --backtest` only reports and writes nothing.

## Fuse live meter, portal and reconstruction

`./homebase fuse` writes `<meterId>_fused_1h.csv`, one row per hour from the best source:

1. A live meter reading in Home Assistant, for example from the meter's wM-Bus radio.
2. The portal, which checks the live hours and fills their gaps. Fully measured hours come first, then substitute values.
3. The reconstructed quarter hours, for 2023.

Columns: `start_local;start_utc;kwh;source;sum_kwh;portal_kwh;flag`.

- **`sum_kwh`**: the running sum, computed in whole Wh.
- **`portal_kwh`**: the complete portal value of the hour, if any.
- **`flag`**: `deviation` when a live hour differs from the portal by more than 2 % (at least 20 Wh). The live value is kept.

The live readings come from a Home Assistant history download of the energy counter sensor. In HA, open History, pick the sensor and the period, and choose "Download data". Then run:

```bash
./homebase fuse --live ~/Downloads/history.csv
```

The counter is cleaned first. Misread phases (wrong scale, near-zero values, spikes) are dropped. An hour gets a live value only if accepted readings at most 60 minutes apart surround both of its ends. The run also compares live meter and portal per hour and per day. It warns about days that differ by more than 2 %.

The fused file prepares the import into the Energy tab. See the [energy fusion plan](energy-fusion-plan.md).

## One file with everything

`./homebase merge` writes `<DATA_DIR>/<meterId>_all.csv`. `csv` and `reconstruct` also write it after every run. It holds the reconstructed history, then every measured quarter hour, without gaps or double counting.

- **Reconstructed part**: the quarter hours from `<meterId>_reconstructed_15min.csv` if it exists, without rows from the first measured reading on. Otherwise the 6-hour blocks, with the last one trimmed to the first measured reading.
- **Columns**: `start_local;end_local;kwh;kw;source;method;note`.
- **`source`**: `chart_ocr` or `portal`.
- **`method`**: `label`, `manual`, `sum`, `height`, `profile`, `measured` or `substitute`.
