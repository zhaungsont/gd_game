extends CanvasLayer
## Independent viewmodel camera. The world camera always owns the interaction ray.
const FOLDER := "res://assets/first_person/sidearms/liminalprops/"
const LONG := "res://assets/first_person/longarms/"
const LONG_MODEL := preload("res://assets/first_person/longarms/animated_pack/field.glb")
const EXTRA := {"K74A":LONG+"cuigames/k74a.glb", "A5":LONG+"cuigames/a5.glb"}
const FLARE := preload("res://player/flare.gdshader")
const LAYERS := {
	"shot":preload("res://assets/audio/city/shot.wav"),
	"echo":preload("res://assets/audio/city/echo.wav"),
	"click":preload("res://assets/audio/city/click.wav"),
	"shift":preload("res://assets/audio/city/shift.wav"),
	"catch":preload("res://assets/audio/city/catch.wav"),
	"impact":preload("res://assets/audio/city/impact.wav")
}
const MAG := 10
const FOLEY := {0.90:"Mag_Out",2.15:"Mag_In",2.96:"Slide_Back",3.25:"Slide_Forward"}
const FIELD_FOLEY := {0.37:"Mag_Out",1.17:"shift",2.03:"Mag_In",2.59:"Slide_Back",2.82:"Slide_Forward"}
const FLASH_TIME := 0.075

signal pulse
var player
var ammo := MAG
var reserve := 60
var capacity := MAG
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
var tint := Color.WHITE
var options: Array[String] = []
var selected := ""
var _rifle: Node3D
var _pistol: Node3D
var _pistol_camera: Camera3D
var _long_camera: Camera3D
var _skeleton: Skeleton3D
var _joint := -1
var _extras := {}
var _base_parts: Array[MeshInstance3D] = []
var _stored := {}
var _flare: MeshInstance3D
var _key: DirectionalLight3D
var _is_long := false
var _pitch := 0.0
var _roll := 0.0
var _sprint := 0.0
var _reload_rate := 1.45
var _kick := 0.0

func setup(actor, district := false) -> void:
	player = actor
	layer = 1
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
	if district:
		_rifle = LONG_MODEL.instantiate()
		pivot.add_child(_rifle)
		_skeleton = _rifle.find_children("*","Skeleton3D",true,false)[0]
		_joint = _skeleton.find_bone("Main_j_049")
		for part in _rifle.find_children("*","MeshInstance3D",true,false):
			if not String(part.name).begins_with("Object_"):
				_base_parts.append(part)
		_long_camera = Camera3D.new()
		_long_camera.position = Vector3(0.011,1.542,-0.101)
		_long_camera.rotation.y = PI
		_long_camera.near = 0.014
		renderer.add_child(_long_camera)
		options.append("M4")
		for label in EXTRA:
			if ResourceLoader.exists(EXTRA[label]):
				options.append(label)
	if ResourceLoader.exists(FOLDER+"TT33.glb"):
		_pistol = load(FOLDER+"TT33.glb").instantiate()
		pivot.add_child(_pistol)
		_pistol_camera = _pistol.find_child("GameCam",true,false)
		_pistol_camera.near = 0.012
		options.append("SIDEARM")
		for sound in ["Fire","Mag_Out","Mag_In","Slide_Back","Slide_Forward"]:
			sounds[sound] = load(FOLDER+"TT33_"+sound+".wav")
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e5ff")
	env.ambient_light_energy = 0.76
	if _long_camera: _long_camera.environment = env
	if _pistol_camera: _pistol_camera.environment = env
	_key = DirectionalLight3D.new()
	_key.name = "Key"
	_key.rotation_degrees = Vector3(-48,55,0)
	renderer.add_child(_key)
	lamp = OmniLight3D.new()
	lamp.light_color = Color("ffbf78")
	lamp.omni_range = 1.25
	lamp.light_energy = 0
	renderer.add_child(lamp)
	_flare = MeshInstance3D.new()
	_flare.mesh = QuadMesh.new()
	_flare.material_override = ShaderMaterial.new()
	_flare.material_override.shader = FLARE
	_flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flare.visible = false
	renderer.add_child(_flare)
	for i in 14:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	if not options.is_empty():
		_select(options[0])

func _select(label: String) -> void:
	selected = label
	_is_long = selected!="SIDEARM"
	capacity = 24 if _is_long else MAG
	camera = _long_camera if _is_long else _pistol_camera
	camera.make_current()
	if _pistol: _pistol.visible = not _is_long
	if _rifle: _rifle.visible = _is_long
	for part in _base_parts:
		part.visible = label=="M4"
	if EXTRA.has(label) and not _extras.has(label):
		var item = load(EXTRA[label]).instantiate()
		pivot.add_child(item)
		_extras[label] = item
		var animator = item.find_children("*","AnimationPlayer",true,false)[0]
		animator.play("Idle")
		animator.seek(0.0,true)
		animator.pause()
	for key in _extras:
		_extras[key].visible = key==label
	var active_model := _rifle if _is_long else _pistol
	clip = active_model.find_children("*","AnimationPlayer",true,false)[0]
	if not _is_long:
		for key in ["Idle","Aim_Idle"]:
			clip.get_animation(key).loop_mode = Animation.LOOP_LINEAR

func cycle() -> void:
	if options.size()<2 or reload_time>=0 or player.hp<=0 or equipped>0:
		return
	_stored[selected] = Vector2i(ammo,reserve)
	_select(options[(options.find(selected)+1)%options.size()])
	var counts: Vector2i = _stored.get(selected,Vector2i(capacity,96 if _is_long else 60))
	ammo = counts.x
	reserve = counts.y
	_draw()
	_layer("shift",-17)

func reset() -> void:
	_stored.clear()
	ammo = capacity
	reserve = 96 if _is_long else 60
	_draw()

func _draw() -> void:
	cooldown = 0
	reload_time = -1
	aiming = false
	zoom = 0
	flash = 0
	hit = 0
	recoil = 0
	_kick = 0
	equipped = 0.65
	for voice in voices:
		voice.stop()
	_pitch = 0
	if _flare: _flare.hide()
	if lamp: lamp.light_energy = 0
	if _is_long:
		# The source timeline starts the draw at 9 seconds.
		_play("Draw",1.65,8.99)
	else:
		_play("Equip",1.3)

func _layer(key: String, gain: float, pitch := 1.0) -> void:
	if voices.is_empty() or DisplayServer.get_name()=="headless":
		return
	var stream = sounds.get(key,LAYERS.get(key))
	if not stream: return
	var voice := voices[current]
	current = (current+1)%voices.size()
	voice.stream = stream
	voice.volume_db = gain
	voice.pitch_scale = pitch*randf_range(0.966,1.035)
	voice.play()

func _sound(key: String) -> void:
	if key == "Fire":
		var damp := -15.0 if get_parent().quiet else 0.0
		_layer("shot",(-7.0 if _is_long else -13.0)+damp,0.94 if _is_long else 1.15)
		_layer("Fire",(-11.0 if _is_long else -7.0)+damp,0.86 if _is_long else 1.0)
		_layer("echo",-16.0+damp)
	else:
		_layer(key,-7.5,0.9 if _is_long else 1.0)
		if key != "shift":
			_layer("catch" if key=="Mag_In" else "click",-14.0,1.1 if key=="Mag_Out" else 0.92)

func impact() -> void:
	_layer("impact",-10)

func _play(key: String, rate := 1.0, offset := 0.0) -> void:
	if clip:
		clip.stop(true)
		clip.play(key,0.0,rate)
		clip.seek(offset,true)

func begin_reload() -> void:
	if reload_time>=0 or reserve<=0 or ammo==capacity or player.hp<=0 or equipped>0:
		return
	reload_time = 0
	aiming = false
	_reload_rate = 1.55 if _is_long else 1.45
	_play("Reload" if _is_long else "Reload_Full",_reload_rate)
	_layer("shift",-16)

func trigger() -> void:
	if player.hp<=0 or cooldown>0 or reload_time>=0 or equipped>0:
		return
	if ammo<=0:
		begin_reload()
		return
	ammo -= 1
	cooldown = 0.145 if _is_long else 0.21
	recoil = 1.0
	_kick = minf(1.3,_kick+0.82)
	flash = 1.0
	_roll = randf_range(-0.7,0.7)
	_flare.material_override.set_shader_parameter("phase",randf_range(0,6.28))
	_sound("Fire")
	if _is_long:
		_play("Fire",2.9,7.565)
	else:
		_play("Aim_Fire" if aiming else "Fire",1.65)
	pulse.emit()

func focus(value: bool) -> void:
	if value==aiming or reload_time>=0 or equipped>0 or player.hp<=0:
		return
	aiming = value
	if not _is_long: _play("Aim_In" if value else "Aim_Out",1.65)

func _process(delta: float) -> void:
	if not player: return
	cooldown = maxf(0,cooldown-delta)
	equipped = maxf(0,equipped-delta)
	recoil = move_toward(recoil,0,delta*6)
	hit = move_toward(hit,0,delta*4)
	flash = move_toward(flash,0,delta/FLASH_TIME)
	zoom = move_toward(zoom,1.0 if aiming else 0.0,delta*5.0)
	if reload_time>=0:
		var before := reload_time
		reload_time += delta*_reload_rate
		var cues := FIELD_FOLEY if _is_long else FOLEY
		for moment in cues:
			if before < moment and reload_time>=moment: _sound(cues[moment])
		if reload_time >= (3.67 if _is_long else 4.667):
			var count := mini(reserve,capacity-ammo)
			ammo += count
			reserve -= count
			reload_time = -1
	_kick *= exp(-delta*15.0)
	_pitch = lerpf(_pitch,_kick,1-exp(-delta*52.0))
	player.camera.fov = lerpf(player.field_of_view,player.field_of_view*0.78,zoom)+_pitch*1.9
	if not clip: return
	if not _is_long and not clip.is_playing():
		clip.play("Aim_Idle" if aiming else "Idle",0.09)
	var pace := clampf(player.speed/6.0,0,1)
	travel += delta*pace*(12.5 if player.sprinting else 9.2)
	_sprint = move_toward(_sprint,1.0 if player.sprinting and not aiming else 0.0,delta*5.0)
	var sway := pace*(1-zoom)*minf(0.008,player.bob*0.62)
	camera.h_offset = sway*sin(travel)+_roll*_pitch*.009
	camera.v_offset = sway*cos(travel*2)-_pitch*.017
	if _is_long:
		camera.fov = lerpf(57,47,zoom)
		var rise := 0.015 if selected=="M4" else 0.043
		camera.position = Vector3(.020-zoom*.078,1.559-zoom*rise,-.113)
		camera.v_offset += _sprint*.034
		if _extras.has(selected):
			var pose := (_skeleton.global_transform*_skeleton.get_bone_global_pose(_joint)).orthonormalized()
			var extra: Node3D = _extras[selected]
			# These two optional models have no matching finger tracks.
			# Lower them during the middle of the shared reload animation.
			if reload_time>=0:
				camera.v_offset += .245*smoothstep(0,.53,minf(reload_time,3.67-reload_time))
			var a5 := selected=="A5"
			var offset := Vector3(0,.002,.195) if a5 else Vector3(0,-.040,.055)
			extra.global_transform = pose*Transform3D(Basis(Vector3.UP,PI/2 if a5 else -PI/2),offset)
	_key.light_color = tint
	_key.light_energy = brightness*1.5
	camera.environment.ambient_light_energy = brightness*0.75
	var socket := Vector3(0.078-.078*zoom,-.087+.032*zoom,-.75) if _is_long else Vector3(.092*(1.0-zoom),-.078+.037*zoom,-.67)
	socket.y -= _sprint*.034 if _is_long else 0.0
	lamp.global_position = camera.global_transform*(socket+Vector3(0,.06,.13))
	lamp.light_energy = flash*1.5
	_flare.visible = flash>0
	if _flare.visible:
		_flare.global_transform = camera.global_transform*Transform3D(Basis.IDENTITY,socket)
		_flare.scale = Vector3.ONE*(.31 if _is_long else .23)
		_flare.material_override.set_shader_parameter("intensity",sqrt(flash))
