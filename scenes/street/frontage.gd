extends "kit.gd"
## A 12 m shop bay. Local +Z faces the street. Every bay shares the same arcade depth.
const STEEL := "596363"
const DARK := "303635"
const WHITE := "e4e2d7"
const SHOPS := [
	["福    氣    早    餐", "早\n餐", "ecb742","702a1c","蛋餅    •    飯糰    •    手工豆漿"],
	["安  康  藥  局", "藥\n局", "15795f","f4fff6","處方箋調劑     ｜     營養保健"],
	["好鄰居   EXPRESS", "超\n商", "106775","ffffff","24 H     便利商店"],
	["大  同  洗  衣", "洗\n衣", "3f6195","ffffff","乾洗   •   水洗   •   專業整燙"],
	["阿   美   麵   店", "麵\n食", "9d3021","fff3d1","滷肉飯   ／   牛肉麵   ／   小菜"],
	["永  興  水  電  行", "水\n電", "e8ddbd","193e62","衛浴設備     ｜     家庭水電"],
	["金   旺   彩   券   行", "彩\n券", "efbb21","992121","大樂透      威力彩      刮刮樂"],
	["新   生   眼   鏡", "眼\n鏡", "243951","fffdf2","專業驗光    •    快速取件"],
]
const WALLS := ["baac97","c6beb1","a5806d","c5c7b7","a8a9a0","c1a899"]
var service_side := 0
var rng := RandomNumberGenerator.new()

func build(kind: int, index: int, open: bool) -> void:
	rng.seed = 127 + index * 113
	var shop: Array = SHOPS[kind]
	var wall: String = WALLS[index%6]
	var storeys := rng.randi_range(3,5)
	var h := storeys * 3.12
	# Arcade ceiling, columns and fluorescent strips.
	block(Vector3(0,3.62,1.46),Vector3(12,0.28,3.4),wall,true,TILE)
	for x in [-5.72,0.0]:
		block(Vector3(x,1.77,2.72),Vector3(0.53,3.54,0.53),wall,true,TILE)
		block(Vector3(x,0.35,2.72),Vector3(0.55,0.7,0.55),STEEL,false,TILE)
		block(Vector3(x+2.8,3.46,1.42),Vector3(1.46,0.05,0.15),"fcffef",false,LIT)
		block(Vector3(x,2.09,3.0),Vector3(0.37,0.22,0.04),"225536")
		lettering(str(101 + 2*index + (1 if x == 0 else 0)),Vector3(x,2.09,3.028),0.113,"eef8e9")
	light(Vector3(0,2.9,1.8),"fff1d5",0.83,6)
	# Upper apartments and roof addition.
	block(Vector3(0,3.7+h/2,-2.64),Vector3(11.99,h,10.96),wall,true,TILE)
	block(Vector3(0,h+3.76,-2.58),Vector3(12.1,0.34,11.24),STEEL)
	block(Vector3(-1,h+4.99,-3.2),Vector3(8.4,2.3,7.2),"737f7c")
	block(Vector3(-1,h+6.18,-3.18),Vector3(8.75,0.14,7.7),"4a746c",false,PLAIN,Vector3(-0.08,0,0))
	for level in storeys:
		var y := 5.46 + level*3.12
		for bay in 3:
			_window(-3.93+bay*3.92,y,level)
		block(Vector3(0,y-1.19,3.09),Vector3(12,0.19,0.62),wall,false,TILE)
	for x in [-5.74,5.65]:
		block(Vector3(x,4+h/2,3.05),Vector3(0.1,h,0.13),"686259")
	# Shop fascia and double-sided projecting sign.
	block(Vector3(0,3.74,3.25),Vector3(11.94,1.13,0.23),shop[2],false,LIT)
	block(Vector3(0,3.18,3.29),Vector3(11.95,0.076,0.34),STEEL)
	lettering(shop[0],Vector3(-1.84,3.78,3.38),0.59,shop[3])
	lettering(shop[4],Vector3(3.54,3.76,3.38),0.195,shop[3])
	if kind == 2:
		for i in 3:
			block(Vector3(0,3.22+i*0.056,3.38),Vector3(11.9,0.05,0.05),["ed9d24","e55428","c2db41"][i],false,LIT)
	block(Vector3(4.4,5.61,3.78),Vector3(0.31,2.94,1.18),DARK)
	for s in [-1,1]:
		block(Vector3(4.4+s*0.167,5.61,3.78),Vector3(0.035,2.83,1.10),shop[2],false,LIT)
		lettering(shop[1],Vector3(4.4+s*0.19,5.66,3.78),0.65,shop[3],s*90)
	if open:
		_interior(kind)
	else:
		_closed(kind,shop)

func _window(x: float, y: float, level: int) -> void:
	var glass: String = ["354a50","49616d","2b3439","55605e"][rng.randi_range(0,3)]
	var lit := rng.randf() < 0.13
	block(Vector3(x,y,2.906),Vector3(2.66,1.89,0.136),DARK)
	block(Vector3(x,y,2.984),Vector3(2.49,1.74,0.04),"eac988" if lit else glass,false,LIT if lit else GLASS)
	block(Vector3(x,y,3.025),Vector3(0.07,1.84,0.065),STEEL)
	var balcony := rng.randf() < 0.45
	if balcony:
		block(Vector3(x,y-1.03,3.4),Vector3(3.28,0.19,1.23),WHITE,false,TILE)
		if level > 0 and rng.randf() < 0.6:
			for k in 3:
				block(Vector3(x-0.9+k*0.87,y+0.19,3.44),Vector3(0.71,0.95,0.03),["b45442","bbbda8","60779a"][k])
	var front := 3.96 if balcony else 3.21
	var rail_h := 1.04 if balcony else 2.0
	for i in 14:
		block(Vector3(x-1.35+i*0.207,y-0.97+rail_h*0.5,front),Vector3(0.025,rail_h,0.03),STEEL)
	for offset in [0,0.14,rail_h]:
		block(Vector3(x,y-0.97+offset,front),Vector3(2.85,0.053,0.06),STEEL)
	for side in [-1,1]:
		block(Vector3(x+side*1.38,y-0.97+rail_h,(front+2.88)/2),Vector3(0.044,0.054,front-2.88),STEEL)
	if rng.randf() < 0.77:
		# Outdoor condenser with louvers and wall brackets.
		block(Vector3(x+1.51,y-0.7,3.27),Vector3(0.86,0.56,0.46),"cccab8")
		block(Vector3(x+1.41,y-0.7,3.51),Vector3(0.44,0.43,0.02),"555f5c")
		for i in 6:
			block(Vector3(x+1.41,y-0.9+i*0.078,3.54),Vector3(0.44,0.016,0.04),"b8b9ab")
		block(Vector3(x+1.51,y-1.01,3.29),Vector3(0.91,0.06,0.62),STEEL)

func _closed(kind: int, shop: Array) -> void:
	block(Vector3(0,1.77,-3.9),Vector3(12,3.54,7.8),STEEL,true)
	for x in [-2.93,2.93]:
		if (kind == 3 or kind == 5) and x > 0:
			for i in range(30):
				block(Vector3(x,0.055+i*0.115,0.056),Vector3(5.65,0.09,0.14),"979991")
		else:
			block(Vector3(x,1.51,0.065),Vector3(5.64,2.94,0.12),"33494f",false,GLASS)
			for i in 3:
				block(Vector3(x-1.55+i*1.55,1.51,0.15),Vector3(0.064,2.95,0.08),"898d85")
			block(Vector3(x,1.12,0.192),Vector3(5.6,0.17,0.016),shop[2])
			lettering(shop[4],Vector3(x,2.04,0.199),0.24,WHITE)

func _interior(kind: int) -> void:
	block(Vector3(0,1.74,-7.85),Vector3(12,3.48,0.3),WHITE,true,TILE)
	block(Vector3(0,3.51,-3.87),Vector3(12,0.14,7.8),WHITE,true)
	for s in [-1,1]:
		if s == service_side:
			# A shared passage between the two shop interiors.
			block(Vector3(s*5.9,1.74,-1.01),Vector3(0.18,3.48,2.02),WHITE,true,TILE)
			block(Vector3(s*5.9,1.74,-5.92),Vector3(0.18,3.48,3.6),WHITE,true,TILE)
			block(Vector3(s*5.9,3.04,-3.07),Vector3(0.18,0.88,2.1),WHITE,true,TILE)
		else:
			block(Vector3(s*5.9,1.74,-3.86),Vector3(0.18,3.48,7.72),WHITE,true,TILE)
		block(Vector3(s*3.66,0.48,0),Vector3(4.51,0.96,0.2),"ebddbf",true,TILE)
		block(Vector3(s*1.39,1.71,0),Vector3(0.09,3.44,0.13),STEEL,true)
		if service_side == 0:
			block(Vector3(s*3.65,2.05,0),Vector3(4.39,0.055,0.085),STEEL)
			var panel := box(Vector3(s*3.65,2.1,0),Vector3(4.4,2.22,0.05),"83b2bd")
			var glass := paint("83b2bd")
			glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			glass.albedo_color.a = 0.19
			glass.roughness = 0.14
			panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hull(Vector3(s*3.65,2.1,0),Vector3(4.4,2.22,0.08))
		block(Vector3(s*2.65,3.41,-3.94),Vector3(0.32,0.07,4.7),"ffffdf",false,LIT)
		light(Vector3(s*2.65,2.95,-3.79),"fff2d8",2.3,6)
	block(Vector3(0,2.48,-7.65),Vector3(9.36,1.25,0.08),"faf1d5")
	var menu := "蛋餅   35     蘿蔔糕   40     鮪魚吐司   45     紅茶   20" if kind == 0 else "茶葉蛋       ｜       現煮咖啡       ｜       熱食專區"
	lettering(menu,Vector3(0,2.49,-7.59),0.296,"842e21")
	block(Vector3(0,0.51,-5.82),Vector3(7.85,1.02,0.82),"ad7352",true)
	block(Vector3(0,1.055,-5.82),Vector3(7.97,0.08,0.94),STEEL)
	for x in [-3.2,3.2]:
		for z in [-1.67,-3.9]:
			if service_side != 0 and z == -1.67:
				continue
			if kind == 0:
				block(Vector3(x,0.78,z),Vector3(1.35,0.09,0.79),"c79864",true)
				block(Vector3(x,0.38,z),Vector3(0.14,0.76,0.14),STEEL,true)
				for s in [-1,1]:
					block(Vector3(x+s*0.95,0.22,z),Vector3(0.44,0.44,0.44),"a23f28",true)
			else:
				block(Vector3(x,0.8,z),Vector3(2.85,1.60,0.66),WHITE,true)
				for i in 4:
					for j in 10:
						block(Vector3(x-1.2+j*0.27,0.24+i*0.36,z+0.37),Vector3(0.233,0.28,0.146),["c97740","627351","b83d35","dfbb69"][(i+j)%4])
