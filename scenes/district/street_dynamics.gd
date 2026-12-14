extends Node3D
## Physical counterparts of the editable street kit. Reset the simulation in place.
const Wear := preload("effects/wear.gdshader")
const GRIME := preload("res://assets/materials/surfaceimperfections001/surfaceimperfections001_alpha.png")
const FX := preload("res://scenes/environment/shop_fx.gd")
const TYPES := {
	"oil_barrels":5.0, "propane":3.0, "jerry_can":2.0,
	"tires":7.0, "first_aid":1.0, "chip":.64, "cone":0.85, "full_cone":1.2, "bollard":1.5, "barrel":3.8, "drum":3.2,
	"tw_plastic_chair":1.1, "cardboard":1.8, "boxes":3.0, "parcel":1.1,
	"trash":2.4, "trash2":2.0, "bag":2.1, "bin":6.0, "barricade":5.2
}
const CARRY := ["oil_barrels","propane","jerry_can"]
const FUSE := 3.0
const BURN := 10.0
const CONTACT_RADIUS := 1.45
const HEAT_DISTANCE := 64.0
const FLAMMABLE := ["cardboard","boxes","parcel","bag","trash","trash2","tw_plastic_chair","tires"]
var surfaces := preload("res://scenes/environment/surface_fire.gd").new()
var kindling: Array[RigidBody3D] = []
var carriers := {}
var spent := {}
const REACH := 3.25
const BLAST := 6.5
var arena
var player
var props: Array[RigidBody3D] = []
var start := {}
var fires := {}
var heat: Array[Vector3] = []
var fuels: Array[RigidBody3D] = []
var transients := Node3D.new()
var fx := FX.new()
var held: RigidBody3D
var target: RigidBody3D
var live := true
var _action := ""
var _tick := 0.0
var _heat_damage := 0.0
var _wear := {}

func setup(site: Node3D, course: Node3D) -> void:
	arena = course
	player = course.player
	add_child(transients)
	add_child(surfaces)
	surfaces.setup([player],_allows_fire,BURN,_active_fire)
	for root in [site.get_node("Aftermath"),site.get_node("Outbreak"),site.get_node("LooseProps"),site.get_node("Cargo")]:
		for node in root.find_children("*","Node3D",true,false):
			if node is MeshInstance3D and node.get_parent().name=="StreetLitter" and node.name.begins_with("Chip"):
				_make(node,[node],"chip")
				continue
			var kind: String = node.scene_file_path.get_file().get_basename()
			if node.name=="Parcels": kind = "parcel"
			if kind=="garbage_bags": kind = "bag"
			if kind not in TYPES: continue
			var static_body = node.get_node_or_null("Solid")
			if static_body:
				static_body.collision_layer = 0
				static_body.collision_mask = 0
			var parts := []
			for mesh in node.find_children("*","MeshInstance3D",true,false):
				if not mesh.is_visible_in_tree(): continue
				if kind in ["tw_plastic_chair","bag","parcel"]:
					_make(node,[mesh],kind)
				else:
					parts.append(mesh)
			if not parts.is_empty(): _make(node,parts,kind)
	for flame in site.get_node("Outbreak/Effects").get_children():
		if flame.name.begins_with("Flame"):
			var pos: Vector3 = flame.global_position
			pos.y = .62
			heat.append(pos)

func _weather(part: MeshInstance3D, local_box: AABB) -> void:
	for i in part.mesh.get_surface_count():
		var src := part.get_active_material(i) as StandardMaterial3D
		if not src: continue
		var key := str(part.mesh.get_instance_id(),":",i)
		if not _wear.has(key):
			var mat := ShaderMaterial.new()
			mat.shader = Wear
			mat.set_shader_parameter("paint",src.albedo_texture)
			mat.set_shader_parameter("color",src.albedo_color)
			mat.set_shader_parameter("relief",src.normal_texture)
			mat.set_shader_parameter("dirt",GRIME)
			mat.set_shader_parameter("lower",local_box.position)
			mat.set_shader_parameter("span",local_box.size)
			mat.set_shader_parameter("seed",float(_wear.size())*.187)
			_wear[key] = mat
		part.material_override = null
		part.set_surface_override_material(i,_wear[key])

func _make(source: Node3D, parts: Array, kind: String) -> void:
	var frame := source.global_transform.orthonormalized()
	var box := AABB()
	for part in parts:
		var aabb: AABB = (frame.affine_inverse()*part.global_transform)*part.get_aabb()
		box = box.merge(aabb) if box.has_volume() else aabb
	var body := RigidBody3D.new()
	body.name = kind+"_"+str(props.size())
	body.set_meta("kind",kind)
	body.mass = TYPES[kind]
	body.collision_layer = 16 if kind=="chip" else 4
	body.collision_mask = 1 if kind=="chip" else 5
	body.continuous_cd = kind in CARRY or kind=="chip"
	body.angular_damp = .78
	body.linear_damp = .16
	body.can_sleep = true
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = .63
	body.physics_material_override.bounce = .14
	add_child(body)
	if kind=="chip": body.add_collision_exception_with(player)
	if kind in CARRY: fuels.append(body)
	if kind in FLAMMABLE: kindling.append(body)
	body.global_transform = Transform3D(frame.basis,frame*box.get_center())
	var hull := CollisionShape3D.new()
	if kind in ["oil_barrels","propane","drum","barrel","bin","bollard"]:
		var cylinder := CylinderShape3D.new()
		cylinder.radius = maxf(box.size.x,box.size.z)*(.44 if kind=="drum" else .493)
		cylinder.height = box.size.y
		hull.shape = cylinder
	elif kind in ["cone","full_cone"]:
		var taper := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for corner in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]:
			pts.append(Vector3(corner.x,-1,corner.y)*box.size*.5)
			pts.append(Vector3(corner.x,-.86,corner.y)*box.size*.5)
			pts.append(Vector3(corner.x*.17,1,corner.y*.17)*box.size*.5)
		taper.points = pts
		hull.shape = taper
	else:
		var block := BoxShape3D.new()
		block.size = box.size*Vector3(.94,1,.94)
		hull.shape = block
	body.add_child(hull)
	for part in parts:
		var visual := MeshInstance3D.new()
		visual.mesh = part.mesh
		visual.material_override = part.material_override
		for i in part.mesh.get_surface_count():
			visual.set_surface_override_material(i,part.get_surface_override_material(i))
		body.add_child(visual)
		visual.global_transform = part.global_transform
		visual.visibility_range_end = 55
		visual.layers = 4
		if kind in ["cone","full_cone","drum","barrel","barricade","bollard","tw_plastic_chair"]:
			_weather(visual,visual.get_aabb())
		part.hide()
	props.append(body)
	start[body] = body.global_transform

func reset() -> void:
	held = null
	target = null
	_action = ""
	_tick = 0
	_heat_damage = 0
	for child in transients.get_children(): child.free()
	surfaces.clear()
	for info in carriers.values():
		if is_instance_valid(info.effect): info.effect.free()
	carriers.clear()
	spent.clear()
	for info in fires.values(): info.effect.free()
	fires.clear()
	for body in props:
		body.visible = true
		body.freeze = not live
		body.global_transform = start[body]
		var chip: bool = body.get_meta("kind")=="chip"
		body.collision_layer = 16 if chip else 4
		body.collision_mask = 1 if chip else 5
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.sleeping = true
		body.set_meta("motion",[Vector3.ZERO,Vector3.ZERO,true])

func set_live(value: bool) -> void:
	if not value and held: _release(false,true)
	surfaces.visible = value
	for body in fires: _show_fire(fires[body].effect,value and _active_fire(body.position))
	for body in carriers: _show_fire(carriers[body].effect,value and _active_fire(body.position))
	transients.visible = value
	transients.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
	live = value
	_action = ""
	for body in props:
		if not body.visible: continue
		if not value and not body.freeze:
			body.set_meta("motion",[body.linear_velocity,body.angular_velocity,body.sleeping])
			body.freeze = true
		elif value and body.freeze:
			body.freeze = false
			var v = body.get_meta("motion",[Vector3.ZERO,Vector3.ZERO,true])
			body.linear_velocity = v[0]
			body.angular_velocity = v[1]
			body.sleeping = v[2]
	set_physics_process(value)

func request(action: String) -> void:
	if live and player.hp>0: _action = action

func _aim() -> RigidBody3D:
	var p: Vector3 = player.camera.global_position
	var to: Vector3 = p-player.camera.global_basis.z*REACH
	var ray := PhysicsRayQueryParameters3D.create(p,to,7,[player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and hit.collider in start and hit.collider.get_meta("kind") in CARRY:
		return hit.collider
	return null

func _follow() -> void:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = held.get_child(0).shape
	var origin: Vector3 = player.camera.global_position
	origin.y = minf(origin.y,player.position.y+1.26)
	q.transform = Transform3D(Basis.IDENTITY,origin)
	q.motion = player.camera.global_basis*Vector3(.34,-.09,-1.12)
	q.exclude = [held.get_rid(),player.get_rid()]
	q.collision_mask = 7
	var travel := get_world_3d().direct_space_state.cast_motion(q)
	held.global_transform = Transform3D(Basis.IDENTITY,origin+q.motion*maxf(0,travel[0]-.03))

func _release(toss: bool, forced := false) -> void:
	if not forced and Vector2(held.position.x-player.position.x,held.position.z-player.position.z).length()<.58:
		return
	held.freeze = false
	held.collision_layer = 4
	held.collision_mask = 5
	held.sleeping = false
	held.linear_velocity = -player.camera.global_basis.z*8+Vector3.UP*2.3 if toss else Vector3.ZERO
	held.angular_velocity = Vector3(2,1,2.5) if toss else Vector3.ZERO
	held = null
	arena.hands.show()

func _physics_process(delta: float) -> void:
	if not arena.live: return
	target = null if held else _aim()
	if held:
		_follow()
		if player.hp<=0: _release(false,true)
		elif _action!="": _release(_action=="throw")
	elif _action=="use" and target and arena.hands.reload_time<0:
		held = target
		held.freeze = true
		held.collision_layer = 0
		held.collision_mask = 0
		arena.release_buttons()
		arena.hands.hide()
		_follow()
	_action = ""
	_tick -= delta
	var check_heat := _tick<=0
	_heat_damage = maxf(_heat_damage-delta,0)
	if check_heat:
		_tick = .12
		for obj in fuels:
			if not obj.visible or fires.has(obj) or not _active_fire(obj.position): continue
			for pos in heat:
				if pos.distance_squared_to(obj.position)<1.45:
					ignite(obj)
					break
	for obj in fires.keys():
		var entry: Dictionary = fires[obj]
		var active := _active_fire(obj.position)
		_show_fire(entry.effect,active)
		if not active: continue
		entry.age += delta
		if entry.age>=FUSE:
			entry.effect.queue_free()
			fires.erase(obj)
			_burst(obj)
		else:
			fx.animate(entry.effect,entry.age)
			if player.hp>0 and _heat_damage==0 and player.position.distance_to(obj.position)<1.35 and _clear(obj.position,player.position+Vector3.UP*.6):
				_hurt(5)
				_heat_damage = .6
			if check_heat:
				for other in fuels:
					if other!=obj and _near(obj.position,other.position):
						ignite(other)
	surfaces.advance(delta)
	_tick_carriers(delta,check_heat)
	if check_heat and not surfaces.patches.is_empty():
		_check_surfaces()

func _active_fire(point: Vector3) -> bool:
	return point.distance_squared_to(player.global_position)<=HEAT_DISTANCE*HEAT_DISTANCE

func _allows_fire(_point: Vector3) -> bool:
	# The current district study is entirely outdoors. The shop trial supplies
	# its own protected-area predicate to the same surface simulation.
	return true

func _show_fire(effect: Node3D, value: bool) -> void:
	if effect.visible==value: return
	effect.visible = value
	if effect.has_meta("sound"): effect.get_meta("sound").stream_paused = not value

func _near(a: Vector3, b: Vector3) -> bool:
	return a.distance_squared_to(b)<=CONTACT_RADIUS*CONTACT_RADIUS and _clear(a,b)

func _check_surfaces() -> void:
	if player.hp>0 and _heat_damage<=0 and surfaces.touches(player):
		_hurt(10)
		_heat_damage = 1.0
	for body in fuels:
		if body.visible and not fires.has(body) and surfaces.touches(body): ignite(body)
	for item in kindling:
		if not spent.has(item) and surfaces.touches(item): _catch(item)
	for walker in arena.walkers:
		if walker.hp>0 and not spent.has(walker) and surfaces.touches(walker): _catch(walker)

func _catch(body: Node3D) -> void:
	if spent.has(body) or not body.visible or not _active_fire(body.position): return
	if body is CharacterBody3D and body.hp<=0: return
	spent[body] = true
	carriers[body] = {"effect":fx.flame(body,false),"age":0.0,"last":body.position}

func _tick_carriers(delta: float, check_heat: bool) -> void:
	for body in carriers.keys():
		var entry: Dictionary = carriers[body]
		var actor := body is CharacterBody3D
		var active := _active_fire(body.position)
		_show_fire(entry.effect,active)
		if not active: continue
		var before: float = entry.age
		entry.age += delta
		if actor and body.hp>0 and int(entry.age)>int(before): body.take_hit(12)
		if entry.age>=BURN or (actor and body.hp<=0):
			entry.effect.queue_free()
			carriers.erase(body)
			continue
		fx.animate(entry.effect,entry.age)
		if not check_heat or entry.age<.75: continue
		if body.position.distance_squared_to(entry.last)>1.0:
			surfaces.seed_at(body.position)
			entry.last = body.position
		var center: Vector3 = body.position+Vector3.UP*.65 if actor else body.position
		if player.hp>0 and _heat_damage<=0 and _near(center,player.position+Vector3.UP*.65):
			_hurt(10)
			_heat_damage = 1.0
		for fuel in fuels:
			if fuel.visible and not fires.has(fuel) and _near(center,fuel.position): ignite(fuel)
		for walker in arena.walkers:
			if walker.hp>0 and not spent.has(walker) and _near(center,walker.position+Vector3.UP*.65):
				_catch(walker)
		for item in kindling:
			if not spent.has(item) and _near(center,item.position): _catch(item)

func hit(body: RigidBody3D, point: Vector3, dir: Vector3) -> void:
	if body not in start: return
	body.apply_impulse(dir*1.78+Vector3.UP*.39,point-body.global_position)
	ignite(body)

func ignite(body: RigidBody3D) -> void:
	if body.visible and not fires.has(body) and body.get_meta("kind") in CARRY:
		fires[body] = {"effect":fx.flame(body),"age":0.0}

func _hurt(damage: int) -> void:
	player.hp = maxi(player.hp-damage,0)
	player.hurt_flash = 1
	player.cue.emit("hurt")

func _clear(origin: Vector3, dest: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(origin,dest,1,[player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _burst(body: RigidBody3D) -> void:
	var p := body.global_position
	if held==body:
		held = null
		arena.hands.show()
	body.hide()
	body.collision_layer = 0
	body.collision_mask = 0
	body.freeze = true
	fx.burst(transients,p)
	var patch := surfaces.seed_blast(p)
	if patch and not patch.has_node("Glow"):
		# One local light per blast site, never one light per tile.
		var glow := OmniLight3D.new()
		glow.name = "Glow"
		glow.light_color = Color("ff7026")
		glow.omni_range = 4.6
		glow.light_energy = 2.15
		glow.position.y = .65
		patch.add_child(glow)
	arena.noise(p,"explosion",36)
	var eye: Vector3 = player.position+Vector3.UP*.88
	if eye.distance_to(p)<4 and _clear(p,eye): _hurt(45)
	for prop in props:
		if not prop.visible: continue
		var v: Vector3 = prop.global_position-p
		if v.length()>BLAST or not _clear(p,prop.position): continue
		if v.length()<3.1: ignite(prop)
		if prop==held: continue
		var force := (1.0-v.length()/BLAST)*9.5
		prop.apply_central_impulse((v.normalized()+Vector3.UP*.85).normalized()*force*sqrt(prop.mass))
		if prop.get_meta("kind")!="chip":
			prop.apply_torque_impulse(Vector3(.11,.035,-.08)*force)
	for walker in arena.walkers:
		if walker.hp<=0: continue
		var v: Vector3 = walker.position+Vector3.UP*.9-p
		if v.length()>BLAST or not _clear(p,p+v): continue
		var launch := (v.normalized()+Vector3.UP*.66).normalized()*(11-v.length())
		walker.take_hit(100 if v.length()<4.5 else 48,launch)
