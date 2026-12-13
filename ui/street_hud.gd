extends "lab_hud.gd"

func _other_name() -> String:
	return "F3   Course"

func _switch_scene() -> void:
	if _menu.visible:
		_toggle_menu()
	_go_to("res://scenes/playground/playground.tscn")

func _instructions(stack: Control) -> void:
	_label(stack,"1 – 5    Weather        6    Street view        7    Above        8    Walk",24)
	_label(stack,"F1    HUD        F2    FPS cap        F3    Course      F4    Targets      R    Reset",24)
	_label(stack,"WASD to move. Try walking through the two open storefronts.",24,DIM)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not _menu.visible:
		var key: int = event.keycode
		if key >= KEY_1 and key <= KEY_5:
			course.set_weather(key-KEY_1)
		elif key >= KEY_6 and key <= KEY_8:
			course.set_view((key-KEY_6+1)%3)
		elif key == KEY_R:
			course.reset_street()
		elif key == KEY_T or key == KEY_Q:
			return
		else:
			super(event)
			return
		get_viewport().set_input_as_handled()
	else:
		super(event)

func _draw_hud() -> void:
	var h := _ink.size.y
	var w := _ink.size.x
	_box(42,38,500,99)
	_text(67,76,"STREET TRIAL    /    POC  02",22,MINT)
	_text(67,115,"%s     /     %s" % [course.NAMES[course.mode],course.VIEWS[course.view]],30)
	_box(w-418,38,376,99)
	_text(w-393,76,"%d FPS    /    %.1f ms" % [Engine.get_frames_per_second(),_ms],24)
	_text(w-393,114,"Texture memory    %.1f MiB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.0),22,DIM)
	_box(42,h-145,505,105)
	_text(68,h-104,"1 – 5   Weather      6 / 7   Views      8   Walk",23)
	_text(68,h-66,"R  Reset    F1  HUD    F3  Course    F4  Targets",21,MINT)
	if course.view == 0:
		_box(w-432,h-145,390,105)
		_text(w-407,h-103,"%s    /    %.1f m/s" % [player.state,player.speed],26)
		_text(w-407,h-65,"HP   %d        STAMINA   %d" % [player.hp,player.stamina],22,MINT)
		_ink.draw_circle(_ink.size/2,4,BG)
		_ink.draw_circle(_ink.size/2,2,WHITE)
		if player.hint:
			_center(w/2,h/2+95,"SPACE    /    "+player.hint,26,MINT)
		if _range_time > 0:
			_center(w/2,h/2-55,"%.2f m" % _range,24,MINT)
	if _life > 0:
		_center(w/2,h-80,_msg,24,WHITE)
