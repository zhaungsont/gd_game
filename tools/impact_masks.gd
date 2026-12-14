extends SceneTree
## Generate small reusable impact masks for the 3D particle and decal passes.
var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()

func _initialize():
	rng.seed = 606
	noise.seed = 213
	noise.frequency = .049
	noise.fractal_octaves = 4
	DirAccess.make_dir_recursive_absolute("res://assets/effects/impacts")
	make_mark(true)
	make_mark(false)
	for i in 3: splatter(i)
	quit()

func save(img: Image, file: String):
	img.fix_alpha_edges()
	img.save_png("res://assets/effects/impacts/"+file+".png")

func make_mark(hole: bool):
	var img = Image.create(192,192,false,Image.FORMAT_RGBA8)
	for y in 192:
		for x in 192:
			var v := Vector2(x-96,y-96)/96
			var n := noise.get_noise_2d(x,y)
			var r := v.length()
			var c := Color.WHITE
			if hole:
				var edge := r+n*.098+sin(v.angle()*11.0)*.029
				var fleck := rng.randf()
				var a := (1.0-smoothstep(.39,.8,edge))*(.48+.42*fleck)
				var gray := clampf(.55+.36*n+.12*fleck+v.y*.36,.21,.86)
				if edge<.37:
					gray = .045+.061*fleck+maxf(v.y,0.0)*.31
					a = 1.0
				elif edge<.44:
					gray = .7+n*.32
					a = .94
				c = Color(gray,gray*.93,gray*.82,a)
			else:
				c.a = (1.0-smoothstep(.02,.92,r+n*.19))*clampf(.54+n*.76,0,1)
			img.set_pixel(x,y,c)
	save(img,"chip" if hole else "mist")

func splatter(i: int):
	var img = Image.create(384,384,false,Image.FORMAT_RGBA8)
	for j in 590:
		var theta := rng.randf()*TAU
		var direction := Vector2.from_angle(theta)
		var dist := pow(rng.randf(),1.54)*176
		var radius := rng.randf_range(.66,2.9)
		var ratio := rng.randf_range(.75,1.78)
		if j<85:
			dist *= .72
			radius *= 2.36
			ratio *= 2.65
		if j<22:
			dist *= .41
			radius *= 2.12
			ratio = rng.randf_range(1.15,2.89)
		var pos := Vector2(192,192)+direction*dist
		var extent := int(ceil(radius*maxf(ratio,1)+2))
		var tint := Color("58050a").lerp(Color("b11618"),rng.randf())
		for y in range(maxi(0,int(pos.y)-extent),mini(384,int(pos.y)+extent+1)):
			for x in range(maxi(0,int(pos.x)-extent),mini(384,int(pos.x)+extent+1)):
				var v := (Vector2(x,y)-pos)/radius
				var r := Vector2(v.dot(direction)/ratio,v.dot(direction.orthogonal())).length()
				if r>1.27: continue
				var n := noise.get_noise_2d(x,y)
				var c := tint
				c.a = (.9+n*.14)*(1.0-smoothstep(.63,1.12,r+n*.32))
				if c.a>img.get_pixel(x,y).a: img.set_pixel(x,y,c)
	save(img,"splash"+str(i))
