extends Node3D
## Active patches use world coordinates, independent of which props have an action.
## Each source feeds a finite outward wave. An occupied patch never refreshes.
const STEP := 0.84
const RINGS := 4
const INTERVAL := 0.57
const LIMIT := 100 # Ordinary spread budget. Each exploding prop can still light its own spot.
const DIRECTIONS := [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
const FLAME := preload("flame.gdshader")
var patches := {}
var _allowed: Callable
var _active: Callable
var _duration: float
var _excluded: Array[RID] = []
var _plane := QuadMesh.new()
var _embers := PlaneMesh.new()

func setup(ignore: Array, allowed: Callable, duration: float, active := Callable()) -> void:
	_allowed = allowed
	_duration = duration
	_active = active
	_plane.size = Vector2(1.32,1.0)
	_embers.size = Vector2(1.22,1.22)
	var mat := ShaderMaterial.new()
	mat.shader = preload("embers.gdshader")
	_embers.material = mat
	for body in ignore:
		_excluded.append(body.get_rid())

func clear() -> void:
	for entry in patches.values(): entry.fx.free()
	patches.clear()

func _in_range(point: Vector3) -> bool:
	return not _active.is_valid() or _active.call(point)

func _cell(point: Vector3) -> Vector2i:
	return Vector2i(roundi(point.x/STEP),roundi(point.z/STEP))

func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(a,b,1 | 8,_excluded)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query)

func _clear(a: Vector3, b: Vector3) -> bool:
	var level := maxf(a.y,b.y)+0.16
	return _ray(Vector3(a.x,level,a.z),Vector3(b.x,level,b.z)).is_empty()

func seed_at(origin: Vector3) -> void:
	# A moving source can leave a short trail. Each new seed must hit real geometry.
	if not _allowed.call(origin):
		return
	_add(_cell(origin),origin,0)

func seed_blast(origin: Vector3) -> Node3D:
	# Locate the actual floor below an airborne burst without snapping across a wall.
	# A roof or tabletop catches the fire instead of passing it to a lower floor.
	if not _allowed.call(origin): return null
	var ground := _ray(origin,origin-Vector3.UP*12.0)
	if ground.is_empty() or ground.normal.y<.75: return null
	var point: Vector3 = ground.position
	if not _allowed.call(point): return null
	var cell := _cell(point)
	if not patches.has(cell):
		_place(cell,point,0)
	elif not _clear(point,patches[cell].point):
		return null
	elif patches[cell].ring>0:
		# A chain reaction can send a fresh wave from the edge of a fire.
		# Preserve the existing burn timer, even during overlapping blasts.
		patches[cell].ring = 0
		if patches[cell].age>=INTERVAL: _spread(cell,patches[cell])
	return patches[cell].fx

func _add(cell: Vector2i, from: Vector3, ring: int) -> void:
	if patches.size()>=LIMIT or patches.has(cell):
		return
	var probe := Vector3(cell.x*STEP,from.y+1.12,cell.y*STEP)
	var hit := _ray(probe,probe-Vector3.UP*2.55)
	if not hit or hit.normal.y < 0.75:
		return
	var point: Vector3 = hit.position
	if not _allowed.call(point):
		return
	if not _clear(from,point):
		return
	_place(cell,point,ring)

func _place(cell: Vector2i, point: Vector3, ring: int) -> void:
	var fx := _patch(point,cell,ring)
	patches[cell] = {"point":point,"ring":ring,"age":0.0,"fx":fx,"material":fx.get_child(1).material_override}

func _patch(point: Vector3, cell: Vector2i, ring: int) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = point+Vector3.UP*0.025
	var ground := MeshInstance3D.new()
	ground.mesh = _embers
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ground)
	var mat := ShaderMaterial.new()
	mat.shader = FLAME
	mat.set_shader_parameter("patch",true)
	var variation := fposmod(sin(cell.x*5.89+cell.y*43.21)*723.4,1.0)
	root.position += Vector3(variation-0.5,0,sin(cell.y*71+cell.x*33)*0.5)*0.47
	root.rotation.y = variation*PI
	var flame := MeshInstance3D.new()
	flame.mesh = _plane
	flame.material_override = mat
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.scale.x = .65+.46*absf(cos(cell.x+cell.y*4.31))
	flame.scale.y = (.52+1.12*variation)*(1.2-.115*ring)
	flame.position.y = flame.scale.y*.49
	root.add_child(flame)
	return root

func advance(delta: float) -> void:
	for key in patches.keys():
		var patch: Dictionary = patches[key]
		patch.fx.visible = _in_range(patch.point)
		if not patch.fx.visible: continue
		var last: float = patch.age
		patch.age += delta
		if patch.age >= _duration-0.00001:
			patch.fx.queue_free()
			patches.erase(key)
			continue
		patch.material.set_shader_parameter("age",patch.age+key.x*0.47+key.y*0.31)
		patch.fx.scale = Vector3.ONE*clampf(minf(patch.age*3.5,(_duration-patch.age)*.42),0.02,1)
		if last < INTERVAL and patch.age >= INTERVAL and patch.ring < RINGS:
			_spread(key,patch)

func _spread(key: Vector2i, patch: Dictionary) -> void:
	for offset in DIRECTIONS:
		_add(key+offset,patch.point,patch.ring+1)

func touches(body: Node3D) -> bool:
	var point := body.global_position
	if patches.is_empty() or not _allowed.call(point) or not _in_range(point):
		return false
	var key := _cell(point)
	for x in range(-1,2):
		for z in range(-1,2):
			var patch = patches.get(key+Vector2i(x,z))
			if patch == null or patch.age<0.18 or not _in_range(patch.point):
				continue
			var diff: Vector3 = point-patch.point
			if absf(diff.y)>0.95 or Vector2(diff.x,diff.z).length_squared()>0.76*0.76:
				continue
			if _clear(patch.point,point):
				return true
	return false
