@tool
extends Node3D
## The imported FBX files have named parts but no image maps. Apply the
## shared finishes by mesh name so edits do not depend on import order.
@export var finishes: Dictionary[String, Material] = {}
@export var far_distance := 0.0

func _ready() -> void:
	for part in $Art.find_children("*", "MeshInstance3D", true, false):
		if finishes.has(part.name):
			part.material_override = finishes[part.name]
		if far_distance > 0.0:
			part.visibility_range_end = far_distance
			part.visibility_range_end_margin = 5.0
