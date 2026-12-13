extends CanvasLayer
## First-person presentation lives in a separate transparent viewport. The imported
## reference camera never changes the street's perspective or collision queries.
const FOLDER := "res://assets/first_person/sidearms/liminalprops/"
const MAG := 10
const FOLEY := {0.90:"Mag_Out",2.15:"Mag_In",2.96:"Slide_Back",3.25:"Slide_Forward"}
signal pulse
var player
var ammo := MAG
var reserve := 60
var cooldown := 0.0
var reload_time := -1.0
var aiming := false
var zoom := 0.0
var recoil := 0.0
var hit := 0.0
var flash := 0.0
var equipped := 0.0
var renderer: SubViewport
var clip: AnimationPlayer
var pivot: Node3D
var lamp: OmniLight3D
var camera: Camera3D
var travel := 0.0
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var current := 0
var brightness := 1.0

func setup(actor) -> void:
	player = actor
	layer = 1
	if not ResourceLoader.exists(FOLDER+"TT33.glb"):
		push_warning("Local first-person art unavailable. Run tools/prepare_trial.ps1 for full presentation.")
		return
	var overlay := SubViewportContainer.new()
	add_child(overlay)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.stretch = true
	renderer = SubViewport.new()
	renderer.transparent_bg = true
	renderer.own_world_3d = true
	renderer.msaa_3d = Viewport.MSAA_2X
	overlay.add_child(renderer)
	pivot = Node3D.new()
	renderer.add_child(pivot)
	var model = load(FOLDER+"TT33.glb").instantiate()
	pivot.add_child(model)
	camera = model.find_child("GameCam",true,false)
	var pose := camera.global_transform
	camera.near = 0.012
	camera.make_current()
	clip = model.find_children("*","AnimationPlayer")[0]
	for key in ["Idle","Aim_Idle"]:
		clip.get_animation(key).loop_mode = Animation.LOOP_LINEAR
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e5ff")
	env.ambient_light_energy = 0.76
	camera.environment = env
	var light := DirectionalLight3D.new()
	light.name = "Key"
	light.rotation_degrees = Vector3(-48,55,0)
	light.light_energy = 1.45
	renderer.add_child(light)
	lamp = OmniLight3D.new()
	lamp.light_color = Color("ffbf78")
	lamp.omni_range = 1.25
	lamp.position = pose * Vector3(0.13,0.06,-0.65)
	lamp.light_energy = 0
	renderer.add_child(lamp)
	for sound in ["Fire","Mag_Out","Mag_In","Slide_Back","Slide_Forward"]:
		sounds[sound] = load(FOLDER+"TT33_"+sound+".wav")
	for i in 6:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

func reset() -> void:
	ammo = MAG
	reserve = 60
	cooldown = 0
	reload_time = -1
	aiming = false
	zoom = 0
	flash = 0
	hit = 0
	recoil = 0
	equipped = 0.65
	for voice in voices:
		voice.stop()
	_play("Equip",1.3)

func _sound(key: String) -> void:
	if voices.is_empty() or DisplayServer.get_name() == "headless":
		return
	var voice := voices[current]
	current = (current+1)%voices.size()
	voice.stream = sounds[key]
	voice.volume_db = -17 if key == "Fire" and get_parent().quiet else -6
	voice.play()

func _play(key: String, rate := 1.0) -> void:
	if clip:
		clip.stop(true)
		clip.play(key,0.0,rate)

func begin_reload() -> void:
	if reload_time >= 0 or reserve <= 0 or ammo == MAG or player.hp <= 0:
		return
	reload_time = 0
	aiming = false
	_play("Reload_Full",1.45)

func trigger() -> void:
	if player.hp <= 0 or cooldown > 0 or reload_time >= 0 or equipped > 0:
		return
	if ammo <= 0:
		begin_reload()
		return
	ammo -= 1
	cooldown = 0.21
	recoil = 1.0
	flash = 1.0
	_sound("Fire")
	_play("Aim_Fire" if aiming else "Fire",1.65)
	pulse.emit()

func focus(value: bool) -> void:
	if value == aiming or reload_time >= 0 or equipped > 0 or player.hp <= 0:
		return
	aiming = value
	_play("Aim_In" if value else "Aim_Out",1.65)

func _process(delta: float) -> void:
	if not player:
		return
	cooldown = maxf(0,cooldown-delta)
	equipped = maxf(0,equipped-delta)
	recoil = move_toward(recoil,0,delta*6)
	hit = move_toward(hit,0,delta*4)
	flash = move_toward(flash,0,delta*16)
	zoom = move_toward(zoom,1.0 if aiming else 0.0,delta*4)
	if reload_time >= 0:
		var before := reload_time
		reload_time += delta*1.45
		for moment in FOLEY:
			if before < moment and reload_time >= moment:
				_sound(FOLEY[moment])
		if reload_time >= 4.667:
			var count := mini(reserve,MAG-ammo)
			ammo += count
			reserve -= count
			reload_time = -1
	player.camera.fov = lerpf(player.field_of_view,player.field_of_view*0.78,zoom)+recoil*0.9
	if not clip:
		return
	if not clip.is_playing():
		clip.play("Aim_Idle" if aiming else "Idle",0.09)
	var pace := clampf(player.speed/6.0,0,1)
	travel += delta*pace*9.2
	var sway := pace*(1-zoom)*minf(0.009,player.bob*0.62)
	camera.h_offset = sway*sin(travel)
	camera.v_offset = sway*cos(travel*2)
	lamp.light_energy = flash*0.85
	camera.environment.ambient_light_energy = brightness*0.75
	renderer.get_node("Key").light_energy = brightness*1.5
