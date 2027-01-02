extends SceneTree
const Depth = preload("res://systems/fishing/pond_depth.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func tap(ui: Control, position: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.position=ui.origin()+position*ui.scale_factor()
	event.pressed=true
	ui._gui_input(event)

func run() -> void:
	change_scene_to_file("res://scenes/tutorial/lele_depth.tscn")
	await scene_changed
	var ui = current_scene
	for dimensions in [Vector2(1280,720),Vector2(640,360),Vector2(844,390),Vector2(1024,768)]:
		ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
		ui.size=dimensions
		await process_frame
		ui.select_stage(0)
		check(is_instance_valid(ui.mentor),"Approved mentor is reused")
		for i in range(1,3):
			tap(ui,ui.NEXT.get_center())
			await process_frame
			check(ui.stage==i and ui.model.find_children("*","MeshInstance3D",true,false).size()>0,"Touchable 3D stage %d" % i)
		tap(ui,ui.NEXT.get_center())
		await process_frame
		check(ui.stage==3,"Depth comparison")
		tap(ui,ui.NEXT.get_center())
		await process_frame
		check(ui.stage==4,"Interactive practice")
		for rect in [ui.NEXT,ui.PROBE,ui.MINUS,ui.PLUS,ui.TRACK]:
			var start: Vector2=ui.origin()+rect.position*ui.scale_factor()
			var end: Vector2=ui.origin()+rect.end*ui.scale_factor()
			check(start.x>=0 and start.y>=0 and end.x<=dimensions.x and end.y<=dimensions.y,"Controls inside viewport")
		var prior: float=ui.rig_length
		tap(ui,ui.PLUS.get_center())
		check(is_equal_approx(ui.rig_length,prior+.05) or is_equal_approx(ui.rig_length,2.5),"Touch plus adjusts")
		var touch := InputEventScreenTouch.new()
		touch.position=ui.origin()+ui.TRACK.get_center()*ui.scale_factor()
		touch.pressed=true
		ui._gui_input(touch)
		var drag := InputEventScreenDrag.new()
		drag.position=ui.origin()+Vector2(ui.TRACK.end.x,ui.TRACK.get_center().y)*ui.scale_factor()
		ui._gui_input(drag)
		touch.pressed=false
		ui._gui_input(touch)
		check(is_equal_approx(ui.rig_length,2.5),"Touch drag changes stopper")
		ui.adjust(.5)
		tap(ui,ui.PROBE.get_center())
		check(ui.result_state()=="submerged" and not ui.can_advance(),"Short rig cannot advance")
		tap(ui,ui.NEXT.get_center())
		check(ui.target_index==0,"Wrong measurement stays on same point")
		ui.adjust(2.5)
		tap(ui,ui.PROBE.get_center())
		check(ui.result_state()=="slack" and not ui.can_advance(),"Long rig cannot advance")
		ui.adjust(Depth.depth_at(ui.targets[0]))
		check(not ui.can_advance(),"Changing stopper requires new measurement")
		tap(ui,ui.PROBE.get_center())
		check(ui.can_advance(),"Correct depth accepted")
	# Verify the three real points, not only repeated first-point tests.
	for i in range(3):
		check(ui.target_index==i,"Expected measurement point")
		ui.adjust(Depth.depth_at(ui.targets[i]))
		ui.probe()
		check(ui.can_advance(),"Point %d measured" % i)
		if i<2: ui.advance()
	check(ui.stage==4 and not ui.navigating,"Final point waits for player confirmation")
	print("Lele depth UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
