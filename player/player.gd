extends CharacterBody3D
## Feet are the origin. Traversal requires free space both above and beyond the lip.
signal landed(distance: float, damage: int)
signal cue(kind: String)
signal ping(point: Vector3, normal: Vector3, distance: float)

@export_group("Travel")
@export var run_speed := 6.0
@export var sprint_speed := 9.0
@export var walk_speed := 2.8
@export var crouch_speed := 1.6
@export var accel_time := 0.25
@export var brake_time := 0.18
@export var jump_height := 1.0
@export var gravity := 20.0
@export var vault_time := 0.45
@export var climb_time := 0.85
@export_group("Endurance")
@export var drain := 12.5
@export var regen := 20.0
@export var recovery_delay := 1.0
@export_group("Camera")
@export var sensitivity := 0.11
@export var bob := 0.012
@export var field_of_view := 76.0

const STANDING := 1.8
const CROUCHED := 1.12
const RADIUS := 0.32
const MAX_CLIMB := 1.8
const MAX_VAULT := 1.1
const JUMP_GRACE := 0.1
@onready var collider: CollisionShape3D = $Collider
@onready var eye: Node3D = $Eye
@onready var camera: Camera3D = $Eye/Camera
var hp := 100
var stamina := 100.0
var recovery := 0.0
var exhausted := false
var crouched := false
var sprinting := false
var state := "IDLE"
var speed := 0.0
var travel := 0.0
var hint := ""
var action_flash := 0.0
var hurt_flash := 0.0
var _pitch := 0.0
var _eye_y := 1.62
var _step := 0.0
var _dip := 0.0
var _buffer := 0.0
var _coyote := 0.0
var _peak := 0.0
var _traversal: Array[Vector3] = []
var _elapsed := 0.0
var _duration := 0.0
var _check_shape := CapsuleShape3D.new()

func _ready() -> void:
	_check_shape.radius = RADIUS
	_check_shape.height = STANDING
	_peak = global_position.y

func reset_at(pos: Vector3, yaw := 0.0) -> void:
	_traversal.clear()
	velocity = Vector3.ZERO
	global_position = pos
	rotation.y = yaw
	_pitch = 0
	eye.rotation.x = 0
	_peak = pos.y
	_step = 0
	_dip = 0
	_eye_y = STANDING - 0.18
	eye.position.y = _eye_y
	_set_crouch(false)
	exhausted = false
	sprinting = false
	state = "IDLE"
	hp = 100
	stamina = 100
	travel = 0
	recovery = 0
	speed = 0
	_buffer = 0
	_coyote = 0
	action_flash = 0
	hurt_flash = 0
	hint = ""
	reset_physics_interpolation()

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		rotate_y(-deg_to_rad(event.screen_relative.x * sensitivity))
		_pitch = clampf(_pitch - deg_to_rad(event.screen_relative.y * sensitivity), -1.49, 1.49)
		eye.rotation.x = _pitch
	if event.is_action_pressed("move_jump"):
		request_jump()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_probe()

func request_jump() -> void:
	_buffer = JUMP_GRACE

func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(a, b, collision_mask, [get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query)

func _probe() -> void:
	var origin := camera.global_position
	var hit := _ray(origin, origin - camera.global_basis.z * 100)
	action_flash = 1
	cue.emit("ping")
	if not hit.is_empty():
		ping.emit(hit.position, hit.normal, origin.distance_to(hit.position))

func _room(feet: Vector3) -> bool:
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = _check_shape
	params.transform = Transform3D(Basis.IDENTITY, feet + Vector3.UP * (STANDING * 0.5 + 0.015))
	params.exclude = [get_rid()]
	params.collision_mask = collision_mask
	return get_world_3d().direct_space_state.intersect_shape(params, 1).is_empty()

func _set_crouch(value: bool) -> void:
	crouched = value
	var height := CROUCHED if value else STANDING
	collider.shape.height = height
	collider.position.y = height / 2.0

# Inspect the near face, measure its lip and check the entire swept path.
# A thin hurdle gets a far-side landing. A deeper obstacle gets a top landing.
func _path() -> Array[Vector3]:
	var forward := -global_basis.z
	var foot := global_position
	var chest := foot + Vector3.UP * 0.42
	var face := _ray(chest, chest + forward * 1.18)
	if face.is_empty() or face.normal.dot(-forward) < 0.78:
		return []
	var depth := chest.distance_to(face.position)
	var top_probe := foot + forward * (depth + 0.10)
	var top := _ray(top_probe + Vector3.UP * (MAX_CLIMB + 0.08), top_probe)
	if top.is_empty() or top.normal.y < 0.95:
		return []
	var rise: float = top.position.y - foot.y
	if rise < 0.43 or rise > MAX_CLIMB + 0.005:
		return []
	var vault := rise <= MAX_VAULT + 0.005
	var above := foot + Vector3.UP * (rise + 0.08)
	var across := above + forward * (depth + (1.12 if vault else 0.43))
	var floor_hit := _ray(across, across - Vector3.UP * (rise + 0.38))
	if floor_hit.is_empty() or floor_hit.normal.y < 0.9:
		return []
	var end: Vector3 = floor_hit.position + Vector3.UP * 0.008
	for leg in [[foot, above], [above, across], [across, end]]:
		if test_move(Transform3D(global_basis, leg[0]), leg[1] - leg[0]):
			return []
	if not _room(end):
		return []
	return [foot, above, across, end]

func _traverse(delta: float) -> void:
	_elapsed += delta
	var t := minf(1.0, _elapsed / _duration)
	var final_drop := _traversal[2].y - _traversal[3].y
	var over := 0.70 if final_drop > 0.25 else 0.92
	var target: Vector3
	if t < 0.40:
		target = _traversal[0].lerp(_traversal[1], smoothstep(0, 0.40, t))
	elif t < over:
		target = _traversal[1].lerp(_traversal[2], smoothstep(0.40, over, t))
	else:
		target = _traversal[2].lerp(_traversal[3], smoothstep(over, 1, t))
	var hit := move_and_collide(target - global_position)
	_peak = global_position.y
	if hit or t >= 1:
		_traversal.clear()
		_buffer = 0
		cue.emit("step")

func _endurance(delta: float) -> void:
	if sprinting:
		recovery = recovery_delay
		stamina = maxf(0, stamina - drain * delta)
		if stamina <= 0.001:
			stamina = 0
			exhausted = true
	elif recovery > 0:
		recovery = maxf(0, recovery - delta)
	else:
		stamina = minf(100, stamina + regen * delta)
		if stamina >= 20:
			exhausted = false

func _physics_process(delta: float) -> void:
	var previous := global_position
	action_flash = move_toward(action_flash, 0, 5 * delta)
	hurt_flash = move_toward(hurt_flash, 0, 1.9 * delta)
	_dip = move_toward(_dip, 0, 0.65 * delta)
	hint = ""
	if not _traversal.is_empty():
		_traverse(delta)
	else:
		_move(delta)
	var shift := global_position - previous
	shift.y = 0
	travel += shift.length()
	speed = shift.length() / delta
	_endurance(delta)
	if is_on_floor() and velocity.length() > 0.2 and _traversal.is_empty():
		_step += shift.length()
		var stride := 2.1 if sprinting else 1.65
		if _step >= stride:
			_step -= stride
			if not crouched:
				cue.emit("step")
	var head := (CROUCHED if crouched else STANDING) - 0.18
	_eye_y = move_toward(_eye_y, head, delta * 4.8)
	var sway := sin(_step * TAU / (2.1 if sprinting else 1.65)) * bob if is_on_floor() else 0.0
	eye.position.y = _eye_y - _dip + sway
	camera.fov = field_of_view + action_flash * 0.8

func _move(delta: float) -> void:
	var grounded := is_on_floor()
	var want_low := Input.is_action_pressed("move_crouch")
	if want_low and not crouched:
		_set_crouch(true)
	elif crouched and not want_low and _room(global_position):
		_set_crouch(false)
	var axis := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := global_basis * Vector3(axis.x, 0, axis.y)
	var walking := Input.is_action_pressed("move_walk")
	sprinting = grounded and not (crouched or walking or exhausted) and axis.y < 0 and Input.is_action_pressed("move_sprint")
	var pace := run_speed
	if crouched:
		pace = crouch_speed
	elif walking:
		pace = walk_speed
	elif sprinting or (not grounded and speed > run_speed):
		pace = sprint_speed
	var accel := pace / accel_time if dir.length_squared() > 0 else run_speed / brake_time
	var flat := Vector3(velocity.x, 0, velocity.z)
	flat = flat.move_toward(dir * pace, delta * accel * (1.0 if grounded else 0.32))
	velocity.x = flat.x
	velocity.z = flat.z
	_coyote = JUMP_GRACE if grounded else maxf(0, _coyote - delta)
	var path: Array[Vector3] = []
	if grounded and not crouched:
		path = _path()
		if not path.is_empty():
			hint = "VAULT" if path[1].y - path[0].y <= MAX_VAULT + 0.085 else "CLIMB"
	if _buffer > 0 and _coyote > 0 and not crouched:
		_buffer = 0
		_coyote = 0
		if not path.is_empty():
			_traversal = path
			state = hint
			_duration = vault_time if state == "VAULT" else climb_time
			sprinting = false
			velocity = Vector3.ZERO
			_elapsed = 0
			hint = ""
			cue.emit("jump")
			_traverse(delta)
			return
		velocity.y = sqrt(2 * gravity * jump_height) - gravity * delta * 0.5
		cue.emit("jump")
	else:
		_buffer = maxf(0, _buffer - delta)
		if not grounded:
			velocity.y -= gravity * delta
	move_and_slide()
	if is_on_floor():
		if not grounded:
			var drop := maxf(0, _peak - global_position.y)
			if drop > 0.32:
				var damage := maxi(0, floori((drop - 3.0) * 10.0 + 0.01))
				hp = maxi(0, hp - damage)
				hurt_flash = 1 if damage else 0
				_dip = minf(0.14, drop * 0.04)
				landed.emit(drop, damage)
				cue.emit("hurt" if damage else "step")
		if get_floor_normal().y >= 0.999 or not grounded:
			_peak = global_position.y
		else:
			# Keep the lip height as the capsule rolls off a sharp edge.
			_peak = maxf(global_position.y, minf(_peak, global_position.y + RADIUS))
		state = "CROUCH" if crouched else ("IDLE" if axis.is_zero_approx() else ("SPRINT" if sprinting else ("WALK" if walking else "RUN")))
	else:
		_peak = maxf(_peak, global_position.y)
		state = "JUMP" if velocity.y > 0 else "FALL"
