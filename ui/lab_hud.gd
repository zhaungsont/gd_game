extends CanvasLayer
## Playground-only instruments and shortcuts. The controller has no dependency on this course.
const BG := Color("0c1b2deb")
const WHITE := Color("f5fbff")
const DIM := Color("bbd1e0")
const MINT := Color("5bf2d5")
const AMBER := Color("ffa05b")
const LIMITS := [0, 30, 60, 120]
const TUNING := [
	["Run   m/s", "run_speed", 2, 8, 0.1],
	["Sprint   m/s", "sprint_speed", 4, 12, 0.1],
	["Crouch   m/s", "crouch_speed", 0.8, 4, 0.1],
	["Jump   m", "jump_height", 0.5, 1.5, 0.05],
	["Acceleration   s", "accel_time", 0.05, 0.6, 0.01],
	["Vault   s", "vault_time", 0.25, 0.85, 0.05],
	["Climb   s", "climb_time", 0.45, 1.35, 0.05],
	["Sprint drain   /s", "drain", 5, 25, 0.5],
	["Recovery   /s", "regen", 5, 40, 1],
	["Vertical FOV", "field_of_view", 55, 95, 1],
	["Head bob   m", "bob", 0, 0.04, 0.001],
	["Mouse   deg/px", "sensitivity", 0.02, 0.25, 0.005],
]
var player
var course
var _ink := Control.new()
var _menu := ColorRect.new()
var _font := SystemFont.new()
var _msg := ""
var _life := 0.0
var _range := 0.0
var _range_time := 0.0
var _ms := 0.0
var _cap := 0
var _sliders: Array[HSlider] = []
var _defaults: Array[float] = []
var _interactive := false

func setup(p, c) -> void:
	player = p
	course = c
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI"])
	_font.font_weight = 600
	add_child(_ink)
	_ink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(_draw_hud)
	player.landed.connect(_landing)
	player.ping.connect(_reading)
	_build_menu()
	var settings: Array = get_tree().get_meta("trial_tuning", [])
	for i in mini(settings.size(), _sliders.size()):
		_sliders[i].value = settings[i]
	_cap = LIMITS.find(Engine.max_fps)
	if _cap == -1:
		_cap = 0
	_interactive = DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--qa")
	if _interactive:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _landing(distance: float, damage: int) -> void:
	notice("DROP   %.1f m      -%d HP" % [distance, damage] if damage else "LAND   %.1f m" % distance, 1.1)

func _reading(_point: Vector3, _normal: Vector3, distance: float) -> void:
	_range = distance
	_range_time = 1.5

func notice(msg: String, duration: float) -> void:
	_msg = msg
	_life = duration

func _toggle_menu() -> void:
	_menu.visible = not _menu.visible
	get_tree().paused = _menu.visible
	if _interactive:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if _menu.visible else Input.MOUSE_MODE_CAPTURED

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _interactive and not _menu.visible:
		_toggle_menu()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: int = event.keycode
	if key == KEY_TAB or key == KEY_ESCAPE:
		_toggle_menu()
	elif _menu.visible:
		return
	elif key == KEY_P:
		_go_to.call_deferred("res://scenes/environment/interaction.tscn")
	elif key == KEY_F4:
		_go_to.call_deferred("res://scenes/encounter/range.tscn")
	elif key == KEY_F3:
		_switch_scene.call_deferred()
	elif key == KEY_R:
		course.reset_course()
	elif key == KEY_Q:
		if course.runway:
			course.start_runway()
		else:
			course.reset_course(course.stage)
	elif key == KEY_T:
		course.start_runway()
	elif key >= KEY_1 and key <= KEY_8:
		course.reset_course(key - KEY_1)
	elif key == KEY_F1:
		_ink.visible = not _ink.visible
	elif key == KEY_F2:
		_cap = (_cap + 1) % LIMITS.size()
		Engine.max_fps = LIMITS[_cap]
		if _interactive:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if _cap == 0 else DisplayServer.VSYNC_DISABLED)
		notice("VSYNC" if _cap == 0 else "%s FPS LIMIT" % LIMITS[_cap], 1.2)
	else:
		return
	_range_time = 0
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if _menu.visible:
		return
	_life -= delta
	_range_time -= delta
	_ms = lerpf(_ms, delta * 1000, minf(1, delta * 6))
	_ink.queue_redraw()

func _box(x: float, y: float, w: float, h: float, color := BG) -> void:
	_ink.draw_rect(Rect2(x,y,w,h),color)

func _text(x: float, y: float, msg: String, size := 24, color := WHITE) -> void:
	_ink.draw_string(_font, Vector2(x,y), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _center(x: float, y: float, msg: String, size: int, color: Color) -> void:
	var w := _font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_box(x-w/2-19, y-1.1*size, w+38, size*1.6)
	_text(x-w/2, y, msg, size, color)

func _draw_hud() -> void:
	var w := _ink.size.x
	var h := _ink.size.y
	var center := _ink.size / 2
	var info: Array = course.STATIONS[course.stage]
	var title := "75 M SPRINT" if course.runway else "%s    /    %s" % [info[0],info[1]]
	var goal: String = "Hold Shift + W to the last stripe" if course.runway else info[2]
	if course.stage == 5 and player.position.y < 1.5:
		goal = "Missed the deck?  Q to try again"
	if course.finished:
		title = "PRACTICE COMPLETE" if course.practice else "LAP COMPLETE"
		goal = "Q   Retry lane" if course.runway else "R   Start another lap"
	if player.hurt_flash > 0:
		_ink.draw_rect(Rect2(Vector2.ZERO,_ink.size), Color(1,0.23,0.09,0.64*player.hurt_flash), false, 46)
	_box(42,38,585,147)
	_box(42,38,6,147,AMBER)
	_text(70,76,"MOVEMENT LAB      /      " + ("PRACTICE" if course.practice else "POC  01"),22,MINT)
	_text(70,121,title,38)
	_text(70,161,goal,25,DIM)
	for i in 8:
		var reached: bool = course.finished or (not course.runway and course.stage >= i)
		_box(42+i*74,192,67,7,MINT if reached else Color("182f46a6"))
	_box(w-394,38,352,147)
	_text(w-366,76,"TIME     %06.2f s" % course.elapsed,30)
	_text(w-366,119,"BEST    " + ("--" if is_inf(course.best) else "%06.2f s" % course.best),24,DIM)
	_text(w-366,160,"%d FPS   /   %.1f ms   %s" % [Engine.get_frames_per_second(),_ms, "SYNC" if _cap == 0 else LIMITS[_cap]],22,MINT)
	_box(42,h-195,510,155)
	_text(68,h-151,"%s    /    %.1f m/s" % [player.state,player.speed],30)
	_text(411,h-151,"%.1f m" % player.travel,22,DIM)
	_bar(h-102,"HEALTH",player.hp,WHITE)
	_bar(h-61,"STAMINA",player.stamina,AMBER if player.exhausted else MINT)
	_box(w-602,h-195,560,155)
	_text(w-576,h-156,"WASD   Move      Shift   Sprint      Alt   Walk",23)
	_text(w-576,h-117,"Ctrl   Duck      Space   Jump / Vault / Climb",23)
	_text(w-576,h-78,"Q  Retry   R  Reset   Tab  Tune   F3  Street   F4  Targets",23,MINT)
	var spread: float = 5 + 14*player.action_flash
	_ink.draw_circle(center,5,Color("0b182b"))
	_ink.draw_circle(center,3,WHITE)
	for axis in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_ink.draw_line(center + axis * (spread+3),center + axis * (spread+12),BG,5)
		_ink.draw_line(center + axis * (spread+4),center + axis * (spread+11),MINT,2)
	if _range_time > 0:
		_center(center.x,center.y-55,"%.2f m" % _range,24,MINT)
	if player.hint != "":
		_center(center.x,center.y+95,"SPACE    /    " + player.hint,28,WHITE)
	if _life > 0:
		_center(center.x,h-120,_msg,26,AMBER if player.hurt_flash > 0 else MINT)

func _bar(y: float, title: String, value: float, color: Color) -> void:
	_text(68,y,title,22,DIM)
	_text(192,y,"%03d" % roundi(value),22,color)
	_box(254,y-16,268,13,Color("40586f"))
	_box(254,y-16,268*value/100,13,color)

func _label(parent: Control, msg: String, size := 24, color := WHITE) -> Label:
	var label := Label.new()
	label.text = msg
	label.add_theme_font_override("font",_font)
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

func _build_menu() -> void:
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu.color = Color("081727f5")
	var stack := VBoxContainer.new()
	_menu.add_child(stack)
	stack.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	stack.offset_left = -455
	stack.offset_top = -445
	stack.offset_right = 455
	stack.offset_bottom = 445
	stack.add_theme_constant_override("separation",12)
	_label(stack,"TAIPEI     /     PAUSED",39,MINT)
	_label(stack,"Adjust this session only.  Tab or Esc to return.",25,DIM)
	var table := GridContainer.new()
	table.columns = 3
	table.add_theme_constant_override("h_separation",32)
	table.add_theme_constant_override("v_separation",12)
	stack.add_child(table)
	for entry in TUNING:
		_label(table,entry[0],25)
		var slider := HSlider.new()
		slider.custom_minimum_size.x = 510
		slider.min_value = entry[2]
		slider.max_value = entry[3]
		slider.step = entry[4]
		slider.value = player.get(entry[1])
		table.add_child(slider)
		_sliders.append(slider)
		_defaults.append(slider.value)
		var number := _label(table,str(slider.value),25,MINT)
		slider.value_changed.connect(_change.bind(entry[1],number))
	_instructions(stack)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation",18)
	stack.add_child(buttons)
	for caption in ["Resume", "Restore defaults", _other_name(), "Quit"]:
		var button := Button.new()
		button.text = caption
		button.add_theme_font_size_override("font_size",21)
		button.custom_minimum_size = Vector2(204,56)
		buttons.add_child(button)
		match caption:
			"Resume": button.pressed.connect(_toggle_menu)
			"Restore defaults": button.pressed.connect(_restore)
			"Quit": button.pressed.connect(get_tree().quit)
			_: button.pressed.connect(_switch_scene,CONNECT_DEFERRED)
	_menu.hide()

func _instructions(stack: Control) -> void:
	_label(stack,"1 – 8    Practice station        Q    Retry        R    Full lap        T    75 m lane",24)
	_label(stack,"LMB    Range pulse        F1    HUD        F2    Sync / 30 / 60 / 120 FPS",24)
	_label(stack,"F4    Targets     P    Shops     •     Follow the arrows. Space to vault or climb.",24,DIM)

func _other_name() -> String:
	return "F3   Street"

func _switch_scene() -> void:
	if _menu.visible:
		_toggle_menu()
	_go_to("res://scenes/street/street.tscn")

func _go_to(path: String) -> void:
	get_tree().set_meta("trial_tuning",_sliders.map(func(slider): return slider.value))
	get_tree().change_scene_to_file(path)

func _change(value: float, property: String, label: Label) -> void:
	player.set(property,value)
	label.text = str(snappedf(value,0.001))

func _restore() -> void:
	for i in _sliders.size():
		_sliders[i].value = _defaults[i]
