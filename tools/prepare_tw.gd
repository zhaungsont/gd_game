extends SceneTree
# Import selected Taiwan PBR PNG sets at runtime-friendly resolution.
# Run headless with --script tools/prepare_tw.gd -- <folder with texture ZIPs>.
func _initialize():
	var source = OS.get_cmdline_user_args()[0]
	var total = 0
	for k in ["truck","scooter1","scooter3","pole","transfomrer","garbage_can"]:
		var zip = ZIPReader.new()
		if zip.open(source.path_join("tw_"+k+"_texture.zip")) != OK:
			push_error("Missing archive "+k)
			quit(1)
			return
		for f in zip.get_files():
			if f.contains("/") or f.begins_with(".") or not f.ends_with("_BaseColor.png"): continue
			var label = f.trim_suffix("_BaseColor.png")
			var folder = "res://assets/materials/taiwan/"+label.to_lower()
			DirAccess.make_dir_recursive_absolute(folder)
			var width = 1024 if not ("Light" in label or "Dashboard" in label or "Mirror" in label) else 512
			var base = read(zip,f,width)
			var alpha = read(zip,label+"_Opacity.png",width)
			var transparent = false
			if alpha:
				alpha.convert(Image.FORMAT_L8)
				var mask = alpha.get_data()
				var check = alpha.duplicate()
				check.resize(32,32)
				transparent = check.get_data().count(255)<1024
				if transparent:
					base.convert(Image.FORMAT_RGBA8)
					var rgb = base.get_data()
					for i in mask.size():
						rgb[i*4+3] = mask[i]
					base = Image.create_from_data(base.get_width(),base.get_height(),false,Image.FORMAT_RGBA8,rgb)
			if not transparent: base.convert(Image.FORMAT_RGB8)
			base.save_png(folder+"/color.png")
			for m in ["Normal","Roughness","Metallic"]:
				var tex = read(zip,label+"_"+m+".png",width)
				if not tex:
					print("missing ",label," ",m)
					continue
				tex.convert(Image.FORMAT_RGB8 if m=="Normal" else Image.FORMAT_L8)
				tex.save_png(folder+"/"+m.to_lower()+".png")
			print("PREP ",label," ",transparent)
			total+=1
		zip.close()
	print("total ",total)
	quit(0 if total==25 else 1)

func read(zip: ZIPReader,file: String,limit: int):
	if not zip.file_exists(file): return null
	var img = Image.new()
	if img.load_png_from_buffer(zip.read_file(file)) != OK: return null
	if img.get_width()>limit:
		img.resize(limit,roundi(limit*float(img.get_height())/img.get_width()),Image.INTERPOLATE_BILINEAR)
	return img
