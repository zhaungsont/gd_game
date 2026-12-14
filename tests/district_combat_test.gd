extends SceneTree
## Run with --fixed-fps 60 --headless --script tests/district_combat_test.gd -- --qa
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL  ",what)

func _ticks(n: int) -> void:
	for i in n:
		await physics_frame

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	await _ticks(3)

func _run() -> void:
	change_scene_to_file("res://scenes/district/taipei_study.tscn")
	await _ticks(70)
	var site = current_scene
	var arena = site.encounter
	var hands = arena.hands
	var hero = site.actor
	var audio = hero.get_node("Feedback")
	_check(site.combat and arena.live and hands.visible and arena.hud.visible,"start with encounter")
	_check(hands.selected=="M4" and hands.ammo==24 and hands.capacity==24,"default view")
	_check(hands.clip.has_animation("Draw") and hands.clip.has_animation("Reload") and
			hands.clip.has_animation("Fire") and hands._joint>=0,"animated arm rig")
	_check(arena.region.navigation_mesh.get_polygon_count()>0,"boulevard walkable area")
	_check(arena.walkers.size()==18 and not arena.active,"wait for first input")
	_check(audio.step_key(true,8)!=audio.step_key(false,6),"distinct sprint audio")
	_check(audio.STEPS[audio.step_key(true,8)]!=audio.STEPS[audio.step_key(false,6)],"different samples")
	if ResourceLoader.exists(arena.GUEST):
		_check(arena.walkers[1]._guest!=null,"alternate visitor")
	for item in hands.EXTRA:
		_check(hands.options.has(item)==ResourceLoader.exists(hands.EXTRA[item]),item+" availability")
	hands.focus(true)
	await _ticks(16)
	_check(hands.zoom>0.99 and hero.camera.fov < hero.field_of_view,"focus zoom")
	hands.focus(false)
	await _ticks(16)
	_check(hands.zoom<0.01,"release focus")
	var first = arena.walkers[0]
	var start: Vector3 = first.position
	hands.trigger()
	hands.trigger()
	await _ticks(2)
	_check(hands.ammo==23 and arena.shots==1 and hands.flash>0,"flash and cooldown")
	_check(arena.active and arena.score==1 and first.hp==60,"first hit")
	_check(arena.get_node_or_null("BloodSpray")!=null and hands.hit>0,"impact and feedback")
	await _ticks(10)
	hands.trigger()
	await _ticks(11)
	hands.trigger()
	await _ticks(3)
	_check(arena.down==1 and first.hp==0,"down counter")
	_check(start.distance_to(first.position)>0.04,"pursuit")
	await _key(KEY_R)
	await _key(KEY_TAB)
	_check(hands.reload_time>0 and hands.selected=="M4","finish reload before switching")
	await _ticks(152)
	_check(hands.reload_time<0 and hands.ammo==24 and hands.reserve==93,"refill and debit reserve")
	await _key(KEY_Q)
	_check(arena.down==0 and arena.score==0 and hands.reserve==96,"reset")
	await _ticks(50)
	for i in hands.options.size():
		await _key(KEY_TAB)
		await _ticks(50)
		_check(hands.selected==hands.options[(i+1)%hands.options.size()],"switch "+hands.selected)
		_check(hands.camera.current and hands.clip!=null and hands.ammo==hands.capacity,"active view")
		if hands.selected=="A5":
			for mesh in hands._extras["A5"].find_children("*","MeshInstance3D",true,false):
				for j in mesh.mesh.get_surface_count():
					var mat = mesh.get_active_material(j)
					if mat and mat.albedo_texture:
						if mat.albedo_texture.resource_path.get_basename().ends_with("_orm"):
							_check(false,"packed surface map in color slot")
	_check(hands.selected=="M4","wrap to first")
	await _key(KEY_4)
	_check(site.view.current and not arena.live and not hero.is_physics_processing(),"overhead")
	await _key(KEY_4)
	await _key(KEY_V)
	_check(not arena.live and not hands.visible and hero.collision_mask==5,"art walk")
	_check(not arena.walkers[0].visible and not arena.can_process(),"suspend encounter")
	await _key(KEY_V)
	_check(arena.live and hands.visible and hero.collision_mask==7,"return to player")
	Input.action_press("move_forward")
	await _ticks(17)
	Input.action_release("move_forward")
	_check(arena.active and hero.travel>.16,"movement starts encounter")
	await _key(KEY_Q)
	_check(hero.hp==100 and not arena.started,"ready for another run")
	print("DISTRICT COMBAT    ",checks," checks    ",failures," failed")
	quit(1 if failures else 0)
