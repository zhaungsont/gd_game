@tool
extends Node3D
## A single editable selection from the original artist's sheet of freight props.
@export var prefix := "ind_wooden_crates_04_tarp_"
@export var size_factor := 0.68
@export var solid := true

func _ready() -> void:
	var art := $Art
	var bounds := AABB()
	var selected := []
	for mesh in art.find_children("*","MeshInstance3D",true,false):
		if not mesh.name.begins_with(prefix):
			mesh.hide()
			continue
		selected.append(mesh)
		var box: AABB = global_transform.affine_inverse()*mesh.global_transform*mesh.get_aabb()
		bounds = bounds.merge(box) if bounds.has_volume() else box
		mesh.visibility_range_end = 74
	if selected.is_empty():
		push_warning("Unknown cargo selection "+prefix)
		return
	art.scale *= size_factor
	art.position = -(bounds.get_center()-Vector3.UP*bounds.size.y*0.5)*size_factor
	if solid:
		var body := StaticBody3D.new()
		add_child(body)
		var proxy := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = bounds.size*size_factor*Vector3(.92,1,.92)
		proxy.shape = shape
		proxy.position.y = shape.size.y*.5
		body.add_child(proxy)
