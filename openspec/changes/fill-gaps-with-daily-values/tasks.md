## 1. Library

- [x] 1.1 `homebase.daily`: parse the portal's daily CSV, read and write `<meterId>_daily.csv`, spread a day's rest over the missing hours
- [x] 1.2 `readings.update_daily`: fetch daily values of days without all quarter hours, one range per fetch; keep the quarter hours when it fails
- [x] 1.3 `fusion.fuse`: fill uncovered hours from daily values as source `portal_daily`, flag `daily`

## 2. App

- [x] 2.1 Fetch daily values with every portal fetch; read them into the fused statistic
- [x] 2.2 Statistic status lists the days from daily values; page attention item and Statistics row
- [x] 2.3 Notification while days use daily values, dismissed when none are left
- [x] 2.4 Texts in English and German; DOCS.md and the data folder table

## 3. Tests

- [x] 3.1 Unit tests for parsing, the file, the spread (even, profile, DST, partial, reconstructed) and the fetch
- [x] 3.2 App test: a day from its daily value is marked, notified, then replaced by quarter hours
