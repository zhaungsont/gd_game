extends "../geometry.gd"
## Batch repeated architectural details per frontage. Keep only playable surfaces solid.
enum { PLAIN, TILE, LIT, ROAD, GLASS }
const SURFACE = preload("surface.gdshader")
var _parts := {}
var _physics: StaticBody3D
var road_material: ShaderMaterial

func _init() -> void:
	super()
	font.font_names = PackedStringArray(["Microsoft JhengHei", "Noto Sans TC", "Segoe UI"])

func block(pos: Vector3, size: Vector3, color: String, solid := false, style := PLAIN, rot := Vector3.ZERO) -> void:
	var orientation := Basis.from_euler(rot)
	if not _parts.has(style):
		_parts[style] = []
	_parts[style].append([Transform3D(orientation.scaled_local(size), pos), Color(color).srgb_to_linear()])
	if solid:
		hull(pos,size,orientation)

func hull(pos: Vector3, size: Vector3, orientation := Basis.IDENTITY) -> void:
	if not _physics:
		_physics = StaticBody3D.new()
		add_child(_physics)
	var body := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	body.shape = shape
	body.transform = Transform3D(orientation,pos)
	_physics.add_child(body)

func bake() -> void:
	for finish in _parts:
		var items: Array = _parts[finish]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		var cube := BoxMesh.new()
		var surface := ShaderMaterial.new()
		surface.shader = SURFACE
		surface.set_shader_parameter("finish",finish)
		if finish == ROAD:
			road_material = surface
		cube.material = surface
		batch.mesh = cube
		batch.instance_count = items.size()
		for i in items.size():
			batch.set_instance_transform(i,items[i][0])
			batch.set_instance_color(i,items[i][1])
		var holder := MultiMeshInstance3D.new()
		holder.multimesh = batch
		add_child(holder)
	_parts.clear()

func lettering(msg: String, pos: Vector3, height: float, color: String, yaw := 0.0) -> Label3D:
	var label := sign3(msg,pos,height,color,yaw)
	label.line_spacing = -9
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	label.shaded = false
	return label

func light(pos: Vector3, color: String, energy: float, radius: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = pos
	lamp.light_color = Color(color)
	lamp.light_energy = energy
	lamp.omni_range = radius
	lamp.shadow_enabled = false
	add_child(lamp)
