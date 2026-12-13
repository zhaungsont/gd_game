extends SceneTree
## Replay in a clean process with --headless --fixed-fps 60 --script tests/encounter_test.gd -- --qa
var checks := 0
var failed := 0
var scene

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		print("FAIL  ",label)
		failed += 1

func wait_ticks(n: int) -> void:
	for i in n:
		await physics_frame

func key(k: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = k
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
	await wait_ticks(7)

func _run() -> void:
	change_scene_to_file("res://scenes/encounter/range.tscn")
	await wait_ticks(60)
	scene = current_scene
	var view = scene.hands
	check(scene.range_only and scene._plates.size() == 3,"range setup")
	if ResourceLoader.exists("res://assets/first_person/sidearms/liminalprops/TT33.glb"):
		check(view.clip.get_animation_list().size()>=8 and view.sounds.size()==5,"local animation and audio import")
		check(view.camera.current and scene.player.camera.current,"isolated cameras")
	view.focus(true)
	await wait_ticks(20)
	check(view.aiming and view.zoom>0.98,"focus")
	view.trigger()
	view.trigger()
	await wait_ticks(2)
	check(view.ammo == 9 and scene.score == 1 and scene.shots == 1,"pulse, hit and cooldown")
	await key(KEY_R)
	check(view.reload_time>=0,"reload begins")
	view.trigger()
	check(view.ammo==9,"no input during animation")
	await wait_ticks(199)
	check(view.ammo == 10 and view.reserve == 59,"reload resolves once")
	for plate in scene._plates:
		check(plate.visible and plate.collision_layer == 4,"target respawn")
	await key(KEY_Q)
	check(scene.score==0 and view.reserve==60,"trial reset")
	await key(KEY_F4)
	scene = current_scene
	await wait_ticks(55)
	check(not scene.range_only and scene.walkers.size()==1,"F4 switch")
	check(scene.active and scene.region.navigation_mesh.get_polygon_count()>0,"bake and sync")
	var actor = scene.walkers[0]
	check(actor.pose.get_bone_count() == 13 and actor.pose.get_child(0).mesh.get_surface_count()==2,"skin and rig")
	check(actor.target == scene.player and actor.position.x < -23.6,"visible pursuit")
	scene.noise(Vector3.ZERO,"noise",90)
	check(actor.target == scene.player and actor.reason=="sight","vision over noise")
	for i in 3:
		scene.hands.trigger()
		await wait_ticks(16)
	check(actor.hp==0 and scene.down==1 and scene.score==3,"hit reaction and defeat")
	await wait_ticks(50)
	check(not actor.is_physics_processing() and actor.death==1,"end pose")
	await key(KEY_Q)
	actor = scene.walkers[0]
	check(actor.hp == 100 and scene.down == 0,"encounter reset")
	await _paths()
	await _perception()
	await key(KEY_Q)
	await wait_ticks(283)
	check(scene.player.hp < 100,"walker contact")
	await wait_ticks(600)
	check(scene.player.hp == 0,"down state")
	await key(KEY_Q)
	check(scene.player.hp == 100 and scene.player.is_physics_processing(),"replay after down")
	for count in [3,6,10,1]:
		await key(KEY_Z)
		check(scene.walkers.size() == count,"population %d" % count)
	await key(KEY_G)
	check(scene.debug,"debug toggle")
	await key(KEY_M)
	check(scene.quiet,"quiet toggle")
	await key(KEY_5)
	check(scene.mode == 4 and scene.weather.rain.emitting,"rain")
	await key(KEY_F3)
	check(current_scene.name == "Street","return to street")
	await key(KEY_F4)
	check(current_scene.name == "Encounter" and current_scene.range_only,"street shortcut")
	print("%d checks, %d failed" % [checks,failed])
	quit(1 if failed else 0)

func _paths() -> void:
	var map = scene.get_world_3d().navigation_map
	var around := NavigationServer3D.map_get_path(map,Vector3(-22,0,0),Vector3(-16,0,0),true)
	var max_z := 0.0
	for point in around:
		max_z = maxf(max_z,absf(point.z))
	check(max_z>1.28,"path around divider")
	var stairs := NavigationServer3D.map_get_path(map,Vector3(-10,0,0),Vector3(0,0,0),true)
	var top := 0.0
	for point in stairs:
		top = maxf(top,point.y)
	check(top>=1.2,"stair path")
	var shop := NavigationServer3D.map_get_path(map,Vector3(-18,0,-11),Vector3(-29,0,0),true)
	check(shop.size()>2 and shop[-1].distance_to(Vector3(-29,0,0))<0.4,"shop exit")
	var actor = scene.walkers[0]
	scene.player.reset_at(Vector3(-23,0.02,0))
	actor.position = Vector3(-16,0.02,0)
	await wait_ticks(244)
	check(actor.position.x < -20.3 and actor.position.y < 0.3,"walker actually rounds barrier")
	scene.player.reset_at(Vector3(-10,0.02,0))
	actor.position = Vector3(0,0.02,0)
	var peak := 0.0
	for i in 465:
		await physics_frame
		peak = maxf(peak,actor.position.y)
	check(peak >= 1.18 and actor.position.x < -8.0,"walker actually crosses stairs")

func _perception() -> void:
	await key(KEY_Q)
	var actor = scene.walkers[0]
	scene.player.reset_at(Vector3(-18,0.02,-11))
	await wait_ticks(16)
	check(actor.target == null,"shop wall occludes")
	await key(KEY_N)
	check(actor.state=="SEARCH" and actor.reason=="noise","sound investigation")
	actor.hear(scene.player.position,"steps",35)
	check(actor.reason=="steps","footsteps")
	scene.player.reset_at(Vector3(32,0.02,0))
	await wait_ticks(626)
	check(actor.memory<=0 and actor.target==null and actor.state!="SEARCH","ten-second loss")
	await key(KEY_Q)
	actor = scene.walkers[0]
	scene.player.reset_at(Vector3(-26,0.02,0))
	await key(KEY_B)
	scene.player.reset_at(Vector3(32,0.02,0))
	await wait_ticks(17)
	check(actor.target==scene.beacon,"stand-in acquisition")
	scene.player.reset_at(Vector3(-24.8,0.02,1))
	await wait_ticks(10)
	check(actor.target==scene.beacon,"first visible retained")
	await key(KEY_B)
	await wait_ticks(15)
	check(actor.target==scene.player,"return to visible player")
