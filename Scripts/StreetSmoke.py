"""UE01 editor smoke test. Run via UnrealEditor -ExecutePythonScript on a fresh editor."""
import os
import time
import traceback
import unreal as ue

level = ue.get_editor_subsystem(ue.LevelEditorSubsystem)
editor = ue.get_editor_subsystem(ue.UnrealEditorSubsystem)
start = time.monotonic()
frames = 0
initial = None
peak = 0.0
phase = 'start'
since = 0
complete = False
end_time = None


def check(condition, message):
    if not condition:
        raise RuntimeError(message)
    ue.log("UE01 OK " + message)


def finish():
    ue.unregister_slate_post_tick_callback(handle)
    ue.EditorPythonScripting.set_keep_python_script_alive(False)


def tick(_delta):
    global frames, complete, end_time, initial, peak, phase, since
    try:
        if complete:
            if time.monotonic() >= end_time:
                finish()
            return
        if time.monotonic() - start > 120:
            raise RuntimeError("Play in Editor timeout")
        if not level.is_in_play_in_editor():
            return
        world = editor.get_game_world()
        if not world:
            return
        frames += 1
        if frames < 32:
            return
        hero = ue.GameplayStatics.get_player_character(world, 0)
        pos = hero.get_actor_location()
        now = ue.GameplayStatics.get_time_seconds(world)
        if phase != 'start':
            if now < since:
                return
            if phase == 'fall':
                check(95 < pos.z < 101 and hero.get_editor_property('health') < 100, 'Landed with fall damage')
                level.editor_request_end_play()
                complete = True
                end_time = time.monotonic() + 1
                ue.log("UE01 PASS street smoke")
                return
        if initial is None:
            check(isinstance(hero, ue.TaipeiCharacter), "Taipei character spawned")
            initial = hero.get_actor_location()
            check(abs(initial.x + 3270) < 5, 'Spawned on west approach')
            hero.jump()
        position = hero.get_actor_location()
        peak = max(peak, position.z - initial.z)
        if frames < 80:
            hero.add_movement_input(ue.Vector(1, 0, 0), 1.0)
            if frames == 40:
                hero.stop_jumping()
            if peak < 5 or position.x - initial.x < 5:
                return
        check(peak > 4, "Jump increased player height")
        check(position.x - initial.x > 4, "Movement advanced player down the course")
        check(hero.get_controller() is not None, "Player has a controller")
        check(ue.GameplayStatics.get_player_camera_manager(world, 0) is not None, "Camera is active")
        check(hero.get_actor_location().z > 0, "Player is above the course")
        walkers=ue.GameplayStatics.get_all_actors_of_class(world,ue.StreetWalker)
        check(len(walkers)==18,'Street crowd spawned')
        check(len(ue.GameplayStatics.get_all_actors_of_class(world,ue.StreetEncounter))==1,'Encounter active')
        hero.set_actor_location(ue.Vector(-3220, 50, 700), False, True)
        phase = 'fall'
        since = now + 1.3
    except Exception:
        ue.log_error("UE01 FAIL " + traceback.format_exc())
        if level.is_in_play_in_editor():
            level.editor_request_end_play()
        finish()


check("L_Taipei" in editor.get_editor_world().get_name(), "Street startup map")
actors = ue.get_editor_subsystem(ue.EditorActorSubsystem).get_all_level_actors()
copies = [actor for actor in actors if isinstance(actor, ue.StaticMeshActor)]
meshes = {actor.static_mesh_component.static_mesh for actor in copies}
# Hand edits may remove instances. Verify the library separately from the placed subset.
library=ue.EditorAssetLibrary.list_assets('/Game/Taipei/PrivateLibrary/Street/Meshes', recursive=False)
check(len(library)>=97,"Source street mesh library available")
check(None not in meshes and {'Boulevard','Guideway','Signals','destroyed_bus_01','ambulance'}.issubset(
    {m.get_name() for m in meshes}),f"Street references intact ({len(meshes)} distinct meshes)")
for mesh in meshes:
    for slot in mesh.get_editor_property('static_materials'):
        mi = slot.get_editor_property('material_interface')
        if not mi or not mi.get_name().startswith('MI_'):
            raise RuntimeError(f"Unbound material on {mesh.get_name()}")
check(True, "All placed mesh slots have material instances")
for stem in ['run_a','run_b','sprint_a','sprint_b']:
    check(ue.EditorAssetLibrary.does_asset_exist('/Game/Taipei/PrivateLibrary/Street/Audio/'+stem),stem)
base='/Game/Taipei/PrivateLibrary/Encounter/'
for name in ['Field','Side','Walker','Visitor']:
    mesh=ue.EditorAssetLibrary.load_asset(base+name+'/'+name)
    clip=ue.EditorAssetLibrary.load_asset(base+name+'/'+name+'_Anim')
    check(mesh and clip and clip.get_play_length()>4.9,name+' mesh and baked clip')
    if name in ['Walker','Visitor']:
        check(mesh.get_editor_property('physics_asset') is not None,name+' ragdoll asset')
check(any(isinstance(a,ue.NavMeshBoundsVolume) for a in actors),'Navigation bounds exist')
for name in ['Flash','Rubble','Manhole','Blood','Asphalt','Chip']:
    check(ue.EditorAssetLibrary.does_asset_exist(base+'FX/'+name),'FX '+name)
settings = level.get_play_settings()
width = settings.get_editor_property("new_window_width")
height = settings.get_editor_property("new_window_height")
check((width, height) == (1920, 1080), f"PIE preset {width}x{height}")
level.editor_request_begin_play()
handle = ue.register_slate_post_tick_callback(tick)
ue.EditorPythonScripting.set_keep_python_script_alive(True)
