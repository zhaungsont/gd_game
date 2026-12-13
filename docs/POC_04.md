# POC 04 · Combined street benchmark

**Recommendation** — Continue with Godot for this prototype. The tested 80-walker street has headroom against the 16.7 ms target. At 210 active walkers frame pacing is unreliable. Keep the planned player-centered simulation boundary and remeasure when the district has representative art, animation, companions and interactions.

## Setup

- Windows x86-64 release export from the development work based on `05c6018`, Godot 4.5.1 stable, Vulkan Forward+, Ryzen 9 8940HX, NVIDIA RTX 5070 Ti Laptop GPU. Hidden window, dummy audio, uncapped, VSync off, 1920 × 1080 viewport in a 1280 × 720 window, 2× MSAA, shadows, SSAO, glow and screen-space reflections in rain.
- [Benchmark driver](../scenes/encounter/benchmark.gd) runs a fixed three-leg camera path on the 72 m test street. Each case has 2 seconds of warm-up followed by 1.6 seconds each under the arcade, looking across the marked crossing and looking down from roof height. The crossing stands in for a future full intersection. The elevated camera does not show the arms.
- The player stays in the arcade with damage disabled. Only the camera moves. The initial actor arrangement and the noise event are deterministic. Every walker uses the same skinned character. Populations are test loads, independent of block unlock rules.
- Samples use elapsed wall time between frames. The 95th percentile is the frame time at or below which 95% of frames fell. Viewport rendering CPU/GPU medians are partial engine counters, excluding some work such as AI and the separate first-person viewport. Memory is the engine's reported rendering memory. Short trials are sensitive to other activity on the laptop.

## Measurements

| Active walkers | Lighting | Initial p95 (ms) | Retest median (ms) | Retest p95 (ms) | Retest over 16.67 ms |
| ---: | --- | ---: | ---: | ---: | ---: |
| 0 | Day | 2.28 | — | — | — |
| 10 | Day | 3.24 | — | — | — |
| 30 | Day | 4.52 | — | — | — |
| 50 | Day | 5.94 | — | — | — |
| 80 | Day | 7.98 | 2.71 | 7.14 | 0% |
| 80 | Night | 8.11 | — | — | — |
| 80 | Heavy rain | 8.47 | 3.37 | 8.04 | 0% |
| 100 | Night | 9.26 | — | — | — |
| 100 | Heavy rain | 11.44 | — | — | — |
| 150 | Night | 15.59 | 3.29 | 11.64 | 0% |
| 150 | Heavy rain | 13.98 | 3.71 | 12.56 | 0% |
| 210 | Day | 31.76 | 15.12 | 17.35 | 8.71% |
| 210 | Heavy rain | 31.12 | 15.10 | 17.47 | 9.92% |
| 210 | Heavy rain repeat | — | 16.70 | 31.40 | 51.46% |

[Baseline CSV](poc04_baseline.csv) and [retest CSV](poc04_retest.csv) include all legs, counts, timing counters and isolation runs. The retest changed both the animation cadence at distance and the scheduling of nearby actor separation. Physics movement remains at 60 Hz.

In the 80-walker rain baseline, hiding the meshes gave 8.01 ms p95. Freezing the walkers while keeping meshes visible gave 4.52 ms. At 210 in the retest, freezing them gave 6.31 ms. This points toward actor updates as the first profiling target. The tests do not isolate navigation from movement and skin updates. The variation between the two 210-walker rain runs rules out claiming a consistent improvement there. Inspect doorway queues and crowd stalls by eye before treating population count as a quality measure.

## Repeat

From the Windows build directory, use one command per run. Each creates a timestamped CSV under `user://` (normally `%APPDATA%/Godot/app_userdata/Taipei MVP/` on Windows) and exits automatically. The default sweep takes about two minutes. Both commands use the currently installed code. The baseline CSV preserves the earlier implementation.

```powershell
./Taipei.exe --audio-driver Dummy -- --qa --trial-benchmark
./Taipei.exe --audio-driver Dummy -- --qa --trial-benchmark --stress-only
```

[Trial controls](POC_01B_03.md) · [Roadmap](POC_ROADMAP.md)
