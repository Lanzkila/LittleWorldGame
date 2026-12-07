# Third-party asset sources and licence register

This document separates assets used by the published legacy island prototype from candidate sources for the Sandakan simulator. A candidate is not considered integrated until its exact downloaded item, version, licence and SHA-256 are recorded.

## Existing legacy prototype assets

### Quaternius — Stylized Nature MegaKit
- Pack: https://quaternius.com/packs/stylizednaturemegakit
- Licence recorded by the legacy project: CC0 1.0 Universal
- Legacy fetcher: scripts/assets/fetch_quaternius_nature.sh
- Cache: assets/external/quaternius/stylized_nature/ (Git-ignored)

### Gobkit — Rigged residents and animals
- Library: https://gobkit.com/freebies
- Manifest: https://gobkit.com/api/free
- Licence recorded by the legacy project: CC0 1.0 Universal
- Legacy fetcher: scripts/assets/fetch_gobkit_assets.sh
- Cache: assets/external/gobkit/ (Git-ignored)

These remain for the historical island prototype until replacement systems pass validation. They are not automatically considered suitable for the new city game.

## Candidate sources for the Sandakan simulator

| Source / pack | Planned role | Licence noted at source | Status |
|---|---|---|---|
| Kenney City Kit Commercial | Commercial blocks, skyline silhouettes and street props | CC0 | Candidate; not imported |
| Kenney City Kit Suburban | Houses, fences and driveways | CC0 | Candidate; not imported |
| Kenney City Kit Industrial | Warehouses and industrial silhouettes | CC0 | Candidate; not imported |
| Kenney Car Kit | Generic cars, trucks and vans; includes glTF formats | CC0 1.0 | Candidate; not imported |
| Quaternius Cars Pack | Additional generic vehicles | CC0 shown on official pack page | Candidate; exact archive pending |
| Quaternius Buildings Pack | Additional modular buildings | CC0 shown on official pack page | Candidate; exact archive pending |
| Quaternius Universal Animation Library | Humanoid locomotion/action clips | Verify exact pack licence before use | Candidate; not imported |
| Poly Haven | PBR surfaces, HDRIs and selected models | CC0 | Candidate; not imported |
| ambientCG | PBR roads, concrete, metal, roofs and glass | CC0 | Candidate; not imported |

Official source pages:
- https://kenney.nl/assets/city-kit-commercial
- https://kenney.nl/assets/city-kit-suburban
- https://kenney.nl/assets/city-kit-industrial
- https://kenney-assets.itch.io/car-kit
- https://quaternius.com/packs/cars.html
- https://quaternius.com/packs/buildings.html
- https://quaternius.com/license.html
- https://polyhaven.com/license
- https://docs.ambientcg.com/license/

## Map data source

The city layout is prepared from OpenStreetMap vector geodata, licensed under ODbL 1.0. The game must show the attribution **© OpenStreetMap contributors** and link to https://www.openstreetmap.org/copyright. Review share-alike obligations for the exact OSM-derived database distributed with the game.

Use approved geodata extracts or the Overpass API for road/building source data. Do not bulk-download public OSM raster or vector tile servers to create an offline tile cache. The game generates its own road/building geometry from the prepared source data.

## Required record before integrating any asset

For every imported asset, record:
- Exact asset name, creator and source page.
- Direct download URL and release/pack version.
- Licence name and a copy of the included licence text where supplied.
- Download date and SHA-256 of the downloaded file.
- Target role, GLB import settings and modifications.
- Required attribution and redistribution restrictions.

A “free download” label alone is not proof of reuse rights. Do not bundle an asset if the exact licence cannot be checked. Do not repackage or resell raw third-party assets as a standalone asset pack.
