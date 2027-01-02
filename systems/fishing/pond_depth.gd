extends RefCounted
## Lele depth foundation. All distances in meters; water surface y = 0.
## Example terrain and tolerances are gameplay tuning, not biological measurements.
## Pure queries: no scene, rendering, RNG, or changes to Nila.

const MIN_DEPTH := 1.2
const MAX_DEPTH := 2.2
const PLUMB_TOLERANCE := 0.03

static func depth_at(position: Vector2) -> float:
	# Local pond coordinates: x lateral, y distance from near bank.
	var distance_factor := smoothstep(0.0, 12.0, position.y)
	var lateral_factor := 0.12 * sin(position.x * 0.35)
	return clampf(1.35 + 0.7 * distance_factor + lateral_factor, MIN_DEPTH, MAX_DEPTH)

static func plumb_state(bottom_depth: float, rig_length: float) -> String:
	# Assumes a plummet heavy enough to submerge the float when suspended.
	var difference := rig_length - bottom_depth
	if difference < -PLUMB_TOLERANCE:
		return "submerged"
	if difference > PLUMB_TOLERANCE:
		return "slack"
	return "upright"

static func bait_placement(bottom_depth: float, rig_length: float) -> Dictionary:
	var bottom := maxf(0.0, bottom_depth)
	var length := maxf(0.0, rig_length)
	var clearance := maxf(0.0, bottom - length)
	var slack := maxf(0.0, length - bottom)
	var mode := "suspended"
	if slack > PLUMB_TOLERANCE:
		mode = "overdepth"
	elif clearance <= PLUMB_TOLERANCE:
		mode = "bottom"
	return {"bait_depth": minf(bottom, length), "clearance": clearance, "slack": slack, "mode": mode}

## Lightweight rounded leader approximation; no rigid-body solver.
## Chord and slack are in the same unit (meters or screen pixels).
static func curve_bow(chord: float, slack: float) -> float:
	var span := maxf(0.0,chord)
	var excess := maxf(0.0,slack)
	return .46 * sqrt(excess * (2.0*span + excess))
