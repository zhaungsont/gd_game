extends RefCounted
## One-off shop fixtures. All distances are in metres in the existing street.
const BOTTLES := preload("res://assets/props/gas_bottles_set.glb")
const INK := "173043"
const TEAL := "11bab0"
const YELLOW := "ffb42f"
const WHITE := "f5edd3"
var site
var pane: StandardMaterial3D

func build(world) -> void:
	site = world
	pane = StandardMaterial3D.new()
	pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.albedo_color = Color(0.23,0.65,0.78,0.36)
	pane.roughness = 0.13
	for x in [-18,-6]:
		for side in [-1,1]:
			_window(x+side*3.65, x == -18)
	_door()
	_shutter()
	_passage()
	_shelter()
	_delivery()
	for i in 3:
		_crate(Vector3(-15.8+i*1.29,0.39,-10.87),i)

func _solid(key: String, point: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	site.add_child(body)
	body.position = point
	body.set_meta("action",key)
	var shape := BoxShape3D.new()
	shape.size = size
	var hit := CollisionShape3D.new()
	hit.shape = shape
	hit.position = Vector3.ZERO
	body.add_child(hit)
	return body

func _part(parent: Node3D, point: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	return site.box(point,size,color,false,parent)

func _label(parent: Node3D, title: String, point: Vector3, size: float, color: String, angle := 0.0) -> void:
	var label = site.lettering(title,Vector3.ZERO,size,color,angle)
	label.reparent(parent,false)
	label.position = point

func _window(x: float, alarmed: bool) -> void:
	var body := _solid("glass",Vector3(x,2.18,-8.12),Vector3(4.43,2.44,0.065))
	body.set_meta("alarm",alarmed)
	site.windows.append(body)
	var glass := _part(body,Vector3.ZERO,Vector3(4.43,2.44,0.065),WHITE)
	glass.material_override = pane
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y in [-0.81,-0.72]:
		_part(body,Vector3(0,y,0),Vector3(4.42,0.043,0.075),YELLOW if alarmed else TEAL)
	for dx in [-1.65,1.65]:
		for i in 2:
			var stripe := _part(body,Vector3(dx+0.14*i,0.27,0),Vector3(0.045,0.62,0.068),"b1d1d2")
			stripe.rotation.z = -0.48
	_part(body,Vector3(0,-0.25,0),Vector3(1.53,0.37,0.08),"992f24" if alarmed else INK)
	_label(body,"防盜警報   ALARM" if alarmed else "玻璃   GLASS",Vector3(0,-0.25,0.048),0.127,WHITE)
	site.box(Vector3(x,0.945,-8.12),Vector3(4.5,0.067,0.27),INK)

func _door() -> void:
	var door := _solid("door",Vector3(-18,1.5,-8.12),Vector3(2.7,3,0.15))
	site.door = door
	for s in [-1,1]:
		var leaf := Node3D.new()
		door.add_child(leaf)
		leaf.position.x = s*0.67
		_part(leaf,Vector3.ZERO,Vector3(1.335,3,0.12),"22615c")
		_part(leaf,Vector3(0,0.4,0),Vector3(1.15,1.67,0.15),"173438")
		_part(leaf,Vector3(-s*0.52,-0.21,0),Vector3(0.05,0.6,0.25),YELLOW)
		_part(leaf,Vector3(0,-1.29,0),Vector3(1.29,0.26,0.15),"658380")
		_label(leaf,"營 業 中" if s < 0 else "OPEN",Vector3(0,0.35,0.08),0.208,WHITE)
		_label(leaf,"←" if s < 0 else "→",Vector3(0,-0.01,0.08),0.23,YELLOW)
	site.alarm_light = OmniLight3D.new()
	site.add_child(site.alarm_light)
	site.alarm_light.position = Vector3(-18,2.97,-7.46)
	site.alarm_light.light_color = Color("ff2813")
	site.alarm_light.omni_range = 5.6
	site.alarm_light.light_energy = 0
	site.box(Vector3(-18,3.21,-7.94),Vector3(0.62,0.18,0.23),"b12320")

func _shutter() -> void:
	var body := _solid("shutter",Vector3(-6,2.32,-8.12),Vector3(2.69,2.17,0.18))
	site.shutter = body
	_part(body,Vector3.ZERO,Vector3(2.68,2.16,0.14),"667679")
	for i in 17:
		_part(body,Vector3(0,1.01-0.122*i,0),Vector3(2.67,0.08,0.17),"aab5b1")
	_part(body,Vector3(0,-1.03,0),Vector3(2.69,0.113,0.21),YELLOW)
	_part(body,Vector3.ZERO,Vector3(1.6,0.45,0.19),INK)
	_label(body,"低頭   1.23 m",Vector3(0,0,0.105),0.19,WHITE)

func _passage() -> void:
	var gate := _solid("gate",Vector3(-12,1.29,-11.19),Vector3(0.17,2.58,2.14))
	site.gate = gate
	for sign_x in [-1,1]:
		_label(gate,"捷徑   SHORTCUT",Vector3(0.11*sign_x,0.3,0),0.14,WHITE,sign_x*90)
	for s in [-1,1]:
		_part(gate,Vector3(0,0,s*1.025),Vector3(0.13,2.55,0.093),INK)
		_part(gate,Vector3(0,s*1.23,0),Vector3(0.13,0.104,2.1),INK)
		for i in range(-11,12):
			var z0 := maxf(-1.0,i*0.188-1.22)
			var z1 := minf(1.0,i*0.188+1.22)
			var z := (z0+z1)*0.5
			var bar := _part(gate,Vector3(0,s*(i*0.188-z),z),Vector3(0.018,0.017,(z1-z0)*sqrt(2)),"87969c")
			bar.rotation.x = s*PI/4
	_part(gate,Vector3(0,0.3,0),Vector3(0.19,0.42,1.65),INK)
	_part(gate,Vector3(0,-0.02,0),Vector3(0.18,0.1,1.65),YELLOW)
	for x in [-13.6,-10.4]:
		site.box(Vector3(x,0.014,-11.24),Vector3(2.51,0.014,0.105),YELLOW)

func _shelter() -> void:
	site.box(Vector3(-34.1,3,0),Vector3(4.4,0.28,5.4),INK,true)
	site.box(Vector3(-35.88,1.5,0),Vector3(0.3,3,5.4),INK,true)
	for z in [-2.59,2.59]:
		site.box(Vector3(-34,1.5,z),Vector3(4.06,3,0.22),"306059",true)
		site.box(Vector3(-31.94,1.5,z),Vector3(0.09,3,0.25),TEAL)
	site.box(Vector3(-31.88,2.8,0),Vector3(0.17,0.62,5.39),"137468")
	site.lettering("安全屋    /    SHELTER",Vector3(-31.78,2.8,0),0.29,WHITE,90)
	site.box(Vector3(-32,0.015,0),Vector3(0.14,0.016,4.99),TEAL)
	site.light(Vector3(-34.2,2.42,0),"87fff3",3.3,5.0)
	# Navigation excludes this footprint. Only walkers collide with the boundary.
	var barrier := _solid("protected",Vector3(-33.96,1.5,0),Vector3(4.05,3,5.1))
	barrier.collision_layer = 8
	barrier.collision_mask = 0

func _delivery() -> void:
	var source := BOTTLES.instantiate()
	for i in 3:
		var original = source.find_children("*","MeshInstance3D")[i]
		var body := RigidBody3D.new()
		body.name = "Bottle"+str(i)
		site.add_child(body)
		body.position = Vector3(-21.28+0.61*i,0.49,-6.66+0.23*sin(i*4))
		body.mass = 3
		body.continuous_cd = true
		body.set_meta("action","carry")
		var shape := CylinderShape3D.new()
		shape.height = 0.92
		shape.radius = 0.2
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		var mesh := MeshInstance3D.new()
		mesh.mesh = original.mesh
		var bounds := mesh.get_aabb()
		var basis := Basis(Vector3.UP,0.48+i)*Basis(Vector3.RIGHT,-PI/2)
		basis = basis.scaled(Vector3.ONE*0.92/bounds.size.z)
		mesh.transform = Transform3D(basis,-(basis*bounds.get_center()))
		body.add_child(mesh)
		site.bottles.append(body)
	source.free()
	site.box(Vector3(-20.66,0.013,-6.68),Vector3(2.12,0.019,1.25),"11615c")
	site.lettering("送 貨 區",Vector3(-20.66,0.03,-6.20),0.16,WHITE).rotation_degrees.x = -90

func _crate(pos: Vector3, id: int) -> void:
	var crate := _solid("crate",pos,Vector3(0.81,0.78,0.81))
	site.crates.append(crate)
	_part(crate,Vector3.ZERO,Vector3(0.79,0.77,0.79),"9a5735")
	for s in [-1,1]:
		_part(crate,Vector3(0,0.32*s,0),Vector3(0.82,0.12,0.82),"da8b48")
		_part(crate,Vector3(s*0.35,0,0),Vector3(0.064,0.8,0.835),"443e38")
		_part(crate,Vector3(0,0,s*0.35),Vector3(0.835,0.8,0.064),"443e38")
	_part(crate,Vector3.ZERO,Vector3(0.81,0.25,0.81),"cd4123")
	_label(crate,"0%d   /   FIRE" % (id+1),Vector3(0,0,0.411),0.083,WHITE)
	_label(crate,"0%d" % (id+1),Vector3(-0.411,0,0),0.14,WHITE,-90)
