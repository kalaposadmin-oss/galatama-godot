extends RefCounted
## Observer of landed counters. Never changes the FishingSim or its RNG.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
signal practice_saved(total: int)
signal save_failed(error: Error)
var progress: Progress
var lesson_id: String
var observed_landed: int

func _init(store: Progress, id: String, starting_count: int = 0) -> void:
	progress = store
	lesson_id = id
	observed_landed = starting_count

func observe_landed(count: int) -> void:
	if count <= observed_landed: return
	# One event per actual landing; repeated result frames cannot count twice.
	while observed_landed < count:
		observed_landed += 1
		var err := progress.record_practice_catch(lesson_id)
		if err != OK:
			save_failed.emit(err)
		else:
			practice_saved.emit(int(progress.snapshot(lesson_id).practice_catches))
