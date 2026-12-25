## Context

The PT-P750W prints 180 dpi: 128 dots across 24 mm tape and 70 dots across 12 mm tape. It accepts raster jobs over USB and on TCP port 9100.

## Decisions

- **Finished jobs are committed.** The Mac only sends a file, so printing needs no Python, Docker or driver settings.
- **Own pictograms instead of SF Symbols.** They match the symbols printed on the appliance and keep the repository free of licence questions.
- **The job names its tape width.** The printer is asked to refuse a job when the wrong tape is loaded.

## Risks

- The raster job follows the published command reference, but needs one print on the real device before the change counts as done.
