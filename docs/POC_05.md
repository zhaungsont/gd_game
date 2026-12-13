# POC 05 · Shopfronts

**Can you see a way into the next shop before a prompt appears?** Start with the HUD off if you want to test the visual cues. Compare two routes and listen for what changes.

Use **F5** or run [interaction.tscn](../scenes/environment/interaction.tscn) with **F6**. Press **P** from the street, movement or encounter trials to come back. Each visit starts a new run.

## First pass

1. Start under the 騎樓 facing 福氣早餐. Walk to the green doors, look at them and press **E**. Look to the right for a way to 好鄰居. Try getting back onto the sidewalk through the half-open 鐵捲門.
2. Press **Q**. Look down at the red bottle on the teal delivery mat, press **E**, then look up at the alarm decal and left-click. The broken window leaves a sill. Walk right up to a clear section and press **Space**. **G** shows the routes of the three walkers drawn to the shop.
3. Try the numbered crates inside the breakfast shop. Use **E** on the first one, then step back. Watch the chain reach the gate. Press **T** halfway through, wait, and press **T** again. Check the timer and which objects are still there. Once the flames die out, walk through.
4. Reset and compare the two ways the red bottle catches fire. A direct hit starts the countdown. In a separate run, leave it near the crate test and let the spreading flames reach it. Use **T** to test the pause during the countdown. Look for fire on pavement, tables and floors after the bottle disappears.
5. A teal shelter marked 安全屋 sits at the west end of the street, left of the starting position. Try leading the walkers back there. It tests the protective boundary only.

| Input | Effect |
| --- | --- |
| WASD, Shift, mouse | Move, sprint, look |
| E | Use the object under the crosshair within 3.2 m. Pick up or drop a bottle, open doors, break a pane, lift a shutter, break through a gate or start a crate test. |
| Left click | Toss a carried bottle. Otherwise use the standard [encounter controls](POC_01B_03.md). |
| Ctrl, Space | Crouch under the shutter or vault a broken window |
| T | Leave the shop area and return with the same local state. Put down any carried prop first. |
| Q | Rebuild the trial, including fixtures, props, health, walkers and weather |
| G, N | Show routes or make a test noise |
| 1–5, F1, F2 | Weather, HUD, frame cap |
| F3, F4, P | Street, targets, shopfronts. F4 again from targets opens zombies. |
| Tab or Esc | Pause, tune controls and see shortcuts |

## What this proves

- The breakfast shop has a one-shot six-second alarm. The neighboring shop has ordinary glass. Both stores share one shortcut. A broken window is a player vault route. Opening a full-height passage updates walker navigation.
- One [red bottle](TRIAL_ASSETS.md#delivery-props) sits on the delivery mat. A toss can break glass. Once lit by a hit or by fire, it burns for three active seconds, then explodes once. The HUD shows time remaining. The burst alerts walkers, damages exposed nearby actors and can affect breakable fixtures and crates. Vehicle reactions remain outside this pass.
- Flames travel across collision surfaces in up to four outward steps per origin, spaced 0.84 m apart at 0.57-second intervals. This trial caps simultaneous patches at 100. Raised furniture can catch fire. Solid walls and the shelter block it. The test covers upward-facing surfaces only. Each patch lasts ten active seconds and can ignite nearby walkers, crates or the red bottle.
- The first crate or burning walker can spread fire after 0.75 seconds to a visible neighbor within 1.55 m. Ordinary sources burn for ten active seconds. The HUD shows the patch count and time left for the oldest active source or, once those expire, the oldest patch. Contact costs 10 player HP at most once a second. The shortcut opens when the fire reaches it or when the player breaks through directly.
- A 32 m radius around the shops pauses local walkers, the alarm, the bottle, burn timers and explosion countdown. Stepping outside and returning keeps the changed layout for this run. This isolated trial uses one cluster. Save files, multiple streaming cells and safehouse services belong to later work.
- The signs, fixtures, particles and synthesized sound cues are temporary. The [game specification](spec.md) remains the source for the intended systems. Distances and sound timings here are test settings.

## Verification

Godot 4.5.1, Windows, 60 Hz physics. [Interaction checks](../tests/interaction_test.gd) and [fire checks](../tests/fire_test.gd) run with fixed render steps of 30, 60 and 120 FPS. These check behavior and timing. They do not measure rendering throughput.

```powershell
godot --headless --fixed-fps 60 --script tests/interaction_test.gd --quit-after 6200 -- --qa
godot --headless --fixed-fps 60 --script tests/fire_test.gd --quit-after 10000 -- --qa
```

An early test caught a bottle contacting the sill and glass on the same tick. The toss now survives glancing contacts. The remaining playtest question is whether someone can spot the quiet entrance and predict the shortcut without reading the instructions.

[Roadmap](POC_ROADMAP.md) · [Asset sources](TRIAL_ASSETS.md)
