extends SceneTree
## Replay the full route through the shared controller. See docs/POC_01.md.
const COURSE = preload("res://scenes/playground/playground.tscn")
var scene
var p
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	scene = COURSE.instantiate()
	root.add_child(scene)
	current_scene = scene
	p = scene.player
	await _ticks(4)
	for pair in [["move_sprint", KEY_SHIFT], ["move_crouch", KEY_CTRL], ["move_walk", KEY_ALT], ["move_jump", KEY_SPACE]]:
		_check(InputMap.action_get_events(pair[0])[0].physical_keycode == pair[1], pair[0])
	await _straight()
	await _jump()
	await _tuning()
	await _limits()
	for lane in [18.0, 22.0]:
		await _lap(lane)
		if failures:
			break
	print("%d checks, %d failed" % [checks, failures])
	scene.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)

func _ticks(n: int) -> void:
	for i in n:
		await physics_frame

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL  ", label, "  ", p.position, "  ", p.state, "  ", p.hint, " stage ", scene.stage+1)

func _until(test: Callable, label: String, limit := 320) -> bool:
	for i in limit:
		if test.call():
			_check(true, label)
			return true
		await physics_frame
	_check(false, label)
	return false

func _straight() -> void:
	for pair in [["move_crouch",1.6],["move_walk",2.8],["",6.0]]:
		scene.start_runway()
		await _ticks(4)
		if pair[0]:
			Input.action_press(pair[0])
		Input.action_press("move_forward")
		await _ticks(15)
		_check(absf(p.speed - pair[1]) < 0.01, "acceleration")
		var distance: float = p.travel
		await _ticks(60)
		print("1s cruise  ", snappedf(p.travel - distance, 0.001), " m")
		_check(absf(p.travel - distance - pair[1]) < 0.01, "one second cruise")
		Input.action_release("move_forward")
		await _ticks(11)
		_check(p.speed < 0.01, "braking")
		if pair[0]:
			Input.action_release(pair[0])
	scene.start_runway()
	await _ticks(3)
	Input.action_press("move_forward")
	Input.action_press("move_sprint")
	await _ticks(480)
	print("8s sprint  ", snappedf(p.travel,0.01), " m  stamina ",p.stamina)
	_check(absf(p.travel - 70.95) < 0.1 and absf(p.speed-9) < 0.01, "sprint distance")
	_check(p.stamina == 0 and p.exhausted, "depletion")
	Input.action_release("move_sprint")
	Input.action_release("move_forward")
	await _ticks(60)
	_check(p.stamina < 0.01, "recovery delay")
	await _ticks(61)
	_check(not p.exhausted and absf(p.stamina - 20) < 0.5, "sprint re-enabled")
	await _ticks(239)
	_check(p.stamina > 99.9, "recovered")

func _jump() -> void:
	scene.reset_course()
	await _ticks(4)
	p.request_jump()
	var peak := 0.0
	for i in 35:
		await physics_frame
		peak = maxf(peak,p.position.y)
	print("jump apex  ", snappedf(peak,0.001), " m")
	_check(absf(peak - 1.0) < 0.01,"jump apex")
	p.request_jump()
	await _ticks(8)
	_check(p.state == "JUMP", "pre-landing jump buffer")
	await _ticks(40)
	_check(p.is_on_floor() and p.hp == 100, "soft landing")

func _tuning() -> void:
	scene.reset_course(2)
	await _ticks(3)
	scene.hud._toggle_menu()
	var before: float = scene._time
	scene.hud._sliders[0].value = 6.1
	await _ticks(5)
	_check(paused and before == scene._time and is_equal_approx(p.run_speed,6.1), "live tuning pauses course")
	scene.hud._restore()
	scene.hud._toggle_menu()
	_check(is_equal_approx(p.run_speed,6.0) and not paused, "restore and resume")
	p._probe()
	_check(scene.hud._range_time > 0 and absf(scene.hud._range - 4.0) < 0.01, "range pulse")

func _limits() -> void:
	# Test thresholds from rest, including hard contact with the front face.
	for height in [1.10, 1.11, 1.80, 1.81]:
		var obstacle = scene.box(Vector3(-18,height/2,0),Vector3(3,height,0.5),"eeeeee",true)
		p.reset_at(Vector3(-18,0.01,1.35))
		Input.action_press("move_forward")
		await _ticks(35)
		Input.action_release("move_forward")
		var expected := "VAULT" if height < 1.11 else ("CLIMB" if height <= 1.8 else "")
		_check(p.hint == expected,"contact at %.2f m" % height)
		obstacle.queue_free()
		await _ticks(3)
	var barrier = scene.box(Vector3(-18,0.5,0),Vector3(3,1,0.5),"eeeeee",true)
	var ceiling = scene.box(Vector3(-18,2.1,0),Vector3(3,0.2,4),"eeeeee",true)
	p.reset_at(Vector3(-18,0.01,1))
	await _ticks(6)
	_check(p.hint.is_empty(), "low roof prevents vault")
	barrier.queue_free()
	ceiling.queue_free()
	await _ticks(3)

func _stop() -> void:
	Input.action_release("move_forward")
	Input.action_release("move_sprint")
	await _ticks(20)

func _lap(x: float) -> void:
	scene.reset_course()
	await _ticks(4)
	Input.action_press("move_forward")
	Input.action_press("move_sprint")
	for kind in ["VAULT","CLIMB"]:
		if not await _until(func(): return p.hint == kind, "prompt " + kind):
			return
		p.request_jump()
		await _ticks(2)
		_check(p.state == kind, "enter " + kind)
		await _ticks(27 if kind == "VAULT" else 51)
		_check(p.position.z < (-12.5 if kind == "VAULT" else -20.3), "land " + kind)
	await _until(func(): return p.position.z < -26.9, "arcade turn")
	await _stop()
	p.rotation_degrees.y = -90
	Input.action_press("move_forward")
	await _until(func(): return p.position.x > 8.37, "approach shutter")
	await _ticks(10)
	_check(p.position.x < 8.5,"standing blocked")
	Input.action_press("move_crouch")
	await _until(func(): return p.position.x >= 8.96, "under shutter")
	Input.action_release("move_crouch")
	await _ticks(4)
	_check(p.crouched, "auto hold beneath shutter")
	await _until(func(): return p.position.x >= x - 0.4, "second turn")
	_check(not p.crouched, "automatic stand")
	await _stop()
	p.rotation_degrees.y = 180
	Input.action_press("move_forward")
	if not await _until(func(): return p.position.z >= -13.4, "ascent"):
		return
	await _stop()
	_check(scene.stage == 5 and absf(p.position.y - 2.4) < 0.02, "on deck")
	# Walk onto the shuttle as it docks. Release forward to test platform carry.
	await _until(func(): return scene._lift.position.z < -9.16 and sin(scene._time*TAU/6) < 0, "board",390)
	Input.action_press("move_forward")
	await _until(func(): return p.position.z >= -9.95, "deck center")
	await _stop()
	await _until(func(): return scene._lift.position.z > -3.85, "ride")
	_check(p.position.y > 2.38 and p.position.z > -5.1,"platform carry")
	Input.action_press("move_forward")
	if not await _until(func(): return p.position.z >= 9.65, "upper turn"):
		return
	await _stop()
	_check(scene.stage == 6 and absf(p.position.y-5) < 0.01, "on upper ledge")
	p.rotation_degrees.y = 90
	Input.action_press("move_forward")
	await _until(func(): return scene.finished,"finish",380)
	await _stop()
	_check(p.hp == 80, "5 m drop costs 20 HP")
	_check(not scene.practice and not is_inf(scene.best), "valid full lap")
	print("route x=",x, "  ",snappedf(scene.elapsed,0.01)," s  HP ",p.hp)
