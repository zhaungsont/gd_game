extends "lab_hud.gd"

func _toggle_menu() -> void:
	if not _menu.visible:
		course.hands.focus(false)
	super()

func _instructions(stack: Control) -> void:
	_label(stack,"LMB   Fire     RMB   Focus     R   Reload     Q   Restart     F4   Trial     P   Shops",23)
	_label(stack,"1–5   Weather     F1   HUD     F2   Frame cap     M   Quiet mode",23)
	_label(stack,"Zombies    Z   1 / 3 / 6 / 10     G   Routes     B   Test ally     N   Noise",23,DIM)
	_label(stack,"Zombie Woman by samsikua (CC BY 4.0, adapted)     •     First-person art by LiminalProps",18,DIM)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not _menu.visible:
		var key: int = event.keycode
		if key == KEY_F4:
			var path := "res://scenes/encounter/zombies.tscn" if course.range_only else "res://scenes/encounter/range.tscn"
			_go_to.call_deferred(path)
		elif key == KEY_Q:
			course.reset_encounter()
		elif key == KEY_R:
			course.hands.begin_reload()
		elif key >= KEY_1 and key <= KEY_5:
			course.set_weather(key-KEY_1)
			course.hands.brightness = [1.0,0.78,0.68,0.34,0.28][course.mode]
			notice(course.NAMES[course.mode].to_upper(),1.0)
		elif key == KEY_M:
			course.quiet = not course.quiet
			notice("QUIET" if course.quiet else "NORMAL SOUND",1)
		elif key == KEY_Z and not course.range_only:
			var sizes := [1,3,6,10]
			course.population = sizes[(sizes.find(course.population)+1)%sizes.size()]
			course.reset_encounter()
		elif key == KEY_G:
			course.debug = not course.debug
		elif key == KEY_N and not course.range_only:
			course.noise(player.position,"noise",36)
			player.cue.emit("ping")
			notice("NOISE AT YOUR POSITION",1)
		elif key == KEY_B and not course.range_only:
			course.place_beacon()
		elif key == KEY_T or (key >= KEY_6 and key <= KEY_8):
			return
		else:
			super(event)
			return
		get_viewport().set_input_as_handled()
	else:
		super(event)

func _draw_hud() -> void:
	if not course.hands:
		return
	var hands = course.hands
	var w := _ink.size.x
	var h := _ink.size.y
	var c := _ink.size/2
	var training: bool = course.range_only
	if player.hurt_flash > 0:
		_ink.draw_rect(Rect2(Vector2.ZERO,_ink.size),Color(0.94,0.15,0.06,player.hurt_flash*0.78),false,68)
	if course.debug and not training:
		for actor in course.walkers:
			_debug_actor(actor)
	_trial_status(training)
	_box(w-432,36,394,103)
	_text(w-410,76,"F4   %s     P   Shops     F3   Street" % ("Zombies" if training else "Targets"),21)
	_text(w-410,114,"%s     /     %d FPS     %.1f ms" % [course.NAMES[course.mode],Engine.get_frames_per_second(),_ms],22,DIM)
	_box(38,h-153,510,117)
	_bar(h-105,"HEALTH",player.hp,WHITE)
	_bar(h-63,"STAMINA",player.stamina,MINT)
	_box(w-432,h-153,394,117)
	_text(w-405,h-105,"SIDEARM    %02d  /  %02d" % [hands.ammo,hands.reserve],32,WHITE)
	_text(w-405,h-63,"R   Reload     Q   Reset     Tab   Help",21,MINT)
	if course.quiet:
		_center(w-233,h-189,"QUIET",22,MINT)
	if hands.flash > 0:
		_ink.draw_circle(c+Vector2(0,42),22*hands.flash,Color(1,0.73,0.28,0.52*hands.flash))
	_ink.draw_circle(c,4,BG)
	_ink.draw_circle(c,2,WHITE)
	for dir in [Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT]:
		var offset: float = 6+hands.recoil*16
		_ink.draw_line(c+dir*offset,c+dir*(offset+9),BG,5)
		_ink.draw_line(c+dir*offset,c+dir*(offset+9),WHITE,2)
		if hands.hit>0:
			var d: Vector2 = dir.rotated(PI/4)
			_ink.draw_line(c+d*14,c+d*27,AMBER,4)
	if player.hp == 0:
		_center(c.x,c.y-110,"DOWN    /    Q   Replay",40,AMBER)
	elif _show_clear():
		_center(c.x,c.y-110,"CLEAR    /    Q   Replay      Z   Change group",30,MINT)
	elif hands.reload_time >= 0:
		_center(c.x,c.y+132,"RELOADING",22,DIM)
	elif hands.ammo == 0:
		_center(c.x,c.y+132,"R   Reload" if hands.reserve else "Q   Reset",24,AMBER)
	elif player.hint:
		_center(c.x,c.y+118,"SPACE    /    "+player.hint,24,MINT)
	if _life>0:
		_center(c.x,h-88,_msg,22,WHITE)
	else:
		_trial_hint(c,h,training)

func _show_clear() -> bool:
	return not course.range_only and course.down == course.population

func _trial_status(training: bool) -> void:
	_box(38,36,425,103)
	_box(38,36,6,103,AMBER)
	_text(65,76,"01B     /     TARGET TRIAL" if training else "03     /     STREET ENCOUNTER",26,MINT)
	var detail := "Hits    %d / %d" % [course.score,course.shots] if training else "Remaining    %d / %d" % [course.population-course.down,course.population]
	if course.beacon_hp > 0:
		detail += "      Ally  %d" % course.beacon_hp
	_text(65,116,detail,26)

func _trial_hint(c: Vector2, h: float, training: bool) -> void:
	if not training:
		_center(c.x,h-78,"Z   Group     G   Routes     B   Ally     N   Noise",21,DIM)
	else:
		_center(c.x,h-78,"LMB   Fire      RMB   Focus      1 – 5   Weather",21,DIM)

func _debug_actor(actor) -> void:
	if actor.hp == 0:
		return
	var camera: Camera3D = player.camera
	var prev: Vector3 = actor.position+Vector3.UP*0.15
	var path: PackedVector3Array = actor.nav.get_current_navigation_path()
	for i in range(actor.nav.get_current_navigation_path_index(),path.size()):
		var next := path[i]+Vector3.UP*0.15
		if not camera.is_position_behind(prev) and not camera.is_position_behind(next):
			_ink.draw_line(camera.unproject_position(prev),camera.unproject_position(next),MINT,3)
		prev = next
	var point: Vector3 = actor.position+Vector3.UP*1.96
	if camera.is_position_in_frustum(point):
		var scr := camera.unproject_position(point)
		var goal: String = actor.target.name if is_instance_valid(actor.target) else actor.reason
		_center(scr.x,scr.y,"%02d   %s   /   %s   %d HP" % [actor.index+1,actor.state,goal,actor.hp],21,AMBER)
