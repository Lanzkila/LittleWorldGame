# Third-party asset and map credits

## OpenStreetMap and Geofabrik — Sandakan map data

The Sandakan starter map is derived from OpenStreetMap vector data downloaded through the Geofabrik Malaysia/Singapore/Brunei extract.

- Geofabrik source page: https://download.geofabrik.de/asia/malaysia-singapore-brunei/
- Geofabrik download information: https://www.geofabrik.de/data/download.html
- OpenStreetMap copyright and licence: https://www.openstreetmap.org/copyright
- Licence: Open Database License 1.0 (ODbL 1.0)
- Required attribution: © OpenStreetMap contributors
- Build script: scripts/assets/fetch_sandakan_osm.sh
- Converter: tools/sandakan_map/osm_to_city_json.py
- Generated file: data/world/sandakan_city.json (build output; not committed)

The OSM attribution/licence notice is stored in licenses/OSM_ODbL_1.0.md. The game packages a map-data snapshot during the build. It does not stream public raster tiles or live traffic at runtime. OSM road geometry is source data; building heights may be estimated where OSM height/level tags are absent. The first converter pass does not yet include every OSM relation, elevation or land-use polygon.

## Quaternius — Downtown City MegaKit (selected; not yet integrated)

- Pack: https://quaternius.com/packs/downtowncitymegakit.html
- Alternate download page: https://quaternius.itch.io/downtown-city-megakit
- Listed licence on the pack page: CC0 1.0 Universal.
- Formats listed: glTF, FBX, OBJ and Blender source.
- Intended use: modular building facades, roof pieces, urban street elements and authored landmark structures.
- Integration status: selected source; specific free Standard files still need to be downloaded, inspected, optimized and imported.

The free Standard download is a subset of the complete pack. Do not assume paid Source-tier project files are part of the free download.

## Kenney — Car Kit (selected; not yet integrated)

- Pack: https://kenney-assets.itch.io/car-kit
- Licence: CC0 1.0 Universal.
- Formats listed: OBJ, FBX and glTF.
- Intended use: unbranded cars, vans and trucks for city traffic and the first drivable-vehicle prototype.
- Integration status: selected source; model files still need to be downloaded, scaled, collision-checked and imported.

## Poly Haven — PBR materials and selected props (selected; not yet integrated)

- Library: https://polyhaven.com/
- Licence: CC0 1.0 Universal for assets published by Poly Haven.
- Licence statement: https://polyhaven.com/license
- Intended use: asphalt, concrete, road markings support textures, plaster, roofing and selected environment props.
- Integration status: selected source; individual materials/models will be chosen and downsized for mobile before import.

## Archived island prototype assets

These assets remain documented because the previous island scene and its scripts are preserved as legacy project source. They are no longer required by the active Sandakan city startup scene.

### Quaternius — Stylized Nature MegaKit

- Original pack: https://quaternius.com/packs/stylizednaturemegakit
- Licence: CC0 1.0 Universal.
- Legacy download script: scripts/assets/fetch_quaternius_nature.sh
- Legacy local cache: assets/external/quaternius/stylized_nature/

### Gobkit — Rigged residents and animals

The earlier island prototype used selected Gobkit GLB models for the characters and wildlife.

- Model library: https://gobkit.com/freebies
- Manifest: https://gobkit.com/api/free
- Licence recorded by the original asset manifest: CC0 1.0 Universal.
- Legacy download script: scripts/assets/fetch_gobkit_assets.sh
- Legacy local cache: assets/external/gobkit/

The archived assets are not fetched by the active city build lane. They can be re-prepared when the legacy island scene is intentionally tested.

## Licence and integration rules

- Re-check the exact pack page and included licence file before importing each asset.
- Track source URLs, licence IDs, author/creator and modified-file notes.
- Do not redistribute downloaded asset packs as standalone products.
- Keep downloaded assets separate from original Little World code and authored files.
- Do not copy GTA/Rockstar maps, models, textures, sounds, scripts or game files.
