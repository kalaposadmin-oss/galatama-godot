extends Control
## Two optional look buttons; same coordinate system as the original fishing HUD.
const FontBold = preload("res://assets/Inter-Bold.ttf")
const BUTTONS := [Rect2(455,76,176,44),Rect2(649,76,176,44)]
var game

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	if not is_instance_valid(game) or not game.can_look():
		return
	draw_set_transform(Vector2.ZERO,0,Vector2(size.x/1280.,size.y/720.))
	for i in 2:
		var dir := -1 if i==0 else 1
		var r: Rect2 = BUTTONS[i]
		var selected: bool = game.look_side==dir
		var style := StyleBoxFlat.new()
		style.bg_color = Color(.18,.27,.20,.95) if selected else Color(.035,.09,.075,.85)
		style.border_color = Color("#dfbc71") if selected else Color(.88,.94,.82,.28)
		style.set_border_width_all(1)
		style.set_corner_radius_all(12)
		draw_style_box(style,r)
		var label := "Kembali ke pancing" if selected else ("‹  Lapak 07" if i==0 else "Lapak 09  ›")
		draw_string(FontBold,Vector2(r.position.x,r.position.y+28),label,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,14,Color("#fff3d3"))
