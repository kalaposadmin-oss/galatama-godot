extends Resource
## A curriculum definition. Fishing tuning belongs to FishingSim instead.
@export var id: String = ""
@export var title: String = ""
@export var subtitle: String = ""
@export var description: String = ""
@export_file("*.png", "*.webp") var art_path: String = ""
@export var prerequisite: String = ""
@export var missions: PackedStringArray = []
@export var challenge_target: int = 0
