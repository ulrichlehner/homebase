# Homebase

Home energy monitoring for a LINZ NETZ smart meter: quarter-hour readings as CSV files, weekly charts, and a Home Assistant app.

> [!NOTE]
> Not affiliated with LINZ NETZ GmbH. The tools and the app use the public LINZ NETZ customer portal with your own login, as you would in the browser.

## Start

You need Docker (Docker Desktop on the Mac). Clone the repo and create `./.env`:

```bash
USERNAME=<LINZ NETZ portal login>
PASSWORD=<LINZ NETZ portal password>
METER_ID=<metering point number (Zählpunktnummer, 33 characters), used as file name prefix>
TZ=Europe/Vienna
DATA_DIR="/Users/<you>/Library/Mobile Documents/com~apple~CloudDocs/<folder>"  # optional, default ./data/databot
# optional, only for `./homebase ha-spike` (Home Assistant statistics import test)
HA_URL=http://homeassistant.local:8123
HA_TOKEN=<long-lived access token from your HA profile, Security tab>
HA_LIVE_ENTITY=sensor.<place>_grid_total_energy_consumption
```

Then fetch the readings:

```bash
./homebase csv
```

The first run downloads the full history the portal offers (about three years). Later runs take a few seconds.

> [!IMPORTANT]
> The portal keeps only about 36 months. Older readings exist only in `<meterId>_readings.csv`. Never delete it, and keep `DATA_DIR` in a folder with a backup.

## Use

| Command | What it does |
| :-- | :-- |
| **`./homebase csv`** | Fetch new readings from the portal into the CSV files. |
| **`./homebase render`** | Draw the current chart. `--archive` adds finished weeks, `--all` redraws every week. |
| **`./homebase check`** | Report incomplete days in the readings CSV. |
| **`./homebase reconstruct`** | Rebuild lost 6-hour values from old chart PNGs. |
| **`./homebase disaggregate`** | Split the 6-hour values into quarter hours. |
| **`./homebase fuse`** | Build one hourly series from live meter, portal and reconstruction. |
| **`./homebase test`** | Run the unit tests. |

Everything runs in Docker through `./homebase`. The wrapper rebuilds its image when `lib/` or `databot/` change.

The Home Assistant app in `linznetz_energy/` fetches the readings regularly. See its [docs](linznetz_energy/DOCS.md).

## More

- [How it works](docs/how-it-works.md): the portal access and the files in the data folder.
- [Commands](docs/commands.md): every command in detail.
- [Develop](docs/develop.md): repository layout, tests, dev container, HA test instance.
- [Releases](docs/releases.md): versions of the app, icon and logo.
- [Energy fusion plan](docs/energy-fusion-plan.md): the design of the Energy tab import.
- [Smart meter radio](smartmeter/README.md): the wM-Bus driver for live readings.
- License: [MIT](LICENSE).
