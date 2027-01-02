extends "res://scripts/training.gd"
## Isolated integration of the approved articulated study into the existing training.
## Never writes FishingSim; original input, HUD, time step and main camera remain intact.
const Arms = preload("res://scripts/arena/study/lapak_arms.gd")
var arms: Arms

func build_world() -> void:
	super.build_world()
	# A modest wider/lower look keeps the reel inside the frame on landscape.
	# Aim uses the real camera ray as before, so the displayed target stays accurate.
	camera.fov = 60.0
	camera.look_at(Vector3(0,-.90,-7.50),Vector3.UP)

func build_tackle() -> void:
	super.build_tackle()
	handle.hide()
	# Replace only the net handle; its rim and position are still the original.
	net_obj.get_child(1).hide()
	arms = Arms.new()
	arms.name = "FirstPersonArms"
	add_child(arms)

func build_zoom() -> void:
	super.build_zoom()
	zoom_camera.set_cull_mask_value(2,false)

func curve_mesh(mesh: ArrayMesh, points: Array[Vector3], first: float, last: float, sides: int=6) -> void:
	if is_equal_approx(first,.023):
		# Match the approved grip diameter, preserving rod curve and original tip.
		first = .011
	elif is_equal_approx(first,.0017) and arms != null:
		points[0] = Arms.rod_frame(handle.global_transform)*Arms.SPOOL_EXIT
	super.curve_mesh(mesh,points,first,last,sides)

func update_visuals(dt: float) -> void:
	super.update_visuals(dt)
	arms.pose(handle.global_transform,crank_angle,reel_angle,net_obj.visible,
		net_obj.to_global(Vector3(0,0,.43)),dt)
