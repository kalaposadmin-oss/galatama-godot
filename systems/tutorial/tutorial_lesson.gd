extends Resource
## A curriculum definition. Fishing tuning belongs to FishingSim instead.
@export var id: String = ""
@export var title: String = ""
@export var subtitle: String = ""
@export var description: String = ""
@export_file("*.png", "*.webp") var art_path: String = ""
@export var prerequisite: String = ""
# Export scalar text, not PackedStringArray: Godot 4.8 binary resource
# conversion in the Web pack lost the packed array on this project.
@export var mission_sequence: String = ""
var missions: PackedStringArray:
	get:
		return mission_sequence.split(",", false)
@export var challenge_target: int = 0
