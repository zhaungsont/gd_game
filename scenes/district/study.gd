extends Node3D
## The map stays editable. Toggle the entire encounter layer without reloading.
const DistrictCombat := preload("res://scenes/district/district_combat.gd")
@export var start_in_combat := true
var encounter := DistrictCombat.new()
var combat := true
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
	combat = start_in_combat
	add_child(encounter)
	_set_camera(false)
	set_light(1)

func _sync_encounter() -> void:
	encounter.set_live(combat and not view.current)
	var enabled: bool = not view.current and actor.hp>0
	actor.set_physics_process(enabled)
	actor.set_process_unhandled_input(enabled)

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

	_sync_encounter()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not view.current and _mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_ESCAPE:
			encounter.release_buttons()
			if _mouse:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KEY_V:
			combat = not combat
			if actor.hp <= 0: encounter.reset_encounter()
			_set_camera(false)
		KEY_Q:
			encounter.reset_encounter()
			_set_camera(false)
		KEY_TAB:
			if encounter.live and not encounter.dynamics.held: encounter.hands.cycle()
		KEY_E:
			if encounter.live: encounter.dynamics.request("use")
		KEY_R:
			if encounter.live:
				if not encounter.dynamics.held: encounter.hands.begin_reload()
			else:
				_set_camera(false)
				_home()
		KEY_1, KEY_2, KEY_3:
			set_light(event.keycode-KEY_1)
		KEY_4:
			_set_camera(not view.current)
		KEY_7:
			_set_camera(false)
			actor.reset_at($BusView.position,$BusView.rotation.y)
		KEY_8:
			set_light(3)
		KEY_5, KEY_6:
			_set_camera(false)
			var marker: Marker3D = $CheckpointView if event.keycode == KEY_5 else $MarketView
			actor.reset_at(marker.position,marker.rotation.y)

func _physics_process(_delta: float) -> void:
	if not combat and (actor.position.y < -3 or actor.hp <= 0):
		_home()

func set_light(index: int) -> void:
	encounter.hands.brightness = [1.0,0.76,0.32,0.78][index]
	encounter.hands.tint = [Color("fff4dc"),Color("ffba83"),Color("9fbeff"),Color("d4e3ff")][index]
	# Comparison presets for the same view. Keep the saved editor environment intact.
	if index == 3:
		var panorama := PanoramaSkyMaterial.new()
		panorama.panorama = preload("res://assets/environment/skies/kloofendal_overcast_puresky_2k.hdr")
		var clouds := Sky.new()
		clouds.sky_material = panorama
		sky.sky = clouds
	elif index == 0:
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
	sky.background_energy_multiplier = [0.60,0.87,0.64,0.54][index]
	sky.ambient_light_energy = [0.61,0.49,0.59,0.51][index]
	sky.fog_light_color = Color(["d4e3ec","ac7964","243351","73818b"][index])
	sky.fog_density = [0.0024,0.008,0.006,0.008][index]
	sun.rotation_degrees = [Vector3(-48,-33,0),Vector3(-11,94.8,0),Vector3(-56,-50,0),Vector3(-58,-15,0)][index]
	sun.light_color = Color(["fff2d8","ff9f63","9fbfff","d3e2ef"][index])
	sun.light_energy = [1.14,1.94,0.24,0.24][index]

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
