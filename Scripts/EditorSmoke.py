"""UE00 editor smoke test. Run via UnrealEditor -ExecutePythonScript on a fresh editor."""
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
complete = False
end_time = None


def check(condition, message):
    if not condition:
        raise RuntimeError(message)
    ue.log("UE00 OK " + message)


def finish():
    ue.unregister_slate_post_tick_callback(handle)
    ue.EditorPythonScripting.set_keep_python_script_alive(False)


def tick(_delta):
    global frames, complete, end_time, initial, peak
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
        if initial is None:
            check(isinstance(hero, ue.TaipeiCharacter), "Taipei character spawned")
            initial = hero.get_actor_location()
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
        if has_local_asset:
            found = ue.GameplayStatics.get_all_actors_with_tag(world, "UE00Recycling")
            check(len(found) == 1, "One local recycling fixture spawned")
            comp = found[0].static_mesh_component
            check(comp.get_material(0).get_name() == "M_TaipeiRecycling", "Bin material bound")
            check(comp.get_collision_enabled() != ue.CollisionEnabled.NO_COLLISION, "Bin collision enabled")
        level.editor_request_end_play()
        complete = True
        end_time = time.monotonic() + float(os.environ.get("TAIPEI_TEST_HOLD_SECONDS", "1"))
        ue.log("UE00 PASS editor smoke")
    except Exception:
        ue.log_error("UE00 FAIL " + traceback.format_exc())
        if level.is_in_play_in_editor():
            level.editor_request_end_play()
        finish()


if "Lvl_FirstPerson" not in editor.get_editor_world().get_name():
    level.load_level("/Game/FirstPerson/Lvl_FirstPerson")
check("Lvl_FirstPerson" in editor.get_editor_world().get_name(), "First-person level loaded")
# Editor asset queries are unavailable during a play session.
has_local_asset = ue.EditorAssetLibrary.does_asset_exist("/Game/Taipei/PrivateLibrary/UE00/tw_recycling_bins")
ue.log(f"UE00 optional asset present: {has_local_asset}")
settings = level.get_play_settings()
width = settings.get_editor_property("new_window_width")
height = settings.get_editor_property("new_window_height")
check((width, height) == (1920, 1080), f"PIE preset {width}x{height}")
level.editor_request_begin_play()
handle = ue.register_slate_post_tick_callback(tick)
ue.EditorPythonScripting.set_keep_python_script_alive(True)
