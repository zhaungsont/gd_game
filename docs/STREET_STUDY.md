# Taipei street study

Open [taipei_study.tscn](../scenes/district/taipei_study.tscn) in Godot 4.5.1 and press **F6**. F5 still opens Shopfronts. The district starts in first person with 18 walkers. Move or fire to start the encounter. Press **V** to pause it and explore the scenery. For art sessions, turn off **Start In Combat** on the scene root in the Inspector before running.

On a clean checkout let Godot finish importing the embedded model textures. If a generated image is missing on the first scan, reopen the project for a second import pass. The district test below also checks the meshes.

**Walk the boulevard.** Press **V** for a clean view. Start beside the 慢 marking in A, walk toward the scooter bays and turn right under the 騎樓. Look for 福氣早餐. The scene starts at sunset. Walk toward the burning sedan and continue through the gap at 防疫檢查站 to reach the elevated line. Compare how the signs, tiled columns and street read in the four lighting presets.

| Input | In the running study |
| --- | --- |
| Mouse, WASD, Shift, Ctrl, Space | Look, move, sprint, crouch, jump |
| 1, 2, 3 | Daylight panorama, sunset, night |
| 4 | Toggle the north-up overview. Movement pauses while overhead. |
| 5, 6 | Jump to the checkpoint or the market-side cordon |
| 7, 8 | Bus viewpoint, overcast sky |
| Left click, right hold | Fire, focus. Holding left repeats on longarms. |
| E | Pick up a nearby fuel container or put it down |
| Left click or right click while carrying | Throw or drop the container |
| Tab | Cycle available views. M4 → K74A → A5 → sidearm on this PC. |
| R | Reload in the encounter or return to Start on the art walk |
| Q | Reset the encounter and return to Start |
| V | Switch between encounter and art walk |
| Esc, left click | Release or recapture the mouse |

For a 1920 × 1080 preview, use **Project → Project Settings → Display → Window**. The viewport is 1920 × 1080 with both window overrides at 0. In the editor's **Game** panel, turn off embedding before launching with F6 if the game is being scaled to fit the panel. The project still renders the viewport internally at 1080p in its default 16:9 window.

## Encounter scope

The initial test covers the main boulevard. Navigation uses static collision proxies in a strip from X = −116 to 86 and Z = −15.9 to 15.9. The rest of the four blocks are available to walk. The encounter uses the existing trial perception, pursuit, damage and hit rules. The fixed group resets with Q. Persistence, new waves and block progression are outside this test.

The M4 uses its own animated first-person hands. K74A and A5 are comparison models on the same arm animation with approximate finger placement. Each view keeps its ammo when switching. The sidearm has its own hands. See [trial credits and local imports](TRIAL_ASSETS.md). During play compare the lighter run with the heavier, faster sprint. A walker hit produces a flash of red mist, a spray of droplets and a mark on a nearby surface. The street light flash is strongest at night. Static scenery collects small chipped marks. The oldest marks retire after 64 decals.

## Street physics playtest

Start with **8** for an overcast view. Look down at the green can on the left or the red cylinder on the right of 慢. Use **E** to pick one up from within 3.25 metres. Click to throw or press **E** again to drop. The oil drum next to the stools is a single rolling body. **Q** restores the props, walkers and ammunition. **V** suspends the encounter for an art walk.

The [loose props](../scenes/district/loose_props.tscn) and the existing kit supply the editable starting positions. [Street dynamics](../scenes/district/street_dynamics.gd) builds simple collision bodies from the art, including separate stools, sacks of rubbish, parcels, traffic fixtures and small masonry chips. Sleeping bodies wake on contact. Fixed scenery and flat paper litter stay in place. The traffic pack and stools use a dirt and wear shader that follows the moving object.

All three fuel props catch fire on a hit or exposure to flames. After three seconds of active simulation they burst. The shockwave pushes loose objects up to 6.5 m away, with distance, mass and intervening solid geometry affecting the response. Nearby fuel can catch fire in sequence. A blast can harm the player. Even on bare pavement, the blast leaves fire that spreads across nearby surfaces. Walk into the flames after the initial blast to test contact damage. Burning walkers and some loose props can carry fire to new spots. Paper parcels, packaging, bags, litter piles, tyres and plastic chairs can catch fire. Each patch burns for ten active seconds. Nearby walls block direct spread.

The street study and Shopfronts share [the surface fire simulation](../scenes/environment/surface_fire.gd). The street prototype pauses burn timers beyond 64 m from the player and in art mode. This distance is a tuning value specific to fire. **Q** restarts the encounter and clears all active fires caused by gameplay. The permanent wreck fires are part of the scenery.

A nearby death uses [an eleven-body ragdoll](../scenes/district/fall.gd) fitted to the current pose. The simulation releases its bodies after 0.36 seconds of low movement or five seconds total. Both skins keep their final poses. At most five falls simulate at once. Ordinary deaths beyond 32 m or over budget use the earlier animation. An explosion can retire the oldest fall early. These are tuning values for this prototype.

## Hand-place a prop in the whole street

1. Open the scene in the **3D** editor. Expand **HandPlaced → A_BreakfastLane → ExamplePlanter**. Select the planter and press **F** to frame it. The ground is close to Y = 0.05 m here.
2. Press **Ctrl+D**, then **W** to move the copy along X or Z. Use **E** for rotation. Keep one continuous walking line between columns and counters. **Ctrl+S** saves the scene. Press **F6** to walk past it.
3. For a different object, select a block group under **HandPlaced**, use **Instantiate Child Scene** and choose a file from [kit](../scenes/district/kit/). Position the new root in the Inspector. For a traffic cone, try [cone.tscn](../scenes/district/kit/outbreak/cone.tscn). Move the whole instance so its collision travels with it.
4. To change the original dressing, open the corresponding block scene via its scene icon in the tree. The same coordinates work there. Edit the kit file only for a change you want everywhere. The visual study stores placements as ordinary Godot nodes. Moving Start sets the next spawn and facing direction.

Use the local scene tree to make edits. Changes in the Remote tree during play are temporary. Keep project artwork under `assets/` and the downloaded originals in the ignored `gd_game_assets/` folder. For a new imported model, wrap its GLB in a small scene with a ground-level pivot and a collision proxy. See [Godot's import and inheritance guide](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html).

The **Outbreak** instance holds the [checkpoint and viaduct](../scenes/district/quarantine.tscn). Open that scene to move an existing barrier or reposition a wreck. The effects are separate nodes. When moving a burning car, move its flame, smoke and glow with it. For a clean comparison toggle the eye beside Outbreak. The dry pavement and lighting presets are shared across the map.

See the [asset library, pack licenses and MVP art priorities](ASSET_LIBRARY.md).

Use [aftermath.tscn](../scenes/district/aftermath.tscn) for the new bus corridor. The [city kit](../scenes/district/kit/city/) supplies the replacement streetlights, shutters and scooters. The previous lamp and OLA scooter files remain available as references. All new sources are listed in [West approach and surface credits](ASSET_LIBRARY.md#west-approach-and-surface-credits).

## What is built

The four [block scenes](../scenes/district/) share the coordinate system from [spec §8](spec.md). The center of the intersection is the origin, east is +X and north is −Z. [The street scene](../scenes/district/streets.tscn) owns the common roadbed, crossings, lamps, markings and walkways.

| Block | X range in m | Z range in m | Current pass |
| --- | --- | --- | --- |
| A · Breakfast Lane | −160 to 0 | 0 to 160 | Closest street dressing, covered shops, scooter bays and a parked car |
| B · Shopping Street | 0 to 220 | 0 to 160 | Walk-ups, arcades and a retail shell |
| C · Market | −160 to 0 | −220 to 0 | Opposite frontage and a second walkable arcade |
| D · Station | 0 to 220 | −220 to 0 | Rough building volumes for the plaza edge |

The four supplied concept images informed the amber sky, smoke, abandoned vehicles, road closure, traffic debris and elevated structure. Static wrecks define the main traffic lanes. Burning cars can ignite a nearby fuel prop. The checkpoint is concentrated along the west approach.

This is a 380 m × 380 m layout study. Most of the area away from the boulevard is empty. The names indicate the intended districts. The market, MRT, interiors, alleys, scripted events, automatic time cycle and weather simulation are future work. Buildings have solid proxy collisions and repeated art. The supplied car has approximately 1.11 million source triangles. Use a lighter version before filling a parking lane.

## Art direction for the next pass

- Compare one photo at walking height on a sunny day, one under a covered walkway, and one at night or in rain. Give each a short note about which detail matters. A loose overhead sketch with paths and doors will guide placement better than a polished painting alone.
- Build one convincing storefront at a time. Vary shutter paint, AC drains, 鐵窗, worn signs, parking marks, drains, meter boxes, pots, water stains and faded notices. Check the silhouettes against the street before adding more clutter.
- Start with 1K repeatable base color, OpenGL normal and roughness maps. Try 2K only where the close-up looks soft. Save custom illustration for local signs, menus and decals. [Material files](../assets/materials/) use world scale in metres.
- Keep the four light presets for comparison before blending a time cycle. Next compare the sound of rain on the road and under cover. Test one frame with the HUD off before deciding whether more screen effects help.

Run [the scene checks](../tests/district_test.gd) from the project root with the local Godot executable.

```powershell
godot --headless --fixed-fps 60 --script tests/district_test.gd --quit-after 1300 -- --qa
godot --headless --fixed-fps 60 --script tests/district_combat_test.gd --quit-after 1300 -- --qa
godot --headless --fixed-fps 60 --script tests/street_fx_test.gd --quit-after 3000 -- --qa
godot --headless --fixed-fps 60 --script tests/district_fire_test.gd --quit-after 3000 -- --qa
```

## Credits and sources

For the additional street kit, keep the [checkpoint credits](ASSET_LIBRARY.md#checkpoint-and-street-kit-credits) with this list. The following table covers the base map. Model authors and license links come from the supplied GLBs. All five use [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/). Keep this credit and the changes notice with any shared build.

| Source | Author | Use and changes |
| --- | --- | --- |
| [Asia Building](https://sketchfab.com/3d-models/asia-building-a3f45195b01f48ff9f687d3ceac52b82) | [Solarliu](https://sketchfab.com/jacky15621419) | Scaled and positioned apartment shell with separate collision. |
| [Taiwan style Signboard (lowpoly)](https://sketchfab.com/3d-models/taiwan-style-signboard-lowpoly-7eeac0582f7746ffafcdf1091f882a5d) | [Solarliu](https://sketchfab.com/jacky15621419) | Selected individual meshes, centered and rescaled. Reused the supplied sign texture and replaced the lighting and metal materials. |
| [Mall building_fbx](https://sketchfab.com/3d-models/mall-building-fbx-c98d27d38bc1446c84b94d3a2bf189f9) | [birdf5994](https://sketchfab.com/birdf5994) | Scaled retail shells and added approximate collision. Both are stand-ins. |
| [2022 Suzuki Ertiga](https://sketchfab.com/3d-models/2022-suzuki-ertiga-4f14afac3ac44ec4a2fb153e18452f8b) | [BHP3D](https://sketchfab.com/BHP3D) | Offset pivot, added simple vehicle collision, placed once. |
| [OLA Electric Scooter (Black Color)](https://sketchfab.com/3d-models/ola-electric-scooter-black-color-7b0cac285c654c248cecec50f97d459a) | [neshallads](https://sketchfab.com/neshallads) | Shared scene with simple collision. Temporary street dressing. |

Scanned materials and daylight panorama from [Poly Haven, CC0](https://polyhaven.com/license). The study uses [Concrete Wall 007](https://polyhaven.com/a/concrete_wall_007), [Square Tiles](https://polyhaven.com/a/square_tiles), [Square Tiled Wall](https://polyhaven.com/a/square_tiled_wall) and [Kloofendal 48d Partly Cloudy (Pure Sky)](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky). Material scale, color and lighting are adjusted in Godot. Made with [Godot Engine](https://godotengine.org/license/).
