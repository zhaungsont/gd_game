extends "kit.gd"
const BAY = preload("frontage.gd")
const SCOOTER = preload("res://assets/vehicles/scooters/prototype/scooter.glb")
const ATMOSPHERE = preload("atmosphere.gd")
const NAMES := ["Sun","Overcast","Sunset","Night","Heavy rain"]
const VIEWS := ["Free walk","Street","Above"]
const EYE := Vector3(-29,1.62,-1.25)
const ROOF := Vector3(-30,19.4,3.55)
@onready var player := get_node_or_null("Player")
@onready var hud := get_node_or_null("HUD")
var viewpoint: Camera3D
var mode := 0
var view := 0
var weather: ATMOSPHERE
var scooters := 0
var interactive_shops := false

func _ready() -> void:
	daylight()
	_road()
	_row(-1,[1,0,2,5,4,3])
	_row(1,[4,7,6,3,1,5])
	_distance()
	bake()
	viewpoint = Camera3D.new()
	weather = ATMOSPHERE.new()
	add_child(viewpoint)
	add_child(weather)
	weather.setup($Weather.environment,$Sun,road_material)
	set_weather(0)
	hud.setup(player,self)
	reset_street()

func _process(_delta: float) -> void:
	weather.follow(get_viewport().get_camera_3d().global_position)

func _physics_process(_delta: float) -> void:
	if player.position.y < -2 or player.hp <= 0:
		reset_street()

func set_weather(index: int) -> void:
	mode = index
	weather.apply(mode)

func reset_street() -> void:
	player.reset_at(Vector3(EYE.x,0.01,EYE.z),deg_to_rad(-69))
	set_view(0)

func set_view(index: int) -> void:
	view = index
	player.process_mode = Node.PROCESS_MODE_INHERIT if index == 0 else Node.PROCESS_MODE_DISABLED
	if index == 0:
		player.camera.make_current()
	else:
		viewpoint.fov = 73 if index == 1 else 58
		viewpoint.position = EYE if index == 1 else ROOF
		viewpoint.look_at(Vector3(-16,3.14,-6.3) if index == 1 else Vector3(-14,4.38,-2.7))
		viewpoint.reset_physics_interpolation()
		viewpoint.make_current()

func _road() -> void:
	const WHITE := "d9d9ca"
	block(Vector3(0,-0.165,0),Vector3(100,0.3,34),"535453",false,ROAD)
	hull(Vector3(0,-0.16,0),Vector3(99,0.32,34))
	for s in [-1,1]:
		var side := float(s)
		block(Vector3(0,-0.07,side*10.46),Vector3(72,0.14,11.08),"a8a698",false,TILE)
		block(Vector3(0,-0.004,side*4.84),Vector3(72,0.012,0.15),"b3342d")
		for x in [-17.5,19.7]:
			block(Vector3(x,-0.005,side*0.097),Vector3(31,0.01,0.095),"d9a22f")
		for x in [-31,-23,-16,-6,7,14,21,28]:
			block(Vector3(x,-0.004,side*3.06),Vector3(5.0,0.01,0.074),WHITE)
			for k in 6:
				block(Vector3(x-2.5+k,-0.004,side*3.94),Vector3(0.05,0.01,1.73),WHITE)
		for x in [-35,1,35]:
			for i in 5:
				block(Vector3(x,-0.003,side*(0.49+i*0.93)),Vector3(2.67,0.013,0.46),WHITE)
		var slow := lettering("慢",Vector3(-6*side,0.016,side*1.52),1.6,WHITE)
		slow.rotation_degrees = Vector3(-90,-90*side,0)
		slow.scale.y = 1.45
		for x in [-32,-12,3.4,24]:
			_pole(x,side)
		for y in [6.3,6.65,7.15,7.25]:
			for i in 38:
				var sag := 0.32 * sin(i*PI/9.0)
				block(Vector3(-37+2*i,y+sag,side*4.05),Vector3(2.05,0.033,0.033),"242931",false,PLAIN,Vector3(0,0,0.054*cos(i*PI/9.0)))
	# Bound the prototype without dividing the arcade into discrete cells.
	for s in [-1,1]:
		hull(Vector3(36.3*s,3,0),Vector3(0.4,6,33))
		for z in [-12,12]:
			hull(Vector3(36.05*s,3,z),Vector3(0.3,6,8.2))

func _pole(x: float, side: float) -> void:
	var z := 4.08*side
	block(Vector3(x,4.15,z),Vector3(0.18,8.3,0.18),"6b6b61",true)
	for i in 8:
		block(Vector3(x,0.13+i*0.159,z),Vector3(0.203,0.16,0.203),"dda329" if i%2 else "262526")
	block(Vector3(x,6.07,z-side*0.82),Vector3(0.112,0.09,1.76),"545b5d")
	block(Vector3(x,6.03,z-side*1.68),Vector3(0.42,0.13,0.86),"ffedd4",false,LIT)
	light(Vector3(x,5.76,z-side*1.68),"ffd39a",2.4,9)
	if side == -1 and x in [-12.0,24.0]:
		block(Vector3(x,4.98,z+1.44),Vector3(0.12,0.08,3.14),"596562")
		block(Vector3(x,4.42,z+1.68),Vector3(0.134,1.09,2.67),"e3e6d9")
		block(Vector3(x,4.42,z+1.68),Vector3(0.163,1.015,2.6),"166548")
		lettering("和平東路",Vector3(x-0.09,4.61,z+1.68),0.349,"ffffff",-90)
		lettering("Heping E. Rd.",Vector3(x-0.09,4.16,z+1.68),0.162,"ffffff",-90)
	if x == 3.4:
		block(Vector3(x,4.81,z-side*1.6),Vector3(0.124,0.09,3.35), "62635a")
		block(Vector3(x,4.48,z-side*2.56),Vector3(0.45,0.61,1.62),"232622")
		for i in 3:
			block(Vector3(x+0.253*side,4.48,z-side*(2.05+i*0.51)),Vector3(0.08,0.385,0.38),"fd3a25" if i==0 else "192124",false,LIT if i==0 else PLAIN)

func _row(side: int, kinds: Array) -> void:
	for i in 6:
		var bay := BAY.new()
		bay.name = ("North" if side < 0 else "South") + str(i)
		add_child(bay)
		bay.position = Vector3(i*12-30,0,side*8.12)
		bay.rotation.y = 0 if side < 0 else PI
		if interactive_shops and side < 0 and i in [1,2]:
			bay.service_side = 1 if i == 1 else -1
		bay.build(kinds[i],i + (0 if side < 0 else 6),side < 0 and i in [1,2])
		bay.bake()
	for x in [-31.5,-29.5,-24.5,-22.5,-17.5,-16.5,-14.5,-7.5,-5.5,6.5,8.5,13.5,14.5,19.5,21.5,29.5]:
		if side == 1 and int(absf(x)) % 3 == 1:
			continue
		var shade: String = ["832f28","e1ddd3","2d414f","37393d","56696a"][scooters%5]
		_scooter(Vector3(x,0,side*3.96),side*1.32+sin(x*8)*0.11,shade)

func _scooter(pos: Vector3, yaw: float, color: String) -> void:
	var bike := SCOOTER.instantiate()
	add_child(bike)
	bike.position = pos
	bike.rotation.y = yaw
	var body_paint := paint(color)
	body_paint.roughness = 0.34
	for mesh in bike.find_children("*","MeshInstance3D",true,false):
		var mat = mesh.get_active_material(0)
		if mat and mat.resource_name == "Body":
			mesh.material_override = body_paint
	hull(pos+Vector3.UP*0.49,Vector3(1.68,0.98,0.53),bike.basis)
	scooters += 1

func _distance() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 277
	for side in [-1,1]:
		block(Vector3(56*side,11,-1),Vector3(10,22,22),"a59885",false,TILE)
		for level in 6:
			for col in 7:
				var z := -9.0 + col*2.8
				block(Vector3(50.9*side,3.6+level*3.1,z),Vector3(0.32,1.92,2.28),"434e54",false,GLASS)
		for i in 16:
			var h := rng.randf_range(11,41)
			var pos := Vector3(side*rng.randf_range(52,84),h/2,rng.randf_range(-67,67))
			block(pos,Vector3(11,h,12),"999995")
			for j in range(4,int(h),3):
				block(Vector3(pos.x,j,pos.z),Vector3(11.07,1.02,12.08),"4e6069")
		for i in 5:
			var x: float = 36.6*side
			block(Vector3(x,0.34,-3.7+i*1.84),Vector3(0.62,0.68,1.76),"c9b696")
			block(Vector3(x-side*0.32,0.36,-3.7+i*1.84),Vector3(0.02,0.15,1.58),"bf5828")
