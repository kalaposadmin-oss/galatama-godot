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
		check(is_instance_valid(ui.tackle_atlas) and ui.tackle_atlas.get_node_or_null("Models/TrainingFloat") != null,"Approved gameplay float reused in chart atlas")
		check(ui.tackle_atlas.size==Vector2i(640,256) and ui.tackle_atlas.own_world_3d,"Small independent transparent tackle atlas")
		check(ui.tackle_atlas.render_target_update_mode!=SubViewport.UPDATE_ALWAYS,"Atlas is not rendering continuously")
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
		check(not ui.can_advance(),"Cannot advance during measurement")
		ui._process(ui.PROBE_DURATION+.01)
		check(ui.can_advance(),"Correct depth accepted")
	var exact: Dictionary = ui.rig_pose(0,0,200,1.4,1.4)
	var deep: Dictionary = ui.rig_pose(0,0,200,1.4,2.13)
	var shallow: Dictionary = ui.rig_pose(0,0,200,1.4,.8)
	check(deep.angle > exact.angle and deep.points[12].x > exact.points[12].x+20,"Overdepth visibly curves and tilts")
	check(deep.weight == exact.weight and shallow.weight == exact.weight,"Plummet remains on bottom")
	check(shallow.float.y > exact.float.y,"Short rig submerges float")
	check(is_equal_approx(exact.tip.y,-ui.IDEAL_VISIBLE_TIP_PX) and exact.angle==0.0,"Only calibrated antenna tip is above water")
	check(shallow.tip.y>0,"Short rig antenna fully submerged")
	check(is_equal_approx(exact.weight.y,200.0),"Flat plummet base touches the bottom")
	check(exact.points[24].is_equal_approx(exact.line_end),"Leader connects to attached hook eye")
	check(deep.tip.y<exact.tip.y or deep.angle>1.0,"Overdepth exposes more float or lies over")
	for length in [1.371,1.4,1.429]:
		var accepted: Dictionary = ui.rig_pose(0,0,200,1.4,length)
		check(is_equal_approx(accepted.tip.y,-ui.IDEAL_VISIBLE_TIP_PX),"Accepted measurement tolerance has same calibrated tip")
	check(ui.tackle_atlas.get_node_or_null("Models/ClipOnDepthPlummet/NilaHook") != null,"Plummet contains the actual clipped hook")
	check(ui.tackle_atlas.get_node_or_null("Models/TeachingBait") != null,"Prepared rig uses mesh bait")
	for point in deep.points:
		check(point.y <= deep.weight.y,"Curve never penetrates floor")
	# Verify the three real points, not only repeated first-point tests.
	for i in range(3):
		check(ui.target_index==i,"Expected measurement point")
		ui.adjust(Depth.depth_at(ui.targets[i]))
		ui.probe()
		ui._process(ui.PROBE_DURATION+.01)
		check(ui.can_advance(),"Point %d measured" % i)
		if i<2: ui.advance()
	check(ui.stage==4 and not ui.navigating,"Final point waits for player confirmation")
	var selected_length: float = ui.rig_length
	ui.advance()
	check(ui.stage==5 and ui.prep_step==0 and not ui.navigating,"Measurement opens preparation, not fishing")
	check(ui.measurement_complete and is_equal_approx(ui.rig_length,selected_length),"Preparation keeps measured length")
	for dimensions in [Vector2(1280,720),Vector2(640,360),Vector2(844,390),Vector2(1024,768)]:
		ui.size=dimensions
		await process_frame
		var start: Vector2=ui.origin()+ui.NEXT.position*ui.scale_factor()
		var end: Vector2=ui.origin()+ui.NEXT.end*ui.scale_factor()
		check(start.x>=0 and start.y>=0 and end.x<=dimensions.x and end.y<=dimensions.y,"Preparation action inside viewport")
	ui.adjust(0.5)
	check(is_equal_approx(ui.rig_length,selected_length),"Preparation cannot change stopper")
	tap(ui,ui.NEXT.get_center())
	check(ui.stage==5 and ui.prep_step==1 and not ui.navigating,"Remove depth plummet first")
	tap(ui,ui.NEXT.get_center())
	check(ui.stage==5 and ui.prep_step==2 and not ui.navigating,"Attach bait before fishing")
	tap(ui,ui.NEXT.get_center())
	await scene_changed
	var practice = current_scene
	check(practice.name=="LelePractice" and practice.sim.lele_slot>=0,"Actual Lele gameplay opens")
	check(is_equal_approx(practice.sim.lele_rig_length,selected_length),"Final measured stopper carried into practice")
	check(practice.hud.capture_species(practice.sim)=="LELE","Catch card names Lele, not Nila")
	check(practice.hud.pond_title(practice.sim,"Teduh")=="KOLAM LELE  ·  TEDUH","Pond title follows active species")
	check(practice.hud.LELE_COACH_RECT.position.y>63 and practice.hud.LELE_COACH_RECT.end.x<980,"Coach panel clears header and right controls")
	practice.set_physics_process(false)
	practice.set_process(false)
	var viewport_size := root.get_visible_rect().size
	var plus := InputEventScreenTouch.new()
	plus.pressed=true
	plus.position=Vector2(1230,165)*viewport_size/Vector2(1280,720)
	practice._input(plus)
	check(absf(practice.sim.lele_rig_length-selected_length-.1)<.011,"Touchscreen stopper control adjusts before cast")
	practice.sim.cast(practice.sim.ideal_power())
	var before: float = practice.sim.lele_rig_length
	practice._input(plus)
	check(is_equal_approx(practice.sim.lele_rig_length,before),"Touch stopper cannot alter cast in progress")
	practice.save_error=OK
	practice.guided_done=true
	practice.challenge_done=false
	practice.challenge_slot=0
	check(practice.tutorial_stage()=="Tantangan 1/5","Coach shows first challenge")
	practice.sim.result_ok=true
	practice.result_stage=practice.tutorial_stage()
	practice.challenge_slot=1
	check(practice.tutorial_result_status()=="Tantangan 1/5 selesai · 1/5 Lele tertangkap","Result preserves completed challenge")
	check(practice.tutorial_stage()=="Tantangan 2/5","Next challenge progresses")
	practice.sim.result_ok=false
	check(practice.tutorial_result_status()=="Tantangan 2/5 · Coba lagi","Failure repeats same challenge")
	practice.challenge_done=true
	practice.challenge_slot=5
	practice.final_score=85
	check(practice.tutorial_result_status()=="5/5 Lele tertangkap · Nilai 85/100","Completed challenge shows evaluation")
	var nila = preload("res://scripts/fishing_sim.gd").new()
	check(practice.hud.capture_species(nila)=="NILA" and practice.hud.pond_title(nila,"Tepi")=="KOLAM NILA  ·  TEPI","Nila identity remains unchanged")
	print("Lele depth UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
