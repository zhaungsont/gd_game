extends Node3D
## The street is authored in the editor. Only the preview controller lives here.
@onready var actor := $Player
@onready var view := $Overview
@onready var sky: Environment = $Daylight.environment
@onready var sun: DirectionalLight3D = $Sun
var _day: Sky
var _mouse := false
var _guide := CanvasLayer.new()

func _ready() -> void:
	_day = sky.sky
	_setup_guide()
	_mouse = DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--qa")
	_set_camera(false)
	_home()
	set_light(1)

func _home() -> void:
	var spawn := $Start as Marker3D
	actor.reset_at(spawn.global_position,spawn.rotation.y)

func _set_camera(overhead: bool) -> void:
	actor.set_physics_process(not overhead)
	actor.set_process_unhandled_input(not overhead)
	_guide.visible = overhead
	sky.fog_enabled = not overhead
	if overhead:
		view.make_current()
		_layout_guide()
	else:
		actor.camera.make_current()
	if _mouse:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if overhead else Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not view.current and _mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_ESCAPE:
			if _mouse:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KEY_R:
			_set_camera(false)
			_home()
		KEY_1, KEY_2, KEY_3:
			set_light(event.keycode-KEY_1)
		KEY_4:
			_set_camera(not view.current)
		KEY_5, KEY_6:
			_set_camera(false)
			var marker: Marker3D = $CheckpointView if event.keycode == KEY_5 else $MarketView
			actor.reset_at(marker.position,marker.rotation.y)

func _physics_process(_delta: float) -> void:
	if actor.position.y < -3 or actor.hp <= 0:
		_home()

func set_light(index: int) -> void:
	# Comparison presets for the same view. Keep the saved editor environment intact.
	if index == 0:
		sky.sky = _day
	elif index==1:
		var sunset := ShaderMaterial.new()
		sunset.shader = preload("effects/afterglow.gdshader")
		var golden := Sky.new()
		golden.sky_material = sunset
		sky.sky = golden
	else:
		var material := ProceduralSkyMaterial.new()
		material.sky_top_color = Color("081125")
		material.sky_horizon_color = Color("223657")
		material.ground_horizon_color = material.sky_horizon_color
		material.ground_bottom_color = Color("101b31")
		var evening := Sky.new()
		evening.sky_material = material
		sky.sky = evening
	sky.background_energy_multiplier = [0.60,0.94,0.64][index]
	sky.ambient_light_energy = [0.61,0.52,0.59][index]
	sky.fog_light_color = Color(["d4e3ec","ac7964","243351"][index])
	sky.fog_density = [0.0024,0.0062,0.006][index]
	sun.rotation_degrees = [Vector3(-48,-33,0),Vector3(-11,94.8,0),Vector3(-56,-50,0)][index]
	sun.light_color = Color(["fff2d8","ff9f63","9fbfff"][index])
	sun.light_energy = [1.14,2.5,0.24][index]

func _setup_guide() -> void:
	add_child(_guide)
	for caption in ["A    早餐街   /   Breakfast Lane", "B    商店街   /   Shopping Street",
			"C    市場   /   Market", "D    車站   /   Station"]:
		var label := Label.new()
		label.text = caption
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Microsoft JhengHei", "Segoe UI"])
		font.font_weight = 700
		label.add_theme_font_override("font",font)
		label.add_theme_font_size_override("font_size",23)
		label.add_theme_constant_override("outline_size",7)
		label.add_theme_color_override("font_outline_color",Color("182932"))
		_guide.add_child(label)
	get_viewport().size_changed.connect(_layout_guide)

func _layout_guide() -> void:
	if not view.current:
		return
	var positions := [Vector3(-80,0,93), Vector3(110,0,93), Vector3(-80,0,-119), Vector3(110,0,-119)]
	for i in positions.size():
		var label := _guide.get_child(i) as Label
		label.position = view.unproject_position(positions[i])-label.get_combined_minimum_size()/2
