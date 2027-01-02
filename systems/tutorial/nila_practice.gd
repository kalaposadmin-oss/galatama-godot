extends "res://scripts/training.gd"
## Foundation entry uses the approved original training scene, not a second simulator.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const Session = preload("res://systems/tutorial/tutorial_session.gd")
var tutorial_session: Session

func _ready() -> void:
	super._ready()
	var store := Progress.new()
	if store.begin("nila") != OK:
		push_warning("Progres sekolah tidak dapat disimpan.")
	tutorial_session = Session.new(store, "nila", sim.landed)
	tutorial_session.save_failed.connect(func(err: Error): push_warning("Gagal menyimpan tangkapan latihan: %s" % error_string(err)))

func _physics_process(dt: float) -> void:
	super._physics_process(dt)
	if tutorial_session != null:
		tutorial_session.observe_landed(sim.landed)
