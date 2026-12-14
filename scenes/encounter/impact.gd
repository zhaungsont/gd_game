extends RefCounted
## Marks use a bounded list per encounter. The short-lived spray and dust
## have independent lifetimes so a dead or removed target never owns them.
const CHIP := preload("res://assets/effects/impacts/chip.png")
const MIST := preload("res://assets/effects/impacts/mist.png")
const STAINS := [preload("res://assets/effects/impacts/splash0.png"),
	preload("res://assets/effects/impacts/splash1.png"),
	preload("res://assets/effects/impacts/splash2.png")]
const LIMIT := 64

static func clear(parent: Node3D) -> void:
	var marks := parent.get_node_or_null("Marks")
	if marks: marks.free()
	for child in parent.get_children():
		if child.has_meta("short_impact"): child.queue_free()

static func play(parent: Node3D, point: Vector3, normal: Vector3, flesh: bool, dir := Vector3.ZERO, fixed := true) -> void:
	if normal.is_zero_approx(): return
	if flesh:
		_spray(parent,point,normal,true)
		_cloud(parent,point+normal*.048,normal,true)
		# Check the backdrop first. A second short ray puts fallout onto
		# the pavement even in an open street. Both stop at real surfaces.
		for delta in [dir*2.6,dir*.58+Vector3.DOWN*2.5]:
			if delta.is_zero_approx(): continue
			var query := PhysicsRayQueryParameters3D.create(point,point+delta,1,[parent.player.get_rid()])
			var contact := parent.get_world_3d().direct_space_state.intersect_ray(query)
			if not contact.is_empty() and contact.collider is StaticBody3D:
				_mark(parent,contact.position,contact.normal,true)
				break
	else:
		if fixed: _mark(parent,point,normal,false)
		_spray(parent,point,normal,false)
		_cloud(parent,point+normal*.03,normal,false)

static func _mark(parent: Node3D, point: Vector3, normal: Vector3, flesh: bool) -> void:
	if normal.is_zero_approx(): return
	var marks := parent.get_node_or_null("Marks")
	if not marks:
		marks = Node3D.new()
		marks.name = "Marks"
		parent.add_child(marks)
	if marks.get_child_count()>=LIMIT:
		var oldest := marks.get_child(0)
		marks.remove_child(oldest)
		oldest.queue_free()
	var mark := Decal.new()
	mark.name = "Blood" if flesh else "Chip"
	mark.texture_albedo = STAINS.pick_random() if flesh else CHIP
	mark.cull_mask = 1
	mark.normal_fade = .58
	mark.distance_fade_enabled = true
	mark.distance_fade_begin = 21 if flesh else 12
	mark.distance_fade_length = 6
	var size := randf_range(.64,1.18) if flesh else randf_range(.085,.135)
	mark.size = Vector3(size,.28 if flesh else .17,size)
	marks.add_child(mark)
	mark.global_transform = Transform3D(Basis(Quaternion(Vector3.UP,normal.normalized()))*Basis(Vector3.UP,randf_range(-PI,PI)),point)

static func _cloud(parent: Node3D, p: Vector3, normal: Vector3, flesh: bool) -> void:
	for i in (3 if flesh else 1):
		var cloud := MeshInstance3D.new()
		cloud.set_meta("short_impact",true)
		var plane := QuadMesh.new()
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.billboard_keep_scale = true
		mat.albedo_texture = MIST if i<2 else STAINS.pick_random()
		mat.albedo_color = (Color("700812bb") if flesh else Color("ae9d8177")) if i<2 else Color(1,1,1,.85)
		mat.disable_receive_shadows = true
		plane.material = mat
		cloud.mesh = plane
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(cloud)
		cloud.global_position = p
		cloud.scale = Vector3.ONE*.16
		var tween := cloud.create_tween().set_parallel()
		var length := .18 if i==2 else randf_range(.24,.36)
		var size := .7 if i==2 else (.86 if flesh else .49)
		var drift := normal*randf_range(.12,.27)+Vector3(randf_range(-.14,.14),.07,randf_range(-.12,.12))
		tween.tween_property(cloud,"scale",Vector3.ONE*size,length).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(cloud,"position",cloud.position+drift,length)
		tween.tween_property(mat,"albedo_color:a",0.0,length).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.chain().tween_callback(cloud.queue_free)

static func _spray(parent: Node3D, point: Vector3, normal: Vector3, flesh: bool) -> void:
	var spray := CPUParticles3D.new()
	spray.set_meta("short_impact",true)
	spray.name = "BloodSpray" if flesh else "Dust"
	spray.emitting = false
	spray.one_shot = true
	spray.amount = 62 if flesh else 9
	spray.lifetime = .43 if flesh else .23
	spray.explosiveness = 1.0
	spray.local_coords = false
	spray.direction = (normal+Vector3.UP*.43).normalized()
	spray.spread = 63
	spray.initial_velocity_min = .7
	spray.initial_velocity_max = 4.25 if flesh else 2.45
	spray.gravity = Vector3(0,-10.5,0)
	spray.scale_amount_min = .15
	spray.scale_amount_max = 1.0
	spray.scale_amount_curve = Curve.new()
	spray.scale_amount_curve.add_point(Vector2(0,1))
	spray.scale_amount_curve.add_point(Vector2(.46,.79))
	spray.scale_amount_curve.add_point(Vector2(1,0))
	spray.particle_flag_align_y = true
	var tint := StandardMaterial3D.new()
	tint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.vertex_color_use_as_albedo = true
	spray.color_ramp = Gradient.new()
	spray.color_ramp.colors = PackedColorArray([Color("ae0811"),Color("380409")]) if flesh else PackedColorArray([Color("ffe3b2"),Color("675441")])
	var drop := SphereMesh.new()
	drop.radial_segments = 5
	drop.rings = 2
	drop.radius = .014 if flesh else .011
	drop.height = drop.radius*(4.6 if flesh else 2.2)
	drop.material = tint
	spray.mesh = drop
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(spray)
	spray.global_position = point+normal*.04
	spray.finished.connect(spray.queue_free)
	spray.emitting = true
