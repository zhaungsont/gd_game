# Taipei • Unreal proof-of-concept roadmap

The [concept](GAME_CONCEPT.md) defines the intended experience. The [specification](spec.md) contains gameplay rules and open questions. This roadmap tracks how to prove them in Unreal Engine 5.9. The playable Godot reference lives on the `godot` branch at `b46d92c`. Previous results provide comparison points. Every Unreal milestone needs a new playtest.

## Working agreement

- Use one project with independent test levels. Share the player and core gameplay code. Keep reset controls, test spawners and import fixtures separate from the authored map.
- Keep implementation in C++ where useful. Expose tuning in Blueprints and data assets. Use the editor for art direction, animation, materials and effects.
- The user owns street layout and object placement. Keep automatic dressing separate and preserve hand-authored actors when regenerating content. Use one editor per binary asset during a change.
- Begin with existing assets and engine tools. Keep the original library outside the content browser. Review permissions before sharing any source or cooked package.
- Record the engine build, commit, hardware, scalability, output size, render scale and route. Compare CPU and GPU frame time, memory and stalls in packaged builds. Use 60 FPS at 1920 × 1080 as a provisional target.

## UE00 · Project baseline

Build the editor and Windows Development game with the base first-person template. Validate the initial map, player possession, camera and collision. Verify the new-window play preset and the separate packaged-game defaults. Check editor Python and the local Unreal MCP endpoint. Test one Taiwanese FBX with separate PBR maps. Package and launch the result.

**Pass when** a tester can open the course, walk and jump, the import can be repeated from its source files and a Windows build starts independently of the editor. Verify that the plain test course can run without private art.

### Baseline record · 14 December 2026

UE 5.9.0 (61469031), MSVC 14.44.35230, Windows SDK 10.0.26100.0 and the RTX 5070 Ti Laptop GPU. The Development build uses DX12, SM6, TSR, Lumen and virtual shadow maps. Hardware ray tracing is off. The first run did substantial shader and pipeline compilation. These checks establish functionality only.

- The editor and game targets compiled. Unreal loaded the first-person course and the player Blueprint derived from the Taipei C++ class.
- The 11 Play in Editor checks passed, including simulated movement and a jump. A separate copy of the project and its compiled editor module passed the eight applicable checks without local art. These used NullRHI. The 1920 × 1080 PIE setting was checked independently of rendering.
- The packaged Windows game rendered at 1920 × 1080. An early offscreen test stalled after window teardown and was stopped. Two subsequent windowed launches of the rebuilt game exited normally.
- Interchange initially classified the recycling bins as skeletal. The import now selects static geometry, creates one collision hull and connects base color, metallic, roughness and normal textures. The FBX lacks smoothing group metadata. The imported height is about 94 cm. Repeating the import kept the same six packages.
- The Unreal MCP server answered initialization, tool listing and toolset discovery on the local machine while the editor was running. The existing desktop chat did not enumerate the tools directly. The local project settings are ignored by Git. The CLI fallback scopes the endpoint to one invocation.

### Run the baseline

Open `Taipei.uproject` in UE 5.9. Select **Play → New Editor Window (PIE)** for a 1920 × 1080 play window. Use WASD, mouse and Space. In the editor, Escape ends play. The optional local bins spawn only during play. The test course is Epic's first-person template. The Taipei street starts in UE01.

The [PowerShell 7 helper](../Scripts/UE00.ps1) accepts these commands at the project root. Set `UE_5_9_ROOT` to the installation folder if the engine is outside the default locations. Close open copies of Taipei Editor before compiling, importing, testing or packaging.

| Command | Purpose |
|---|---|
| `./Scripts/UE00.ps1 Build` | Compile the editor module after C++ changes. |
| `./Scripts/UE00.ps1 Open` | Open the interactive editor. Builds first if the local module is missing. |
| `./Scripts/UE00.ps1 Test` | Start an isolated editor process, run the level and character checks, then exit. See `Saved/Logs/UE00-Test.log`. |
| `./Scripts/UE00.ps1 VerifyAssets` | Compare the local art mirror and concept images against all 937 original checksums. |
| `./Scripts/UE00.ps1 Import` | Refresh only the six local recycling-bin packages from the FBX and four maps. |
| `./Scripts/UE00.ps1 Package` | Cook a Windows Development build under `LocalBuilds/Windows`. Add `-IncludeLocalFixture` for the local bin test. |
| `./Scripts/UE00.ps1 Codex` | With the editor running, start a Codex CLI session using the project endpoint at `http://127.0.0.1:8000/mcp`. |

Keep `SourceAssets/` and `Content/Taipei/PrivateLibrary/` local. The [inventory](../Scripts/AssetInventory.csv) paths starting with `concept_art/` resolve at the repository root. Other paths resolve under `SourceAssets/`. The local mirror excludes Godot import sidecars and preserves the original archive files. Git LFS handles Unreal packages and large authored formats. Check redistribution rights before sharing any package. The source for the Taiwan bins has no supplied license. Preserve the credits from the Godot reference at `b46d92c` when selecting later assets.

## UE01 · Movement and street study

Build a disposable 60–80 m route based on the existing Godot study. Include stairs, a narrow entrance, obstacles, an arcade (騎樓), a shop, a vehicle, scooters and street signage. Test run, sprint, crouch, jump, stamina and fall feedback. Keep movement values visible and adjustable. Compare reach, timing and eye-level scale.

Capture the same views at sunset, night and overcast daylight. Compare Lumen settings and Nanite on suitable dense geometry. Record how long it takes to assemble a second storefront. Confirm a player recognizes everyday Taipei without a place label.

### UE01 baseline record · 14 December 2026

The local `L_TaipeiStreet` level opens at the west end of a fictional Taipei intersection. Walk past the damaged bus, follow the arcades on either side and cross the yellow box to reach the elevated MRT. Turn around at spawn for the stairs and four graduated obstacles. Check the partially lowered shutters while crouching. UE01 used this level for movement and lighting. UE02 adds a playable encounter on the same street. The four-block layout remains open for the designer's own work.

| Input | Result |
|---|---|
| WASD and mouse | Run at 6 m/s and look around |
| Hold left Shift, Alt or Ctrl | Sprint at 9 m/s, walk or crouch respectively |
| Space | Jump |
| 1, 2, 3 | Sunset, night and overcast presets |
| F4 | Show health, stamina, movement speed and frame time |
| F5 | Return to the start and restore health and stamina |

Open `Taipei.uproject` and use **Play → New Editor Window (PIE)**. The map is in `Content/Taipei/PrivateLibrary/Street/`. For a packaged build, launch with `-windowed -ForceRes -ResX=1920 -ResY=1080` to avoid the desktop scaling fallback. The local UE01 shortcut includes these options. Use Alt+F4 to leave the game.

#### Art and iteration

The map contains 375 actors, including 292 static mesh placements using 97 distinct meshes. All 50 environmental GLB and FBX sources under `SourceAssets/assets` and all nine GLBs now under `SourceAssets/UE01/Downloads` contribute to the scene. The import selects parts from collections, merges submeshes and reduces very dense cars. The 77 prepared meshes are supplemented by 20 original street modules, including eight independently placeable shophouse designs. Surface materials, road wear, original bilingual signs, delivery baskets and emergency notices dress the street. The MRT, vehicles, barricades and roadside props are static. The four footstep samples are included in the Windows cook.

Duplicate the level before a layout experiment. The Outliner groups actors by use under **Street**. The generator refuses to overwrite a level. Each shop pair moves as one module. The road and scanned markings share a mesh. The patch, manhole and rubble overlays are independently movable in the Street/Surface detail folder. Keep private art, generated levels and platform-specific launch settings local. Back up the assets and any hand-edited level separately from Git, since the scripts only reconstruct the initial study.

Use the [UE01 PowerShell 7 helper](../Scripts/UE01.ps1) from the checkout. Close the editor before running tools that write packages. The current machine already has the generated level.

| Action | When to use |
|---|---|
| `./Scripts/UE01.ps1 Test` | Check the local street in an isolated editor and read `Saved/Logs/UE01-Test.log`. |
| `./Scripts/UE01.ps1 Template` | Switch local startup back to the template before packaging UE00. |
| `./Scripts/UE01.ps1 Select` | Restore the street for the editor and packaged game. |
| `./Scripts/UE01.ps1 Package` then `./Scripts/UE01.ps1 Play` | Create and start a separate Windows build in `LocalBuilds/UE02`. |

For a fresh reconstruction, restore both source directories first, build with `./Scripts/UE00.ps1 Build`, then run the UE01 helper in order with `Prepare`, `Import`, `Create`, `Setup`, `Select` and `Test`. Preparation uses Blender 5.2 and the local Chinese system fonts. Import skips existing packages. Create and Select accept `-Level L_TaipeiStudyB` for a separate draft. New layouts reference the same materials and meshes as the original.

#### Validation

UE 5.9.0 Windows Development, built from UE00 checkpoint `64d170e` with the local UE01 changes. The original 20 editor checks included material assignment, spawning, jumping, the since-removed traversal, and landing damage. The final cook reported zero errors and warnings. The packaged game initially warned about missing Nanite material usage flags. The importer now sets them and the rebuilt game no longer reports missing flags.

The following figures are the range of **median frame times across eight fixed views** on the RTX 5070 Ti Laptop GPU. Each view uses 100 samples after warm-up. The game rendered at 1920 × 1080, 100% screen percentage, Epic settings, DX12, VSync off. Reproduce with `-StreetCapture -NoVSync -ExecCmds="r.ScreenPercentage 100"` in addition to the window flags. This writes screenshots and exits. All comparison runs used muted audio.

| Configuration | Median range |
|---|---|
| Lumen with Nanite on selected detailed meshes | 12.14–15.25 ms |
| Lumen with Nanite disabled and fallback meshes | 10.74–13.08 ms |
| Nanite on, dynamic GI and reflections disabled | 7.36–11.06 ms |

Keep Lumen for the shaded storefronts. Review Nanite per asset before extending the map. These short captures include no crowd or streaming traversal. The 60 FPS target still needs a continuous run. One virtual shadow map queue warning appeared on the first frame. Check large shadow casters first. Also compare the movement feel against the Godot reference, time a second hand-authored storefront and ask a playtester which city the street suggests.

For the next surface pass, try small [Asphalt Crack](https://www.fab.com/listings/f5cf6f96-685a-4aa5-9d62-cd741f083f8c) and [Torn Asphalt Patch](https://www.fab.com/listings/74d7e33f-6b8f-4878-919d-dd43f3b1199f) decals near damaged kerbs. Check the listing and license in [Window → Fab](https://dev.epicgames.com/documentation/unreal-engine/fab-window-in-unreal-engine?lang=en-US) before acquiring them. UE01 used the local art library. UE02 uses the supplied scans.

## UE02 · Characters and encounters

Validate the animation pipeline before building out a crowd. The reference walker GLB has no skin or animations. Godot creates its rig and motion at runtime. Test a reusable rig or a baked export and verify first-person animation alignment independently.

Test perception priorities, crouched movement, sound investigation, pursuit, loss of contact, stairs and pathfinding around a divider. Compare a single zombie with a small group and the reference study population. Review camera comfort, feedback, collision, death transitions and the cost of sleeping or retiring ragdolls.

### UE02 · Street encounter controls

Open the local `L_TaipeiStreet` level. The new Windows preview and Play in Editor start with the crowd paused until the first movement or shot. This gives you time to look around. F6 can disable enemies for an art pass. Launch with `-StreetOnly` for the bare movement course.

| Input | Current study |
|---|---|
| WASD, Shift, Ctrl, Alt, Space | Run, sprint, crouch, walk and jump |
| LMB / RMB | Fire / hold to aim |
| Q or mouse wheel | Switch between longarm and sidearm |
| R | Reload with timed audio cues |
| F | Toggle silent shots for AI perception |
| B | Place a test sound ahead of the player |
| 1 / 2 / 3 | Sunset, night and overcast |
| F4 | Inspect HP, stamina, movement, frame time, walker state and paths |
| F5 | Restart the current encounter |
| F6 | Cycle 18, 1, 6 and 0 infected |

The custom vault and ledge traversal have been removed. Normal jumping, short input forgiveness and fall damage remain. The optional [Mover example](https://dev.epicgames.com/documentation/unreal-engine/mover-01-project-and-character-setup?lang=en-US) uses a different pawn and movement system. Revisit traversal separately if a suitable stock option becomes available.

#### Content and rebuild

The source drop is a staging folder. `SourceAssets/UE01/Downloads` holds the nine street GLBs. `SourceAssets/UE02/ImportedSources.csv` records the checksums and locations of those GLBs and seven texture packs. Keep the extracted Road and Details folders next to the original archives. The asphalt's embedded stripe runs along the boulevard. The supplied white line follows the carriageway. RoadLines021B covers the junction. Both use their opacity maps. The Quixel patch, manhole, tile rubble and blood use projected surface materials.

The two local zombie models share an animation layout with a physics asset fitted to each model. The Blender preparation script bakes local motion clips and the supplied first-person animation tracks. Unreal's physics asset generator fits the two bodies separately. The playable build uses local materials and sounds. The zombie voices are temporary synthesized cues.

For a clean local reconstruction, restore the private source library, compile the editor with `./Scripts/UE00.ps1 Build`, then use `./Scripts/UE01.ps1` with `Prepare`, `Import`, `Create`, `Setup`, `Select`, `Test` and `Package` in sequence. Close the interactive editor. The **Setup** step adds the navigation bounds and detail decals to the original study and creates any missing physics assets. Existing levels are protected from recreation. Use `Play` for a local 1080p build, or run the executable with `-EncounterTest -windowed -ForceRes -ResX=1920 -ResY=1080` for repeatable captures of the one-, six- and eighteen-actor scenarios. The diagnostic sequence exits automatically.

#### Encounter rules in this study

- Walkers idle and wander, investigate sounds, chase a visible target, swing in reach and can throw nearby loose props. They use street navigation and cannot climb. Sight takes priority over footsteps, which take priority over other sounds. Loss of contact leaves ten seconds of memory. A crouched player is quieter and harder to spot. F suppresses the AI noise event. Nearby explosions attract attention.
- The encounter starts with 18 walkers. Death restarts this test instead of loading a save. The two body designs use color variations and occupation tags for pickup tests. Walk over a drop for ammunition, food, a medkit or a materials count. These are sample rewards. Unique occupational outfits, progression and persistent inventory remain future work. Resistance and follower targets have hooks for later encounters.
- The first-person models have draw, recoil and reload motion. Shots briefly light the street. Surface marks, hit mist, moving spray and projected splatter give different feedback on scenery and characters. Footsteps use separate run and sprint recordings.
- Death switches to simulated bodies. Let a body sleep once slow for 0.52 seconds after the first 0.8 seconds, with a four-second timeout. Keep up to five active bodies and retire a fresh overflow body instead of freezing it upright. Corpses leave the scene after 28 seconds. All numbers here are provisional.
- The street includes a small ignition and knockback test. Burning walkers can spread fire to other walkers. Check sustained environmental fire, destruction, prop interaction and chain reactions separately in UE03.

#### UE02 validation · 14 December 2026

UE 5.9.0 on Windows, Development build from checkpoint `64d170e` with local UE01 and UE02 edits. The 32 Play in Editor checks passed with NullRHI. The Windows cook finished with zero errors and zero warnings. The packaged run used the RTX 5070 Ti Laptop GPU, DX12, 1920 × 1080 at 100% screen percentage with VSync off. It captured 16 frames and exited normally. The street profile now uses a directional shadow LOD bias of 0 for both stationary and moving lights. This trades a little fine shadow detail for avoiding the startup virtual shadow map queue overflow seen at −1.5.

| Test | Observed in the packaged game |
|---|---|
| Single walker | Three hits, one death, an active two-point path, a sleeping body and a reload to 24 with 93 in reserve |
| Sidearm and impact effects | Switched, fired once and reached nine rounds with five total marks across both tests |
| Six simultaneous deaths | Five active ragdolls at peak |
| 18 walkers | Five routing and five tracking a visible target at the sample time. Counts vary with movement. |
| Perception | Footstep and sight priority checks passed. A walker facing away ignored a suppressed shot and investigated an audible one with ten seconds of memory. |
| Audio | Fourteen encounter sounds loaded and the audio mixer ran with output muted. Listening and balance checks are still open. |

The first packaged trial had no usable navigation despite actor movement. The street now checks the start area after possession and requests navigation generation once if it has no tiles. The test logs an error if the lead or the crowd loses its route.

For a hands-on pass, start with one walker. Try crouching behind the bus, break sight and change position. Compare F and B. Bring the crowd up to six for the effect and sound review, then play with eighteen around cover. Check tight corners, stairs, occlusion, the sound balance and the feel of aiming before locking in tuning. The small encounter test does not establish performance for the four-block map.

## UE03 · Environmental interactions

Revalidate pickup, throwing, rolling, collision, loose props, chain reactions and the effect of obstructions. Verify a lone explosion starts spreading fire on bare pavement. Check contact damage, carrier trails, independent ten-second expiry, protection, pausing outside simulation range and encounter reset. Test access through storefronts, alarms and shortcuts.

## UE04 · Combined benchmark

Run the same route at rest, in motion and during an encounter. Measure median, 95th and 99th percentile frame time, VRAM, load time and visible hitches. Separate cold shader work from warm traversal. Record the actual bottleneck and retest each optimization on matching settings.

## UE05 · District gameplay

Revalidate turret placement and repairs, guards, companions, progression, locked and unlocked blocks, safehouses, local simulation, farming and save slots against the spec. Test death and reload. Keep gameplay boundaries independent of streaming cells. Distant agents pause while crop growth continues. Helicopter swarms remain outside the MVP.

## UE06 · First authored block

Trace the user's plan to scale, return a top-down comparison and offer a walkable greybox for approval. Check widths, building heights, entrances, sightlines and circulation before decorating. Test one complete outing through a block unlock, safehouse visit and return to the street.

## UE07 · Four-block MVP

Extend the approved layout to all four blocks. Verify seamless crossings, persistence, travel, performance and repeat visits. Evaluate whether exploration, local resistance and the next outing are enjoyable without requiring repeated maintenance.

## Evidence for each milestone

| Field | What to capture |
|---|---|
| Build | Engine version, Git revision, map, platform, configuration, hardware |
| Setup | Start point, input sequence, route, population, lighting and quality |
| Evidence | Logs, timings, screenshots and player observations |
| Decision | Keep, revise or replace, with a reason and next check |
