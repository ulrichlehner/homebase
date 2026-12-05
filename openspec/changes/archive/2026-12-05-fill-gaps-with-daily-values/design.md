## Context

The statistic is fused per hour from live meter, portal quarter hours and reconstructed history (`fusion.fuse`). Hours no source covers are a gap. The portal also offers daily values ("Tageswerte"), as CSV `Datum;Energiemenge in kWh;Ersatzwert`.

## Decisions

- **Spread, not one entry.** Home Assistant statistics are hourly. One entry at midnight would show a spike and put a whole day into one hour of the price. The rest of the day is spread over the missing hours by the mean of each local hour over the measured hours of the 28 days before; with fewer than 7 such days, evenly. Integer Wh with largest remainder, so the day's total is exact. Deterministic: the same files give the same hours.
- **Only the rest of the day.** Hours that other sources cover keep their values. The fallback fills only the missing hours with the daily total minus the covered hours. When nothing is left, the hours stay a gap rather than getting made-up zeros.
- **Lowest rank, never over history.** The fallback is the last source, after incomplete portal hours. A day with any reconstructed quarter hour is skipped, so the reconstructed months stay as they are.
- **Own file.** Daily values go into `<meterId>_daily.csv`, not into the readings file; the readings file stays measured quarter hours only. A day looked up without a value is stored with an empty value, so old days are not asked again; days of the last 31 days are looked up again on every fetch.
- **Re-check through the existing fetch.** Incomplete days are already re-fetched as quarter hours on every portal fetch. The daily values follow in one request per fetch (one range from the first to the last day needed).
- **Warning.** The page's attention list, a Statistics row and one persistent notification (updated when the days change, dismissed when none are left).

## Risks

- A daily value that already counts hours a live meter also covers could leave a small rest in the wrong hours; the day's total is still the portal's.
