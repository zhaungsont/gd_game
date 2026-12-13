extends Node3D
## Small building primitives shared by independent test scenes.
var _materials := {}
var font := SystemFont.new()

func _init() -> void:
	font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Microsoft JhengHei"])
	font.font_weight = 700

func paint(color: String) -> StandardMaterial3D:
	if not _materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.86
		_materials[color] = mat
	return _materials[color]

func box(pos: Vector3, size: Vector3, color: String, solid := false, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = paint(color)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	var base := self if parent == null else parent
	if solid:
		var body := StaticBody3D.new()
		visual.add_child(body)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
	base.add_child(visual)
	visual.position = pos
	return visual

func sign3(text: String, pos: Vector3, height: float, color: String, yaw := 0.0) -> Label3D:
	var label := Label3D.new()
	label.font = font
	label.font_size = 88
	label.pixel_size = height / 66
	label.text = text
	label.outline_size = 0
	label.modulate = Color(color)
	label.position = pos
	label.rotation_degrees.y = yaw
	label.double_sided = false
	label.no_depth_test = false
	add_child(label)
	return label

func daylight() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("4579a6")
	sky.sky_horizon_color = Color("d7eaf3")
	sky.ground_horizon_color = Color("c6dbe7")
	sky.sky_curve = 0.24
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c5ddfb")
	env.ambient_light_energy = 0.68
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 4.0
	env.fog_enabled = true
	env.fog_light_color = Color("dae6f6")
	env.fog_density = 0.0035
	world.environment = env
	world.name = "Weather"
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-39, -35, 0)
	sun.shadow_enabled = true
	sun.light_energy = 1.5
	sun.light_color = Color("ffedd5")
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)
