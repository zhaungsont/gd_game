extends Skeleton3D
## Prototype skin for samsikua's static Zombie Woman T-pose, in metres, facing +Z.
## Skin weights are generated once per encounter and shared between the walkers.
const SOURCE := preload("res://assets/characters/zombies/walker/zombie_woman.glb")
const JOINTS := ["Hips","Chest","Head","LUpper","LLower","RUpper","RLower","LThigh","LShin","LFoot","RThigh","RShin","RFoot"]
const PARENTS := [-1,0,1,1,3,1,5,0,7,8,0,10,11]
const PIVOTS := [
	Vector3(0,0.91,0),Vector3(0,1.13,0),Vector3(0,1.49,0),
	Vector3(-0.162,1.405,-0.04),Vector3(-0.45,1.395,-0.05),
	Vector3(0.162,1.405,-0.04),Vector3(0.45,1.395,-0.05),
	Vector3(-0.078,0.89,0),Vector3(-0.074,0.495,-0.035),Vector3(-0.074,0.09,-0.066),
	Vector3(0.078,0.89,0),Vector3(0.074,0.495,-0.035),Vector3(0.074,0.09,-0.066)
]
var phase := 0.0
var clock := 0.0

static func skin_mesh() -> ArrayMesh:
	var result := ArrayMesh.new()
	var source := SOURCE.instantiate()
	for part in source.find_children("*","MeshInstance3D"):
		var data: Array = part.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var tangent: PackedFloat32Array = data[Mesh.ARRAY_TANGENT]
		var bones := PackedInt32Array()
		var weights := PackedFloat32Array()
		bones.resize(vertices.size()*4)
		weights.resize(vertices.size()*4)
		for i in vertices.size():
			var raw := vertices[i]
			var p := Vector3(raw.x, raw.z, -raw.y)*0.01
			vertices[i] = p
			var n := normals[i]
			normals[i] = Vector3(n.x,n.z,-n.y)
			var k := i*4
			var temp := tangent[k+1]
			tangent[k+1] = tangent[k+2]
			tangent[k+2] = -temp
			var x := absf(p.x)
			var a := 0
			var b := 1
			var w := smoothstep(1.01,1.25,p.y)
			if p.y > 1.29 and x > 0.13:
				var arm := 3 if p.x < 0 else 5
				if x < 0.30:
					a = 1
					b = arm
					w = smoothstep(0.13,0.216,x)
				else:
					a = arm
					b = arm+1
					w = smoothstep(0.39,0.51,x)
			elif p.y > 1.4:
				a = 1
				b = 2
				w = smoothstep(1.425,1.53,p.y)
			elif p.y < 0.94:
				var leg := 7 if p.x < 0 else 10
				if p.y > 0.65:
					b = leg
					w = 1-smoothstep(0.77,0.94,p.y)
				elif p.y > 0.20:
					a = leg
					b = leg+1
					w = 1-smoothstep(0.425,0.56,p.y)
				else:
					a = leg+1
					b = leg+2
					w = 1-smoothstep(0.058,0.14,p.y)
			bones[k] = a
			bones[k+1] = b
			weights[k] = 1.0-w
			weights[k+1] = w
		data[Mesh.ARRAY_VERTEX] = vertices
		data[Mesh.ARRAY_NORMAL] = normals
		data[Mesh.ARRAY_TANGENT] = tangent
		data[Mesh.ARRAY_BONES] = bones
		data[Mesh.ARRAY_WEIGHTS] = weights
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		result.surface_set_material(result.get_surface_count()-1,part.mesh.surface_get_material(0))
	source.free()
	result.custom_aabb = AABB(Vector3(-1,-0.3,-2.0),Vector3(2,2.5,4))
	return result

func setup(mesh: ArrayMesh, index: int) -> void:
	for i in JOINTS.size():
		add_bone(JOINTS[i])
		var origin: Vector3 = PIVOTS[i]
		if i > 0:
			set_bone_parent(i,PARENTS[i])
			origin -= PIVOTS[PARENTS[i]]
		set_bone_rest(i,Transform3D(Basis.IDENTITY,origin))
	reset_bone_poses()
	var body := MeshInstance3D.new()
	body.mesh = mesh
	body.skin = create_skin_from_rest_transforms()
	body.skeleton = NodePath("..")
	add_child(body)
	phase = index * 1.477
	clock = index * 2.5
	animate(0,0,0,0,0)

func _turn(i: int, x: float, y: float, z: float) -> void:
	set_bone_pose_rotation(i,Quaternion.from_euler(Vector3(x,y,z)))

func animate(dt: float, speed: float, strike: float, flinch: float, fall: float) -> void:
	clock += dt
	phase += dt*speed*TAU/1.65
	var moving := clampf(speed/0.64,0,1)
	var step := sin(phase)*moving
	var limp := sin(phase*2.0)*moving
	var sway := sin(clock*2.13)
	var collapse := smoothstep(0,1,fall)
	var y := 0.895 - 0.025*absf(step) + 0.008*sway
	set_bone_pose_position(0, Vector3(0.026*step,lerpf(y,0.128,collapse),-0.33*collapse))
	_turn(0,-collapse*1.55,step*0.107,0.035*step)
	_turn(1,0.17+0.042*limp+strike*0.27-flinch*0.42,-0.14*step,0.043*sway)
	_turn(2,-0.105+0.065*sway,0.13*sin(clock*1.57),-0.15+0.08*step)
	for side in 2:
		var s := -1.0 if side == 0 else 1.0
		var leg := 7+side*3
		var arm := 3+side*2
		var swing := s*step
		var bend := maxf(0,s*cos(phase))*moving*0.51+0.045
		_turn(leg,-0.44*swing-0.38*bend,0,0)
		_turn(leg+1,bend,0,0)
		_turn(leg+2,0.28*swing-0.4*bend,0,0)
		var reach := 1.08 + 0.25*s + 0.146*swing + 0.38*strike
		_turn(arm,-reach,0,-s*(1.43+0.08*sway))
		_turn(arm+1,0,-s*0.13,-s*(0.21+0.16*sway))
