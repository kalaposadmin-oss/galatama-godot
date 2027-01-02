extends SceneTree
## Native Compatibility renderer test (requires a display, e.g. Xvfb).
## Keep separate from the headless check_*.gd suite.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,720)
	change_scene_to_file("res://scenes/tutorial/lele_depth.tscn")
	await scene_changed
	var ui = current_scene
	ui.select_stage(4)
	ui.adjust(1.25)
	for i in 8:
		await process_frame
		await RenderingServer.frame_post_draw
	var img: Image = ui.tackle_atlas.get_texture().get_image()
	if img == null or img.is_empty():
		push_error("Depth tackle atlas did not render")
		quit(1)
		return
	var red := 0
	var yellow := 0
	var green := 0
	var translucent := 0
	var weight_pixels := 0
	var hook_pixels := 0
	var plummet_pixels := 0
	var bait_pixels := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x,y)
			if x < 128:
				if c.a < .05: translucent += 1
				elif c.r>.6 and c.g<.45 and c.b<.3: red += 1
				elif c.r>.6 and c.g>.5 and c.b<.4: yellow += 1
				elif c.g>c.r*1.2 and c.g>c.b*1.15: green += 1
			elif c.a>.5:
				if x<256: weight_pixels += 1
				elif x<384: hook_pixels += 1
				elif x<512: plummet_pixels += 1
				else: bait_pixels += 1
	if mini(red,mini(yellow,green))<10 or translucent<1000 or mini(mini(weight_pixels,hook_pixels),mini(plummet_pixels,bait_pixels))<20:
		push_error("Missing real float color bands, transparency, sinker or hook")
		print([red,yellow,green,translucent,weight_pixels,hook_pixels,plummet_pixels,bait_pixels])
		quit(1)
		return
	print("RENDER LELE atlas: ",[red,yellow,green,translucent,weight_pixels,hook_pixels,plummet_pixels,bait_pixels])
	for sample in [1.25,1.4,2.13]:
		ui.adjust(sample)
		for i in 3:
			await process_frame
			await RenderingServer.frame_post_draw
		var screenshot := root.get_texture().get_image()
		if screenshot==null or screenshot.is_empty():
			push_error("Depth chart screenshot unavailable")
			quit(1)
			return
		var output := OS.get_environment("LELE_SCREENSHOT_DIR")
		if not output.is_empty():
			screenshot.save_png(output.path_join("lele-depth-%.2f.png" % sample))
	print("RENDER LELE chart: three setelan rendered")
	ui.measurement_complete=true
	ui.select_stage(5)
	for stage in 3:
		for i in 3:
			await process_frame
			await RenderingServer.frame_post_draw
		var screenshot := root.get_texture().get_image()
		if screenshot==null or screenshot.is_empty():
			push_error("Preparation screenshot unavailable")
			quit(1)
			return
		var output := OS.get_environment("LELE_SCREENSHOT_DIR")
		if not output.is_empty():
			screenshot.save_png(output.path_join("lele-preparation-%d.png" % stage))
		if stage<2: ui.advance()
	print("RENDER LELE preparation: three states rendered")
	quit()
