extends "res://systems/tutorial/nila_practice.gd"
## Only observes the live simulation; no modifications to controls or physics.
const Coach = preload("res://systems/tutorial/cast_coach.gd")
var coach: Coach

func _ready() -> void:
	super._ready()
	coach = Coach.new(tutorial_session.progress,sim.casts)
	hud.queue_redraw()

func _physics_process(dt: float) -> void:
	super._physics_process(dt)
	if coach != null and coach.observe(sim):
		hud.queue_redraw()

func tutorial_cast_title() -> String:
	return "KAK BIMA · LEMPARAN LULUS" if coach != null and coach.complete else "KAK BIMA · PRAKTIK LEMPAR"

func tutorial_cast_message() -> String:
	return coach.message if coach != null else ""
