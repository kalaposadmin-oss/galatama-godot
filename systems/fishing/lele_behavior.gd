extends RefCounted
## Isolated Lele behavior model. Coefficients are gameplay hypotheses,
## not measured strike durations, probabilities or biological constants.
const Depth = preload("res://systems/fishing/pond_depth.gd")
const PROFILES := [
	{"name":"Pemula","weight":Vector2(.45,.75),"power":.90,"endurance":.90,"moves":["dive","recover","side"]},
	{"name":"Pencari dasar","weight":Vector2(.65,1.05),"power":1.0,"endurance":1.05,"moves":["dive","recover","dive","side"]},
	{"name":"Pelari samping","weight":Vector2(.8,1.25),"power":1.12,"endurance":1.0,"moves":["side","recover","run","dive"]},
	{"name":"Berat","weight":Vector2(1.35,1.85),"power":1.18,"endurance":1.18,"moves":["dive","recover","run","side"]},
	{"name":"Waspada","weight":Vector2(.9,1.4),"power":1.04,"endurance":1.1,"moves":["side","recover","toward","dive"]}
]
const PATTERNS := ["contact_only","direct_take","slow_pull","take_release","side_pull","lift","contact_take","intermittent_pull","falling_take","delayed_take"]

static func attraction(bottom_depth: float, rig_length: float, distance: float, scent: float) -> float:
	var placement := Depth.bait_placement(bottom_depth, rig_length)
	# Near-bottom preference, not a prohibition on feeding higher in the water.
	var vertical := lerpf(.25, 1.0, exp(-float(placement.clearance) * 1.8))
	var proximity := exp(-maxf(0.0, distance) * .45)
	return clampf(vertical * proximity * lerpf(.35, 1.0, clampf(scent, 0.0, 1.0)), 0.0, 1.0)

static func choose_pattern(rng: RandomNumberGenerator, recent: Array[String], sinking: bool, lift_capable: bool) -> String:
	var candidates: Array[String] = []
	for pattern in PATTERNS:
		if pattern == "falling_take" and not sinking:
			continue
		if pattern == "lift" and not lift_capable:
			continue
		if not recent.has(pattern):
			candidates.append(pattern)
	if candidates.is_empty():
		return "direct_take"
	return candidates[rng.randi_range(0, candidates.size()-1)]

static func is_hook_opportunity(pattern: String, bait_in_mouth: bool) -> bool:
	# Float movement alone is not proof of ingestion.
	return bait_in_mouth and pattern != "contact_only"
