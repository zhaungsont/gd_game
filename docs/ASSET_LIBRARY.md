# Taipei asset library

To place something in the map, use [the scene kit](../scenes/district/kit/). The [street guide](STREET_STUDY.md) covers placement and lighting. Open [quarantine.tscn](../scenes/district/quarantine.tscn) to rearrange the existing checkpoint and wrecks. Each placement is a regular, saved Godot instance.

## Where to put a new download

1. Save the original ZIP, GLB, FBX, textures and license together in `gd_game_assets/<category>/<kind>/<pack>/`. Keep the original filenames, internal paths and license. This folder is local and excluded from both Git and Godot. Save the author, source URL, terms and any required credit alongside the files. Keep a separate backup of this library.
2. Keep art references in `concept_art/`. Git can track them. Godot skips that folder. They guide the scene's lighting, layout and details.
3. Make a game copy of selected meshes under `assets/` using the same category. Use lowercase names with underscores. Prefer GLB with embedded textures. Test the scale, orientation, collision and appearance at eye level in Godot. Keep authored textures and `.import` settings. Only generated texture copies from known GLBs are ignored in [assets/.gitignore](../assets/.gitignore). Extend that list for a new model if necessary. The [local trial pack](TRIAL_ASSETS.md) stays private.
4. Create a small scene in [kit](../scenes/district/kit/) with a ground-level origin, an Art child and simple collision if needed. Place the scene in a block or under HandPlaced. For shared assets already in use, move them through Godot's FileSystem dock and check any dynamically constructed paths in scripts and tests.
5. Record attribution, modifications and any sharing restrictions alongside this guide. Include the appropriate credits with exports. Confirm the license before sharing a new asset.

| Folder below the library root | Examples |
| --- | --- |
| `architecture/residential`, `architecture/commercial` | Walk-up apartment and mall |
| `vehicles/cars`, `vehicles/scooters` | Ertiga, wrecked sedan and scooter |
| `street/traffic`, `street/signs` | Cones, signals, shop and road signs |
| `street/fixtures`, `street/checkpoint` | Street furniture, fencing, sandbags and steel obstacles |
| `environment/debris`, `environment/skies` | Rubble, tires and panoramas |
| `props/medical`, `props/containers` | First aid, body bags and cans |
| `characters/zombies`, `first_person/sidearms`, `first_person/longarms` | Character models and first-person packs |
| `materials/<surface>` | Each reusable surface has its own maps and material |

For example, the original sedan is in `gd_game_assets/vehicles/cars/abandoned_sedan/`. Its reduced game copy is [sedan.glb](../assets/vehicles/cars/abandoned_sedan/sedan.glb). Place [sedan.tscn](../scenes/district/kit/outbreak/sedan.tscn) to include the sized collision shape. The fire and smoke are separate effects in the street scene.

## Suggested MVP purchases and recordings

Start with a zero purchase budget. Review one walk from the parked scooters to the checkpoint before expanding the library. The following are suggestions for later passes.

1. **Audio first.** Record original Mandarin announcements and two short seamless ambience loops for the open road and the 騎樓. Add a few variations of footsteps on wet asphalt and tile, metal shutters, glass and a nearby fire. Try [Kenney's CC0 impact sounds](https://kenney.nl/assets/impact-sounds) for generic transients. Use WAV for short one-shots and OGG for long loops. Check the change in sound when crossing under cover and use positional audio for localized sources.
2. **Surface detail.** Make a small sheet of Traditional Chinese notices, parking paint, leak stains, soot and tire scuffs. Keep type legible up close. Use [Godot Decal nodes](https://docs.godotengine.org/en/4.5/tutorials/3d/using_decals.html) for isolated wear in Forward+, custom sign textures for text and [ambientCG's CC0 materials](https://docs.ambientcg.com/license/) for generic surface variation. Check corners for projection onto unrelated props.
3. **Effects.** Start from the study's [shaders](../scenes/district/effects/) and [Godot particles](https://docs.godotengine.org/en/4.5/tutorials/3d/particles/index.html). Try one small splash, a few drifting embers and a rain test under the arcade. Check frame time at the checkpoint with several effects visible. Consider a licensed transparent fire flipbook only if the close view still feels flat. Keep lens flare and extra sky packs for a later review.

Proposed future subfolders include `audio/ambience`, `audio/foley`, `audio/voices`, `decals/signage`, `decals/wear` and `vfx/flipbooks`. Keep the same original-to-game split.

## Checkpoint and street kit credits

The 27 scenes below use selected meshes from 15 supplied GLBs. Credits and license links follow the source metadata. Game copies were re-exported with centered ground pivots, selected meshes, reduced texture resolution where needed, and adjusted scale. Some scene wrappers add simplified collision. The construction pile uses one fragment of the source pack. The traffic signal is a visual stand-in.

The adapted [steel_obstacle.glb](../assets/street/checkpoint/steel_obstacle/steel_obstacle.glb) by Panzerschokolade, including its modified textures, is provided under the same [Creative Commons Attribution-ShareAlike 4.0](https://creativecommons.org/licenses/by-sa/4.0/) license as its source. Preserve this notice with that model. The other entries below use [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/).

| Original model | Creator | Placeable scene | License |
| --- | --- | --- | --- |
| [Barrier & Traffic Cone Pack](https://sketchfab.com/3d-models/barrier-traffic-cone-pack-23c4dfca76a24bf0b21894847867af2a) | [Sabri Ayeş](https://sketchfab.com/sabriayes) | [barrel](../scenes/district/kit/outbreak/barrel.tscn), [barricade](../scenes/district/kit/outbreak/barricade.tscn), [bollard](../scenes/district/kit/outbreak/bollard.tscn), [cone](../scenes/district/kit/outbreak/cone.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Concrete Road Barrier Game Asset](https://sketchfab.com/3d-models/concrete-road-barrier-game-asset-1043dfcdcd0b4fac91b4d7a191ddf1b2) | [lahoainhan](https://sketchfab.com/lahoainhan) | [concrete_barrier](../scenes/district/kit/outbreak/concrete_barrier.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Construction Debris](https://sketchfab.com/3d-models/construction-debris-aeaf1e200bef43e696b64080d79b6f81) | [Derin Pinarbasi](https://sketchfab.com/DerinPinarbasi) | [construction](../scenes/district/kit/outbreak/construction.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Czech Hedgehog](https://sketchfab.com/3d-models/czech-hedgehog-fe1c3219fc1a450b8bb8ec53233f4bf4) | [Panzerschokolade](https://sketchfab.com/Panzerschokolade) | [steel_obstacle](../scenes/district/kit/outbreak/steel_obstacle.tscn) | [BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| [Dirty Old Tires](https://sketchfab.com/3d-models/dirty-old-tires-3ac31ac8a2cf4b7187b4d1b95d2aeea0) | [chrisg4919](https://sketchfab.com/chrisg4919) | [tires](../scenes/district/kit/outbreak/tires.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [First Aid Kit](https://sketchfab.com/3d-models/first-aid-kit-a6cc12f1d4a14a0fb3aed520cb196549) | [Doctor_Fastoss87](https://sketchfab.com/Doctor_Fastoss87) | [first_aid](../scenes/district/kit/outbreak/first_aid.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Japanese Traffic Light](https://sketchfab.com/3d-models/japanese-traffic-light-3e35c76a6ee24d759e39edc2f90677e1) | [AFX/CGMotion 3DModel Maker](https://sketchfab.com/afx_cgmotion) | [traffic_light](../scenes/district/kit/outbreak/traffic_light.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Jerry Cans Model Free](https://sketchfab.com/3d-models/jerry-cans-model-free-7b79616bd4534970a4dd6b25e28c38eb) | [Nicholas-3D](https://sketchfab.com/Nicholas01) | [jerry_can](../scenes/district/kit/outbreak/jerry_can.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Optimized Rubble Photoscan](https://sketchfab.com/3d-models/optimized-rubble-photoscan-4b1e5269b3554ceda313b7302d0ddd67) | [shash_wut](https://sketchfab.com/Shashwat.Patkar.Sh) | [rubble](../scenes/district/kit/outbreak/rubble.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Rubble Pile - Photoscan (Optimized)](https://sketchfab.com/3d-models/rubble-pile-photoscan-optimized-5986d1487d9443b883d67b121c2c903c) | [GameDev Nick](https://sketchfab.com/GameDevNick) | [pile](../scenes/district/kit/outbreak/pile.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Sandbag Wall - 24MB](https://sketchfab.com/3d-models/sandbag-wall-24mb-35f39f3b391040169eb04d9a339d88a5) | [adventurer](https://sketchfab.com/ahmagh2e) | [sandbags](../scenes/district/kit/outbreak/sandbags.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Simple Metal Fence](https://sketchfab.com/3d-models/simple-metal-fence-9450c03e6c074982b9f86cd73866b461) | [Blender3D](https://sketchfab.com/Blender3D) | [fence](../scenes/district/kit/outbreak/fence.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [smartinius body bag 3D asset](https://sketchfab.com/3d-models/smartinius-body-bag-3d-asset-48d33832605545828f8297b64ddf599d) | [smartinius](https://sketchfab.com/smartinius) | [body_bag](../scenes/district/kit/outbreak/body_bag.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Street Asset Pack](https://sketchfab.com/3d-models/street-asset-pack-f3eb47d02e2e4ab290e66752fa354b48) | [vmatthew](https://sketchfab.com/vmatthew) | [bent_barrier](../scenes/district/kit/outbreak/bent_barrier.tscn), [bin](../scenes/district/kit/outbreak/bin.tscn), [boxes](../scenes/district/kit/outbreak/boxes.tscn), [cardboard](../scenes/district/kit/outbreak/cardboard.tscn), [drum](../scenes/district/kit/outbreak/drum.tscn), [full_cone](../scenes/district/kit/outbreak/full_cone.tscn), [hydrant](../scenes/district/kit/outbreak/hydrant.tscn), [ped_barrier](../scenes/district/kit/outbreak/ped_barrier.tscn), [trash](../scenes/district/kit/outbreak/trash.tscn), [trash2](../scenes/district/kit/outbreak/trash2.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Abandoned Car - BMW E30 Sedan](https://sketchfab.com/3d-models/abandoned-car-bmw-e30-sedan-32498418a32d43a78d0847ce4c55fcb0) | [ROH3D](https://sketchfab.com/roh3d) | [sedan](../scenes/district/kit/outbreak/sedan.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

See also the [base street art and material credits](STREET_STUDY.md#credits-and-sources) and [gameplay trial credits](TRIAL_ASSETS.md).
