extends RefCounted
## In-memory tutorial retry only. Copies actual simulation state, including RNG.
## Never serializes active fish or alters FishingSim's algorithms.
var values: Dictionary = {}
var seed_value: int
var rng_state: int

func _init(sim: FishingSim) -> void:
	for prop in sim.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.name != "rng":
			values[prop.name] = copy_value(sim.get(prop.name))
	seed_value = sim.rng.seed
	rng_state = sim.rng.state

func restore(sim: FishingSim) -> void:
	for key in values:
		sim.set(key, copy_value(values[key]))
	sim.rng.seed = seed_value
	sim.rng.state = rng_state

func copy_value(value: Variant) -> Variant:
	if value is Dictionary or value is Array:
		return value.duplicate(true)
	return value
