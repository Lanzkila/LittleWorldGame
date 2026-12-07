# Little World Roadmap — Part 2

**Status: Planned / blocked.** Part 2 expands the Sandakan simulator into additional districts. Do not start district expansion until the Part 1 first-district release gate in ROADMAP.md has passed CI and physical Android testing.

## Part 2.1 — Unlockable Sandakan districts

- [ ] Add separate district metadata with boundaries, display names, unlock conditions and content readiness.
- [ ] Keep future district geometry hidden or inaccessible until its unlock requirement is met.
- [ ] Add Bandar Sandakan as the initial playable core.
- [ ] Prepare Harbour Square and waterfront as the next unlockable district.
- [ ] Prepare Sim-Sim and its coastal settlement roads as a later district.
- [ ] Add nearby residential districts and further Sandakan destinations one by one.
- [ ] Show each locked district on the map with a clear unlock status; do not allow the player to enter incomplete zones.

## Part 2.2 — City services and interiors

- [ ] Add selected stores, restaurants, service centres and public locations as usable interiors.
- [ ] Build simple interior scenes that stream independently from the outdoor city.
- [ ] Add safe spawn/exit points so the player cannot become trapped inside a building.
- [ ] Add shopkeepers and service NPCs only where the locations are ready.

## Part 2.3 — Jobs, vehicles and economy

- [ ] Add more delivery routes, taxi pickups, errands and service jobs.
- [ ] Add vehicle ownership, garage storage and vehicle condition.
- [ ] Add vehicle types with distinct handling and performance limits.
- [ ] Add optional cosmetic vehicle customization with earned in-game currency.
- [ ] Keep rewards deterministic and local; do not add loot boxes, paid random rewards or real-money currency.

## Part 2.4 — Pedestrians and traffic

- [ ] Add NPC schedules with inexpensive distance-based activation.
- [ ] Add crosswalk behaviour and basic traffic-light phases.
- [ ] Add road junction priority and fallback recovery when an agent loses its path.
- [ ] Cap active pedestrians and vehicles to the tested Android budget.
- [ ] Pool or reuse traffic agents to prevent uncontrolled node creation.

## Part 2.5 — World atmosphere

- [ ] Add a local day/night cycle with adjustable performance quality.
- [ ] Add tropical weather such as rain and cloud cover using mobile-friendly particle and shader budgets.
- [ ] Add city ambience, waterfront sound and location-specific environmental audio.
- [ ] Add a minimap/navigation screen and named points of interest.

## Part 2.6 — Further world expansion

- [ ] Complete the selected Sandakan districts and test transitions between them.
- [ ] Prepare additional Sabah destinations as separate world expansions only after the Sandakan save/world format is stable.
- [ ] Keep district data versioned so future map updates do not break existing saves.

## Rules

- Sandakan is built and tested before new towns are added.
- OSM remains a dated offline snapshot with correct ODbL attribution; no public tile-server scraping or live traffic assumptions.
- Re-check licences per asset pack; "free" does not automatically mean unrestricted.
- No GTA/Rockstar game assets or proprietary game data may be copied.
- No feature is marked complete solely because it has code; it must pass scene, Android and device testing.
