"""Daily values of the LINZ NETZ portal: the fallback while quarter hours are missing.

The portal can have a day's total ("Tageswerte") before or without its quarter-hour
readings. Such days would be a gap in the hourly statistic. This module keeps the
daily totals in their own file and spreads a day's total over the hours no other
source covers:

  <meterId>_daily.csv    date;kwh;substitute   one row per local day looked up, as the portal
                                               reports it; an empty kwh: the portal had none

The quarter-hour readings always win: a day's total only fills hours nothing else
covers, and only the part of the total the covered hours leave over. Once the
quarter hours arrive the day is no longer filled (see `fill`). A day with any
reconstructed quarter hour is never filled, so the reconstructed history stays as it is.

The spread follows the typical shape of a day: the mean of each local hour of the day
over the measured hours of the `PROFILE_DAYS` days before; with too few of them the
total is spread evenly. The same inputs give the same hours.
"""

from __future__ import annotations

import csv
import io
import logging
from collections import defaultdict
from datetime import date, datetime, timedelta
from pathlib import Path
from typing import Optional
from zoneinfo import ZoneInfo

from .portal import DATE_FORMAT, ParseError, _parse_number

logger = logging.getLogger(__name__)

UTC = ZoneInfo('UTC')
HOUR = timedelta(hours=1)
CSV_HEADER = ['date', 'kwh', 'substitute']
PROFILE_DAYS = 28             # days before a filled day whose measured hours give its shape
PROFILE_MIN_DAYS = 7          # fewer days with measured hours: an even spread
PROFILE_SOURCES = ('live', 'portal')   # measured hours only, no estimates
RECHECK_DAYS = 31             # days without all quarter hours are looked up again this long (values change)


def daily_path(folder: Path, meter_id: str) -> Path:
    return folder / f'{meter_id}_daily.csv'


# -- Portal CSV ------------------------------------------------------------------------

def parse_daily_csv(content: bytes) -> dict:
    """{local date: (kWh, substitute)} from the portal's CSV export of daily values.

    The first column whose header names a date ("Datum", "Datum von") gives the day; its
    value may carry a time (the day's start). The value is the column naming kWh
    ("Verbrauch ... in kWh", "Energiemenge in kWh"); an empty value with a value in the
    "Ersatzwert" column is a substitute value.
    """
    text = content.decode('utf-8-sig', errors='replace')
    reader = csv.reader(io.StringIO(text), delimiter=';')
    try:
        headers = [h.strip() for h in next(reader)]
    except StopIteration:
        return {}

    def col(*needles):
        for i, h in enumerate(headers):
            if all(n in h.lower() for n in needles):
                return i
        return None

    i_date = col('datum')
    i_subst = col('ersatz')
    i_value = next((i for i, h in enumerate(headers) if 'kwh' in h.lower() and i != i_subst), None)
    if i_date is None or i_value is None:
        raise ParseError(f'unexpected daily CSV header: {headers}')
    out = {}
    for row in reader:
        if len(row) <= max(i_date, i_value) or not row[i_date].strip():
            continue
        raw = row[i_date].strip().split()[0]
        try:
            day = datetime.strptime(raw, DATE_FORMAT).date()
        except ValueError:
            logger.debug('Daily CSV: skipping row %r', row)
            continue
        value = _parse_number(row[i_value])
        substitute = False
        if value is None and i_subst is not None and len(row) > i_subst:
            value = _parse_number(row[i_subst])
            substitute = value is not None
        if value is None:
            continue
        out[day] = (value, substitute)
    return out


# -- The daily file ----------------------------------------------------------------------

def read_daily(path: Path) -> dict:
    """{local date: (kWh or None, substitute)} from <meterId>_daily.csv, None for a day the portal
    had no daily value for; malformed lines are skipped."""
    out = {}
    if not path.exists():
        return out
    with path.open(newline='') as fh:
        for r in csv.DictReader(fh, delimiter=';'):
            try:
                kwh = float(r['kwh']) if r['kwh'].strip() else None
                out[date.fromisoformat(r['date'])] = (kwh, r['substitute'] == 'true')
            except (AttributeError, KeyError, TypeError, ValueError):
                continue
    return out


def write_daily(path: Path, days: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + '.tmp')
    with tmp.open('w', newline='') as fh:
        writer = csv.writer(fh, delimiter=';')
        writer.writerow(CSV_HEADER)
        for day in sorted(days):
            kwh, substitute = days[day]
            writer.writerow([day.isoformat(), '' if kwh is None else f'{kwh:.3f}', 'true' if substitute else 'false'])
    tmp.replace(path)


def days_to_look_up(incomplete: list, known: dict, recheck_from: date) -> list:
    """The incomplete days (no full set of quarter hours) whose daily value to fetch: the ones
    never looked up, and the recent ones from `recheck_from` on (the portal publishes and
    corrects daily values later). An older day the portal had nothing for is not asked again."""
    return [d for d in incomplete if d not in known or d >= recheck_from]


# -- Filling the hours ------------------------------------------------------------------

def day_hours(day: date, zone: ZoneInfo) -> list:
    """The UTC hour starts of a local day (23, 24 or 25 of them)."""
    start = datetime(day.year, day.month, day.day, tzinfo=zone).astimezone(UTC)
    end = datetime.combine(day + timedelta(days=1), datetime.min.time(), tzinfo=zone).astimezone(UTC)
    return [start + HOUR * i for i in range(round((end - start) / HOUR))]


def profile(picked: dict, day: date, zone: ZoneInfo) -> Optional[dict]:
    """{local hour of day: mean Wh} over the measured hours (`PROFILE_SOURCES`) of the
    `PROFILE_DAYS` days before `day`; None with fewer than `PROFILE_MIN_DAYS` such days."""
    first = day - timedelta(days=PROFILE_DAYS)
    sums: dict = defaultdict(lambda: [0, 0])
    days = set()
    for d in (first + timedelta(days=i) for i in range(PROFILE_DAYS)):
        for h in day_hours(d, zone):
            p = picked.get(h)
            if p and p[1] in PROFILE_SOURCES and not p[3]:
                a = sums[h.astimezone(zone).hour]
                a[0] += p[0]
                a[1] += 1
                days.add(d)
    if len(days) < PROFILE_MIN_DAYS:
        return None
    return {hour: total / n for hour, (total, n) in sums.items()}


def split(total_wh: int, weights: list) -> list:
    """`total_wh` split by the weights into integers that add up exactly (largest remainder)."""
    weight_sum = sum(weights)
    if weight_sum <= 0:
        weights, weight_sum = [1.0] * len(weights), float(len(weights))
    raw = [total_wh * w / weight_sum for w in weights]
    out = [int(x) for x in raw]
    order = sorted(range(len(raw)), key=lambda i: (-(raw[i] - out[i]), i))
    for i in order[:total_wh - sum(out)]:
        out[i] += 1
    return out


def fill(picked: dict, daily: dict, reconstructed_days: set, zone: ZoneInfo) -> dict:
    """{UTC hour: Wh} for the hours to fill from daily values. `picked` holds the hours the
    other sources cover, {UTC hour: (Wh, source, complete portal Wh, flag)}. A day is filled
    where some of its hours are not covered, it has no reconstructed quarter hour, and its
    total exceeds what the covered hours already hold."""
    out = {}
    for day in sorted(daily):
        if daily[day][0] is None or day in reconstructed_days:
            continue
        hours = day_hours(day, zone)
        missing = [h for h in hours if h not in picked]
        if not missing:
            continue
        rest = round(daily[day][0] * 1000) - sum(picked[h][0] for h in hours if h in picked)
        if rest <= 0:
            logger.info('Daily value of %s is already covered by the other hours, not filling', day)
            continue
        shape = profile(picked, day, zone)
        weights = [shape.get(h.astimezone(zone).hour, 0.0) + 1.0 if shape else 1.0 for h in missing]
        out.update(zip(missing, split(rest, weights)))
    return out
