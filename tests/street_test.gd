extends SceneTree
## Launch from the course as a player would. No graphics device or external test plugin needed.
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		print("FAIL  ",label)
		failures += 1

func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame

func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
	await _wait(6)

func _run() -> void:
	change_scene_to_file("res://scenes/playground/playground.tscn")
	await _wait(6)
	current_scene.hud._sliders[0].value = 5.1
	await _press(KEY_F3)
	var street = current_scene
	_check(street.name == "Street", "F3 to street")
	if failures:
		quit(1)
		return
	var p = street.player
	_check(is_equal_approx(p.run_speed,5.1),"keep tuning between scenes")
	street.hud._restore()
	_check(street.scooters >= 24,"import instances")
	print("Imported scooter instances  ",street.scooters)
	_check(street.get_node("North1") != null and street.get_node("South5") != null,"rows")
	for index in 5:
		await _press(KEY_1 + index)
		_check(street.mode == index,"select lighting %d" % index)
		_check(street.weather.rain.emitting == (index==4),"rain %d" % index)
	for key in [KEY_6,KEY_7]:
		await _press(key)
		_check(street.viewpoint.current and not p.is_processing_input(),"locked camera")
	await _press(KEY_8)
	_check(p.camera.current and p.can_process(),"back to player")
	# Walk both full-length covered paths at a constant z.
	for z in [-6.68,6.68]:
		p.reset_at(Vector3(-34,0.01,z),-PI/2)
		await _wait(5)
		Input.action_press("move_forward")
		await _wait(690)
		Input.action_release("move_forward")
		await _wait(15)
		print("Arcade finish  ",p.position)
		_check(p.position.x > 33 and p.position.x < 36.2,"continuous arcade")
	for x in [-18,-6]:
		p.reset_at(Vector3(x,0.01,-6.55))
		await _wait(5)
		Input.action_press("move_forward")
		await _wait(63)
		Input.action_release("move_forward")
		await _wait(16)
		_check(p.position.z < -12 and p.position.z > -13.6,"enter shop %d" % x)
		Input.action_press("move_back")
		await _wait(63)
		Input.action_release("move_back")
		await _wait(16)
		_check(p.position.z > -8.0,"leave shop %d" % x)
	p.reset_at(Vector3(-17.5,0.01,-1.55))
	await _wait(5)
	Input.action_press("move_forward")
	await _wait(55)
	Input.action_release("move_forward")
	_check(p.position.z > -3.3,"scooter collision")
	await _press(KEY_R)
	_check(p.position.distance_to(Vector3(-29,0,-1.25)) < 0.02, "reset")
	await _press(KEY_F3)
	_check(current_scene.name == "Playground","return to course")
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)
