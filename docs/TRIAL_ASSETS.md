# Trial art and audio

## Local first-person pack

[LiminalProps free first-person pack](https://liminalprops.itch.io/free-animated-tt-33-pistol-hd-pbr-fps-weapon-with-arms), version 1.0, copyright 2026 LiminalProps. The supplied license permits incorporation in packaged games and modification, and prohibits redistribution of the source assets on their own or in an asset pack, template or starter kit. The local copy of the license lives beside the imported model. Credit is included in the pause menu.

For a fresh checkout, place the original `LiminalProps_TT33_Free_v1.zip` under `gd_game_assets/first_person/sidearms/liminalprops/` and run the following in PowerShell from the project root before reopening Godot.

```powershell
./tools/prepare_trial.ps1
```

The [preparation script](../tools/prepare_trial.ps1) extracts the GLB, five WAVs and license into `assets/first_person/sidearms/liminalprops/`. Repeating it refreshes those local copies. Keep the original downloads and extracted files out of Git. This PC already has the prepared files. Without the pack, the trial still has its controls, HUD and targets, with no first-person artwork or recorded effects.

## District view and sound

[M4 - FPS Weapon Animations Pack (v.1)](https://sketchfab.com/3d-models/m4-fps-weapon-animations-pack-v1-662fc74dda2646cfb48fc610705768ef) by [BarcodeGames](https://sketchfab.com/barcodegames), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The file is renamed to `assets/first_person/longarms/animated_pack/field.glb`. The game changes camera placement and animation timing, adds effects and hides selected meshes to reuse the hands for two comparison models. Keep this attribution and the changes notice with builds.

Optional models by CuiGames, © 2026, [K74A](https://cuigames.itch.io/k74a-rifle) and [A5](https://cuigames.itch.io/a5-carbine). Both have animated geometry and no arms. The local import decodes Draco geometry and restores the A5 color bindings from the supplied textures. The district follows the M4 rig and lowers the comparison models during reload. Their own full clip sets are available in the assets for later animation work. The supplied free asset licenses permit packaged game builds. Keep the source archives and converted GLBs local.

Put `K74A_Rifle_Free_meters.zip` and `A5_Base.zip` under `gd_game_assets/first_person/longarms/cuigames/`. From the project root on this PC run the converter with Blender's bundled Python, then let Godot import the files. The converter uses the Windows Draco bridge in Blender 5.2 and writes the two local models and license files under `assets/first_person/longarms/cuigames/`.

```powershell
$blender = "C:\Program Files\Blender Foundation\Blender 5.2"
& "$blender\5.2\python\bin\python.exe" -I tools/prepare_cuigames.py $blender
```

The original sound layers in `assets/audio/city/` cover transients, echoes, impacts, reload cues and separate run and sprint steps. The LiminalProps recordings layer with these when installed. The earlier trial scenes keep the sidearm view.

## Walker

[Zombie Woman](https://sketchfab.com/3d-models/zombie-woman-4cd9c13dabcc4181b4546e976e444068) by [samsikua](https://sketchfab.com/samsikua), licensed under [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/), as recorded in the supplied GLB metadata. The original model accompanies the source. [Walker pose](../scenes/encounter/walker_pose.gd) changes scale and axes and adds skin weights, a skeleton and animations at runtime. Godot converts legacy material maps on import and warns that gloss may differ. The generated texture copies are local. Preserve this attribution and changes notice with distributed builds.

[Zombie](https://sketchfab.com/3d-models/zombie-6ff73b06cf63405d9557720c78cf5e0c) by David Glynch, Sketchfab Standard license per the supplied file. Local district variant, scaled and posed with a shared collision shape and a procedural fall. The local copy lives in `assets/characters/zombies/visitor/zombie.glb`. If absent, the original walker fills all slots.

## Delivery props

[Gas Bottles Set](https://sketchfab.com/3d-models/gas-bottles-set-d671d93577b546b3bc8eda586ee75b31) by [Gamefruit](https://sketchfab.com/step), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [standalone GLB](../assets/props/containers/gas_bottles/gas_bottle_red.glb) retains only the red mesh, its material and three texture maps. The game centers, reorients and rescales the mesh and adds a physics shape. The original pack remains under `gd_game_assets/props/containers/gas_bottles/` on the development PC. Source and license are recorded in the supplied GLB metadata. Keep the model, import settings and this credit together. Generated PNG copies are ignored.

The trial uses original placeholder sounds. Useful optional replacements are short glass and gate impacts, a rolling shutter, and looping shop alarm and fire ambience. WAV or OGG is fine. A shop shutter with a separate movable panel and a gate with distinct posts and door would be useful as textured GLBs. Include the creator, source URL and license with each download.

## Selecting downloads

Prefer GLB including textures and named clips. Keep FBX if it has alternate clips, a better rig or editable source data. A glTF folder is equally useful if it includes all referenced binary and texture files. No USDZ copy is required for the present Godot pipeline. See [Godot 4.5 import formats](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html).

The [3dmodelscc0 collection](https://3dmodelscc0.itch.io/free-cc0-guns-explosives-pack) is a possible source of world props. Its comments flag missing material links and point to a [community GLB conversion](https://github.com/BoQsc/cc0-guns-explosives-pack-glb). Neither version has been imported in these trials. Test one model visually before adopting any of the conversions.
