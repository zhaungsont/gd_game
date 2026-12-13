# Proposed proof-of-concept roadmap

**Goal.** Find out whether moving through a believable Taipei street, surviving an encounter and unlocking a neighborhood makes the player want another outing. Test the expensive assumptions before furnishing the entire district.

The [game concept](GAME_CONCEPT.md) describes the experience. The [gameplay specification](spec.md) defines the rules and provisional tuning. This roadmap proposes an order for testing them. Start with **zero spending on assets and plugins**. Record the source, license, attribution and redistribution terms of each third-party asset before adding it to the repo.

## How we work

- Use one Godot project. Each experiment should run independently from the editor. Add a small development launcher once there are multiple scenes to choose from.
- Reuse the same player, characters, interactions and HUD across scenes. Keep test fixtures, stress controls and reset buttons local to each experiment.
- Begin with simple shapes and add representative art early in POC 02. Keep the first playable street useful for later tests.
- Make important parameters editable. Give each experiment a repeatable starting point, a quick reset and a clear question.
- At the end of each experiment, record the build, settings, observations, what to keep and the next decision. Distinguish measured results from targets.

## 00 · Project baseline

Initialize the project in the repository root. Pin the engine version and renderer for comparisons. Verify the project imports and its main scene runs. Start with desktop at 1920 × 1080. Use 60 FPS (16.7 ms per frame) as a provisional performance goal on the development laptop. Establish a repeatable camera route and record hardware, resolution, quality settings and build type with every benchmark.

## 01 · Player playground

[Playtest guide and first results](POC_01.md)

**Question.** Is moving around enjoyable before there is an objective?

Build a small, untextured route with flat ground, stairs, a slope, a narrow shop entrance, a low shutter, obstacles of different heights, a drop and a moving platform. Mark distances and heights. Include a short stretch resembling a covered sidewalk (騎樓).

- Try sprinting, jumping, crouching, vaulting, climbing, stamina recovery and fall feedback. Compare the values in the gameplay spec with the distances actually traveled.
- Try first-person action feedback with placeholders. Evaluate responsiveness, camera comfort, animation, sound and HUD readability.
- Expose speed, stamina, movement state and frame time. Repeat the route at different frame rates.

**Exit check.** Complete the route repeatedly without snagging, unwanted camera motion or inconsistent traversal. Record which actions still feel awkward. Carry this controller into the street scene.

## 01B · First-person feedback

[Play the target trial and compare it with the street encounter](POC_01B_03.md). Test responsiveness, focus, hit feedback, animation timing and sound with the existing movement controller. [Asset sources and local setup](TRIAL_ASSETS.md).

## 02 · Taipei street and asset pipeline

[Street controls, asset trial and first results](POC_02.md)

**Question.** Can a short street look and feel like everyday Taipei on a zero-dollar asset budget?

Dress a 60–80 m section of Block A with four to six buildings. Include a breakfast shop, convenience store, one accessible interior, continuous 騎樓, parked scooters, balconies, 鐵窗, exterior air conditioners, Traditional Chinese signs, utilities and road markings.

- Make a small reusable façade and storefront kit. Test one complete asset import, including scale, materials, collision and reuse across buildings.
- Compare the same views in sun, overcast light, sunset, night and heavy nighttime rain. Save matching views at street level and from above.
- Record preparation time, missing props, texture memory and attribution requirements. Identify what looks generic and what makes the street recognizable.

**Exit check.** A player can recognize the setting without a landmark or location caption. A second storefront can be built from the kit. Identify whether remaining visual problems come from the assets, lighting or renderer.

## 03 · Zombie playground

[Playable trial, controls and check results](POC_01B_03.md)

**Question.** Can slow zombies create pressure while leaving the player free to improvise?

Use the shared player and a short street with stairs, a blind corner, a low divider, a shop and a second route. Begin with one animated character. Increase the population gradually.

- Check perception, target choice, pursuit, losing track, group movement and reactions to environmental sounds against §6 of the spec.
- Compare a vaultable divider with walkable stairs. Watch for blocked doorways, stuck crowds, animation sliding and unexplained changes of target.
- Show each actor's current state, target and route on demand. Allow a fixed starting arrangement to be replayed.

**Exit check.** A player can explain why a pursuit started or ended. Zombies consistently take available walking routes and groups remain interesting without faster variants.

## 04 · Combined benchmark and engine decision

[Initial release benchmark and retest](POC_04.md)

**Question.** Can the street art, animation, navigation and active population coexist at the intended quality?

Combine POCs 01–03. Run an exported build on the same route after warm-up. Include a ground-level arcade walk, an open intersection and a rooftop view. Start with a fixed daytime scene, then repeat selected loads in darkness and rain to separate crowd cost from rendering cost.

| Active zombies | Conditions | Why |
| ---: | --- | --- |
| 0, 10 | Day | Establish rendering and small-group baselines. |
| 30, 50, 80 | Day, then repeat 80 at night and in heavy rain | Match the three block population targets and isolate weather cost. |
| 100, 150 | Night, then heavy rain | Examine headroom and frame spikes in a busy crossing. |
| 210 | Stress test | The entire initial map population. Ordinary play pauses distant actors. |

Record median and 95th-percentile frame times, slow frames, CPU and GPU time where available, memory, active agents and visible clustering or stalls. Repeat with navigation, animated models or expensive visual effects isolated if a result regresses.

**Decision before expansion.** Keep Godot if representative play meets the target or has a credible, measured path to it. Treat the 210-actor run as diagnostic. If performance falls short, identify the limiting work, try established optimizations and rerun the same case. If a reproducible engine limitation still blocks the intended experience, compare the same street and workload in another engine before committing to more content.

## 05 · Environmental interactions

[Playable shopfronts, routes and checks](POC_05.md)

**Question.** Does the player experiment because the surroundings respond consistently?

Use the street scene to try movable props, breakable windows, alarmed stores, doors, shutters, short-lived fire, destructible scenery and a shortcut. Check which openings are readable before interaction. Repeat after leaving and returning to the active area.

**Exit check.** Players discover an alternate route and can explain a chain reaction. Resetting the scene restores the original layout. Fire respects the ten-second rule and protected facilities stay safe.

## 06 · Local resistance and companions

**Question.** Is it satisfying to stay and watch a street the player has fortified?

Test a single block with a safehouse, nearby wandering zombies and an observation point. Compare solo play, one human companion and a permitted dog group. Exercise guard placement, material spending, placement limits, persistent defenses, damage, recovery and companion selection. Use repeatable encounters to compare an undefended street with a defended one.

**Exit check.** Defenders usually manage ordinary encounters themselves. A player can leave voluntarily or enjoy observing them. A nearby encounter continues when the player looks away and pauses outside the simulation area.

## 07 · World simulation and persistence

**Question.** Does the world remain consistent across boundaries, saves, sleep and travel?

Use a simple 2 × 2 map before producing the remaining buildings. Start A/B/C/D at 30/50/50/80 zombies. Exercise the unlock threshold and grace period, wandering across blocks, paused occupants, manual save slots, death and reload, safehouse travel, six-plot farms, time, loot, scarcity and placement persistence.

- Walk between blocks while watching the debug counts. Verify that an inactive occupant still counts.
- Sleep with a mixture of locked and unlocked blocks. Check population refill, crop maturity and the separate dropped-loot timer.
- Save, leave, change the world and reload. Compare against the [gameplay checks](spec.md#11-gameplay-checks).

**Exit check.** All four blocks can unlock independently. Revisits and reloads do not duplicate actors, loot, upgrades or progression. Every unexpected outcome has a reproducible case.

## 08 · Block A vertical slice

Build out the 160 × 160 m southwest block around the street from POC 02. Start in the courtyard, explore the breakfast lane, reduce the local population from 30 to three or fewer for the grace period, find the safehouse, save, visit the farm and establish optional resistance. Keep one adjoining route available for a return trip.

**Exit check.** Play from a fresh start through the first unlock, then save, reload and revisit the street without developer intervention. Ask what prompted exploration, what felt tedious and whether the player wanted another outing.

## 09 · Four-block MVP

Expand the established kit into B (shopping street), C (traditional market) and D (MRT plaza). Join C and D through the public concourse. Retest the full loop, especially sleep, travel, scarcity and mixed active and paused populations. Repeat the benchmark on the busiest finished route.

**Exit check.** The player can begin in A, unlock all four neighborhoods in a self-chosen route, use their services and return to a persistent world. Revisit any regression in the smallest scene that reproduces it.

## Playtest record

| Field | What to record |
| --- | --- |
| Experiment and build | POC number, commit, engine version, hardware and quality settings |
| Setup | Starting scene, route, time, weather and active population |
| Evidence | Player observations, timings, captures and reproducible problems |
| Decision | Keep, revise or replace, with the reason and the next test |
