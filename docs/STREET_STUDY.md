# Taipei street study

Open [taipei_study.tscn](../scenes/district/taipei_study.tscn) in Godot 4.5.1 and press **F6**. F5 still opens Shopfronts. This is a separate visual study with free walking, no encounters and no changes to the gameplay rules.

On a clean checkout let Godot finish importing the embedded model textures. If a generated image is missing on the first scan, reopen the project for a second import pass. The district test below also checks the meshes.

**Walk the boulevard.** Start beside the 慢 marking in A, walk toward the scooter bays and turn right under the 騎樓. Look for 福氣早餐. The scene starts at sunset. Walk toward the burning sedan and continue through the gap at 防疫檢查站 to reach the elevated line. Compare how the signs, tiled columns and street read in the four lighting presets.

| Input | In the running study |
| --- | --- |
| Mouse, WASD, Shift, Ctrl, Space | Look, move, sprint, crouch, jump |
| 1, 2, 3 | Daylight panorama, sunset, night |
| 4 | Toggle the north-up overview. Movement pauses while overhead. |
| 5, 6 | Jump to the checkpoint or the market-side cordon |
| 7, 8 | Bus viewpoint, overcast sky |
| R | Return to the Start marker |
| Esc, left click | Release or recapture the mouse |

For a 1920 × 1080 preview, use **Project → Project Settings → Display → Window**. The viewport is 1920 × 1080 with both window overrides at 0. In the editor's **Game** panel, turn off embedding before launching with F6 if the game is being scaled to fit the panel. The project still renders the viewport internally at 1080p in its default 16:9 window.

## Hand-place a prop in the whole street

1. Open the scene in the **3D** editor. Expand **HandPlaced → A_BreakfastLane → ExamplePlanter**. Select the planter and press **F** to frame it. The ground is close to Y = 0.05 m here.
2. Press **Ctrl+D**, then **W** to move the copy along X or Z. Use **E** for rotation. Keep one continuous walking line between columns and counters. **Ctrl+S** saves the scene. Press **F6** to walk past it.
3. For a different object, select a block group under **HandPlaced**, use **Instantiate Child Scene** and choose a file from [kit](../scenes/district/kit/). Position the new root in the Inspector. For a traffic cone, try [cone.tscn](../scenes/district/kit/outbreak/cone.tscn). Move the whole instance so its collision travels with it.
4. To change the original dressing, open the corresponding block scene via its scene icon in the tree. The same coordinates work there. Edit the kit file only for a change you want everywhere. The visual study stores placements as ordinary Godot nodes. Moving Start sets the next spawn and facing direction.

Use the local scene tree to make edits. Changes in the Remote tree during play are temporary. Keep project artwork under `assets/` and the downloaded originals in the ignored `gd_game_assets/` folder. For a new imported model, wrap its GLB in a small scene with a ground-level pivot and a collision proxy. See [Godot's import and inheritance guide](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html).

The **Outbreak** instance holds the [checkpoint and viaduct](../scenes/district/quarantine.tscn). Open that scene to move an existing barrier or reposition a wreck. The effects are separate nodes. When moving a burning car, move its flame, smoke and glow with it. For a clean comparison toggle the eye beside Outbreak. The wet pavement and lighting presets are shared across the map.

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

The four supplied concept images informed the amber sky, smoke, abandoned vehicles, road closure, traffic debris, raised structure and wet road. Wrecks, medical props and barriers are set dressing in this scene. Fires are visual effects and do no damage here. The checkpoint is concentrated along the west approach.

This is a 380 m × 380 m layout study. Most of the area away from the boulevard is empty. The names indicate the intended districts. The market, MRT, interiors, alleys, scripted events, automatic time cycle and weather simulation are future work. Buildings have solid proxy collisions and repeated art. The supplied car has approximately 1.11 million source triangles. Use a lighter version before filling a parking lane.

## Art direction for the next pass

- Compare one photo at walking height on a sunny day, one under a covered walkway, and one at night or in rain. Give each a short note about which detail matters. A loose overhead sketch with paths and doors will guide placement better than a polished painting alone.
- Build one convincing storefront at a time. Vary shutter paint, AC drains, 鐵窗, worn signs, parking marks, drains, meter boxes, pots, water stains and faded notices. Check the silhouettes against the street before adding more clutter.
- Start with 1K repeatable base color, OpenGL normal and roughness maps. Try 2K only where the close-up looks soft. Save custom illustration for local signs, menus and decals. [Material files](../assets/materials/) use world scale in metres.
- Keep the four light presets for comparison before blending a time cycle. Next compare the sound of rain on the road and under cover. Test one frame with the HUD off before deciding whether more screen effects help.

Run [the scene checks](../tests/district_test.gd) from the project root with the local Godot executable.

```powershell
godot --headless --fixed-fps 60 --script tests/district_test.gd --quit-after 1300 -- --qa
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

Scanned materials and daylight panorama from [Poly Haven, CC0](https://polyhaven.com/license). The study uses [Asphalt 02](https://polyhaven.com/a/asphalt_02), [Concrete Wall 007](https://polyhaven.com/a/concrete_wall_007), [Square Tiles](https://polyhaven.com/a/square_tiles), [Square Tiled Wall](https://polyhaven.com/a/square_tiled_wall) and [Kloofendal 48d Partly Cloudy (Pure Sky)](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky). Material scale, color and lighting are adjusted in Godot. Made with [Godot Engine](https://godotengine.org/license/).
