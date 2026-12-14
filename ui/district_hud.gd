extends CanvasLayer
## Restrained game overlay. V leaves a completely unobstructed art view.
var course
var ink := Control.new()
var font := SystemFont.new()
const IVORY := Color("fff5df")
const AMBER := Color("ffbe68")
const SHADE := Color(0.035,0.04,0.04,0.79)
const MINT := Color("a6ded3")

func _ready() -> void:
	font.font_names = PackedStringArray(["Bahnschrift","Segoe UI"])
	font.font_weight = 600
	add_child(ink)
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ink.draw.connect(_paint)

func _process(_delta: float) -> void:
	if visible: ink.queue_redraw()

func label(at: Vector2, message: String, size: int, color := IVORY, centered := false) -> void:
	if centered:
		at.x -= font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	ink.draw_string_outline(font,at,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,SHADE)
	ink.draw_string(font,at,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _paint() -> void:
	var dim := ink.size
	var center := dim/2
	var hero = course.player
	var hands = course.hands
	var b := dim.y-59
	var r := dim.x-54
	if hero.hurt_flash>0:
		ink.draw_rect(Rect2(Vector2.ZERO,dim),Color(.76,.035,.015,hero.hurt_flash*.16))
	label(Vector2(52,b-37),"HEALTH     %03d" % hero.hp,21)
	ink.draw_rect(Rect2(53,b-24,202,8),SHADE)
	ink.draw_rect(Rect2(53,b-24,2.02*hero.hp,8),IVORY if hero.hp>30 else Color("fe6040"))
	ink.draw_rect(Rect2(53,b-9,202,4),SHADE)
	ink.draw_rect(Rect2(53,b-9,2.02*hero.stamina,4),MINT)
	label(Vector2(r-197,b-50),hands.selected,23,AMBER)
	label(Vector2(r-200,b),"%02d" % hands.ammo,50)
	label(Vector2(r-121,b-2),"/   %03d" % hands.reserve,25)
	label(Vector2(52,56),"WEST APPROACH     /     %02d   REMAIN" % (course.population-course.down),19)
	label(Vector2(dim.x-456,56),"TAB   SWITCH     ·     R   RELOAD     ·     Q   RESET     ·     V   VIEW",16)
	if hero.hp<=0:
		label(center,"DOWN     /     Q TO RESTART",34,AMBER,true)
		return
	if course.dynamics.held:
		label(center+Vector2(0,95),"LMB   THROW     ·     E   DROP",21,AMBER,true)
	elif course.dynamics.target:
		label(center+Vector2(0,95),"E   PICK UP",22,IVORY,true)
	elif hands.reload_time>=0:
		label(center+Vector2(0,95),"RELOADING",19,AMBER,true)
	elif hands.ammo==0:
		label(center+Vector2(0,95),"R   RELOAD" if hands.reserve else "TAB   SWITCH",19,AMBER,true)
	if course.down==course.population:
		label(Vector2(center.x,108),"STREET CLEAR     /     Q TO REPLAY",23,AMBER,true)
	var gap: float = 5.0+hands.recoil*12.0+hero.speed*.39
	for i in 4:
		var v := Vector2.RIGHT.rotated(i*PI/2)
		var a: Vector2 = center+v*gap
		ink.draw_line(a,a+v*7,SHADE,4,true)
		ink.draw_line(a,a+v*7,IVORY,2,true)
		if hands.hit>0:
			var d := v.rotated(PI/4)
			ink.draw_line(center+d*9,center+d*19,Color(1,.68,.38,hands.hit),3,true)
