extends "../street/street.gd"
## The target course and live encounter share the actual street, controller and HUD.
signal world_hit(body: Node3D)
const Impacts := preload("res://scenes/encounter/impact.gd")
const Hands := preload("res://player/trial_view.gd")
const Walker := preload("walker.gd")
const Pose := preload("walker_pose.gd")
const START := Vector3(-29,0.02,0)
const SPAWNS := [
	Vector3(-23,0.02,0),Vector3(-18,0.02,-6.6),Vector3(-15,0.02,-2.1),
	Vector3(-8,0.02,2.4),Vector3(-21,0.02,6.6),Vector3(-18,0.02,-10),
	Vector3(-9,0.02,-6.6),Vector3(-6,0.02,-10),Vector3(-3,1.28,1),Vector3(3,0.02,-2)
]
@export var range_only := false
var hands := Hands.new()
var walkers: Array = []
var population := 1
var active := false
var down := 0
var score := 0
var shots := 0
var debug := false
var beacon: StaticBody3D
var beacon_hp := 0
var quiet := false
var region: NavigationRegion3D
var _skin: ArrayMesh
var _plates := {}
var _step := 0.0
var _audio := {}
var _last_voice := 0.0
var _time := 0.0
var _pending := false
var _cells := {}
var measuring := false

func _ready() -> void:
	measuring = OS.get_cmdline_user_args().has("--trial-benchmark")
	if measuring:
		range_only = false
		population = 0
	super()
	player.collision_mask = 3
	hud.layer = 2
	add_child(hands)
	hands.setup(player)
	hands.pulse.connect(func(): _pending = true)
	_obstacles()
	if range_only:
		for p in [Vector3(-23,1.62,0),Vector3(-18.6,1.42,-2.1),Vector3(-14,1.96,2.65)]:
			_plate(p)
	else:
		_skin = Pose.skin_mesh()
		_build_navigation()
		_audio = _make_voices()
		reset_encounter()
	hands.reset()
	if measuring:
		add_child(preload("benchmark.gd").new())
	hud.notice("RANGE   /   THREE TARGETS" if range_only else "ENCOUNTER    /    01",1.8)

func reset_street() -> void:
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	player.reset_at(START, -PI/2)
	player.camera.make_current()

func reset_encounter() -> void:
	Impacts.clear(self)
	for walker in walkers:
		walker.free()
	walkers.clear()
	_cells.clear()
	if is_instance_valid(beacon):
		beacon.free()
	beacon = null
	beacon_hp = 0
	_last_voice = 0
	_time = 0
	_step = 0
	_pending = false
	down = 0
	shots = 0
	score = 0
	reset_street()
	hands.reset()
	for plate in _plates:
		_plates[plate] = 0.0
		plate.visible = true
		plate.collision_layer = 4
	if not range_only:
		for id in population:
			var actor := Walker.new()
			add_child(actor)
			var spawn: Vector3 = SPAWNS[id % SPAWNS.size()]
			if measuring:
				var slot: int = (id*83)%210
				var desired := Vector3(-30+2*(slot%30),0.45,(-3+floori(slot/30.0))*0.84)
				spawn = NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,desired)+Vector3.UP*0.08
			actor.setup(self,id,spawn,_skin)
			walkers.append(actor)
	hud.notice("RESET",0.6)

func _obstacles() -> void:
	# Walkers must go around this divider. Both ends are open.
	box(Vector3(-19.7,0.465,0),Vector3(0.43,0.93,2.55),"bb562d",true)
	box(Vector3(-19.7,0.89,0),Vector3(0.45,0.067,2.56),"efe6ce")
	for i in 5:
		box(Vector3(-19.93,0.45,i*0.52-1.04),Vector3(0.012,0.44,0.18),"ecd6a7").rotation.x = 0.28
	# Solid blind corner by the shops.
	box(Vector3(-13.9,1.22,-2.44),Vector3(4.3,2.44,1.94),"4e666a",true)
	for i in 17:
		box(Vector3(-15.9+i*0.25,1.15,-1.45),Vector3(0.12,2.25,0.05),"395458")
	# Two staircases share the same continuous walking surfaces as the lab stairs.
	box(Vector3(-5,0.6,0),Vector3(3.2,1.2,3.8),"819193",true)
	for side in [-1.0,1.0]:
		for i in 6:
			var height := 0.20*(i+1)
			box(Vector3(-5+side*(4.35-i*0.5),height/2,0),Vector3(0.5,height,3.8),"b0b5ab" if i%2 else "9aa096")
		var ramp := box(Vector3(-5+side*3.1,0.5,0),Vector3(3.25,0.186,3.8),"919399",true)
		ramp.rotation.z = -side*atan(0.4)
		ramp.visible = false

func _plate(pos: Vector3) -> void:
	var plate := StaticBody3D.new()
	plate.collision_layer = 4
	add_child(plate)
	plate.position = pos
	var hitbox := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.54
	shape.height = 0.09
	hitbox.shape = shape
	hitbox.rotation.z = PI/2
	plate.add_child(hitbox)
	for i in 5:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.54-i*0.105
		disc.bottom_radius = disc.top_radius
		disc.height = 0.09
		disc.material = paint(["0e2029","eee7cf","172831","fff3d1","f05a2a"][i])
		var mesh := MeshInstance3D.new()
		mesh.mesh = disc
		mesh.rotation.z = PI/2
		mesh.position.x = -0.005*i
		plate.add_child(mesh)
	box(Vector3(pos.x+0.12,pos.y/2,pos.z),Vector3(0.1,pos.y,0.1),"2d3940")
	_plates[plate] = 0.0

func _build_navigation(source: Node3D = self, bounds := AABB(Vector3(-36,-0.6,-16.2),Vector3(72,3.6,32.4))) -> void:
	# Bake from the street's static collision proxies. Decorative details
	# and dynamic bodies never participate in the bake.
	var mesh := NavigationMesh.new()
	mesh.cell_size = 0.15
	mesh.cell_height = 0.10
	mesh.agent_radius = 0.30
	mesh.agent_height = 1.7
	mesh.agent_max_climb = 0.3
	mesh.agent_max_slope = 38
	mesh.filter_walkable_low_height_spans = true
	mesh.filter_baking_aabb = bounds
	var data := NavigationMeshSourceGeometryData3D.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = 1 | 8
	NavigationServer3D.parse_source_geometry_data(mesh,data,source)
	NavigationServer3D.bake_from_source_geometry_data(mesh,data)
	if not region:
		region = NavigationRegion3D.new()
		add_child(region)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map,mesh.cell_size)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map,mesh.cell_height)
	region.navigation_mesh = mesh

func actors() -> Array:
	return [player,beacon] if is_instance_valid(beacon) else [player]

func valid_actor(actor: Node3D) -> bool:
	return is_instance_valid(actor) and ((actor == player and player.hp>0) or (actor == beacon and beacon_hp>0))

func eye_of(actor: Node3D) -> Vector3:
	return player.camera.global_position if actor == player else actor.position+Vector3.UP*1.15

func place_beacon() -> void:
	if is_instance_valid(beacon):
		for walker in walkers:
			if walker.target == beacon:
				walker.target = null
		beacon.queue_free()
		beacon = null
		beacon_hp = 0
		return
	beacon = StaticBody3D.new()
	beacon.name = "StandIn"
	add_child(beacon)
	beacon.position = player.position
	beacon.add_collision_exception_with(player)
	var hitbox := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.42,1.28,0.42)
	hitbox.shape = shape
	hitbox.position.y = 0.64
	beacon.add_child(hitbox)
	box(Vector3(0,0.64,0),shape.size,"168f87",false,beacon)
	box(Vector3(0,1.18,0),Vector3(0.44,0.06,0.44),"d4ffee",false,beacon)
	beacon_hp = 100

func contact(victim: Node3D) -> void:
	if victim == player:
		if measuring:
			return
		player.hp = maxi(0,player.hp-15)
		player.hurt_flash = 1
		player.cue.emit("hurt")
	elif victim == beacon:
		beacon_hp -= 20
		if beacon_hp <= 0:
			place_beacon()

func noise(where: Vector3, kind: String, radius: float) -> void:
	for walker in walkers:
		walker.hear(where,kind,radius)

func _input(event: InputEvent) -> void:
	if get_tree().paused or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or not event is InputEventMouseButton:
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			hands.trigger()
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		hands.focus(event.pressed)
	else:
		return
	get_viewport().set_input_as_handled()

func _index_walkers() -> void:
	_cells.clear()
	for walker in walkers:
		if walker.hp > 0:
			var point: Vector3 = walker.position
			var key := Vector2i(floori(point.x),floori(point.z))
			if not _cells.has(key):
				_cells[key] = []
			_cells[key].append(walker)

func separation(actor) -> Vector3:
	var point: Vector3 = actor.position
	var key := Vector2i(floori(point.x),floori(point.z))
	var avoid := Vector3.ZERO
	for i in range(-1,2):
		for j in range(-1,2):
			var cell := key+Vector2i(i,j)
			if not _cells.has(cell):
				continue
			for other in _cells[cell]:
				if actor == other:
					continue
				var diff: Vector3 = point-other.position
				if diff.length_squared() < 0.81:
					diff.y = 0
					avoid += diff.normalized()*(0.9-diff.length())*2.4
	return avoid

func _physics_process(delta: float) -> void:
	_index_walkers()
	active = range_only or NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map) > 0
	_time += delta
	if _pending:
		_pending = false
		_resolve()
	for plate in _plates:
		if _plates[plate] > 0:
			_plates[plate] -= delta
			if _plates[plate] <= 0:
				plate.visible = true
				plate.collision_layer = 4
	if player.position.y < -2:
		reset_encounter()
	if player.hp <= 0:
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)
		return
	if not range_only and player.is_on_floor() and not player.crouched:
		_step += player.speed*delta
		if _step > 1.6:
			_step = 0
			noise(player.position,"steps",9.0 if player.sprinting else 5.0)

func _resolve() -> void:
	shots += 1
	var origin: Vector3 = player.camera.global_position
	var ray := PhysicsRayQueryParameters3D.create(origin,origin-player.camera.global_basis.z*85,7 | 16,[player.get_rid()])
	var result := get_world_3d().direct_space_state.intersect_ray(ray)
	if not quiet:
		noise(player.position,"report",30)
	if result.is_empty():
		return
	var entity = result.collider
	world_hit.emit(entity)
	if _plates.has(entity):
		_plates[entity] = 1.1
		entity.visible = false
		entity.collision_layer = 0
		score += 1
		hands.hit = 1
	elif entity is Walker:
		entity.take_hit(40,-player.camera.global_basis.z*1.32)
		hands.hit = 1
		score += 1
		hands.impact()
	_impact_at(entity,result.position,result.normal,-player.camera.global_basis.z)

func _impact_at(entity: Node3D, point: Vector3, normal: Vector3, dir: Vector3) -> void:
	Impacts.play(self,point,normal,entity is Walker,dir,entity is StaticBody3D and not _plates.has(entity))

func _make_voices() -> Dictionary:
	# Original temporary cues. Each actor plays them from its own 3D location.
	var sounds := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 1701
	for key in ["alert","hurt","down"]:
		var clip := AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 22050
		var n := 14332 if key == "alert" else (6700 if key == "hurt" else 19900)
		var samples := PackedByteArray()
		samples.resize(n*2)
		var breath := 0.0
		var phase := 0.0
		for i in n:
			var t := float(i)/n
			var envelope := sin(PI*t)*0.34
			var pitch := 95.0+24*sin(t*5)+5*sin(t*45)
			phase += TAU*pitch/22050
			breath = lerpf(breath,rng.randf_range(-1,1),0.16)
			var wave := 0.53*sin(phase)+0.22*sin(phase*2.04)+0.15*sin(phase*4.1)+0.49*breath
			samples.encode_s16(i*2,int(32760*envelope*wave))
		clip.data = samples
		sounds[key] = clip
	return sounds

func voice(walker, kind: String) -> void:
	if DisplayServer.get_name() == "headless" or (kind == "alert" and _last_voice > _time):
		return
	_last_voice = _time+0.3
	var speaker := AudioStreamPlayer3D.new()
	walker.add_child(speaker)
	speaker.stream = _audio[kind]
	speaker.unit_size = 4.0
	speaker.pitch_scale = 0.89+(walker.index%4)*0.075
	speaker.finished.connect(speaker.queue_free)
	speaker.play()
