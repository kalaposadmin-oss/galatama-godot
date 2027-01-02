extends SceneTree
const Depth = preload("res://systems/fishing/pond_depth.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	for x in range(-15, 16):
		for z in range(0, 25):
			var point := Vector2(x, z)
			var d := Depth.depth_at(point)
			check(d >= Depth.MIN_DEPTH and d <= Depth.MAX_DEPTH, "Depth bounds")
			check(d == Depth.depth_at(point), "Deterministic depth")
	check(Depth.depth_at(Vector2(0, 12)) > Depth.depth_at(Vector2.ZERO), "Sloping bottom")
	check(Depth.plumb_state(1.8, 1.5) == "submerged", "Short rig")
	check(Depth.plumb_state(1.8, 1.8) == "upright", "Matched rig")
	check(Depth.plumb_state(1.8, 2.0) == "slack", "Long rig")
	var suspended := Depth.bait_placement(1.8, 1.6)
	check(suspended.mode == "suspended" and is_equal_approx(suspended.clearance, 0.2), "Suspended bait")
	var bottom := Depth.bait_placement(1.8, 1.8)
	check(bottom.mode == "bottom" and is_zero_approx(bottom.clearance), "Bottom bait")
	var over := Depth.bait_placement(1.8, 2.0)
	check(over.mode == "overdepth" and is_equal_approx(over.slack, 0.2) and is_equal_approx(over.bait_depth, 1.8), "Overdepth bait")
	print("POND DEPTH | ", checks, " checks | ", failures, " failures")
	quit(1 if failures else 0)
