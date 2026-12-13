extends RefCounted
## Synthesized positional placeholders keep the shop trial playable without audio downloads.
const FLAME := preload("flame.gdshader")
var clips := {}

func sound(source: Node3D, point: Vector3, kind: String) -> AudioStreamPlayer3D:
	if DisplayServer.get_name() == "headless":
		return null
	if not clips.has(kind):
		clips[kind] = _clip(kind)
	var audio := AudioStreamPlayer3D.new()
	source.add_child(audio)
	audio.stream = clips[kind]
	audio.position = point
	audio.unit_size = 4
	audio.finished.connect(audio.queue_free)
	audio.tree_exiting.connect(audio.stop)
	audio.play()
	return audio

func _clip(kind: String) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	var n := int(clip.mix_rate*float({"alarm":0.56,"glass":0.55,"fire":1.5,"metal":0.45}[kind]))
	var data := PackedByteArray()
	data.resize(n*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	var low := 0.0
	for i in n:
		var t := float(i)/n
		var phase := t*TAU
		var sample := rng.randf_range(-1,1)
		low = lerpf(low,sample,0.17)
		var wave := 0.0
		match kind:
			"alarm":
				wave = sin(phase*(394 if t<0.5 else 541))*0.24*sin(phase)**2
			"glass":
				wave = (0.34*sample+0.28*sin(phase*1393)+0.17*sin(phase*1753))*exp(-5*t)*absf(cos(phase*4))
			"metal":
				wave = (low+0.29*sin(phase*83)+0.18*sin(phase*149))*exp(-6*t)
			"fire":
				wave = low*0.29+sample*0.22*pow(rng.randf(),20)
		data.encode_s16(i*2,int(clampf(wave,-1,1)*32000))
	clip.data = data
	if kind in ["alarm","fire"]:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = n
	return clip

func flame(body: Node3D) -> Node3D:
	var effect := Node3D.new()
	body.add_child(effect)
	effect.position.y = 0.76 if body is StaticBody3D else 1.02
	var mat := ShaderMaterial.new()
	mat.shader = FLAME
	var plane := QuadMesh.new()
	plane.size = Vector2(1.36,1.66)
	plane.material = mat
	for i in 3:
		var plume := MeshInstance3D.new()
		plume.mesh = plane
		plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plume.rotation.y = PI*i/3
		effect.add_child(plume)
	var lamp := OmniLight3D.new()
	effect.add_child(lamp)
	lamp.light_color = Color("ff8326")
	lamp.omni_range = 3.6
	var crackle := sound(effect,Vector3.ZERO,"fire")
	effect.set_meta("material",mat)
	effect.set_meta("lamp",lamp)
	if crackle:
		effect.set_meta("sound",crackle)
	return effect

func animate(effect: Node3D, age: float) -> void:
	effect.get_meta("material").set_shader_parameter("age",age)
	var intensity := minf(minf(1.0,age*4),maxf(0.02,10-age))
	effect.scale = Vector3.ONE*intensity
	effect.get_meta("lamp").light_energy = (2.5+0.35*sin(age*19)+0.22*sin(age*33))*intensity

func fragments(site, body: StaticBody3D) -> void:
	var glass: bool = body.get_meta("action") == "glass"
	var size: Vector3 = body.get_child(0).shape.size
	var rng := RandomNumberGenerator.new()
	rng.seed = 670
	for i in 36:
		var point := body.position+size*Vector3(rng.randf()-0.5,rng.randf()-0.5,rng.randf()-0.5)
		var chip = site.box(point,Vector3(0.09,rng.randf_range(0.06,0.24),0.025),"a4edff" if glass else "697678")
		chip.rotation.z = rng.randf()*PI
		var tween: Tween = chip.create_tween().set_parallel()
		var dest := Vector3(point.x+rng.randf()-0.5,0.05,point.z+rng.randf()-0.5)
		tween.tween_property(chip,"position",dest,0.39).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(chip,"rotation:x",TAU,0.42)
		tween.tween_property(chip,"scale",Vector3.ONE*0.01,0.18).set_delay(0.39)
		tween.chain().tween_callback(chip.queue_free)
