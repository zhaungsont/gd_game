# POC 02 · Taipei street trial

**Playtest question** — With the HUD off, what tells you where you are? Which details still feel generic? This is an invented stretch of street using a familiar road name. The layout does not reproduce a specific intersection.

Press **F3** from the [movement lab](POC_01.md) to switch scenes. You can also run [street.tscn](../scenes/street/street.tscn) directly with F6. Walk forward and turn left into 福氣早餐. Explore behind its counter, return to the 騎樓 and continue to the next shop, 好鄰居. Cross at the marked crossing and walk the opposite side. Test again at night in the rain.

| Control | Effect |
| --- | --- |
| 1, 2, 3, 4, 5 | Sun, overcast, sunset, night, heavy nighttime rain |
| 6, 7 | Stationary street and overhead cameras. Movement pauses. |
| 8 | Return to the player at the same position |
| R | Return to the start, preserving weather |
| F1, F2, F3 | Toggle HUD, cycle frame cap, switch scenes |
| Tab or Esc | Pause, tune the controller, switch experiments or quit |

Changes to controller tuning carry across scenes. Each scene switch starts a fresh trial. The two cameras allow you to compare identical compositions. These weather switches have no gameplay effect.

## Content and asset trial

- **Scope** — 72 m of road with six 12 m frontages on each side. The [frontage kit](../scenes/street/frontage.gd) builds both enterable shops and closed alternatives. Upper floors, utility lines and the distant skyline are scenery. The playable area ends at the two outer crossings.
- **Details** — Traditional Chinese shop signs, painted 慢 markings, address plates, tiled arcades, red curbs, balconies, barred windows, external air conditioners, rooftop additions, laundry, streetlamps, overhead cables and scooter bays.
- **Import** — [Original scooter source](../tools/build_scooter.gd) → [glTF binary](../assets/vehicles/scooters/prototype/scooter.glb) → Godot scene importer → 26 parked instances with shared meshes and five paint options. About 1.8 m long and 1.33 m high. Each instance uses an oriented 1.68 × 0.98 × 0.53 m collision proxy. The generator is optional. Rebuilding overwrites the GLB.
- **Cost and rights** — $0 spent. All geometry, signs, shaders and sounds were created for this project. Godot resolves system fonts locally, primarily Microsoft JhengHei or Noto Sans TC. No fonts, third-party art or plugins are redistributed. A system font with Traditional Chinese coverage is needed.
- **Preparation** — The first street pass took approximately eight minutes of this development session, including the scooter source, kit, scene and initial capture iterations. This only measures prototype preparation. It cannot predict final environment production time.

## Test record

Working tree based on `041da1d`. Godot 4.5.1 stable, Windows, Forward+, RTX 5070 Ti Laptop GPU, 1920 × 1080 viewport, 2× MSAA, SSAO, glow, shadows and no active crowds. Windows desktop editor executable running the project. Rain adds screen-space reflections. The two reference cameras were rendered at all five settings.

| Check | Observation |
| --- | --- |
| [Street replay](../tests/street_test.gd) | 26 checks passed. Both covered paths were traversable for over 68 m. Both shops could be entered and exited. The parked scooter stopped the player. F3 worked in both directions. |
| Texture memory reported by the renderer | 257.1 MiB in the four dry presets, 323.0 MiB during heavy rain in this capture run. This includes render targets. It is neither total GPU memory nor a frame-rate benchmark. |
| Camera placement | The first elevated camera intersected a balcony. Moving it over the street gave a clear view of the two rows. |
| Reuse | A second interior and both rows use the same shop bay. Signs, tile color, floors, stocked shelves, tables, balconies and frontage treatments vary by bay. |

To repeat, run from the repo root after importing the project. The capture command requires a graphics device. It saves ten PNGs under `user://street_views/` and prints the resolved folder. It replaces previous captures with matching names.

```powershell
godot --headless --fixed-fps 60 --script tests/street_test.gd -- --qa
godot --script tests/street_views.gd -- --qa
```

**Decision** — Keep the scale, arcades, modular layout and camera comparisons available for playtesting. The tiled façades, shop lettering and parked scooters give the strongest local cues. Repeated window grids, sparse counters, simple scooter silhouettes, clean materials and the skyline still look like a prototype. Prioritize surface wear, irregular storefront proportions, richer interiors, foliage and street clutter before evaluating realism. Check whether a player can find both entrances and recognize the setting without coaching. The engine comparison belongs to the later combined benchmark.

[Return to the roadmap](POC_ROADMAP.md)
