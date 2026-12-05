from datetime import date, datetime, timedelta
from zoneinfo import ZoneInfo

import pytest

from homebase import daily, fusion, readings
from homebase.portal import GRANULARITY_DAY, NoDataError, ParseError

UTC = ZoneInfo('UTC')
ZONE = ZoneInfo('Europe/Vienna')
TZ = 'Europe/Vienna'


def quarters(day: date, wh: int = 100, hours: int = 24) -> dict:
    """Measured portal quarter hours {UTC quarter: (Wh, False)} of the first `hours` hours of a local day."""
    start = datetime(day.year, day.month, day.day, tzinfo=ZONE).astimezone(UTC)
    return {start + timedelta(minutes=15 * i): (wh // 4, False) for i in range(hours * 4)}


# -- Portal CSV ---------------------------------------------------------------------

def test_parse_daily_csv_reads_the_portal_export():
    content = b'Datum;Energiemenge in kWh;Ersatzwert\n10.03.2026;5,1;\n11.03.2026;4,2;\n15.03.2026;;3,3\n'
    assert daily.parse_daily_csv(content) == {date(2026, 3, 10): (5.1, False), date(2026, 3, 11): (4.2, False),
                                              date(2026, 3, 15): (3.3, True)}
    # a BOM, a time after the date, a thousands separator
    assert daily.parse_daily_csv('﻿Datum von;Verbrauch in kWh;Ersatzwert\n01.01.2026 00:00;1.234,5;\n'.encode()) \
        == {date(2026, 1, 1): (1234.5, False)}
    assert daily.parse_daily_csv(b'') == {}
    with pytest.raises(ParseError):
        daily.parse_daily_csv(b'Zeit;Wert\n')


def test_daily_file_round_trip_keeps_days_without_a_value(tmp_path):
    path = daily.daily_path(tmp_path, 'M')
    days = {date(2026, 3, 15): (3.3, False), date(2026, 3, 14): (None, False)}
    daily.write_daily(path, days)
    assert path.read_text().splitlines() == ['date;kwh;substitute', '2026-03-14;;false', '2026-03-15;3.300;false']
    assert daily.read_daily(path) == days
    assert daily.read_daily(tmp_path / 'missing.csv') == {}


def test_days_to_look_up_skips_old_days_already_asked():
    incomplete = [date(2025, 10, 1), date(2025, 10, 2), date(2026, 3, 14)]
    known = {date(2025, 10, 1): (None, False), date(2026, 3, 14): (4.0, False)}
    assert daily.days_to_look_up(incomplete, known, date(2026, 3, 1)) == [date(2025, 10, 2), date(2026, 3, 14)]


# -- Filling ----------------------------------------------------------------------------

def test_split_keeps_the_total_exact():
    assert daily.split(10, [1, 1, 1]) == [4, 3, 3]
    assert sum(daily.split(9601, [0.3, 2.5, 7.1, 0.0])) == 9601
    assert daily.split(5, [0, 0]) == [3, 2]       # no weight at all: even


def test_a_day_without_quarter_hours_is_spread_evenly_without_history():
    hours = fusion.fuse({}, {}, {}, daily={date(2026, 3, 15): (9.6, False)}, zone=ZONE)
    assert len(hours) == 24 and {h.source for h in hours} == {'portal_daily'} and {h.flag for h in hours} == {'daily'}
    assert hours[-1].sum_wh == 9600 and {h.wh for h in hours} == {400}
    assert hours[0].start == datetime(2026, 3, 14, 23, tzinfo=UTC)


def test_quarter_hours_always_win_over_the_daily_value():
    day = date(2026, 3, 15)
    hours = fusion.fuse(quarters(day, 200), {}, {}, daily={day: (5.1, False)}, zone=ZONE)
    assert {h.source for h in hours} == {'portal'} and hours[-1].sum_wh == 4800


def test_only_the_uncovered_hours_get_the_rest_of_the_day():
    day = date(2026, 3, 15)
    # 18 hours of quarter hours (1800 Wh), the last 6 hours missing
    hours = fusion.fuse(quarters(day, 100, hours=18), {}, {}, daily={day: (3.0, False)}, zone=ZONE)
    filled = [h for h in hours if h.flag == 'daily']
    assert len(filled) == 6 and sum(h.wh for h in filled) == 1200 and hours[-1].sum_wh == 3000
    # the covered hours already hold the whole day: nothing is made up, the hours stay a gap
    assert all(h.flag != 'daily' for h in fusion.fuse(quarters(day, 200, hours=18), {}, {},
                                                       daily={day: (3.0, False)}, zone=ZONE))


def test_live_hours_count_as_covered():
    day = date(2026, 3, 12)
    start = datetime(2026, 3, 12, tzinfo=ZONE).astimezone(UTC)
    live = {start + timedelta(hours=12 + i): 200 for i in range(12)}     # the afternoon from the live meter
    hours = fusion.fuse({}, live, {}, daily={day: (4.0, False)}, zone=ZONE)
    assert sum(h.wh for h in hours if h.source == 'live') == 2400
    assert sum(h.wh for h in hours if h.flag == 'daily') == 1600 and hours[-1].sum_wh == 4000


def test_reconstructed_days_and_days_without_a_value_are_never_filled():
    day = date(2024, 5, 6)
    start = datetime(2024, 5, 6, tzinfo=ZONE).astimezone(UTC)
    rec = {start + timedelta(minutes=15 * i): 50 for i in range(4 * 6)}  # 6 reconstructed hours
    hours = fusion.fuse({}, {}, rec, daily={day: (10.0, False), date(2026, 3, 14): (None, False)}, zone=ZONE)
    assert {h.source for h in hours} == {'reconstructed'} and len(hours) == 6


def test_dst_days_have_23_and_25_hours():
    spring, autumn = date(2026, 3, 29), date(2026, 10, 25)
    hours = fusion.fuse({}, {}, {}, daily={spring: (2.3, False), autumn: (2.5, False)}, zone=ZONE)
    per_day = {}
    for h in hours:
        per_day.setdefault(h.start.astimezone(ZONE).date(), []).append(h.wh)
    assert len(per_day[spring]) == 23 and sum(per_day[spring]) == 2300
    assert len(per_day[autumn]) == 25 and sum(per_day[autumn]) == 2500


def test_the_spread_follows_the_typical_day():
    day = date(2026, 3, 15)
    portal = {}
    for i in range(1, 15):   # two weeks before: 300 Wh in the evening hours (18-21), 50 Wh else
        d = day - timedelta(days=i)
        start = datetime(d.year, d.month, d.day, tzinfo=ZONE)
        for hour in range(24):
            for q in range(4):
                t = (start + timedelta(hours=hour, minutes=15 * q)).astimezone(UTC)
                portal[t] = (75 if 18 <= hour < 22 else 12, False)
    hours = fusion.fuse(portal, {}, {}, daily={day: (2.4, False)}, zone=ZONE)
    filled = {h.start.astimezone(ZONE).hour: h.wh for h in hours if h.flag == 'daily'}
    assert sum(filled.values()) == 2400 and filled[19] > 4 * filled[3]
    # the same inputs give the same hours
    assert hours == fusion.fuse(portal, {}, {}, daily={day: (2.4, False)}, zone=ZONE)


# -- Fetching ------------------------------------------------------------------------------

class FakePortal:
    def __init__(self, content=None):
        self.content = content
        self.calls = []

    def fetch_csv(self, a, b, granularity, unit):
        self.calls.append((a, b, granularity, unit))
        if self.content is None:
            raise NoDataError('none')
        return self.content


def rows_for(days):
    out = {}
    for d in days:
        for q, _ in quarters(d).items():
            out[q.timestamp()] = [q.astimezone(ZONE).isoformat(), '', '0.025', '0.1', 'false']
    return out


def test_update_daily_fetches_the_days_without_quarter_hours_in_one_range(tmp_path):
    rows = rows_for([date(2026, 3, 9)])
    portal = FakePortal(b'Datum;Energiemenge in kWh;Ersatzwert\n10.03.2026;5,1;\n11.03.2026;4,2;\n'
                        b'13.03.2026;4,4;\n15.03.2026;3,3;\n')
    found = readings.update_daily(portal, tmp_path, 'M', TZ, rows, date(2026, 3, 16))
    assert portal.calls == [(date(2026, 3, 10), date(2026, 3, 15), GRANULARITY_DAY, 'KWH')]
    assert found[date(2026, 3, 10)] == (5.1, False) and found[date(2026, 3, 14)] == (None, False)
    assert daily.read_daily(daily.daily_path(tmp_path, 'M')) == found
    assert list((tmp_path / 'csv').glob('*daily_kwh.csv'))
    # nothing missing: no request at all
    portal.calls.clear()
    readings.update_daily(portal, tmp_path, 'M', TZ, rows, date(2026, 3, 10))
    assert portal.calls == []


def test_update_daily_keeps_a_known_value_when_the_portal_has_none(tmp_path):
    path = daily.daily_path(tmp_path, 'M')
    daily.write_daily(path, {date(2026, 3, 10): (5.1, False)})
    found = readings.update_daily(FakePortal(), tmp_path, 'M', TZ, rows_for([date(2026, 3, 9)]), date(2026, 3, 11))
    assert found == {date(2026, 3, 10): (5.1, False)}
