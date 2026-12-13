extends SceneTree
## Save matching views with a graphics driver. Pass -- --qa to leave the pointer alone.
func _initialize() -> void:
	call_deferred("_views")

func _views() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphics driver is required for street captures.")
		quit(1)
		return
	var scene = load("res://scenes/street/street.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.hud.visible = false
	var folder := "user://street_views/"
	if OS.get_cmdline_user_args().has("--qa") and FileAccess.file_exists("res://qa/.gdignore"):
		folder = "res://qa/"
	var err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if err != OK:
		quit(err)
		return
	print("Views saved in ",ProjectSettings.globalize_path(folder))
	for index in 5:
		scene.set_weather(index)
		for view in [1,2]:
			scene.set_view(view)
			for tick in 8:
				await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			var output := folder+"%s_%d.png" % [scene.NAMES[index].to_lower().replace(" ","_"),view]
			err = img.save_png(output)
			if err != OK:
				quit(err)
				return
			print(output,"  ",img.get_size()," texture MiB ",snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.0,0.1))
	quit()
