extends SceneTree
## Optional source for the original scooter model. The checked-in GLB runs without this tool.
var model := Node3D.new()
var materials := {}

func _initialize() -> void:
	model.name = "CityScooter"
	var gloss := "8f292a"
	var trim := "293139"
	for x in [-0.60,0.60]:
		disc(Vector3(x,0.25,0),0.245,0.15,"171a1c")
		disc(Vector3(x,0.25,0),0.155,0.16,"747d82")
		disc(Vector3(x,0.25,0),0.082,0.18,trim)
	oval(Vector3(0.57,0.432,0),Vector3(0.57,0.15,0.225),gloss)
	rect(Vector3(-0.32,0.275,0),Vector3(0.9,0.19,0.35),trim)
	rect(Vector3(0.17,0.245,0),Vector3(0.51,0.08,0.4),trim)
	oval(Vector3(-0.38,0.51,0),Vector3(1.0,0.51,0.52),gloss,10)
	oval(Vector3(-0.38,0.76,0),Vector3(0.93,0.18,0.505),trim,8)
	rect(Vector3(-0.82,0.604,0),Vector3(0.075,0.084,0.33),"fa432b",8)
	rect(Vector3(-0.849,0.505,0),Vector3(0.02,0.103,0.2),"d0cbae",20)
	rect(Vector3(-0.61,0.32,0.213),Vector3(0.45,0.11,0.1),"50535a",9)
	oval(Vector3(0.43,0.64,0),Vector3(0.23,0.84,0.46),gloss,-7)
	oval(Vector3(0.46,0.65,0),Vector3(0.22,0.67,0.33),trim,-7)
	rect(Vector3(0.463,1.05,0),Vector3(0.065,0.066,0.68),trim)
	oval(Vector3(0.471,1.066,0),Vector3(0.25,0.18,0.48),gloss)
	oval(Vector3(0.58,1.075,0),Vector3(0.073,0.127,0.266),"ebeacb")
	for s in [-1,1]:
		rect(Vector3(0.46,1.168,s*0.265),Vector3(0.017,0.24,0.017),"7e8b90",-15)
		oval(Vector3(0.493,1.287,s*0.265),Vector3(0.042,0.092,0.155),trim)
		rect(Vector3(-0.3,0.123,0.132*s),Vector3(0.025,0.24,0.034),trim,-10)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(model,state)
	if err == OK:
		err = doc.write_to_filesystem(state,"res://assets/vehicles/scooters/prototype/scooter.glb")
	model.free()
	quit(err)

func _part(pos: Vector3, mesh: PrimitiveMesh, color: String, degrees: float) -> void:
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.35 if color == "8f292a" else 0.7
		mat.resource_name = "Body" if color == "8f292a" else "Trim" + color
		materials[color] = mat
	mesh.material = materials[color]
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.rotation_degrees.z = degrees
	model.add_child(part,true)
	part.owner = model

func rect(pos: Vector3, size: Vector3, color: String, angle := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_part(pos,mesh,color,angle)

func oval(pos: Vector3, size: Vector3, color: String, angle := 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 16
	mesh.rings = 8
	_part(pos,mesh,color,angle)
	model.get_child(-1).scale = size

func disc(pos: Vector3, radius: float, width: float, color: String) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 20
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = width
	_part(pos,mesh,color,0)
	model.get_child(-1).rotation_degrees.x = 90
