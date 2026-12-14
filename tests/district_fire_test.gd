extends SceneTree
## Run with --fixed-fps 60 --headless --script tests/district_fire_test.gd -- --qa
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

var site
var sim
var arena
var hero

func _near(kind: String, x: float):
	for b in sim.props:
		if b.get_meta("kind")==kind and absf(b.position.x-x)<.35:
			return b
	return null

const ROAD := Vector3(-103,0.05,4)
func _prepare() -> void:
	arena.reset_encounter()
	hero.reset_at(ROAD+Vector3.LEFT*7,-PI/2)
	for walker in arena.walkers: walker.set_physics_process(false)
	await _ticks(5)

func _spark(item: RigidBody3D, height := .5) -> void:
	item.freeze = true
	item.position = ROAD+Vector3.UP*height
	sim.ignite(item)
	sim.fires[item].age = sim.FUSE-.005
	await _ticks(3)
	_check(not item.visible and not sim.fires.has(item),"single burst removes the source")
	_check(sim.surfaces.patches.size()==1,"a blast lights a bare road before the first spread")

func _run() -> void:
	change_scene_to_file("res://scenes/district/taipei_study.tscn")
	await _ticks(65)
	site = current_scene
	hero = site.actor
	arena = site.encounter
	sim = arena.dynamics
	var oil = _near("oil_barrels",-62.05)
	var gas = _near("propane",-66.28)
	var can = _near("jerry_can",-66.53)
	var ground = sim.surfaces

	await _prepare()
	await _spark(oil)
	await _ticks(46)
	_check(ground.patches.size()>=4,"fire spreads even without other fuel")
	var center = ground.patches[ground._cell(ROAD)]
	_check(center.fx.has_node("Glow"),"ground fire casts a local light")
	var elapsed: float = center.age
	hero.reset_at(Vector3(60,.05,4),0)
	await _ticks(35)
	_check(center.age==elapsed and not center.fx.visible,"distant fire suspends")
	hero.reset_at(ROAD+Vector3.LEFT*7,-PI/2)
	await _ticks(4)
	_check(center.age>elapsed and center.fx.visible,"return resumes the patch")
	await _key(KEY_V)
	elapsed = center.age
	await _ticks(12)
	_check(center.age==elapsed and not ground.visible,"art walk pauses fire")
	await _key(KEY_V)
	await _ticks(195)
	_check(ground.patches.size()>10 and ground.patches.size()<=41,"single wave is finite")
	await _ticks(380)
	_check(not ground.patches.has(ground._cell(ROAD)) and not ground.patches.is_empty(),"each patch expires separately")
	await _ticks(145)
	_check(ground.patches.is_empty(),"the road burns out")

	await _prepare()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(.3,3,12)
	wall.add_child(shape)
	site.add_child(wall)
	wall.position = ROAD+Vector3(1,1,0)
	await _ticks(3)
	await _spark(gas,3.7)
	await _ticks(160)
	var stopped := true
	var reached := false
	for patch in ground.patches.values():
		if patch.point.x>wall.position.x: stopped = false
		if patch.point.x<ROAD.x-1.6 and absf(patch.point.y)<.3: reached = true
	_check(stopped and reached,"airburst reaches real pavement and cannot cross a solid wall")
	wall.free()

	await _prepare()
	await _spark(can)
	await _ticks(60)
	var walker = arena.walkers[0]
	var initial_hp: int = walker.hp
	var initial_player: int = hero.hp
	hero.reset_at(ROAD+Vector3.RIGHT*.72,-PI/2)
	walker.position = ROAD+Vector3.LEFT*.78
	var prop = sim.kindling[0]
	prop.freeze = true
	prop.position = ROAD+Vector3(0,.3,.9)
	await _ticks(24)
	_check(hero.hp<initial_player,"standing in a patch hurts the player after the explosion")
	_check(sim.carriers.has(walker),"zombie ignites on contact")
	_check(sim.carriers.has(prop),"ordinary loose prop catches fire")
	hero.reset_at(ROAD+Vector3.LEFT*7,-PI/2)
	walker.position = ROAD+Vector3.LEFT*5
	await _ticks(60)
	_check(walker.hp<initial_hp,"burn hurts a zombie over time")
	_check(ground.patches.has(ground._cell(walker.position)),"a burning zombie leaves a trail")
	gas.freeze = true
	gas.position = ROAD+Vector3.UP*.5
	await _ticks(16)
	_check(sim.fires.has(gas),"fuel brought to a burning area ignites")
	await _ticks(185)
	_check(not gas.visible,"secondary ignition completes a delayed explosion")
	await _key(KEY_Q)
	_check(ground.patches.is_empty() and sim.fires.is_empty() and sim.carriers.is_empty() and sim.spent.is_empty(),"reset clears all fire state")
	print("STREET FIRE   ",checks," checks   ",failures," failed")
	quit(1 if failures else 0)
