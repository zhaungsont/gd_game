extends SceneTree
## Run with --fixed-fps 60 --headless --script tests/district_test.gd -- --qa
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL  ",what)

func _ticks(n: int) -> void:
	for i in n:
		await physics_frame

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	await _ticks(3)

func _run() -> void:
	change_scene_to_file("res://scenes/district/taipei_study.tscn")
	await _ticks(32)
	var site = current_scene
	var actor = site.actor
	if site.combat: await _key(KEY_V)
	_check(actor.is_on_floor() and actor.camera.current,"spawn on the boulevard")
	_check(site.get_node("HandPlaced").get_child_count()==4,"four placement groups")
	for lot in site.get_node("HandPlaced").get_children():
		var block = site.get_node(NodePath(str(lot.name)))
		_check(block.scene_file_path.ends_with(".tscn"),str(lot.name)+" is independently editable")
		_check(block.get_node("Buildings").get_child_count()>0,str(lot.name)+" has an anchor")
	for kit in ["car","scooter","walkup","mall"]:
		var item = load("res://scenes/district/kit/"+kit+".tscn").instantiate()
		var art = item.get_node_or_null("Art")
		_check(art!=null and not art.find_children("*","MeshInstance3D",true,false).is_empty(),kit+" import has geometry")
		item.free()
	var placements := {}
	for instance in site.get_node("Outbreak").find_children("*","Node3D",true,false):
		var path: String = instance.scene_file_path
		if path.begins_with("res://scenes/district/kit/outbreak/") and not placements.has(path):
			placements[path] = true
			var art = instance.get_node_or_null("Art")
			_check(art!=null and not art.find_children("*","MeshInstance3D",true,false).is_empty(),path+" has geometry")
	_check(placements.size()>=26,"street kit represented in the level")
	for code in [KEY_5,KEY_6]:
		await _key(code)
		await _ticks(12)
		var marker = site.get_node("CheckpointView" if code == KEY_5 else "MarketView")
		_check(actor.position.distance_to(marker.position)<0.15 and actor.is_on_floor(),"walkable "+str(marker.name))
	var city := {}
	for obj in site.find_children("*","Node3D",true,false):
		if obj.scene_file_path.begins_with("res://scenes/district/kit/city/"):
			city[obj.scene_file_path.get_file().get_basename()] = true
	for kit in ["tw_delivery_truck","tw_electric_scooter","tw_scooter3","tw_pole","tw_transformer",
			"tw_recycling_bins","tw_plastic_chair","wooden_barrier","barbed_wire","no_entry","no_parking","speed_bump",
			"overhead_sign","destroyed_bus","streetlamp","oil_barrels","teal_shutter","propane"]:
		_check(city.has(kit),"new street placement "+kit)
	await _key(KEY_7)
	await _ticks(10)
	_check(actor.is_on_floor() and actor.position.distance_to(site.get_node("BusView").position)<0.15,"walkable bus view")
	await _key(KEY_8)
	_check(site.sky.sky.sky_material is PanoramaSkyMaterial and site.sky.sky != site._day,"overcast panorama")
	var example = site.get_node("HandPlaced/A_BreakfastLane/ExamplePlanter")
	var moved: Vector3 = example.position+Vector3(1.3,0,0)
	example.position = moved
	for code in [KEY_2,KEY_3,KEY_1]:
		await _key(code)
		_check(example.position==moved,"light changes preserve placement")
	_check(site.sky.sky == site._day,"restore panorama")
	await _key(KEY_4)
	_check(site.view.current and not actor.is_physics_processing() and not site.sky.fog_enabled,"unobstructed overhead view")
	await _key(KEY_4)
	_check(actor.camera.current and actor.is_physics_processing() and site.sky.fog_enabled,"walk view restored")
	for side in [-1,1]:
		actor.reset_at(Vector3(-74,0.07,12.12*side),-PI/2)
		await _ticks(6)
		Input.action_press("move_forward")
		await _ticks(392)
		Input.action_release("move_forward")
		await _ticks(12)
		_check(actor.position.x > -38 and actor.is_on_floor(),"clear covered route "+str(side)+" "+str(actor.position))
	await _key(KEY_R)
	_check(actor.position.distance_to(site.get_node("Start").position)<0.15,"reset to start")
	for mat in ["square_tiles","square_tiled_wall","road009c","concrete_wall_007"]:
		var surface = load("res://assets/materials/"+mat+"/"+mat+".tres")
		if mat == "road009c":
			_check(surface is ShaderMaterial and surface.get_shader_parameter("base")!=null and
					surface.get_shader_parameter("rough_map")!=null and surface.get_shader_parameter("relief")!=null,mat+" maps")
			continue
		_check(surface.albedo_texture!=null and surface.normal_texture!=null and surface.roughness_texture!=null,mat+" maps")
	print("DISTRICT    ",checks," checks    ",failures," failed")
	quit(1 if failures else 0)
