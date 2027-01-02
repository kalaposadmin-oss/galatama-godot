extends "res://scripts/training.gd"
## Arena preview only. Player rod, HUD, input, camera and simulation are inherited.
const Venue = preload("res://scripts/arena/neighbor_venue.gd")
const Neighbors = preload("res://scripts/arena/neighbor_anglers.gd")
const Controls = preload("res://scripts/arena/neighbor_controls.gd")
var venue: Venue
var neighbors: Neighbors
var look_controls: Controls
var look_side := 0
var look_remaining := 0.
var normal_view := Transform3D.IDENTITY
var buttons_were_visible := false

func backdrop_position() -> Vector3:
	# Behind the far 15 numbered stalls, rather than intersecting them.
	return Vector3(0,9.95,-30.0)

func build_bank() -> void:
	venue = Venue.new()
	venue.name = "Arena30Lapak"
	add_child(venue)

func _ready() -> void:
	super._ready()
	normal_view = camera.transform
	neighbors = Neighbors.new()
	neighbors.name = "LapakTetangga"
	add_child(neighbors)
	neighbors.setup(randi(),fish_obj)
	# Keep the float zoom identical and exclude all NPC geometry from its render.
	zoom_camera.set_cull_mask_value(2,false)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	look_controls = Controls.new()
	look_controls.game = self
	layer.add_child(look_controls)
	look_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	look_controls.queue_redraw()
	print("GALATAMA NEIGHBORS READY | 30 slots, 2 decorative bots, unchanged fishing view")

func can_look() -> bool:
	return not paused and not book_open and not warmup_active and sim.phase in ["ready","settle","wait"]

func turn_to(side: int) -> void:
	if not can_look() or side==look_side:
		restore_view()
		return
	look_side = side
	look_remaining = 8. if sim.phase=="ready" else 3.
	apply_look()
	hud.hide()
	look_controls.queue_redraw()

func apply_look() -> void:
	# Same eye position: turn toward the adjacent seated angler, not a free camera.
	camera.look_at(Vector3(side_x(),.88,.88),Vector3.UP)

func side_x() -> float:
	return float(look_side)*Venue.SPACING

func restore_view() -> void:
	if look_side==0:
		return
	look_side = 0
	look_remaining = 0.
	camera.transform = normal_view
	hud.show()
	hud.queue_redraw()
	if is_instance_valid(look_controls): look_controls.queue_redraw()

func update_visuals(dt: float) -> void:
	super.update_visuals(dt)
	normal_view = camera.transform
	if look_side!=0:
		if can_look():
			apply_look()
		else:
			restore_view()

func _process(dt: float) -> void:
	super._process(dt)
	if not paused and not book_open and not warmup_active:
		neighbors.step(dt,mobile_web)
	if look_side!=0:
		look_remaining -= dt
		if look_remaining<=0. or not can_look():
			restore_view()
	var show_buttons := can_look()
	if buttons_were_visible != show_buttons:
		buttons_were_visible = show_buttons
		look_controls.queue_redraw()

func pointer_down(id: int,p: Vector2) -> void:
	if can_look() and active.is_empty():
		var ui := p/get_viewport().get_visible_rect().size*Vector2(1280,720)
		for i in 2:
			if Controls.BUTTONS[i].has_point(ui):
				turn_to(-1 if i==0 else 1)
				return
	restore_view()
	super.pointer_down(id,p)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and look_side!=0:
		restore_view()
	super._input(event)

func toggle_pause() -> void:
	restore_view()
	super.toggle_pause()
