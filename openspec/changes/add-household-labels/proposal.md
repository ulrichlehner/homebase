## Why

Household appliances have long manuals that nobody opens. Short pictogram labels stuck where an appliance is used answer the everyday questions. They need a home, one design and a way to print them without label software.

## What Changes

- A new folder `labels/` holds one folder per appliance: the source that draws the labels and the finished PNGs. The first two are a dishwasher and a cooker hood.
- `labels/drucken/` turns the PNGs into jobs for a Brother PT-P750W and prints them. On a Mac: double-click, pick a label, done.
- All labels share one design: Syne for headings, Schibsted Grotesk for text, black on white, own line pictograms.
- Local values, such as the place name on the water hardness label, come from a gitignored `.env`. The repository only holds generic labels.
- Manufacturer manuals are not added. Each label folder names the manual it is based on.

## Capabilities

### New Capabilities

- `household-labels`: how labels are drawn, checked and printed.

### Modified Capabilities

None.

## Impact

- `labels/` (new), a row in `README.md` and in the `AGENTS.md` tables.
- `labels/` is outside the Home Assistant app, so it does not trigger an app release.
- Fonts are bundled under the SIL Open Font License, with the licence text.
