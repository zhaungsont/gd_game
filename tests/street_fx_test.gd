extends SceneTree
## Run with --fixed-fps 60 --headless --script tests/street_fx_test.gd -- --qa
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

var site
var sim
var arena
var hero

func _near(kind: String, x: float):
	for b in sim.props:
		if b.get_meta("kind")==kind and absf(b.position.x-x)<.35:
			return b
	return null

func _aim(point: Vector3) -> void:
	var delta: Vector3 = point-hero.camera.global_position
	hero.rotation.y = atan2(-delta.x,-delta.z)
	hero.eye.rotation.x = asin(delta.normalized().y)

func _run() -> void:
	change_scene_to_file("res://scenes/district/taipei_study.tscn")
	await _ticks(65)
	site = current_scene
	hero = site.actor
	arena = site.encounter
	sim = arena.dynamics
	var covered := {}
	for obj in site.find_children("*","Node3D",true,false):
		var kind: String = obj.scene_file_path.get_file().get_basename()
		if kind in ["tw_delivery_truck","tw_electric_scooter","tw_scooter3","tw_pole","tw_transformer","tw_recycling_bins"] and not covered.has(kind):
			covered[kind] = true
			for part in obj.get_node("Art").find_children("*","MeshInstance3D",true,false):
				var mat = part.material_override
				_check(mat and mat.albedo_texture and mat.normal_texture and mat.metallic_texture and mat.roughness_texture,part.name+" PBR")
	_check(covered.size()==6,"six textured TW models")
	_check(site.has_node("Cargo/Tarp/Solid") or site.get_node("Cargo/Tarp").find_children("*","StaticBody3D",true,false).size()==1,"cargo")
	_check(sim.fuels.size()>=6 and sim.fires.is_empty(),"inert fuel until hit or burned")
	_check(sim.props.filter(func(b): return b.get_meta("kind")=="tw_plastic_chair").size()>=24,"individual stools")
	_check(sim.props.filter(func(b): return b.get_meta("kind")=="chip").size()==160,"physical rubble chips")
	var oil = _near("oil_barrels",-62.05)
	var gas = _near("propane",-66.28)
	var can = _near("jerry_can",-66.53)
	var cone = _near("cone",-62.47)
	_check(oil and can and gas and cone,"test objects")
	if not (oil and can and gas and cone):
		quit(1)
		return
	_check(oil.get_child(0).shape is CylinderShape3D and oil.find_children("*","MeshInstance3D",true,false).size()==1,"single rolling barrel")
	_check(cone.get_child(1).get_active_material(0) is ShaderMaterial,"worn traffic kit")
	for item in [gas,can,oil]:
		arena.reset_encounter()
		await _ticks(43)
		if item==oil: hero.reset_at(Vector3(-64,.1,4.25),-PI/2)
		await _ticks(8)
		_aim(item.position)
		await _ticks(3)
		_check(sim.target==item,"detect "+item.name)
		await _key(KEY_E)
		_check(sim.held==item and not arena.hands.visible and item.freeze,"carry "+item.name)
		hero.eye.rotation.x = 0
		await _ticks(3)
		var start: Vector3 = item.position
		sim.request("throw")
		await _ticks(6)
		_check(sim.held==null and arena.hands.visible and not item.freeze and item.position.distance_to(start)>.27,"throw "+item.name)
	arena.reset_encounter()
	await _ticks(47)
	_aim(can.position)
	await _key(KEY_E)
	_check(sim.held==can,"carrying before view change")
	await _key(KEY_V)
	_check(not arena.live and sim.held==null and not arena.hands.visible,"release prop and keep art view clean")
	await _key(KEY_V)
	_check(arena.hands.visible and not can.freeze,"resume after art walk")
	arena.reset_encounter()
	await _ticks(50)
	_aim(cone.position)
	await _ticks(2)
	arena.hands.trigger()
	await _ticks(3)
	_check(cone.linear_velocity.length()>.18,"prop reacts to hit")
	_check(arena._flare_light.light_energy>0,"muzzle lights street")
	await _ticks(12)
	_check(arena._flare_light.light_energy==0,"brief light")
	_aim(Vector3(-66,0,5.24))
	await _ticks(2)
	arena.hands.trigger()
	await _ticks(3)
	_check(arena.has_node("Marks/Chip"),"static surface chip")
	await _ticks(12)
	_aim(oil.position)
	await _ticks(2)
	arena.hands.trigger()
	await _ticks(5)
	_check(sim.fires.has(oil) and oil.visible,"delay on hit")
	await _ticks(147)
	_check(sim.fires.has(oil) and oil.visible,"still lit before deadline")
	await _ticks(32)
	_check(not oil.visible and oil.collision_layer==0,"detonation")
	arena.reset_encounter()
	_check(oil.visible and oil.collision_layer==4 and sim.fires.is_empty() and not arena.has_node("Marks"),"clean reset")
	await _ticks(3)
	gas.position = sim.heat[0]+Vector3.UP*.3
	gas.sleeping = true
	await _ticks(12)
	_check(sim.fires.has(gas),"street fire ignites fuel")
	arena.reset_encounter()
	await _ticks(3)
	can.position = oil.position+Vector3(0,0,1)
	sim.ignite(oil)
	await _ticks(12)
	_check(sim.fires.has(can),"burn propagates")
	arena.reset_encounter()
	await _ticks(6)
	arena.walkers[0].position = oil.position+Vector3(-1,-.4,.7)
	arena.walkers[1].position = oil.position+Vector3(-1,-.4,-.7)
	sim.ignite(oil)
	sim.fires[oil].age = sim.FUSE-.01
	await _ticks(8)
	_check(cone.linear_velocity.length()>1 or cone.position.y>.65,"shockwave")
	_check(arena.down>=2 and arena.falls.size()>=2,"blast kills and launches both rigs")
	for r in arena.falls:
		_check(r.bodies.size()==11 and r.bodies[0].linear_velocity.length()>1,"articulated airborne")
	for i in range(2,11):
		arena.walkers[i].take_hit(100,Vector3(4,5,1))
	await _ticks(4)
	_check(arena.falls.size()==arena.MAX_FALLS,"cap active bodies")
	await _ticks(340)
	_check(arena.falls.filter(func(r): return is_instance_valid(r)).is_empty(),"retire physics")
	_check(arena.walkers[0].death>=1 and arena.walkers[1].death>=1,"retain final pose")
	arena.reset_encounter()
	await _ticks(50)
	arena.hands.trigger()
	await _ticks(3)
	_check(arena.has_node("Marks/Blood"),"projected stain")
	for i in 70:
		arena.Impacts._mark(arena,Vector3(i,0,0),Vector3.UP,false)
	_check(arena.get_node("Marks").get_child_count()==64,"bounded decal count")
	print("STREET FX   ",checks," checks   ",failures," failed")
	quit(1 if failures else 0)
