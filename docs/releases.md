# Releases

## Versions

The Home Assistant app in `linznetz_energy/` is versioned with [release-please](https://github.com/googleapis/release-please). It reads [Conventional Commits](https://www.conventionalcommits.org/):

| Commit | Release |
| :-- | :-- |
| **`fix:`** | patch |
| **`feat:`** | minor |
| **`feat!:`** or a `BREAKING CHANGE:` footer | major |
| **`docs:`, `chore:`, `test:`, `refactor:`** | none |

1. On every push to `main`, release-please opens or updates a release PR.
2. The release PR sets the next version in `linznetz_energy/config.yaml` and adds the entries to `linznetz_energy/CHANGELOG.md`.
3. Merging it creates the tag and the GitHub release.
4. The image workflow builds the images of that version. HA offers the update a few minutes later.

Version images are never overwritten. The only exception is a manual run of `addon-image.yml` with `force`. Use it, for example, to replace an image built from a branch by mistake.

## App icon and logo

`linznetz_energy/icon.png` and `logo.png` are rendered from the SVG sources in `linznetz_energy/assets/`. `logo.svg` embeds `icon.svg` and adds the name.

1. Change the SVG.
2. Run `./homebase assets`.
3. Commit the PNGs too.

`./homebase assets --check` and the workflow `addon-assets.yml` fail when a PNG no longer matches its SVG.
