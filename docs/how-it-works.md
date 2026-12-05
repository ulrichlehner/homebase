# How it works

## Portal access

`lib/homebase/portal.py` talks to the portal ("Verbrauchsdateninformation") over plain HTTP. It logs in through the Keycloak SSO. It replays the JSF form posts that select *Viertelstundenwerte* and the date range. Then it downloads the CSV exports for *Energiemenge in kWh* and *Leistung in kW*. No browser, no database.

Two things the portal needs:

- **Quarter-hour analysis**: "Viertelstundenauswertung" must be enabled for the meter in the portal.
- **Delay**: the portal shows the values of a day one to two days later.

## The data folder

Everything lives in one data folder, `DATA_DIR` in `.env`. The default is `./data/databot`. Point it at an iCloud folder, so nothing is lost when the machine dies.

| File | Content |
| :-- | :-- |
| **`<meterId>_readings.csv`** | Every measured quarter hour: local and UTC start, kWh, kW, substitute flag. |
| **`<meterId>_reconstructed_6h.csv`** | 6-hour values reconstructed from old chart PNGs (optional). |
| **`<meterId>_reconstructed_15min.csv`** | The 6-hour values split into quarter hours by a typical profile. |
| **`<meterId>_daily.csv`** | The portal's daily values of days without all quarter hours (the Home Assistant app only); an empty value: the portal had none. |
| **`<meterId>_all.csv`** | Both combined into one timeline with `source`, `method` and `note`. |
| **`<meterId>_fused_1h.csv`** | One row per hour from the best source. |
| **`csv/`** | The raw portal exports, exactly as downloaded. |
| **`*.png`** | The weekly charts and `current.png`, all at the top level. |
| **`original_charts/`** | Backup of the charts before `render --all` replaced them. Never delete it. |

`./homebase csv` keeps the readings file current and rewrites the combined file. `render` draws the charts from the combined file. Both run on demand. The app in `linznetz_energy/` does the regular fetching for Home Assistant.

## Keep the history

The portal keeps only about 36 months. It drops the oldest month every month. So older readings exist only in `<meterId>_readings.csv`.

If the folder was emptied, restore the CSV files and `original_charts/` from a backup first. Then run `csv`. Otherwise the first run starts a new file with whatever the portal still has.

All files are semicolon-separated and contain no commas. Do not edit them with Excel: it rewrites the timestamps.
