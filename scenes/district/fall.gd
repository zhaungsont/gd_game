extends Node3D
## Eleven constrained bodies drive either rig. The skin retains its last pose
## when the bodies are released, so corpses need no ongoing simulation.
const BONES := ["Hips","Chest","Head","LUpper","LLower","RUpper","RLower","LThigh","LShin","RThigh","RShin"]
const MIX := ["Hips","Spine1","Head","LeftArm","LeftForeArm","RightArm","RightForeArm","LeftUpLeg","LeftLeg","RightUpLeg","RightLeg"]
const PARENT := [-1,0,1,1,3,1,5,0,7,0,9]
const RADII := [.127,.146,.104,.06,.054,.06,.054,.085,.065,.085,.065]
const MASSES := [6.0,8.0,3.1,2.3,1.6,2.3,1.6,4.5,3.1,4.5,3.1]
const MAX_TIME := 5.0
var skin: Skeleton3D
var ids: Array[int] = []
var bodies: Array[RigidBody3D] = []
var local_bind: Array[Transform3D] = []
var age := 0.0
var still := 0.0
var finished := false

func _bone(label: String) -> int:
	for i in skin.get_bone_count():
		if skin.get_bone_name(i).begins_with("mixamorig_"+label+"_"): return i
	return -1

func _point(id: int) -> Vector3:
	return skin.global_transform*skin.get_bone_global_pose(id).origin

func begin(walker: Node3D, velocity: Vector3) -> bool:
	var guest: bool = walker._guest!=null
	skin = walker._guest.find_children("*","Skeleton3D",true,false)[0] if guest else walker.pose
	for i in BONES.size():
		var bone := _bone(MIX[i]) if guest else skin.find_bone(BONES[i])
		if bone<0: return false
		ids.append(bone)
	if guest: walker._guest_clip.pause()
	var points: Array[Vector3] = []
	for id in ids: points.append(_point(id))
	for i in ids.size():
		var a := points[i]
		var b := a
		match i:
			0,1,3,5,7,9: b = points[i+1]
			2: b = _point(_bone("HeadTop_End")) if guest else a+Vector3.UP*.195
			4,6:
				if guest: b = _point(_bone("LeftHand" if i==4 else "RightHand"))
				else: b = a+(a-points[i-1]).normalized()*.30
			8,10:
				var end_bone := _bone("LeftFoot" if i==8 else "RightFoot") if guest else skin.find_bone("LFoot" if i==8 else "RFoot")
				b = _point(end_bone)
		var body := RigidBody3D.new()
		body.mass = MASSES[i]
		body.collision_layer = 32
		body.collision_mask = 1
		body.angular_damp = 2.6
		body.linear_damp = .32
		body.can_sleep = true
		body.continuous_cd = i<3
		var axis := (b-a).normalized()
		var orientation := Basis(Quaternion(Vector3.UP,axis))
		body.transform = global_transform.affine_inverse()*Transform3D(orientation,(a+b)*.5)
		var collider := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = RADII[i]
		shape.height = maxf(a.distance_to(b)+.035,2.0*RADII[i])
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
		bodies.append(body)
		local_bind.append(body.global_transform.affine_inverse()*skin.global_transform*skin.get_bone_global_pose(ids[i]))
		if i>0:
			var joint := ConeTwistJoint3D.new()
			joint.swing_span = .44 if i<3 else (1.17 if i in [3,5,7,9] else .94)
			joint.twist_span = .27 if i<3 else .39
			joint.transform = global_transform.affine_inverse()*Transform3D(Basis(Quaternion(Vector3.RIGHT,axis)),a)
			add_child(joint)
			joint.node_a = joint.get_path_to(bodies[PARENT[i]])
			joint.node_b = joint.get_path_to(body)
		body.linear_velocity = velocity*(1.08 if i<3 else .88)
	# Offset the torso so a standing pose always topples.
	bodies[1].apply_central_impulse((velocity.normalized()+Vector3(.05,0,.15))*5)
	bodies[1].angular_velocity = Vector3.UP.cross(velocity).normalized()*1.9
	return true

func _physics_process(delta: float) -> void:
	if finished: return
	age += delta
	var slow := true
	var space := skin.global_transform.affine_inverse()
	for i in bodies.size():
		var part := bodies[i]
		if not part.sleeping and (part.linear_velocity.length_squared()>.015 or part.angular_velocity.length_squared()>.16):
			slow = false
		skin.set_bone_global_pose(ids[i],space*part.global_transform*local_bind[i])
	still = still+delta if slow else 0.0
	if still>.36 or age>=MAX_TIME:
		finish()

func finish() -> void:
	if finished: return
	finished = true
	get_parent().death = 1.0
	set_physics_process(false)
	queue_free()
