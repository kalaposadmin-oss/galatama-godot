extends "res://systems/tutorial/nila_practice.gd"
## Only this school route freezes simulation; free practice remains untouched.
const Lesson = preload("res://systems/tutorial/guided_lesson.gd")
const LessonHUD = preload("res://ui/tutorial/guided_hud.gd")
@export var challenge_replay := false
var lesson: Lesson
var lesson_hud: Control

func _ready() -> void:
	super._ready()
	lesson = Lesson.new(sim,tutorial_session.progress,challenge_replay)
	lesson_hud = LessonHUD.new()
	hud.get_parent().add_child(lesson_hud)
	lesson_hud.game = self
	lesson_hud.lesson = lesson
	lesson_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lesson.changed.connect(_refresh_lesson)
	_refresh_lesson()

func _refresh_lesson() -> void:
	if not is_instance_valid(lesson_hud): return
	if not lesson.frozen.is_empty():
		clear_input()
		zoom_refresh_timer = 0.0
		update_visuals(0)
	lesson_hud.queue_redraw()
	hud.queue_redraw()

func _physics_process(dt: float) -> void:
	if lesson == null or warmup_active or paused or book_open or not lesson.frozen.is_empty(): return
	super._physics_process(dt)
	lesson.observe()

func _process(dt: float) -> void:
	if lesson == null: return
	if lesson.frozen.is_empty():
		super._process(dt)
	lesson_hud.queue_redraw()

func _advance_lesson() -> void:
	if lesson.frozen == "complete":
		get_tree().change_scene_to_file("res://scenes/tutorial/school_menu.tscn")
		return
	var previously := sim.phase
	var old_reason := lesson.frozen
	clear_input()
	lesson.resume()
	if old_reason == "strike" and sim.phase == "fight":
		trigger_haptic("hook")
		# Capture the hooked fish immediately, before its first fight frame.
		lesson.observe()
	if old_reason.begins_with("retry_"):
		last_phase = sim.phase
		last_taste_pulse = -1
		fight_pulse_at = sim.clock
		previous_danger = false
		previous_payout = false
		previous_fight_move = ""
	if previously != sim.phase or not lesson.frozen.is_empty():
		update_visuals(0)

func pointer_down(id: int,p: Vector2) -> void:
	if lesson == null: return
	var n := p/get_viewport().get_visible_rect().size
	var pos := n*Vector2(1280,720)
	if paused or book_open or (n.x>0.93 and n.y<0.11):
		super.pointer_down(id,p)
		lesson_hud.queue_redraw()
		return
	if not lesson.frozen.is_empty():
		if lesson_hud.action_rect().has_point(pos) or (lesson.frozen=="strike" and n.x>0.73 and n.y>0.62):
			_advance_lesson()
		return
	if lesson.stage <= Lesson.Stage.NET and Rect2(1008,18,111,45).has_point(pos): return
	if lesson.stage == Lesson.Stage.AIM and n.x>0.73 and n.y>0.62:
		lesson.aim_rejected()
		return
	super.pointer_down(id,p)

func _input(event: InputEvent) -> void:
	if lesson == null or warmup_active: return
	if event is InputEventKey and not event.echo and not paused and not book_open:
		if event.keycode==KEY_ESCAPE:
			super._input(event)
			return
		if not lesson.frozen.is_empty():
			if event.pressed and (event.keycode in [KEY_ENTER,KEY_KP_ENTER] or (lesson.frozen=="strike" and event.keycode==KEY_SPACE)):
				_advance_lesson()
			return
		if lesson.stage <= Lesson.Stage.NET:
			if event.keycode in [KEY_R, KEY_H]: return
			if event.keycode == KEY_SPACE and lesson.stage == Lesson.Stage.AIM:
				if event.pressed: lesson.aim_rejected()
				return
	super._input(event)

func pointer_move(id: int,p: Vector2) -> void:
	if lesson != null and lesson.frozen.is_empty(): super.pointer_move(id,p)

func pointer_up(id: int,p: Vector2) -> void:
	if lesson != null and lesson.frozen.is_empty(): super.pointer_up(id,p)

func guided_keys_only() -> bool:
	return lesson != null and lesson.stage <= Lesson.Stage.NET
