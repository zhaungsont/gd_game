extends "encounter_hud.gd"

func _instructions(stack: Control) -> void:
	_label(stack,"E   Interact / drop     LMB   Toss / fire     Space   Vault     Ctrl   Crouch",23)
	_label(stack,"T   Leave / return     Q   Reset     1–5   Weather     G   Routes     N   Noise",23)
	_label(stack,"F3   Street     F4   Targets     P   Shops     R   Reload     M   Quiet mode",22,DIM)
	_label(stack,"Gamefruit • Gas Bottles Set     samsikua • Zombie Woman     CC BY 4.0, adapted    /    LiminalProps",17,DIM)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not _menu.visible:
		match event.keycode:
			KEY_E: course._use = true
			KEY_Q,KEY_P: _go_to.call_deferred("res://scenes/environment/interaction.tscn")
			KEY_T: course.travel()
			KEY_Z,KEY_B: pass
			KEY_R:
				if not course.held:
					course.hands.begin_reload()
			_:
				super(event)
				return
		get_viewport().set_input_as_handled()
	else:
		super(event)

func _show_clear() -> bool:
	return false

func _trial_status(_training: bool) -> void:
	_box(38,36,462,103)
	_box(38,36,6,103,AMBER)
	_text(65,76,"05     /     SHOPFRONTS",26,MINT)
	var status := "Shortcut open" if not course.gate.visible else "Find the shortcut"
	if not course.nearby:
		status = "Shops paused"
	elif course.sheltered(player.position):
		status = "Shelter   /   Safe"
	elif course.alarm_time > 0:
		status = "ALARM    %.1f s" % course.alarm_time
	_text(65,116,"%s     •     %d nearby" % [status,course.population-course.down],24)
	var bottle = course.bottles[0]
	var count: int = course.surfaces.patches.size()
	if course.burning.has(bottle):
		_box(38,150,365,48)
		_text(65,183,"EXPLOSION IN    %.1f s" % (course.BOTTLE_DELAY-course.burning[bottle].age),25,AMBER)
	elif count or course.burning.size():
		_box(38,150,401,48)
		var first: Dictionary = course.burning.values()[0] if course.burning.size() else course.surfaces.patches.values()[0]
		_text(65,183,"FIRE     %d patches    /    %.1f s" % [count,course.BURN-first.age],23,AMBER)
	if player.hp > 0 and course.prompt:
		var c := _ink.size/2
		_center(c.x,c.y+76,course.prompt,25,WHITE)

func _trial_hint(c: Vector2, h: float, _training: bool) -> void:
	_center(c.x,h-78,"E   Interact      Ctrl   Crouch      T   Leave / return",22,WHITE)
