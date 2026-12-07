# Little World Roadmap — Part 2: Region Expansion

**Status: [TODO] / blocked.** Part 2 begins only after the first Sandakan city-centre region passes the Part 1 acceptance gate in [ROADMAP.md](ROADMAP.md).

## Region model

Each area is a separately identified world region with its own map-data snapshot, chunk manifest, spawn points, unlock requirement and validation record. The player sees locked areas on the map but cannot enter unloaded or unavailable geometry.

## Expansion order — provisional

1. **Downtown Sandakan** — first playable region; central streets, commercial blocks and selected waterfront connections.
2. **Harbour and waterfront extension** — harbour-side streets, public spaces and the sea-facing promenade.
3. **Sim Sim / water village approach** — coastal approach and accessible public areas, subject to reliable geodata and a reviewed playable boundary.
4. **Residential extension** — selected residential streets and services connected to the existing city road graph.
5. **Airport / outer road corridor** — only after the central region's streaming, long-distance driving and terrain pipeline are stable.
6. **Sepilok / nature and tourism area** — a separate region with its own environment assets and gameplay loop, not a seamless full-district promise in the first build.
7. **Further Sandakan areas** — selected one at a time after map, art, performance and gameplay review.

This is a development order, not a promise that the complete administrative district will be reproduced. Every region needs a scoped boundary and verified data coverage before work starts.

## Unlock and continuity system

- Regions unlock through clear mission or exploration milestones; no paid unlocks.
- Locked regions appear as map silhouettes/markers, not as invisible collision walls across a continuous unbuilt world.
- On unlock, the game loads the region's signed/versioned local manifest and its required content.
- A region remains available offline after it is included in the installed game.
- Player position is saved using region ID plus local transform; entering a region without valid data redirects to its safe spawn.
- Cross-region roads require matching edge/portal metadata so players do not fall through gaps when crossing a boundary.

## Content progression

Later regions may add more civilian jobs, new vehicles, services, interiors, waterfront activities, tourist sites and local NPCs. These are optional systems and must not block exploration or force daily activity.

## Expansion quality gate

Do not mark a region [DONE] until:
- its map data and licence are recorded;
- road, terrain, buildings and collision align;
- entry/exit links to neighbouring regions are safe;
- chunk streaming does not leak nodes or memory;
- target hardware performance is measured;
- its activity/save state is tested offline.
