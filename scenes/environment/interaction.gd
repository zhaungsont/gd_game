extends "../encounter/encounter.gd"
## A single active shop cluster. Crossing its boundary suspends local time.
const SHOP := Vector3(-12,0,-8)
const RADIUS := 32.0
const REACH := 3.2
const BURN := 10.0
const BOTTLE_DELAY := 3.0
const BURST_RANGE := 4.0
var surfaces := preload("surface_fire.gd").new()
const SPREAD := 1.55
const ENTRY := Vector3(-20.1,0.02,-2.8)
var fx := preload("shop_fx.gd").new()
var windows: Array = []
var crates: Array = []
var bottles: Array = []
var door: StaticBody3D
var gate: StaticBody3D
var shutter: StaticBody3D
var alarm_light: OmniLight3D
var alarm_time := 0.0
var alarm_used := false
var siren: AudioStreamPlayer3D
var burning := {}
var held: RigidBody3D
var prompt := ""
var nearby := true
var alert := false
var _return_point := ENTRY
var _return_yaw := 0.0
var _rebake := false
var _injury := 0.0
var _use := false
var _throw := false

func _ready() -> void:
	if OS.get_cmdline_user_args().has("--trial-benchmark"):
		set_physics_process(false)
		set_process(false)
		get_tree().change_scene_to_file.call_deferred("res://scenes/encounter/range.tscn")
		return
	interactive_shops = true
	population = 3
	super()
	world_hit.connect(_hit)
	for item in bottles:
		item.contact_monitor = true
		item.max_contacts_reported = 4
		item.body_entered.connect(_impact.bind(item))
	hud.notice("Find a way through both shops",3.0)

func reset_street() -> void:
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	player.reset_at(ENTRY,-0.19)
	player.camera.make_current()

func _obstacles() -> void:
	preload("fixtures.gd").new().build(self)
	add_child(surfaces)
	surfaces.setup(crates+bottles+[player],_allows_fire,BURN)

func _allows_fire(point: Vector3) -> bool:
	return not sheltered(point) and point.distance_to(SHOP)<=RADIUS

func reset_encounter() -> void:
	super()
	for i in walkers.size():
		var actor = walkers[i]
		actor.position = Vector3(-5+i*2.6,0.02,-1.5+i*1.4)
		actor.home = actor.position
		actor.collision_mask |= 8
		actor.pose.rotation.y = PI/2

func sheltered(point: Vector3) -> bool:
	return point.x <= -32 and absf(point.z)<2.59 and point.y < 2.9

func valid_actor(actor: Node3D) -> bool:
	return super(actor) and not sheltered(actor.position)

func contact(victim: Node3D) -> void:
	if not sheltered(victim.position):
		super(victim)

func noise(where: Vector3, kind: String, radius: float) -> void:
	if not nearby:
		return
	super(where,kind,radius)
	for actor in walkers:
		if actor.hp > 0 and actor.memory > 0:
			alert = true
			break

func _input(event: InputEvent) -> void:
	if held and event is InputEventMouseButton:
		if not get_tree().paused and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_throw = true
		get_viewport().set_input_as_handled()
	else:
		super(event)

func _physics_process(delta: float) -> void:
	_set_nearby(player.position.distance_to(SHOP) <= RADIUS)
	super(delta)
	if not nearby:
		active = false
		if held:
			_follow()
			if _throw or _use:
				_release(_throw)
		prompt = "E   Put down" if held else "T   Return to the shops"
		_use = false
		_throw = false
		return
	# A toss can graze another prop or the sill before reaching a pane.
	for item in bottles:
		if item.get_meta("flight",0.0)>0:
			item.set_meta("flight",item.get_meta("flight")-delta)
	if not alert:
		for actor in walkers:
			if actor.position.distance_to(player.position)<6.5 or actor.hp < 100:
				alert = true
	active = active and alert
	prompt = ""
	if player.hp > 0:
		if held:
			_follow()
			prompt = "LMB   Toss      E   Put down"
			if _throw or _use:
				_release(_throw)
		else:
			var focus := _target()
			if focus:
				prompt = _hint(focus)
				if _use:
					_interact(focus)
	_throw = false
	_use = false
	_tick_alarm(delta)
	_tick_fire(delta)
	if _rebake:
		_build_navigation()
		_rebake = false

func _target() -> Node3D:
	var eye: Vector3 = player.camera.global_position
	var hit: Dictionary = player._ray(eye,eye-player.camera.global_basis.z*REACH)
	if hit and hit.collider.has_meta("action"):
		return hit.collider
	return null

func _hint(body: Node3D) -> String:
	match body.get_meta("action"):
		"glass":
			return "E   Break glass    /    ALARM" if body.get_meta("alarm") and not alarm_used else "E   Break glass"
		"shutter": return "Ctrl   Crouch under      E   Raise shutter"
		"door": return "E   Open shop"
		"gate": return "E   Break through to next shop"
		"crate":
			if burning.has(body):
				return "Burning    %.1f s" % (BURN-burning[body].age)
			return "E   Start fire test"
		"carry":
			if burning.has(body):
				return "Burning    %.1f s" % (BOTTLE_DELAY-burning[body].age)
			return "E   Pick up red bottle"
	return ""

func _interact(body: Node3D) -> void:
	match body.get_meta("action"):
		"carry":
			if burning.has(body) or not body.visible:
				return
			held = body
			held.set_meta("flight",0.0)
			held.freeze = true
			held.collision_mask = 0
			held.collision_layer = 0
			hands.focus(false)
			hands.hide()
			_follow()
		"door","shutter","gate","glass": _open(body)
		"crate": ignite(body)

func _hit(body: Node3D) -> void:
	if not nearby:
		return
	match body.get_meta("action",""):
		"gate","glass": _open(body)
		"crate","carry": ignite(body)

func _impact(other: Node, item: RigidBody3D) -> void:
	if nearby and other.get_meta("action","") == "glass" and item.get_meta("flight",0.0)>0:
		_open.call_deferred(other)

func _follow() -> void:
	# Sweep the prop's own hull to keep it on the player's side of a wall.
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = held.get_child(0).shape
	var origin: Vector3 = player.camera.global_position
	origin.y = clampf(origin.y,player.position.y+0.53,player.position.y+1.25)
	query.transform = Transform3D(Basis.IDENTITY,origin)
	query.motion = player.camera.global_basis*Vector3(0.32,-0.09,-1.06)
	query.exclude = [player.get_rid(),held.get_rid()]
	query.collision_mask = 3
	var fraction := get_world_3d().direct_space_state.cast_motion(query)
	held.global_transform = Transform3D(Basis.IDENTITY,origin+query.motion*maxf(0,fraction[0]-0.025))

func _release(toss: bool) -> void:
	if held.position.distance_to(Vector3(player.position.x,held.position.y,player.position.z))<0.55:
		hud.notice("Step back to put this down",1)
		return
	held.freeze = false
	held.collision_layer = 1
	held.collision_mask = 3
	held.sleeping = false
	held.linear_velocity = -player.camera.global_basis.z*8+Vector3.UP*2.1 if toss else Vector3.ZERO
	held.angular_velocity = Vector3(3,0,2) if toss else Vector3.ZERO
	held.set_meta("flight",1.25 if toss else 0.0)
	held = null
	hands.show()

func _open(body: StaticBody3D) -> void:
	if not body.visible or not body.collision_layer:
		return
	var kind: String = body.get_meta("action")
	body.collision_layer = 0
	body.collision_mask = 0
	body.get_child(0).disabled = true
	_rebake = true
	fx.sound(self,body.position,"glass" if kind=="glass" else "metal")
	if kind in ["door","shutter"]:
		var tween := body.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if kind == "door":
			for leaf in body.get_children():
				if not leaf is CollisionShape3D:
					tween.tween_property(leaf,"position:x",leaf.position.x*3.0,0.38)
					tween.tween_property(leaf,"position:z",-0.27,0.12)
		else:
			tween.tween_property(body,"position:y",body.position.y+2.2,0.45)
		tween.chain().tween_callback(body.hide)
		return
	fx.fragments(self,body)
	body.hide()
	if kind == "gate":
		hud.notice("Shortcut open   /   Both shops connected",2.5)
	elif body.get_meta("alarm") and not alarm_used:
		alarm_used = true
		alarm_time = 6
		siren = fx.sound(self,alarm_light.position,"alarm")
		noise(alarm_light.position,"alarm",36)
		hud.notice("Alarm   /   Zombies approaching",2.5)
	else:
		noise(body.position,"glass",5)
		hud.notice("Move up to the sill and press Space",1.9)

func _tick_alarm(delta: float) -> void:
	if alarm_time <= 0:
		return
	alarm_time = maxf(0,alarm_time-delta)
	alarm_light.light_energy = 7 if sin(alarm_time*16)>0 else 0
	if alarm_time == 0 and is_instance_valid(siren):
		siren.queue_free()

func ignite(body: Node3D) -> void:
	if not nearby or body.has_meta("spent") or sheltered(body.position) or not body.visible:
		return
	if body is Walker and body.hp <= 0:
		return
	body.set_meta("spent",true)
	burning[body] = {"age":0.0,"effect":fx.flame(body),"last_seed":Vector3.INF}

func _touches(body: Node3D, other: Node3D) -> bool:
	if body == other or sheltered(other.position):
		return false
	var start := _fire_point(body)
	var end := _fire_point(other)
	if start.distance_squared_to(end)>SPREAD*SPREAD:
		return false
	var query := PhysicsRayQueryParameters3D.create(start,end,1,[body.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == other

func _fire_point(body: Node3D) -> Vector3:
	if body is Walker or body == player:
		return body.position+Vector3.UP*0.7
	if body is RigidBody3D:
		return body.position
	return body.position+Vector3.UP*0.34

func _hurt_player(amount: int) -> void:
	if player.hp > 0 and not sheltered(player.position):
		player.hp = maxi(0,player.hp-amount)
		player.hurt_flash = 0.7
		player.cue.emit("hurt")

func _burst_reaches(origin: Vector3, target: Node3D) -> bool:
	var point := _fire_point(target)
	if sheltered(target.position) or point.distance_squared_to(origin)>BURST_RANGE*BURST_RANGE:
		return false
	var query := PhysicsRayQueryParameters3D.create(origin,point,1 | 8)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == target

func _explode(body: RigidBody3D) -> void:
	var at := body.global_position
	if held == body:
		held = null
		hands.show()
	body.hide()
	body.collision_layer = 0
	body.collision_mask = 0
	body.freeze = true
	body.get_child(0).disabled = true
	fx.burst(self,at)
	surfaces.seed_blast(at)
	noise(at,"explosion",36)
	# Resolve all visibility against the same intact layout before breaking glass.
	if _burst_reaches(at,player):
		_hurt_player(45)
	for actor in walkers:
		if actor.hp > 0 and _burst_reaches(at,actor):
			actor.take_hit(100)
	for crate in crates:
		if crate.visible and _burst_reaches(at,crate):
			ignite(crate)
	var broken := []
	for target in windows+[gate]:
		if target.visible and _burst_reaches(at,target):
			broken.append(target)
	for target in broken:
		_open(target)

func _tick_fire(delta: float) -> void:
	_injury = maxf(0,_injury-delta)
	for body in burning.keys():
		var fire: Dictionary = burning[body]
		var age: float = fire.age+delta
		fire.age = age
		var bottle := body is RigidBody3D
		var duration := BOTTLE_DELAY if bottle else BURN
		if age >= duration-0.00001 or sheltered(body.position):
			fire.effect.queue_free()
			burning.erase(body)
			if sheltered(body.position):
				body.remove_meta("spent")
			elif bottle:
				_explode(body)
			elif body in crates:
				body.hide()
				body.collision_layer = 0
				body.get_child(0).disabled = true
				_rebake = true
			continue
		fx.animate(fire.effect,age)
		if _injury <= 0 and player.hp > 0 and _touches(body,player):
			_injury = 1
			_hurt_player(10)
		if age < 0.75:
			continue
		if body.position.distance_squared_to(fire.last_seed)>1.0:
			surfaces.seed_at(body.position)
			fire.last_seed = body.position
		if body is Walker and int(age) > int(age-delta):
			body.take_hit(12)
		for candidate in crates+walkers+bottles:
			if not candidate.has_meta("spent") and _touches(body,candidate):
				ignite(candidate)
		if gate.visible and _touches(body,gate):
			_open(gate)

	surfaces.advance(delta)
	if surfaces.patches.is_empty():
		return
	if _injury <= 0 and player.hp > 0 and surfaces.touches(player):
		_injury = 1
		_hurt_player(10)
	for candidate in crates+walkers+bottles:
		if not candidate.has_meta("spent") and surfaces.touches(candidate):
			ignite(candidate)

func travel() -> void:
	if player.state in ["VAULT","CLIMB"]:
		return
	if held or player.hp <= 0:
		hud.notice("Put down the delivery first" if held else "Q   Reset",1.5)
		return
	if nearby:
		_return_point = player.position
		_return_yaw = player.rotation.y
		player.global_position = Vector3(29,0.04,0)
		player.rotation.y = PI/2
	else:
		player.global_position = _return_point
		player.rotation.y = _return_yaw
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()

func _set_nearby(value: bool) -> void:
	if nearby == value:
		return
	nearby = value
	surfaces.visible = nearby
	if held:
		_release(false)
	for actor in walkers:
		actor.set_physics_process(nearby and actor.death<1)
	for item in bottles:
		if item == held or not item.visible:
			continue
		if not nearby:
			item.set_meta("motion",[item.linear_velocity,item.angular_velocity])
			item.freeze = true
		else:
			item.freeze = false
			if item.has_meta("motion"):
				item.linear_velocity = item.get_meta("motion")[0]
				item.angular_velocity = item.get_meta("motion")[1]
				item.remove_meta("motion")
	for fire in burning.values():
		fire.effect.visible = nearby
		var crackle = fire.effect.get_meta("sound",false)
		if crackle and is_instance_valid(crackle):
			crackle.stream_paused = not nearby
	if is_instance_valid(siren):
		siren.stream_paused = not nearby
	alarm_light.visible = nearby
