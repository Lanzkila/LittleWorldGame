# Little World Roadmap — Part 2

**Status: Planned / blocked.** Part 2 expands the Sandakan simulator into additional districts. Do not start district expansion until the Part 1 first-district release gate in ROADMAP.md has passed CI and physical Android testing.

## Part 2.1 — Unlockable Sandakan districts

- [TODO] Add separate district metadata with boundaries, display names, unlock conditions and content readiness.
- [TODO] Keep future district geometry hidden or inaccessible until its unlock requirement is met.
- [TODO] Add Bandar Sandakan as the initial playable core.
- [TODO] Prepare Harbour Square and waterfront as the next unlockable district.
- [TODO] Prepare Sim-Sim and its coastal settlement roads as a later district.
- [TODO] Add nearby residential districts and further Sandakan destinations one by one.
- [TODO] Show each locked district on the map with a clear unlock status; do not allow the player to enter incomplete zones.

## Part 2.2 — City services and interiors

- [TODO] Add selected stores, restaurants, service centres and public locations as usable interiors.
- [TODO] Build simple interior scenes that stream independently from the outdoor city.
- [TODO] Add safe spawn/exit points so the player cannot become trapped inside a building.
- [TODO] Add shopkeepers and service NPCs only where the locations are ready.

## Part 2.3 — Jobs, vehicles and economy

- [TODO] Add more delivery routes, taxi pickups, errands and service jobs.
- [TODO] Add vehicle ownership, garage storage and vehicle condition.
- [TODO] Add vehicle types with distinct handling and performance limits.
- [TODO] Add optional cosmetic vehicle customization with earned in-game currency.
- [TODO] Keep rewards deterministic and local; do not add loot boxes, paid random rewards or real-money currency.

## Part 2.4 — Pedestrians and traffic

- [TODO] Add NPC schedules with inexpensive distance-based activation.
- [TODO] Add crosswalk behaviour and basic traffic-light phases.
- [TODO] Add road junction priority and fallback recovery when an agent loses its path.
- [TODO] Cap active pedestrians and vehicles to the tested Android budget.
- [TODO] Pool or reuse traffic agents to prevent uncontrolled node creation.

## Part 2.5 — World atmosphere

- [TODO] Add a local day/night cycle with adjustable performance quality.
- [TODO] Add tropical weather such as rain and cloud cover using mobile-friendly particle and shader budgets.
- [TODO] Add city ambience, waterfront sound and location-specific environmental audio.
- [TODO] Add a minimap/navigation screen and named points of interest.

## Part 2.6 — Further world expansion

- [TODO] Complete the selected Sandakan districts and test transitions between them.
- [TODO] Prepare additional Sabah destinations as separate world expansions only after the Sandakan save/world format is stable.
- [TODO] Keep district data versioned so future map updates do not break existing saves.

## Rules

- Sandakan is built and tested before new towns are added.
- OSM remains a dated offline snapshot with correct ODbL attribution; no public tile-server scraping or live traffic assumptions.
- Re-check licences per asset pack; "free" does not automatically mean unrestricted.
- No GTA/Rockstar game assets or proprietary game data may be copied.
- No feature is marked complete solely because it has code; it must pass scene, Android and device testing.
