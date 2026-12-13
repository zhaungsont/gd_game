# POC 01 · Movement lab

**Playtest question** — Would you take another lap just for the movement? Try the [playground](../scenes/playground/playground.tscn) with F6, or use F5 and press F3 twice from [Shopfronts](POC_05.md). The [original scale scene](../scenes/main.tscn) remains available separately.

## First lap

Follow the white chevrons. Run toward the orange 0.95 m hurdle and press Space when the prompt appears. Repeat at the blue 1.65 m ledge. Turn right under the 騎樓, crouch through the 1.22 m shutter and turn right again. Choose stairs or ramp. Board the orange shuttle when it docks, stand still as it crosses, and step off at the far end. Take the slope to the rail, turn right, drop 5 m and pass under the finish gate.

| Control | Effect |
| --- | --- |
| WASD, mouse | Move at a run and look around |
| Shift, Alt, Ctrl | Hold to sprint forward, walk or crouch. Releasing Ctrl under the shutter keeps the player low until there is headroom. |
| Space | Jump, or vault or climb when prompted |
| Left click | Pulse the rangefinder. Compare the reticle, sound, camera response and distance readout. |
| R, Q | Restart the lap or retry the current station |
| 1–8, T | Jump to a station or try the straight 75 m stamina lane |
| Tab or Esc | Pause, change controller settings, restore defaults, resume or quit |
| F3 | Switch to the [street trial](POC_02.md) with the same tuning |
| F1, F2 | Toggle the instruments or cycle VSync, 30, 60 and 120 FPS caps |

The lap timer begins with movement. A new run from station 1 can set the session best. Practice starts elsewhere cannot. Tuning lasts until you restore defaults or quit. Set head bob to zero to compare comfort. The distance counter records horizontal travel including platform carry.

## Repeatable check

Run the following in PowerShell at the repository root with the Godot 4.5.1 console executable available as `godot`, or substitute the full executable path.

```powershell
foreach ($fps in 30,60,120) {
    godot --headless --fixed-fps $fps --script tests/playground_test.gd -- --qa
    if ($LASTEXITCODE -ne 0) { throw "Replay failed at $fps FPS" }
}
```

The [replay](../tests/playground_test.gd) uses the real controller and collisions. It drives movement actions, requests jumps and sets yaw at turns. It exercises the ramp and the stairs on separate complete laps. Fixed frame steps vary the rate of the outer loop with physics at 60 Hz. They do not measure GPU performance or input latency.

## Faster movement playtest

- **Build** — working tree based on `041da1d`, Godot 4.5.1 stable, Windows, Forward+, 1920 × 1080 internal viewport, 1280 × 720 window, 2× MSAA and physics interpolation. Visual check on a GeForce RTX 5070 Ti Laptop GPU. No purchased assets, external plugins or bundled fonts.
- **Setup** — fixed daylight, no actors, baseline values from [§4](spec.md). The headless replay skips sound playback and mouse capture. A separate Vulkan run checked the rendered course and pause menu.
- **Observations** — The original jump overshot by 11 cm. Rounding the edge of the drop lost one point of damage. At 120 simulated FPS the shuttle could begin in the wrong lane. All three cases were corrected and retested.

| Check | Observed at 30, 60 and 120 simulated FPS |
| --- | --- |
| One second at steady crouch, walk and run speeds | 1.60, 2.80 and 6.00 m |
| Sprint from rest | 70.95 m in 8 s including acceleration. Empty stamina, 1 s delay, full after 5 more seconds. |
| Jump peak and 5 m drop | 1.001 m and 20 HP lost |
| Ramp and stair replays | 25.53 s and 26.20 s including scripted stops and the shuttle wait |
| Automated checks | 77 passed at each rate |

**Decision** — Keep the controller for the next street trial. Stair treads use a continuous sloped collision surface. The range pulse is a temporary action cue. Check the actual feel by hand before settling on speed, head bob or vault timing. Try approaching the hurdle diagonally, releasing crouch early and stepping onto a departing shuttle. Note any lost inputs, abrupt camera movement and places where the next turn is unclear.

[Return to the roadmap](POC_ROADMAP.md)
