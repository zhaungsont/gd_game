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

Build a disposable 60–80 m route based on the existing Godot study. Include stairs, a narrow entrance, obstacles, an arcade (騎樓), a shop, a vehicle, scooters and street signage. Test run, sprint, crouch, jump, stamina, vaults, climb and fall feedback. Keep movement values visible and adjustable. Compare reach, timing and eye-level scale.

Capture the same views at sunset, night and overcast daylight. Compare Lumen settings and Nanite on suitable dense geometry. Record how long it takes to assemble a second storefront. Confirm a player recognizes everyday Taipei without a place label.

## UE02 · Characters and encounters

Validate the animation pipeline before building out a crowd. The reference walker GLB has no skin or animations. Godot creates its rig and motion at runtime. Test a reusable rig or a baked export and verify first-person animation alignment independently.

Test perception priorities, crouched movement, sound investigation, pursuit, loss of contact, stairs and pathfinding around a divider. Compare a single zombie with a small group and the reference study population. Review camera comfort, feedback, collision, death transitions and the cost of sleeping or retiring ragdolls.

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
