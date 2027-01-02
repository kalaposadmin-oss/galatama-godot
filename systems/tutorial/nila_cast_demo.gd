extends "res://scripts/training.gd"
## Direct demonstration: original training rendering and actual FishingSim cast.
## Demo-only scene, never credits a practice cast or a catch.
const Progress = preload("res://systems/tutorial/tutorial_progress.gd")
const DemoHUD = preload("res://ui/tutorial/cast_demo_hud.gd")
var demo_time := 0.
var demo_done := false
var demo_ui: Control
var navigating := false

func _ready() -> void:
	super._ready()
	# Demo has its own explicitly non-interactive HUD. No inert gameplay buttons.
	hud.hide()
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	demo_ui = DemoHUD.new()
	demo_ui.game = self
	layer.add_child(demo_ui)
	demo_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	replay()

func replay() -> void:
	demo_time = 0.
	demo_done = false
	sim.reset()
	sim.set_aim(Vector3(-1.5,0,-6))
	sim.update_rod(0.)
	demo_ui.queue_redraw()

func _physics_process(dt: float) -> void:
	if warmup_active or demo_done: return
	demo_time += dt
	if demo_time>=1.0 and demo_time<2.3:
		if sim.phase=="ready": sim.set_phase("charging")
		sim.power = sim.ideal_power()*clampf((demo_time-1.)/1.3,0.,1.)
	elif demo_time>=2.3 and sim.phase in ["ready","charging"]:
		sim.cast(sim.ideal_power())
	# Only drive the original simulation; keyboard and touch cannot interfere.
	sim.step(dt)
	if sim.phase=="wait" or (sim.phase=="settle" and sim.elapsed>=.45):
		demo_done = true
	demo_ui.queue_redraw()

func _input(_event: InputEvent) -> void:
	pass

func _notification(_what: int) -> void:
	# Focus loss is not a gameplay pause in the non-interactive demonstration.
	pass

func finish_demo() -> void:
	if not demo_done or navigating: return
	var store := Progress.new()
	var err := store.begin("nila")
	if err==OK: err=store.complete_mission("nila","introduction")
	if err!=OK:
		demo_ui.error_message = "Progres belum tersimpan: " + error_string(err)
		demo_ui.queue_redraw()
		return
	navigating = true
	get_tree().change_scene_to_file("res://scenes/tutorial/nila_guided.tscn")

func go_back() -> void:
	if navigating: return
	navigating = true
	get_tree().change_scene_to_file("res://scenes/tutorial/nila_intro.tscn")
