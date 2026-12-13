extends SceneTree
## Run with --headless --fixed-fps 60 --script tests/interaction_test.gd -- --qa
var site
var player
var failed := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		print("FAIL   ",label)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
	await ticks(6)

func load_trial() -> void:
	await ticks(25)
	site = current_scene
	player = site.player

func at(point: Vector3, yaw := 0.0, pitch := 0.0) -> void:
	player.reset_at(point,yaw)
	player.eye.rotation.x = pitch
	await ticks(6)

func move(t: int) -> void:
	Input.action_press("move_forward")
	await ticks(t)
	Input.action_release("move_forward")
	await ticks(7)

func _run() -> void:
	change_scene_to_file("res://scenes/environment/interaction.tscn")
	await load_trial()
	check(site.bottles.size()==1 and site.windows.size()==4 and site.walkers.size()==3,"initial fixtures")
	check(not site.alert and not site.alarm_used,"quiet start")
	await at(Vector3(-20.67,0.02,-4.85),0,-0.49)
	check(site._target() == site.bottles[0],"delivery in reach")
	await key(KEY_E)
	check(site.held==site.bottles[0] and not site.hands.visible,"carry")
	await key(KEY_E)
	check(site.held==null and site.hands.visible and not site.bottles[0].freeze,"drop")
	await ticks(45)
	var dropped: Vector3 = site.bottles[0].position
	await at(Vector3(dropped.x,0.02,dropped.z+1.7),0,-0.55)
	await key(KEY_E)
	check(site.held==site.bottles[0],"pick up again")
	player.eye.rotation.x = 0.08
	site._throw = true
	await ticks(35)
	check(not site.held and not site.windows[0].visible,"toss shatters glass")
	check(site.alarm_time>0 and site.alert and site.walkers[0].memory>0,"alarm attracts walkers")
	var before: float = site.alarm_time
	site._open(site.windows[1])
	check(site.alarm_time==before,"one alarm per store")
	await key(KEY_T)
	var remaining: float = site.alarm_time
	var prior: Vector3 = site.walkers[0].position
	await ticks(100)
	check(not site.nearby and site.alarm_time==remaining and site.walkers[0].position==prior,"local simulation stops")
	await key(KEY_T)
	check(site.nearby and site.alarm_time<remaining and not site.windows[0].visible,"return preserves changes")
	await ticks(110)
	check(site.walkers[0].position.distance_to(site.alarm_light.position)<prior.distance_to(site.alarm_light.position)-0.8,"walkers converge on store")
	check(site.walkers[0].position.distance_to(prior)>1,"route is navigable")
	await at(Vector3(-22.57,0.02,-7.37))
	check(not player._path().is_empty(),"broken window offers vault")
	player.request_jump()
	await ticks(44)
	check(player.position.z<-8.65,"vault through broken glass")
	await key(KEY_Q)
	await load_trial()
	check(site.windows[0].visible and site.windows[1].visible and not site.alarm_used,"reset restores storefront")
	await at(Vector3(-18,0.02,-6.6))
	check(site._target()==site.door,"door in reach")
	await key(KEY_E)
	await move(30)
	check(player.position.z < -8.9 and not site.alarm_used,"quiet door entry")
	await at(Vector3(-17.6,0.02,-10.87),-PI/2,-0.54)
	check(site._target()==site.crates[0],"crate in reach")
	await key(KEY_E)
	# Wait outside the advancing fire until the direct-contact check.
	await at(Vector3(-20.5,0.02,-10.45))
	await ticks(40)
	check(site.burning.size()==2 and site.gate.visible,"spread begins with adjacent crate")
	var age: float = site.burning[site.crates[0]].age
	site.ignite(site.crates[0])
	check(site.burning[site.crates[0]].age==age,"repeated trigger cannot refresh timer")
	await key(KEY_T)
	var pause_age: float = site.burning[site.crates[0]].age
	await ticks(180)
	check(site.burning[site.crates[0]].age==pause_age and site.gate.visible,"fire freezes at distance")
	await key(KEY_T)
	await ticks(91)
	check(site.burning.size()==3 and not site.gate.visible and site.gate.collision_layer==0,"chain opens passage")
	check(player.hp==100,"watch the fire from outside its reach")
	await at(Vector3(-16.92,0.02,-10.87))
	check(player.hp==90,"fire damages player")
	await at(Vector3(-18.3,0.02,-10.87))
	while site.burning.has(site.crates[0]) and Engine.get_physics_frames()<2000:
		age = site.burning[site.crates[0]].age
		await ticks(1)
	check(absf(age-10.0+1.0/60)<0.001 and site.burning.size()==2,"each object gets ten active seconds")
	await ticks(110)
	check(site.burning.is_empty() and not site.crates[2].visible,"chain ends and scenery removed")
	await at(Vector3(-13.5,0.02,-11.01),-PI/2)
	await move(34)
	check(player.position.x>-11.2,"walk through shortcut")
	await key(KEY_Q)
	await load_trial()
	check(site.gate.visible and site.crates[2].visible,"reset restores shortcut and scenery")
	await at(Vector3(-9.65,0.02,-7.47))
	check(player._path().is_empty(),"cannot vault intact glass")
	await at(Vector3(-6,0.02,-6.4))
	await move(29)
	check(player.position.z > -8 and site._target()==site.shutter,"standing blocked")
	Input.action_press("move_crouch")
	await move(59)
	check(player.position.z < -8.6 and player.crouched,"crouch under shutter")
	Input.action_release("move_crouch")
	await ticks(8)
	check(not player.crouched,"stand inside shop")
	await at(Vector3(-6,0.02,-9.8),PI)
	await key(KEY_E)
	await move(32)
	check(player.position.z > -7.7 and not site.shutter.visible,"raised shutter opens tall route")
	await at(Vector3(-9.65,0.02,-6.5))
	site._resolve()
	check(not site.windows[2].visible and not site.alarm_used,"ordinary glass has no alarm")
	await at(Vector3(-30.5,0.02,0),PI/2)
	await move(34)
	check(site.sheltered(player.position) and not site.valid_actor(player),"player can enter shelter")
	site.contact(player)
	check(player.hp==100,"no shelter damage")
	var actor = site.walkers[0]
	actor.position = Vector3(-31.4,0.02,0)
	check(actor.test_move(actor.global_transform,Vector3.LEFT*1.2),"shelter excludes walkers")
	actor.position = Vector3(-32.3,0.02,0)
	site.ignite(actor)
	check(not site.burning.has(actor),"shelter refuses fire")
	actor.position = Vector3(-31.72,0.02,0)
	site.ignite(actor)
	await at(Vector3(-32.68,0.02,0))
	check(player.hp==100,"fire cannot cross shelter boundary")
	actor.position = Vector3(-20,0.02,0)
	site.walkers[1].position = Vector3(-20,0.02,1)
	site.ignite(actor)
	for i in 46:
		site._tick_fire(1.0/60.0)
	check(site.burning.has(site.walkers[1]),"walkers spread fire")
	await key(KEY_F4)
	await ticks(20)
	check(current_scene.range_only,"target scene still accessible")
	await key(KEY_P)
	await load_trial()
	check(site.windows.size()==4,"return to shops")
	print("SHOP TRIAL    ",checks," checks    ",failed," failed")
	quit(1 if failed else 0)
