extends "../geometry.gd"

const INK := "233748"
const BLUE := "246082"
const MINT := "47dec7"
const ORANGE := "ff6325"
const WHITE := "f8faf1"
const WALL := "c0cbd1"
const GRAY := "818f9c"
const GRID = preload("grid.gdshader")

# Each checkpoint is a safe restart just beyond the previous obstacle.
const STATIONS := [
	["01", "RUN-UP", "Sprint to the orange hurdle", Vector3(0, 0.01, 7), 0],
	["02", "VAULT", "Space close to the low hurdle", Vector3(0, 0.01, -9.5), 0],
	["03", "CLIMB", "Space at the tall ledge", Vector3(0, 0.01, -16), 0],
	["04", "ARCADE", "Turn right and duck under the shutter", Vector3(0, 0.01, -28), -90],
	["05", "ASCENT", "Turn right. Take stairs or ramp", Vector3(20, 0.01, -28), 180],
	["06", "TRANSFER", "Ride the moving deck to the far side", Vector3(20, 2.41, -13), 180],
	["07", "DROP", "Climb the slope, then turn right at the rail", Vector3(20, 2.41, -0.6), 180],
	["08", "FINISH", "Cross the turquoise line", Vector3(10, 0.01, 10), 90]
]
@onready var player := $Player
@onready var hud := $HUD
var stage := 0
var elapsed := 0.0
var best := INF
var running := false
var finished := false
var practice := false
var runway := false
var _time := 0.0
var _lift: AnimatableBody3D

func _ready() -> void:
	daylight()
	_shell()
	_hurdles()
	_arcade()
	_ascent()
	_return()
	_runway()
	hud.setup(player, self)
	reset_course()

func reset_course(index := 0) -> void:
	runway = false
	stage = index
	elapsed = 0
	running = false
	finished = false
	practice = index > 0
	_time = 0
	var station: Array = STATIONS[stage]
	player.reset_at(station[3], deg_to_rad(station[4]))
	hud.notice("STATION RESET" if practice else "READY", 0.8)

func start_runway() -> void:
	reset_course()
	practice = true
	runway = true
	player.reset_at(Vector3(-9, 0.01, 5))
	hud.notice("75 M TEST", 0.8)

func _physics_process(delta: float) -> void:
	_time += delta
	_lift.position.z = -6.5 - cos(_time * TAU / 6.0) * 2.85
	var pos: Vector3 = player.global_position
	if pos.y < -3 or player.hp <= 0:
		reset_course()
		return
	if finished:
		return
	if not running and player.speed > 0.05:
		running = true
	if running:
		elapsed += delta
	if runway:
		if pos.z <= -70:
			finished = true
			running = false
			player.cue.emit("finish")
		return
	var reached := false
	match stage:
		0: reached = absf(pos.x) < 3.25 and pos.z <= -9
		1: reached = absf(pos.x) < 3.25 and pos.z <= -14.0
		2: reached = absf(pos.x) < 3.25 and pos.z <= -25
		3: reached = absf(pos.z + 28) < 3 and pos.x >= 17
		4: reached = absf(pos.x - 20) < 4 and pos.z >= -15 and pos.y >= 2.38
		5: reached = absf(pos.x - 20) < 3 and pos.z >= -1.6 and pos.y >= 2.38
		6: reached = absf(pos.z - 10) < 2.4 and pos.x <= 15.2 and pos.y < 0.2
		7: reached = absf(pos.z - 10) < 2.4 and pos.x <= 4.0
	if reached:
		if stage < STATIONS.size() - 1:
			stage += 1
			player.cue.emit("gate")
		else:
			finished = true
			running = false
			if not practice:
				best = minf(best, elapsed)
			player.cue.emit("finish")

func _shell() -> void:
	var floor_mesh := box(Vector3(3,-0.15,-30.5), Vector3(60,0.3,97), GRAY, true)
	var grid := ShaderMaterial.new()
	grid.shader = GRID
	grid.set_shader_parameter("tint", Color("909eaa"))
	floor_mesh.material_override = grid
	for x in [-26.8,32.8]:
		box(Vector3(x,2,-30.5),Vector3(0.4,4,97),WALL,true)
	for z in [-78.8,17.8]:
		box(Vector3(3,2,z),Vector3(60,4,0.4),WALL,true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4321
	for i in range(38):
		var x := rng.randf_range(-48,54)
		var z := rng.randf_range(-101,25)
		if z > -83:
			x = rng.randf_range(40,61) * (-1 if i % 2 == 0 else 1)
		var h := rng.randf_range(6,24)
		box(Vector3(x,h/2,z),Vector3(8,h,9),"a2b1bb")
		box(Vector3(x,h+0.6,z),Vector3(4,1.2,5),"8e9aa8")
		for j in range(2,int(h),3):
			box(Vector3(x,j,z),Vector3(8.03,0.55,9.03),"667c8e")
	for z in [-35.0,15.8]:
		box(Vector3(14,1.65,z),Vector3(34,3.3,0.4),INK,true)
	for z in [-3,-15,-24]:
		for side in [-1,1]:
			var x: float = side * 3.45
			box(Vector3(x,0.43,z),Vector3(0.35,0.86,5),WALL,true)
			box(Vector3(x,0.81,z),Vector3(0.38,0.1,5),INK)
	for x in [-2.6,2.6]:
		box(Vector3(x,0.007,-11),Vector3(0.08,0.01,40),WHITE)
	for i in range(16):
		var z := 6.0 - 2*i
		box(Vector3(-2.25,0.009,z), Vector3(0.65 if i%5==0 else 0.28,0.012,0.09), WHITE)
		if i%5 == 0:
			sign3("%02d M" % (i*2),Vector3(-1.45,0.016,z),0.22,WHITE).rotation_degrees.x = -90
	for z in [4,1,-2,-5,-8,-16,-24]:
		_arrow(0,z,0)
	for x in [2.5,6,12,16]:
		_arrow(x,-28,-90)
	for z in [-26,-24]:
		_arrow(20,z,180)
	for x in [12,9,6]:
		_arrow(x,10,90)

func _arrow(x: float, z: float, yaw: float, y := 0.0) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = Vector3(x,y+0.018,z)
	root.rotation_degrees.y = yaw
	for side in [-1,1]:
		var mark := box(Vector3(side*0.31,0,0),Vector3(0.79,0.01,0.17),WHITE,false,root)
		mark.rotation_degrees.y = -side*32

func _hurdles() -> void:
	# Low and high faces use actual marked heights.
	box(Vector3(0,0.475,-12),Vector3(5.8,0.95,0.48),ORANGE,true)
	box(Vector3(0,0.92,-12),Vector3(5.82,0.06,0.5),WHITE)
	sign3("02    /    VAULT      0.95 M",Vector3(0,0.49,-11.75),0.29,INK)
	box(Vector3(0,0.825,-21.5),Vector3(5.8,1.65,3),BLUE,true)
	box(Vector3(0,1.605,-21.5),Vector3(5.82,0.09,3.02),MINT)
	sign3("03    /    CLIMB      1.65 M",Vector3(0,1.12,-19.99),0.3,WHITE)
	for x in [-3.35,3.35]:
		box(Vector3(x,2.5,-10),Vector3(0.42,5,0.48),INK,true)
		box(Vector3(x,1.45,-9.74),Vector3(0.42,2.9,0.06),ORANGE)
	box(Vector3(0,4.4,-10),Vector3(7.12,1.28,0.5),INK,true)
	sign3("02    /    VAULT", Vector3(0,4.4,-9.735),0.62,WHITE)
	box(Vector3(-3.12,4.4,-9.735),Vector3(0.16,0.8,0.04),ORANGE)
	box(Vector3(0,2,-31.1),Vector3(6,4,0.4),INK,true)
	sign3("04   /   ARCADE    ›",Vector3(0,2.5,-30.89),0.47,WHITE)
	sign3("騎 樓    →",Vector3(0,1.44,-30.89),0.65,MINT)
	# Parallel arcade frontage and lane-side numerals.
	box(Vector3(9,3,-7),Vector3(6,6,31),WALL,true)
	for z in range(-21,9,4):
		box(Vector3(6,1.68,z),Vector3(0.13,3.35,3.7),INK)
		box(Vector3(6,4.9,z),Vector3(0.13,1.4,3.5),BLUE)
		box(Vector3(4.5,1.72,z),Vector3(0.38,3.44,0.38),WALL,true)
	box(Vector3(5,3.57,-7),Vector3(2.5,0.3,31),INK,true)
	box(Vector3(5,3.78,-7),Vector3(2.5,0.14,31),ORANGE)
	sign3("01",Vector3(9,3.4,8.53),2.1,INK)

func _arcade() -> void:
	for side in [-1,1]:
		var z: float = -28.0 + side * 2.8
		for x in range(3,17,4):
			box(Vector3(x,2,z),Vector3(0.38,4,0.38),WHITE,true)
			box(Vector3(x,0.35,z),Vector3(0.42,0.7,0.42),BLUE)
		box(Vector3(9,1.8,-28.0+side*1.91), Vector3(0.55,3.6,2.2),BLUE,true)
	box(Vector3(9,4.15,-28),Vector3(16,0.35,6.5),WALL,true)
	box(Vector3(9,2.44,-28),Vector3(0.45,2.44,1.64),GRAY,true)
	for i in range(12):
		box(Vector3(8.756,1.26+i*0.18,-28),Vector3(0.035,0.04,1.6),INK)
	box(Vector3(8.7,1.27,-28),Vector3(0.15,0.1,1.62),ORANGE)
	sign3("CROUCH   /   1.22 M",Vector3(8.69,3.2,-28),0.32,WHITE,-90)
	sign3("05    /    ASCENT    ›",Vector3(23.7,1.5,-28),0.41,WHITE,-90)
	box(Vector3(24,1.75,-28),Vector3(0.4,3.5,6),INK,true)

func _ascent() -> void:
	# Stair treads have a continuous walking surface to avoid capsule judder.
	for i in range(12):
		var h := 0.2*(i+1)
		box(Vector3(22,h/2,-21.75+i*0.5),Vector3(4,h,0.5),WHITE if i%2==0 else WALL)
	_slope(22,-22,-16,0,2.4,4,false)
	_slope(18,-22,-16,0,2.4,4,true)
	for x in [18,22]:
		sign3("RAMP" if x==18 else "STAIRS", Vector3(x,0.03,-23),0.38,WHITE,180).rotation_degrees.x = -90
	box(Vector3(20,1.2,-13.5),Vector3(8,2.4,5),GRAY,true)
	box(Vector3(20,2.41,-11.15),Vector3(8,0.02,0.27),MINT)
	sign3("06    /    TRANSFER", Vector3(20,2.43,-12.4),0.37,WHITE,180).rotation_degrees.x = -90
	_lift = AnimatableBody3D.new()
	_lift.name = "Shuttle"
	_lift.position = Vector3(20,2.2,-9.35)
	add_child(_lift)
	var shape := BoxShape3D.new()
	shape.size = Vector3(5.8,0.4,3.18)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	_lift.add_child(collision)
	box(Vector3.ZERO,shape.size,ORANGE,false,_lift)
	for x in [-2.65,2.65]:
		box(Vector3(x,0.209,0),Vector3(0.14,0.013,3.1),WHITE,false,_lift)
	box(Vector3(20,1.2,-0.1),Vector3(8,2.4,3.8),BLUE,true)
	box(Vector3(20,2.412,-1.85),Vector3(8,0.02,0.25),MINT)
	_slope(20,1.8,8,2.4,5,8,true)

func _slope(x: float, z1: float, z2: float, y1: float, y2: float, width: float, visible: bool) -> void:
	var slope := Vector2(z2-z1,y2-y1)
	var center := Vector3(x,(y1+y2)/2,(z1+z2)/2)
	var rot := -slope.angle()
	var mesh := box(center - Vector3.UP.rotated(Vector3.RIGHT,rot)*0.14,Vector3(width,0.28,slope.length()),BLUE,true)
	mesh.rotation.x = rot
	mesh.visible = visible

func _return() -> void:
	box(Vector3(20,2.5,10.2),Vector3(8,5,4.4),GRAY,true)
	box(Vector3(20,5.6,12.3),Vector3(8,1.2,0.2),INK,true)
	sign3("07    /    DROP     5 M     ›", Vector3(20,5.65,12.18),0.39,WHITE,180)
	box(Vector3(16.14,5.013,10.2),Vector3(0.25,0.02,4.4),ORANGE)
	_arrow(18,10,90,5)
	for z in [8.1,11.9]:
		box(Vector3(4,2,z), Vector3(0.3,4,0.3),BLUE,true)
	box(Vector3(4,3.69,10),Vector3(0.38,0.84,4.15),MINT,true)
	sign3("FINISH",Vector3(4.2,3.68,10),0.43,INK,90)
	box(Vector3(4,0.016,10),Vector3(0.3,0.02,4),MINT)

func _runway() -> void:
	for x in [-12,-6]:
		box(Vector3(x,0.014,-32.5),Vector3(0.1,0.02,79),MINT)
	for m in range(0,76,5):
		box(Vector3(-9,0.018,5-m),Vector3(5.9,0.012,0.09),WHITE)
		sign3("%02d M" % m,Vector3(-11,0.035,5.6-m),0.3,WHITE).rotation_degrees.x = -90
	box(Vector3(-9,2,-72),Vector3(7,4,0.4),BLUE,true)
	sign3("75 M",Vector3(-9,2,-71.78),1.4,WHITE)
	sign3("SPRINT   /   75 M",Vector3(-9,0.02,7.0),0.43,WHITE).rotation_degrees.x = -90
