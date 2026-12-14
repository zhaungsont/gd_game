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

The checkpoint kit below uses selected meshes from the supplied GLBs. Credits and license links follow the source metadata. Game copies were re-exported with centered ground pivots, selected meshes, reduced texture resolution where needed, and adjusted scale. Some scene wrappers add simplified collision. The construction pile uses one fragment of the source pack. The traffic signal is a visual stand-in.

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
| [smartinius body bag 3D asset](https://sketchfab.com/3d-models/smartinius-body-bag-3d-asset-48d33832605545828f8297b64ddf599d) | [smartinius](https://sketchfab.com/smartinius) | [body_bag](../scenes/district/kit/outbreak/body_bag.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Street Asset Pack](https://sketchfab.com/3d-models/street-asset-pack-f3eb47d02e2e4ab290e66752fa354b48) | [vmatthew](https://sketchfab.com/vmatthew) | [bent_barrier](../scenes/district/kit/outbreak/bent_barrier.tscn), [bin](../scenes/district/kit/outbreak/bin.tscn), [boxes](../scenes/district/kit/outbreak/boxes.tscn), [cardboard](../scenes/district/kit/outbreak/cardboard.tscn), [drum](../scenes/district/kit/outbreak/drum.tscn), [full_cone](../scenes/district/kit/outbreak/full_cone.tscn), [hydrant](../scenes/district/kit/outbreak/hydrant.tscn), [ped_barrier](../scenes/district/kit/outbreak/ped_barrier.tscn), [trash](../scenes/district/kit/outbreak/trash.tscn), [trash2](../scenes/district/kit/outbreak/trash2.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| [Abandoned Car - BMW E30 Sedan](https://sketchfab.com/3d-models/abandoned-car-bmw-e30-sedan-32498418a32d43a78d0847ce4c55fcb0) | [ROH3D](https://sketchfab.com/roh3d) | [sedan](../scenes/district/kit/outbreak/sedan.tscn) | [BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

See also the [base street art and material credits](STREET_STUDY.md#credits-and-sources) and [gameplay trial credits](TRIAL_ASSETS.md).

## West approach and surface credits

The [Aftermath scene](../scenes/district/aftermath.tscn) and [city kit](../scenes/district/kit/city/) add a burned bus, utility poles, wires, vehicles, market furnishings, roof structures and road repairs. The saved instances can be moved in the local scene tree. BusWreck holds the props around the bus. The road surface details are under RoadWear. Move the associated prop copies and collision with the parent. The road signs and speed bump use selected mesh resources from their packs. The other meshes remain available in the original files.

The eight GLB models below are [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) according to their embedded metadata. Changes include scale, pivot, placement, selected parts, import resolution, collision and visibility ranges. Keep this credit with the street study.

| Download | Author | Project file |
| --- | --- | --- |
| [Barbed Wire](https://sketchfab.com/3d-models/barbed-wire-55ecdba178e94003856fb2aad45d7a31) | [CliffUnderside](https://sketchfab.com/CliffUnderside) | [barbed_wire.glb](../assets/street/checkpoint/coil/barbed_wire.glb) |
| [Barrier _ Wooden_ Barbed_ Wire Protection_13_MB](https://sketchfab.com/3d-models/barrier---wooden--barbed--wire-protection-13-mb-a99f8daa113a4439b24869e41643ecb4) | [Mehdi Shahsavan](https://sketchfab.com/ahmagh2e) | [wooden_barrier.glb](../assets/street/checkpoint/wooden_barrier/wooden_barrier.glb) |
| [Bridge street light 3](https://sketchfab.com/3d-models/bridge-street-light-3-758491c162e74077950a67fda4953b6c) | [Streetlights & ETC](https://sketchfab.com/daffyxxcoolxx) | [bridge_street_light_3.glb](../assets/street/fixtures/lighting/bridge_street_light_3.glb) |
| [Chinese Road Signs (32 road signs and more)](https://sketchfab.com/3d-models/chinese-road-signs-32-road-signs-and-more-241ed4fd2fc145259ff9b51bd6f04877) | [bobymonsuta](https://sketchfab.com/bobymonsuta) | [chinese_road_signs_32_road_signs_and_more.glb](../assets/street/signs/road_signs/chinese_road_signs_32_road_signs_and_more.glb) |
| [Oil barrel](https://sketchfab.com/3d-models/oil-barrel-ec37cc2a844f4f0ca0873d85a8b3b976) | [farsmok](https://sketchfab.com/farsmok) | [oil_barrel.glb](../assets/props/containers/oil_barrel/oil_barrel.glb) |
| [Road Traffic Sign](https://sketchfab.com/3d-models/road-traffic-sign-13eeb2da01c046a1a0fc8ce8a7e262ab) | [Solarliu](https://sketchfab.com/jacky15621419) | [road_traffic_sign.glb](../assets/street/traffic/gantry/road_traffic_sign.glb) |
| [speed bump Bump the traffic Avenue_13MB](https://sketchfab.com/3d-models/speed-bump-bump-the-traffic-avenue-13mb-5cab02a4935044218cec674e29f2df0c) | [Mehdi Shahsavan](https://sketchfab.com/ahmagh2e) | [speed_bump.glb](../assets/street/traffic/speed_bump/speed_bump.glb) |
| [destroyed Bus 01](https://sketchfab.com/3d-models/destroyed-bus-01-fdf39ca893a64368af45f82a6b6d68a4) | [o0ozexo0o](https://sketchfab.com/dadndan0091) | [destroyed_bus_01.glb](../assets/vehicles/buses/destroyed_bus_01/destroyed_bus_01.glb) |

The six supplied FBX texture archives now provide 25 PBR sets for the truck, two scooters, pole, utility cabinet and recycling bins. The chairs use the existing colored plastic finishes with procedural wear. No separate author or license information came with these files. Confirm their distribution rights before publishing a build or repository containing them.

| Supplied FBX name | Project path |
| --- | --- |
| `09ce5918feb34a8f8d400d0e192feeee.FBX` | [assets/vehicles/trucks/tw_delivery_truck.fbx](../assets/vehicles/trucks/tw_delivery_truck.fbx) |
| `62eb4b42fe6b467fa88cf2ae3cdc775e.FBX` | [assets/vehicles/scooters/tw_electric_scooter.fbx](../assets/vehicles/scooters/tw_electric_scooter.fbx) |
| `c528b839bf1c494cadbdb370e42fd23d.FBX` | [assets/street/fixtures/tw_recycling_bins.fbx](../assets/street/fixtures/tw_recycling_bins.fbx) |
| `tw_plastic_chair.FBX` | [assets/street/fixtures/tw_plastic_chair.fbx](../assets/street/fixtures/tw_plastic_chair.fbx) |
| `tw_pole.fbx` | [assets/street/utilities/tw_pole.fbx](../assets/street/utilities/tw_pole.fbx) |
| `tw_scooter3.FBX` | [assets/vehicles/scooters/tw_scooter3.fbx](../assets/vehicles/scooters/tw_scooter3.fbx) |
| `tw_transformer.fbx` | [assets/street/utilities/tw_transformer.fbx](../assets/street/utilities/tw_transformer.fbx) |

The [original ambientCG archives](../source_art/ambientcg/) are kept outside the import scan via `.gdignore`. Game copies in [materials](../assets/materials/) use OpenGL normals, color, roughness, ambient occlusion, metalness or opacity as appropriate. Most color and normal maps are limited to 1K. The [ambientCG CC0 license](https://docs.ambientcg.com/license/) applies to [Bricks066](https://ambientcg.com/view?id=Bricks066), [Concrete026](https://ambientcg.com/view?id=Concrete026), [Concrete042C](https://ambientcg.com/view?id=Concrete042C), [CorrugatedSteel009](https://ambientcg.com/view?id=CorrugatedSteel009), [Ground110](https://ambientcg.com/view?id=Ground110), [ManholeCover008](https://ambientcg.com/view?id=ManholeCover008), [PaintedPlaster014](https://ambientcg.com/view?id=PaintedPlaster014), [PaintedPlaster015](https://ambientcg.com/view?id=PaintedPlaster015), [PavingStones072](https://ambientcg.com/view?id=PavingStones072), [PavingStones107](https://ambientcg.com/view?id=PavingStones107), [SurfaceImperfections001](https://ambientcg.com/view?id=SurfaceImperfections001), [TactilePaving003](https://ambientcg.com/view?id=TactilePaving003), [Tiles136C](https://ambientcg.com/view?id=Tiles136C).

The additional surfaces and sky are from [Poly Haven, CC0](https://polyhaven.com/license). They include [Painted Metal Shutter](https://polyhaven.com/a/painted_metal_shutter), [Rusty Metal Shutter](https://polyhaven.com/a/rusty_metal_shutter), [Long White Tiles](https://polyhaven.com/a/long_white_tiles), [Terrazzo Tiles](https://polyhaven.com/a/terrazzo_tiles), [Concrete Pavement 02](https://polyhaven.com/a/concrete_pavement_02), [Brick Pavement 02](https://polyhaven.com/a/brick_pavement_02), [Granite Tile 04](https://polyhaven.com/a/granite_tile_04), [Worn Mossy Plasterwall](https://polyhaven.com/a/worn_mossy_plasterwall), [Chipped Concrete](https://polyhaven.com/a/chipped_concrete), [Worn Corrugated Iron](https://polyhaven.com/a/worn_corrugated_iron), [Metal Grate Rusty](https://polyhaven.com/a/metal_grate_rusty), [Rough Linen](https://polyhaven.com/a/rough_linen), [Kloofendal Overcast (Pure Sky)](https://polyhaven.com/a/kloofendal_overcast_puresky).

## Dry road, freight and physics pass

- [Road009C](https://ambientcg.com/view?id=Road009C) by ambientCG, [CC0](https://docs.ambientcg.com/license/). The road and paint use the same 5.25 m world scale. Puddle generation is disabled. The original ZIP is in the local library under `materials/road009c/`.
- [Cargo Asset Set](https://sketchfab.com/3d-models/cargo-asset-set-a55f3c989d644dfa8ed8113882bb8f47) by [feivelyn](https://sketchfab.com/feivelyn), **[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)** per the supplied metadata. Selected tarped crates, sacks, parcels and an open crate. Local noncommercial playtest only. Before commercial distribution, obtain appropriate permission or replace the [cargo scene](../scenes/district/cargo.tscn) and exclude its source assets under `assets/props/cargo/freight/` from the all-resources export.
- [Garbage bags](https://sketchfab.com/3d-models/garbage-bags-9e769751ac3a4b6a893a5719349b78ca) by [DJMaesen](https://sketchfab.com/bumstrum) and [A pile of clay](https://sketchfab.com/3d-models/a-pile-of-clay-c356e6679e8242659adee7f6c6304c37) by [3dhdscan](https://sketchfab.com/3dhdscan), both [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Scaled, placed and given collision. Bags have individual bodies.
- The oil barrel by farsmok now contains just the upright mesh, re-centered on its cylindrical collision body. The two-object source remains in the local library under `props/containers/oil_barrel/`. See [trial assets](TRIAL_ASSETS.md) for the propane bottle credits.
- The original Taiwan texture archives live in `gd_game_assets/materials/taiwan/`. The [preparation tool](../tools/prepare_tw.gd) reads their base color, opacity, normal, metallic and roughness channels. The district kit scenes bind these to named FBX parts. Texture copies under `assets/materials/taiwan/` are limited to 512 or 1024 pixels wide. The two new scooter FBXs matched the existing electric and scooter3 files by hash.
- [Impact masks](../tools/impact_masks.gd) generate the chip, mist and three splatter textures. The traffic wear shader uses the ambientCG SurfaceImperfections001 map listed above.
