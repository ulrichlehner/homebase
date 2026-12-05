## Why

The LINZ NETZ portal can have the total of a day before, or without, its quarter-hour readings. The app only reads quarter hours, so such days stay a gap in the consumption statistic and in the costs, sometimes for days.

## What Changes

- The app fetches the portal's daily values for days that lack quarter hours and keeps them in `<meterId>_daily.csv`.
- The consumption statistic fills the hours no other source covers from the day's total, spread like a typical day. These hours are a new, lowest-ranked source, `portal_daily`, flagged `daily`.
- Quarter hours always win: as soon as the portal has them, they replace the daily value at the next run. The app looks again with every portal fetch.
- While a day uses a daily value, the app page ("Needs a look" and the Statistics card) and a notification list it. The notification goes away once all such days have quarter hours.
- A day with neither stays a gap. Days of the reconstructed history are never filled from daily values.

## Capabilities

### New Capabilities

- `consumption-statistic`: how the app builds the hourly consumption statistic when quarter hours are missing (the daily-value fallback, its marking and its replacement).

### Modified Capabilities

None.

## Impact

- `lib/homebase/daily.py` (new), `lib/homebase/fusion.py`, `lib/homebase/readings.py`
- `linznetz_energy/app/main.py`, `web.py`, `texts.py`
- One more portal request per fetch while days lack quarter hours.
