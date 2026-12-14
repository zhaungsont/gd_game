extends CharacterBody3D
## Sluggish street actor. Visual targets lock before audio investigations.
const Pose := preload("walker_pose.gd")
const MEMORY := 10.0
const SIGHT := 25.0
var pose := Pose.new()
var nav := NavigationAgent3D.new()
var arena
var index := 0
var hp := 100
var state := "IDLE"
var reason := "quiet"
var target: Node3D
var last := Vector3.ZERO
var home := Vector3.ZERO
var memory := 0.0
var think := 0.0
var idle := 0.0
var attack := 0.0
var hurt := 0.0
var death := 0.0
var _turn := 0
var _destination := Vector3.INF
var _strike := false
var _avoid := Vector3.ZERO
var _animation_dt := 0.0
var _animation_travel := 0.0
var _body: CollisionShape3D
var _guest: Node3D
var _guest_clip: AnimationPlayer

func setup(owner_scene, id: int, point: Vector3, mesh: ArrayMesh) -> void:
	arena = owner_scene
	index = id
	name = "Walker%02d" % (id+1)
	position = point
	home = point
	collision_layer = 2
	collision_mask = 3
	floor_snap_length = 0.33
	_body = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.29
	capsule.height = 1.68
	_body.shape = capsule
	_body.position.y = 0.84
	add_child(_body)
	add_child(pose)
	pose.setup(mesh,id)
	pose.rotation.y = -PI/2
	for mesh_part in pose.find_children("*","MeshInstance3D",true,false): mesh_part.layers = 2
	add_child(nav)
	nav.path_desired_distance = 0.35
	nav.target_desired_distance = 0.44
	nav.path_max_distance = 1.4
	nav.radius = 0.31
	nav.height = 1.7
	nav.simplify_path = true
	nav.simplify_epsilon = 0.15
	idle = 1.4+0.37*(id%7)
	think = (id%6)*0.02

func dress(model: PackedScene) -> void:
	# The alternative pack has a single in-place animation. Keep the same
	# collision, facing, damage and navigation as the original walker.
	_guest = model.instantiate()
	for visual in pose.get_children():
		if visual is MeshInstance3D:
			visual.hide()
	pose.add_child(_guest)
	for mesh_part in _guest.find_children("*","MeshInstance3D",true,false): mesh_part.layers = 2
	_guest.scale = Vector3.ONE*0.465
	_guest_clip = _guest.find_children("*","AnimationPlayer",true,false)[0]
	var name_ := _guest_clip.get_animation_list()[0]
	_guest_clip.get_animation(name_).loop_mode = Animation.LOOP_LINEAR
	_guest_clip.play(name_)
	_guest_clip.seek(fmod(index*1.61,_guest_clip.current_animation_length),true)

func _clear(start: Vector3, end: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(start,end,1,[get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or hit.collider == arena.player or hit.collider == arena.beacon

func sees(candidate: Node3D) -> bool:
	if not arena.valid_actor(candidate):
		return false
	var diff := candidate.global_position-global_position
	var distance := diff.length()
	var limit := SIGHT
	if candidate == arena.player and arena.player.crouched:
		limit *= 0.52
	if distance > limit:
		return false
	if distance > 2.3 and pose.basis.z.dot(diff.normalized()) < 0.26:
		return false
	return _clear(global_position+Vector3.UP*1.45,arena.eye_of(candidate))

func hear(where: Vector3, kind: String, radius: float) -> void:
	if hp <= 0 or position.distance_to(where)>radius or sees(target):
		return
	if kind != "steps" and reason == "steps" and memory > 9.45:
		return
	target = null
	last = where
	reason = kind
	state = "SEARCH"
	memory = MEMORY
	idle = 0.0

func _sense() -> void:
	if not sees(target):
		target = null
		for candidate in arena.actors():
			if sees(candidate):
				target = candidate
				break
	if target:
		if state != "CHASE" and state != "STRIKE":
			arena.voice(self,"alert")
		last = target.global_position
		memory = MEMORY
		reason = "sight"
		state = "CHASE"
	elif memory > 0:
		if reason == "sight":
			reason = "last seen"
		state = "SEARCH"
	elif state == "SEARCH" or state == "CHASE" or state == "STRIKE":
		state = "IDLE"
		reason = "lost"
		idle = 1.6
	if state == "IDLE" and idle <= 0:
		_turn += 1
		last = home+Vector3(1.9*cos(index+_turn*2.2),0,1.65*sin(index+_turn*2.2))
		state = "WANDER"
		reason = "patrol"
		idle = 5.5
	if state == "WANDER" and (idle <= 0 or position.distance_to(last)<0.55):
		state = "IDLE"
		idle = 2.5
	if state != "IDLE" and last.distance_to(_destination)>0.36:
		_destination = last
		nav.target_position = last

func take_hit(amount: int, impulse := Vector3.ZERO) -> void:
	if hp == 0:
		return
	hp = maxi(0,hp-amount)
	hurt = 0.29
	arena.voice(self,"down" if hp == 0 else "hurt")
	if hp == 0:
		state = "DOWN"
		_body.set_deferred("disabled",true)
		arena.down += 1
		velocity = Vector3.ZERO
		target = null
		attack = 0
		if arena.has_method("start_fall") and arena.start_fall(self,impulse):
			set_physics_process(false)
	else:
		hear(arena.player.position,"impact",100)
		think = 0

func _physics_process(delta: float) -> void:
	if hp <= 0:
		death = minf(death+delta/0.79,1.0)
		if _guest:
			_guest_clip.pause()
			_guest.rotation.x = -smoothstep(0.0,1.0,death)*1.45
			_guest.position.y = death*0.19
		else:
			pose.animate(delta,0,0,0,death)
		if death >= 1:
			set_physics_process(false)
		return
	if not arena.active or arena.player.hp <= 0:
		return
	memory = maxf(0,memory-delta)
	idle -= delta
	think -= delta
	attack = maxf(0,attack-delta)
	hurt = maxf(0,hurt-delta)
	if think <= 0:
		think = 0.12
		_sense()
	var dir := Vector3.ZERO
	var pace := 0.7 if (state == "IDLE" or state == "WANDER") else 1.4
	if is_instance_valid(target) and position.distance_to(target.position) < 1.38 and sees(target):
		state = "STRIKE"
		if attack <= 0:
			attack = 1.55
			_strike = true
		elif _strike and attack <= 1.13:
			_strike = false
			arena.contact(target)
	elif state != "IDLE" and not nav.is_navigation_finished():
		dir = nav.get_next_path_position()-global_position
		dir.y = 0
		dir = dir.normalized()
		if attack < 1.13:
			_strike = false
	var look := dir
	if target:
		look = target.position-position
	if look.length_squared()>0.01:
		pose.rotation.y = lerp_angle(pose.rotation.y,atan2(look.x,look.z),minf(1,delta*6))
	# Neighbor offsets change slowly at shuffling speed. Interleave the
	# local queries while retaining 60 Hz collision and perception timers.
	var tick := Engine.get_physics_frames()+index
	if tick%3 == 0:
		_avoid = arena.separation(self)
	var flat := (dir+_avoid).limit_length(1.0)*pace
	if hurt > 0.12:
		flat *= 0.16
	velocity.x = flat.x
	velocity.z = flat.z
	velocity.y = -1.0 if is_on_floor() else velocity.y-18.0*delta
	var before := position
	move_and_slide()
	var distance := Vector2(position.x-before.x,position.z-before.z).length()
	if _guest:
		_guest.rotation.x = -0.32*hurt + 0.16*maxf(0,1-absf(attack-1.13)*3)
		_guest_clip.speed_scale = 1.2 if distance > 0.001 else 0.72
		return
	_animation_dt += delta
	_animation_travel += distance
	var camera := get_viewport().get_camera_3d()
	var stride := 1
	if camera:
		var dist := camera.global_position.distance_squared_to(global_position)
		if dist>36 and not camera.is_position_in_frustum(global_position+Vector3.UP):
			stride = 6
		elif dist>400:
			stride = 3
		elif dist>100:
			stride = 2
	if tick%stride == 0 or hurt > 0 or attack > 0:
		pose.animate(_animation_dt,_animation_travel/_animation_dt,maxf(0,1-absf(attack-1.13)*3),hurt/0.29,0)
		_animation_dt = 0
		_animation_travel = 0
