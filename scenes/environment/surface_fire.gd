extends Node3D
## Active patches use world coordinates, independent of which props have an action.
## Each source feeds a finite outward wave. An occupied patch never refreshes.
const STEP := 0.84
const RINGS := 4
const INTERVAL := 0.57
const LIMIT := 100
const DIRECTIONS := [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
const FLAME := preload("flame.gdshader")
var patches := {}
var _site
var _excluded: Array[RID] = []
var _plane := QuadMesh.new()
var _embers := PlaneMesh.new()

func setup(site) -> void:
	_site = site
	_plane.size = Vector2(1.10,1.0)
	_embers.size = Vector2(1.22,1.22)
	var mat := ShaderMaterial.new()
	mat.shader = preload("embers.gdshader")
	_embers.material = mat
	for body in site.crates+site.bottles+[site.player]:
		_excluded.append(body.get_rid())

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
	if _site.sheltered(origin):
		return
	_add(_cell(origin),origin,0)

func _add(cell: Vector2i, from: Vector3, ring: int) -> void:
	if patches.size()>=LIMIT or patches.has(cell):
		return
	var probe := Vector3(cell.x*STEP,from.y+1.12,cell.y*STEP)
	var hit := _ray(probe,probe-Vector3.UP*2.55)
	if not hit or hit.normal.y < 0.75:
		return
	var point: Vector3 = hit.position
	if _site.sheltered(point) or point.distance_to(_site.SHOP)>_site.RADIUS:
		return
	if not _clear(from,point):
		return
	var fx := _patch(point,cell)
	patches[cell] = {"point":point,"ring":ring,"age":0.0,"fx":fx,"material":fx.get_child(1).material_override}

func _patch(point: Vector3, cell: Vector2i) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = point+Vector3.UP*0.043
	var ground := MeshInstance3D.new()
	ground.mesh = _embers
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ground)
	var mat := ShaderMaterial.new()
	mat.shader = FLAME
	mat.set_shader_parameter("patch",true)
	var variation := fposmod(sin(cell.x*5.89+cell.y*43.21)*723.4,1.0)
	root.position += Vector3(variation-0.5,0,sin(cell.y*71+cell.x*33)*0.5)*0.26
	root.rotation.y = variation*PI
	var flame := MeshInstance3D.new()
	flame.mesh = _plane
	flame.material_override = mat
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.scale.y = 0.43+0.83*variation
	flame.position.y = flame.scale.y*0.42
	root.add_child(flame)
	return root

func advance(delta: float) -> void:
	for key in patches.keys():
		var patch: Dictionary = patches[key]
		var last: float = patch.age
		patch.age += delta
		if patch.age >= _site.BURN-0.00001:
			patch.fx.queue_free()
			patches.erase(key)
			continue
		patch.material.set_shader_parameter("age",patch.age+key.x*0.47+key.y*0.31)
		patch.fx.scale = Vector3.ONE*clampf(minf(patch.age*3.5,_site.BURN-patch.age),0.02,1)
		if last < INTERVAL and patch.age >= INTERVAL and patch.ring < RINGS:
			for offset in DIRECTIONS:
				_add(key+offset,patch.point,patch.ring+1)

func touches(body: Node3D) -> bool:
	var point := body.global_position
	if patches.is_empty() or _site.sheltered(point):
		return false
	var key := _cell(point)
	for x in range(-1,2):
		for z in range(-1,2):
			var patch = patches.get(key+Vector2i(x,z))
			if patch == null or patch.age<0.18:
				continue
			var diff: Vector3 = point-patch.point
			if absf(diff.y)>0.95 or Vector2(diff.x,diff.z).length_squared()>0.76*0.76:
				continue
			if _clear(patch.point,point):
				return true
	return false
