extends "../encounter/encounter.gd"
## Reuse the trial's perception, actor AI, hit queries and spatial sounds.
## The district owns its terrain, environment, player and view controls.
const DistrictHUD := preload("res://ui/district_hud.gd")
const GUEST := "res://assets/characters/zombies/visitor/zombie.glb"
const BOULEVARD := AABB(Vector3(-116,-0.6,-15.9),Vector3(202,3.6,31.8))
const LOCATIONS := [
	Vector2(-59.2,4.69),Vector2(-54.7,6.1),Vector2(-55.8,0.6),
	Vector2(-48.1,3.7),Vector2(-45.6,-1.5),Vector2(-46.2,11.9),
	Vector2(-41.5,-4.0),Vector2(-35.1,1.8),Vector2(-26.6,3.9),
	Vector2(-25.3,-1.9),Vector2(-13.3,1.3),Vector2(-10,-4.4),
	Vector2(8.1,5.5),Vector2(16.0,-3.5),Vector2(29.8,2.2),
	Vector2(-63,-11.9),Vector2(-85,3.8),Vector2(-72,-4.1)
]
const Dynamics := preload("street_dynamics.gd")
const Fall := preload("fall.gd")
const MAX_FALLS := 5
var dynamics := Dynamics.new()
var falls: Array[Node3D] = []
var live := true
var started := false
var _auto := false
var _variant: PackedScene
var _flare_light := OmniLight3D.new()

func _ready() -> void:
	player = get_parent().actor
	player.collision_mask = 3
	add_child(hands)
	hands.setup(player,true)
	hands.pulse.connect(func(): _pending = true)
	hud = DistrictHUD.new()
	hud.layer = 3
	hud.course = self
	add_child(hud)
	add_child(_flare_light)
	_flare_light.light_color = Color("ffba68")
	_flare_light.omni_range = 6.2
	_flare_light.omni_attenuation = 1.28
	_flare_light.shadow_enabled = true
	_flare_light.shadow_bias = .065
	_flare_light.light_energy = 0
	_skin = Pose.skin_mesh()
	_audio = _make_voices()
	if ResourceLoader.exists(GUEST):
		_variant = load(GUEST)
	get_parent().add_child(dynamics)
	dynamics.setup(get_parent(),self)
	_build_navigation(get_parent(),BOULEVARD)
	reset_encounter()

func reset_encounter() -> void:
	Impacts.clear(self)
	falls.clear()
	dynamics.reset()
	for w in walkers: w.free()
	walkers.clear()
	_cells.clear()
	down = 0
	shots = 0
	score = 0
	active = false
	started = false
	_pending = false
	_auto = false
	_step = 0
	_time = 0
	_last_voice = 0
	get_parent()._home()
	hands.reset()
	for i in LOCATIONS.size():
		var point: Vector2 = LOCATIONS[i]
		var w := Walker.new()
		add_child(w)
		w.setup(self,i,Vector3(point.x,.06,point.y),_skin)
		if _variant and i%3==1:
			w.dress(_variant)
		walkers.append(w)
	population = walkers.size()
	set_live(live)

func set_live(value: bool) -> void:
	live = value
	_auto = false
	_pending = false
	hands.focus(false)
	dynamics.set_live(value)
	visible = value
	hands.visible = value
	hud.visible = value
	for walker in walkers:
		walker.visible = value
		walker.collision_layer = 2 if value else 0
		# A suspended walker must not obstruct the art-only walk.
		walker.collision_mask = 3 if value else 0
	player.collision_mask = 7 if value else 5
	if not value:
		_flare_light.light_energy = 0
		player.camera.fov = player.field_of_view
		for voice in hands.voices: voice.stop()
	process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED

func _input(event: InputEvent) -> void:
	if not live or get_tree().paused or Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		return
	if dynamics.held and event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			dynamics.request("throw" if event.button_index==MOUSE_BUTTON_LEFT else "drop")
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		_auto = event.pressed
	super(event)

func _process(_delta: float) -> void:
	_flare_light.light_energy = sqrt(hands.flash)*10.5
	_flare_light.position = player.camera.global_transform*Vector3(.18,-.09,-.84)

func _physics_process(delta: float) -> void:
	if not live: return
	if not started:
		started = dynamics.held!=null or not dynamics.fires.is_empty() or _pending or player.travel>0.16 or player.position.distance_to(get_parent().get_node("Start").position)>1.0
		if not started: return
	if not dynamics.held and _auto and hands.selected!="SIDEARM" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		hands.trigger()
	super(delta)

func release_buttons() -> void:
	_auto = false
	hands.focus(false)

func _impact_at(entity: Node3D, point: Vector3, normal: Vector3, dir: Vector3) -> void:
	if entity is RigidBody3D: dynamics.hit(entity,point,dir)
	super(entity,point,normal,dir)

func start_fall(walker, impulse: Vector3) -> bool:
	var blast := impulse.length()>2.0
	if not blast and player.position.distance_to(walker.position)>32: return false
	falls = falls.filter(func(f): return is_instance_valid(f) and not f.finished)
	if falls.size()>=MAX_FALLS:
		if not blast: return false
		falls.pop_front().finish()
	var rag := Fall.new()
	walker.add_child(rag)
	if impulse.is_zero_approx(): impulse = -walker.pose.global_basis.z*1.25
	if not rag.begin(walker,impulse):
		rag.free()
		return false
	falls.append(rag)
	return true
