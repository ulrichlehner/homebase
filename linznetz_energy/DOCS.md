# LINZ NETZ Energy

> Not affiliated with LINZ NETZ GmbH. The app uses the public LINZ NETZ customer portal with your own
> login, the same way you would in the browser.

Fetches the quarter-hour readings of your smart meter from the
[LINZ NETZ service portal](https://www.linznetz.at/portal/de/home/online_services/serviceportal) and
writes them into Home Assistant as a long-term statistic for the Energy dashboard. Next steps
(fusion with the live wM-Bus readings of the meter) are planned in
[docs/energy-fusion-plan.md](https://github.com/ulrichlehner/homebase/blob/main/docs/energy-fusion-plan.md).

## Prerequisites

- A LINZ NETZ portal account with the quarter-hour analysis ("Viertelstundenauswertung") enabled
  for the meter. The portal shows the values of a day one to two days later.

## First start

Install the app (Home Assistant calls add-ons "apps" since 2026.2), fill in the **Configuration** tab
(portal username, portal password and the metering point; everything else has defaults), save and
start it. If you start it before that, it starts anyway and tells you what is missing: on its page
(**Open Web UI**), in a notification and in the log. After saving the configuration, restart the
app on the **Info** tab, and the first download begins.

Note: Home Assistant only enables **Save** after a field was changed. The page and the
notifications follow the language of Home Assistant (German and English; the log stays English).

## Configuration

| Option                 | Meaning                                                                    |
| ---------------------- | -------------------------------------------------------------------------- |
| `portal_username`      | portal login                                                               |
| `portal_password`      | portal password                                                            |
| `metering_point`       | the metering point number (Zählpunktnummer, not the meter number), 33 characters starting with `AT`; spaces, dots and lowercase letters are fine |
| `site`                 | name of the place, shown as you write it (default `Home`); the statistic IDs use a simplified form (`Zweitwohnsitz Linz` → `zweitwohnsitz_linz`) |

### The portal password as a secret

The form hides the password, but the YAML view of the configuration shows it. Keep it in Home
Assistant's `secrets.yaml` instead, the way Home Assistant handles secrets everywhere:

1. Add a line to `secrets.yaml` in the Home Assistant configuration folder, for example with the
   File editor app (Settings > Apps > Install app > File editor); keep the quotes:

   ```yaml
   linznetz_password: "your-portal-password"
   ```

2. In the app's **Configuration** tab, open the menu (⋮) > **Edit in YAML** and write

   ```yaml
   portal_password: "!secret linznetz_password"
   ```

   then save and restart the app.

If saving reports "Unknown secret 'linznetz_password'", Home Assistant has not seen the line yet:
make sure `secrets.yaml` is saved (in File editor the disk icon at the top right is red while
something is unsaved), wait a minute (the Supervisor reads `secrets.yaml` at most once a minute),
reload the page and save again. Double or single quotes around `!secret …` make no difference.

The app configuration then only holds the reference; Home Assistant puts the password in when
the app starts. The same works for `portal_username`. Choosing the live meter on the app page
keeps the reference as it is. Backups contain `secrets.yaml`, so keep them encrypted (the default
for Home Assistant backups).

While the password is stored as plain text, the app page shows these steps and Home
Assistant gets one notification with them; the app works either way.

There is no fetch interval to set: the app knows when the portal can have something new
(see below).

## What it does

Every hour at a quarter past (Home Assistant has compiled the previous hour by then), the app

1. takes over history files you dropped into its `import/` folder (see below),
2. fetches new readings from the portal when it can have something new: LINZ NETZ publishes a
   day one to two days later, at a time of its own. So while yesterday is not complete on the
   portal yet, the app looks at every hourly run between 06:00 and 22:00, and every quarter
   hour (:00, :15, :30, :45) from one hour before to two hours after the time new days usually
   arrive, so a new day is in Home Assistant within 15 minutes; once it has arrived, it waits for
   the next day. That is a few logins a day. The app page shows the next fetch and when new
   days usually arrive, to the quarter hour. A quarter hour check only looks at the portal; when it
   brings a new day, the rest of the run follows right away. The first run downloads everything the portal still has (about
   three years) right away, **Fetch now** on the app page fetches at any time, and after a
   rejected login it waits 6 hours,
3. imports one external statistic, `linznetz_energy:<site>_grid_consumption`, shown as
   "<Site> grid consumption" (in German "<Site> Netzbezug"): the best source per hour (the live meter
   readings, then the portal readings, then the imported reconstructed history, then the portal's
   daily values for days without quarter hours). It is rebuilt
   completely every time, so values the portal delivers or corrects later end up in Home Assistant
   too. This is the statistic for the Energy dashboard.

The live meter and the portal are compared by the app itself (its page, the status entities and a
notification), so there is no separate portal statistic; the one written by versions before 1.0.0
is deleted once.

Pick the statistic in a statistics graph card, or in the Energy dashboard under **Energy imported
from grid**.

## How the statistic is built

The statistic has one value per hour. For every hour the app takes the best source it has:

| Order | Source | When it is used |
| --- | --- | --- |
| 1 | Live meter | the hour has good live readings; available right after the hour |
| 2 | Portal, measured | the portal has all four quarter hours of the hour (one to two days later) |
| 3 | Portal, substitute values | all four quarter hours, but some are substitute values (see below) |
| 4 | Reconstructed history | your imported `_reconstructed_15min.csv`, for months the portal no longer has |
| 5 | Portal, incomplete | some quarter hours are missing; the ones that are there |
| 6 | Portal, daily values | no other source has the hour, but the portal has the day's total (see below) |

**Substitute values** (Ersatzwerte): when LINZ NETZ receives no reading from the meter for a quarter
hour (for example after a transmission fault or a meter change), it calculates one so the bill has
no hole, and marks it in the portal's "Ersatzwert" column. It may replace it with the real reading
later. Such hours rank below measured ones, and they are not used to check the live meter.

**Daily values** (Tageswerte): the portal can have the total of a day before, or without, its
quarter hours. For such a day the app takes the daily total, subtracts what the covered hours of
the day already hold, and spreads the rest over the missing hours like a typical day (the measured
hours of the four weeks before; evenly without them). The day's total is right, its hours are an
estimate. The app page and a notification list these days. The app keeps looking on the portal,
and as soon as the quarter hours are there they replace the daily value. A day with neither stays
a gap, and a day of the reconstructed history is never filled from daily values.

A few rules on top:

- **Live first, portal as check.** When the portal later has an hour the live meter already
  delivered, the live value stays. If the two differ by more than 2 % (at least 20 Wh), the hour
  counts as a deviation on the app page; whole days are compared too.
- **Reception gaps.** When the meter sends no usable counter for a while, the app splits the
  consumption of that gap between the hours by the meter's power readings. Without power readings
  the split is an estimate, and the measured portal value replaces it once the portal has it.
- **Nothing is double.** Each hour has exactly one value from one source, so switching sources
  never counts anything twice.
- **Gaps stay gaps.** An hour no source has (not even a daily value) gets no value; the running total simply continues.
  The app page lists such gaps under **Statistics**, and older readings fill them (see
  "Bringing older history").
- **Rebuilt every hour.** The whole statistic is written again each time, so a value the portal
  delivers or corrects later replaces the earlier one in Home Assistant.

An example day, seen on the next morning: the hours until midnight come from the live meter, one
hour around a reception gap is split by the power readings, and an hour in which the receiver was
off is still empty. A day later the portal has the whole day: the empty hour gets the portal value,
and the app checks the live hours against the portal.

## Costs

The app also writes the costs of the consumption, as on the bills of grid operator and supplier
together: the statistic `linznetz_energy:<site>_grid_cost`, shown as "<Site> electricity cost" (in
German "<Site> Stromkosten"), a running total in EUR. In the Energy dashboard, pick it at the grid
connection under **Cost tracking**, **Use an entity tracking the total costs**. (For a statistic
like "<Site> grid consumption", Home Assistant offers only this option; a fixed price or a price
sensor cannot be chosen there.)

Every hour costs:

- the kWh of the hour times every per-kWh price valid then: the supplier's energy price, the grid
  charges (Netznutzung, Netzverlust) and the levies (Elektrizitätsabgabe, Erneuerbaren-Förderbeitrag),
- its share of the fixed fees: the supplier's basic fee, the grid's Leistungspreis and Messentgelt,
  the Erneuerbaren-Pauschalen, spread evenly over the hours of their month or year,
- 20 % VAT on all of it; a subsidy such as the Stromkostenzuschuss is deducted after VAT, as on the bill.

**Grid operator.** It follows from the metering point. The app knows the charges and levies of
LINZ NETZ since 2023. Once a day it also reads the grid usage charge, the flat rate and the grid
loss charge from the current regulation (Systemnutzungsentgelte-Verordnung, SNE-V) in the Austrian
legal information system [RIS](https://www.ris.bka.gv.at), from December on also next January's
version, and keeps them. So new grid charges count without an app update. The card shows
"grid charges checked today"; if the RIS cannot be read, the built-in charges count. If neither
has charges for the current year, the card and a Home Assistant notification say so: the costs
then use the last known charges until an app update. The metering fee and the levies come
from other regulations and are updated with the app. For another grid operator only the
supplier is counted until its charges are added.

From 1 April 2026 the grid usage charge is 20 % lower from April to September between 10:00
and 16:00 (Sommer-Nieder-Arbeitspreis); the app counts these hours with the lower price.

The supplier and the price lists are set on the app page under **Setup**, card **Supplier and
prices**; the costs themselves are on the **Overview**. After saving, the card shows "being
calculated" and updates itself until the costs are there.

**Supplier.** You can switch suppliers, so the supplier is set on the app page under **Setup**,
**Supplier and prices**, **Set the supplier**, from a date:

| Supplier | Prices |
| --- | --- |
| go green energy (strom flex) | the energy price changes every month; the app reads it from the same data go green's [flex price page](https://www.gogreenenergy.at/flexpreisentwicklung.html) shows (the last 13 months), as soon as a new month is published, and keeps it. Basic fee and online bonus: as entered for the contract until the app first reads them from go green, then as published, each change from the month it is seen (the online bonus only if the contract has one); the "plus" products add their monthly fee. |
| Fixed price | any supplier with a price guarantee: energy price and basic fee as entered |

A new supplier from a date ends the previous one; the costs before stay as they were. More
suppliers can be added to the app as modules.

**How fresh the prices are.** Under **Price now** the Costs card says which month go green's
monthly price is for and when the app fetched it; the fixed price tile of the comparison says
since when the offer is unchanged and when go green's price page was last checked.

**Earlier months.** go green shows the last 13 months; the app keeps every month it has
fetched, so from then on nothing is missing. Older months have no energy price; the page lists
them under **Months without energy price** (they count grid charges, levies and fees only). A
price list fills them: choose it or drop it in the **Supplier and prices** card under **Setup** (it uploads right away), as `prices.csv`
or any name ending in `_prices.csv`, for example with the monthly prices from your bills:

```text
valid_from;valid_to;kind;component;unit;value;vat
2025-01-01;2025-02-01;energy;Energiepreis;ct/kWh;12.50;0.2
2024-07-01;2025-01-01;subsidy;Stromkostenzuschuss;ct/kWh;-2.00;0
```

`kind` is `energy`, `grid`, `levy` or `subsidy`; `unit` is `ct/kWh`, `EUR/month` or `EUR/year`;
values are net, `vat` as a fraction; `valid_to` is the first day no longer covered (empty: open).
For go green's "future" products the energy price includes the future surcharge (the bill lists
it separately). A price list has the last word: its rows replace fetched or built-in values of
the same charge for their period, for example a basic fee that differed for some months.
`window` (optional, last column) limits a per-kWh row to months and hours, such as `04-09 10-16`. The prices are kept in `prices.csv` in the app folder; importing the same list
again changes nothing.

### Fixed price comparison

Once a supplier is set, the card **Fixed price comparison** shows what go green's fixed price
would have cost instead, on your actual consumption. Only the supplier's part is compared (energy
price and basic fee, both with VAT): grid charges, levies and subsidies are the same either way.
The fixed product matches your strom flex product ("strom future" for "strom flex future", the
"plus" fee for the plus products); with another supplier it is "strom".

- **Today:** go green's current fixed price and its guarantee, and what it would have cost over
  your last 12 complete months compared to what you paid, plus what 1 ct/kWh makes per year at
  your consumption.
- **Chart:** the energy price you paid per month (per kWh, weighted by your consumption) and the
  fixed price go green offered that month.
- **If you had switched in …:** a bar per switch month (a fixed contract from the 1st of that
  month, with the price go green showed then, compared until the end of the last complete month),
  as the difference per kWh, which makes months with different spans comparable. Green: your
  contract was cheaper; red: the fixed price would have been cheaper. Pointing at or tapping a bar
  shows its details in a panel below (switch month, fixed price, result, guarantee); the newest
  month is shown first. Below, a table of the 12 most recent switch months in € and per kWh, the rest
  behind **Show all**. When the guarantee ended before today, the fixed price go green offered at
  that time is assumed from then on, and a guarantee that was not stated counts as 12 months; an
  (i) next to the guarantee explains which applies.

go green publishes no history of its fixed prices. The app knows them from snapshots of go
green's [price page](https://www.gogreenenergy.at/strom.html) in the Internet Archive (monthly
since 11/2024; before that only the lowest fixed price, without fee and guarantee), reads the page
once a day and keeps each new offer in `fixed_offers.csv` in the app folder. An offer counts
from the day it was seen; a month gets the offer shown on its 15th. Bonuses for new customers
and other one-off conditions are not included.

## Live meter readings (optional)

Any entity in Home Assistant that has the meter's energy counter live (a total in kWh) can serve as
the live source: for example the meter's wM-Bus radio received with the wmbusmeters app and the
`amiplus_linznetz` driver of this repository, or a reader on the meter's customer interface.

Pick it on the app page (**Open Web UI**) under **Setup**, **Live meter**: the list shows the sensors that
count energy upwards (Wh, kWh or MWh, without daily or monthly utility meters) with their current
value, so the right counter is easy to spot. **Save** applies it right away, without a restart.
The choice is kept in the app's own folder (and so in its backups); the page is the one place
to pick it.

Choosing another counter later starts a new live archive, because its readings do not continue
the old ones; the hours before stay covered by the portal. The same happens when you choose no
live meter at all, and after a meter swap where the new meter's sensor took over the old entity
ID (the app notices the new unique ID in the entity registry). Hours the old counter had added
after the portal's last one are removed from the statistic, so it ends without a jump. With a live meter, the app

- reads the new counter readings every hour (only reads, nothing is changed in Home Assistant),
- cleans them: repeated values count from their first occurrence, phases in which the meter sends
  wrong values (a tenth of the counter, near-zero values, spikes) are dropped, and an hour gets a
  value only if good readings at most 60 minutes apart surround both of its ends (or the counter
  did not move in between, as during hours of PV export),
- makes them the **primary source** of the consumption statistic: the hours since the last portal
  day come from the live meter right away, and where it has no value (a gap, a misread phase) the
  portal fills in a day or two later,
- splits the counter across reception gaps by the meter's **power**: the meter sends no usable
  counter for about half an hour now and then, while its power readings keep coming. The app
  finds the power sensor of the same device by itself (for the wM-Bus meter
  `…_current_power_consumption`) and keeps minute means of it for 14 days. On real data that
  splits the hours around a gap to within 1 Wh of the portal (an even split was off by up to
  100 Wh). Without a power sensor such hours are split evenly and count as **estimates**: the
  portal value replaces them as soon as the portal has them, and until then the page shows them
  as "estimated hours", an info, not a deviation,
- compares the live meter with the portal for every day both have (up to 4 hours may be missing on
  either side, the rest is compared), and sends a notification when a day differs by more than 2 %
  (the live value is kept),
- sends a notification when the portal has had only substitute values for 3 days or more while the
  live meter kept counting: the live meter cannot be checked then, and the usual cause is a meter
  change, after which the live source may still be receiving the old meter,
- archives the readings in its own folder: the raw readings of the last 90 days and the cleaned
  hourly values for good. Home Assistant's recorder drops raw states after 10 days by default; the
  archive is independent of that.

## Switching the Energy dashboard

The statistic "<Site> grid consumption" ("<Site> Netzbezug") is meant for the Energy dashboard: the
whole history, the live meter readings, gaps filled by the portal. The app never changes the
dashboard itself; its page shows what the dashboard uses now and what to do:

1. **Settings > Backup**: create a backup.
2. **Settings > Energy**, section **Electricity grid**: open **Edit grid connection** (pencil) at
   the grid connection, or **Add grid connection** if there is none yet.
3. Under **Energy imported from grid**, choose "<Site> grid consumption" instead of the sensor used
   so far (for example the live counter) and save. Do not keep both: that counts the consumption
   twice.
4. Check a few days in the Energy dashboard against your bill or the portal.

This can be undone at any time: the old statistics of the sensor stay, switch back the same way.

## Status entities

If an MQTT broker is set up in Home Assistant (for example the Mosquitto app), the app creates
a device **LINZ NETZ Energy <site>** with these entities (no credentials needed, the app gets the
broker from Home Assistant):

| Entity | Content |
| --- | --- |
| Last portal fetch | when the portal was fetched successfully the last time |
| Portal data until | the end of the newest portal reading |
| Live data until | the end of the newest hour with a live value |
| Live deviation last day | the deviation on the last day both have complete, in % |
| Deviating hours last 7 days | live hours of the last 7 days that differ from the portal |
| Portal login problem | on while the portal rejects the login |
| Electricity price grid | what one more kWh costs now at the grid operator: its charges and the levies, in ct/kWh |
| Electricity price energy | the same at the supplier: the energy price of the current contract |
| Electricity price total | both together |

Without a broker the app works the same, only without these entities.

The app page lists all of them with their current entity IDs under **Setup**, **Sensors and
statistics**. When the price sensors are first created, a Home Assistant notification points there.

### Electricity prices

The three price sensors show the price per kWh of the current hour, with VAT, as it is on the bills:
the grid operator's per-kWh charges and levies on one, the supplier's energy price on the other.
Fixed fees (per month or year) do not depend on the consumption and are left out; they are in the
cost statistic. The grid price follows the summer low rate (April to September, 10:00 to 16:00), the
energy price follows a monthly price (goGreen Strom FLEX) or a contract change. The sensors change a
few minutes after the full hour, when the app runs. Before a supplier is set on the app page
they are unknown.

Their history goes back to the start of the first contract, not only to when the sensors were
created: the app writes the price of every past hour into the sensors' long-term statistics
(again completely when a price changes, for example after a price list import). Show them with a
**Statistics graph** card (statistic type "mean", period "hour" to "month") or a **History graph**
card, for example:

```yaml
type: statistics-graph
title: Electricity price
entities:
  - sensor.<site>_linznetz_price_grid
  - sensor.<site>_linznetz_price_energy
  - sensor.<site>_linznetz_price_total
stat_types: [mean]
period: day
days_to_show: 365
chart_type: line
```

## The app page

**Open Web UI** on the app page (or the sidebar entry, if you switch on "Show in sidebar") opens
the app's page inside Home Assistant. It has three tabs:

- **Overview**, what you look at often: a short list of what needs a look (a rejected portal login,
  gaps in the statistic, live meter deviations, missing prices, double counting in the Energy
  dashboard), each with a link to where it is fixed; the costs (supplier, price now, totals per
  year); the fixed price comparison; and the status in short.
- **Setup**: the setup checklist, then the cards for the live meter (see above), supplier and
  prices, the Energy dashboard, and **Sensors and statistics**: everything the app gives Home
  Assistant (the statistics with their use, every sensor with its current entity ID), plus a price
  chart card to copy into a dashboard.
- **Data & maintenance**: the status in full (runs, portal login and schedule, **Fetch now**), the
  data and their ranges, the statistic with its sources and gaps (hours no source covers, for
  example months the portal no longer has; older readings fill them, see below), the history
  import with the result of the last import, and at the bottom removing everything from Home
  Assistant (see "Uninstalling").

Messages (for example after an upload), an incomplete configuration and the password warning
show above the tabs. The page refreshes itself while something runs and stays on its tab.

**Getting started.** The checklist lists every setup step in order with its state: portal
access, first download, older history (optional), live meter (optional, recommended), supplier,
prices for earlier months (optional) and the Energy dashboard. Each open step links to its card.
While a required step is open, the page opens on **Setup** with the checklist as "Getting started"
and the tab shows how many are left. **Skip for now** opens the **Overview** instead, where a line
says how many steps are still open. Once everything required is done, the checklist stays under
**Setup** as a reference.

## Bringing older history

The portal keeps only about 36 months. If you have older data from the homebase tools, upload it on
the app page under **Data & maintenance**, **Import older readings** (the names start with your metering point number):

- `<meterId>_readings.csv`: older portal readings. They are merged row by row; readings the app
  already has win, so the file can overlap with the portal.
- `<meterId>_reconstructed_15min.csv`: the reconstructed history from `./homebase disaggregate`. It
  replaces an earlier one and becomes part of the consumption statistic.

The app imports the files right away, the page and a notification list what was imported.
Importing the same file again changes nothing. Files that cannot be imported (another metering
point, an unexpected header, another file) are listed with the reason.

Alternatively, copy the files into the `import` folder of the app configuration folder (for
example with the Samba app); they are picked up on the next full hour. Processed files move to
`import/done/`, rejected ones to `import/failed/`.

## Data

The CSV files (readings, the reconstructed history and the raw portal exports) live in the app
configuration folder `/addon_configs/<id>_linznetz_energy/`, reachable with the Samba or SSH
app, and are part of every Home Assistant backup that includes the app.

## Security

The app runs with Ingress (Home Assistant handles the login of its page, and the page only
answers Home Assistant) and its own AppArmor profile (`apparmor.txt`): it may use the network,
read Python and the system files it needs, and write only to its own folders; it starts no other
program. Access outside these rules is denied; the host logs it as `apparmor="DENIED"` with
`profile="…linznetz_energy"` (Terminal & SSH: `ha host logs --identifier audit | grep linznetz`).

Home Assistant's security rating of the app counts the profile once the app is installed.

## Uninstalling

Uninstalling an app does not touch what it created in Home Assistant itself: the statistic lives
in Home Assistant's database, and the device with the status entities is kept by the MQTT broker.
So, before uninstalling:

1. If the Energy dashboard uses "<Site> grid consumption", switch it back to another source first.
2. On the app page, at the bottom: **Remove everything from Home Assistant**. It deletes the
   statistics (consumption, costs and the price history), the device with its status entities and the app's notifications, and pauses the
   app so nothing is created again. (It refuses while the Energy dashboard still uses the
   statistic. Changed your mind? **Reactivate** brings everything back within an hour.)
3. Uninstall the app and tick the option to also delete its data: that removes its own files
   (the readings archive). Backups that include the app keep them.
