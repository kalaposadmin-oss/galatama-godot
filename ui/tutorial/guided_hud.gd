extends "res://scripts/fishing_hud.gd"
## Uses the same reference coordinate system and typography as the approved HUD.
const ACTION := Rect2(488, 642, 304, 62)
var lesson

func action_rect() -> Rect2:
	return Rect2(450,548,380,58) if game.sim.phase=="result" else ACTION

func _draw() -> void:
	if not is_instance_valid(game) or lesson == null or game.paused or game.book_open:
		return
	draw_set_transform(Vector2.ZERO,0,Vector2(size.x/1280.0,size.y/720.0))
	if lesson.stage <= lesson.Stage.CAST and game.sim.phase in ["ready","charging","casting","settle"]:
		var points := PackedVector2Array()
		for i in 65:
			var a := TAU*i/64
			var world: Vector3 = lesson.TARGET + Vector3(cos(a),.02,sin(a))*lesson.PASS_RADIUS
			points.append(game.camera.unproject_position(world)*Vector2(1280.0/size.x,720.0/size.y))
		draw_polyline(points,Color(.57,.95,.68),3,true)
		var pos: Vector2 = game.camera.unproject_position(lesson.TARGET)*Vector2(1280.0/size.x,720.0/size.y)
		draw_circle(pos,4,Color(.57,.95,.68))
		txt("TARGET",pos+Vector2(-30,-23),13,Color(.57,.95,.68),true)
	var frozen: bool = not lesson.frozen.is_empty()
	var done: bool = lesson.stage >= lesson.Stage.GUIDED_DONE
	if done and game.sim.phase == "result" and not frozen:
		return
	panel(Rect2(350,76,580,136 if frozen else 103),Color(.026,.075,.064,.96),GOLD if frozen else Color(.85,.97,.86,.24),12)
	txt("KAK BIMA  ·  "+lesson.title(),Vector2(368,101),15,GOLD,true)
	var info: String = lesson.message
	if not frozen:
		match lesson.stage:
			lesson.Stage.AIM: info = lesson.message + "  Akurasi: %d%% / 80%%" % lesson.accuracy(game.sim.aim)
			lesson.Stage.CAST: info = "Tahan AYUN / spasi. Lepas saat tenaga mencapai tanda hijau."
			lesson.Stage.FLOAT: info = "Amati gerak kambangan. Tunggu, jangan buru-buru sentak."
			lesson.Stage.FIGHT: info = "Gulung saat tarikan reda. Lepas reel saat ikan lari. Tekan SEROK saat ikan dekat."
			lesson.Stage.NET: info = "Serok sedang mengangkat ikan."
			lesson.Stage.ASSISTED: info = "Coba tangkap 1 nila. Bantuan biasa aktif, tanpa freeze."
			lesson.Stage.CHALLENGE: info = "Tangkapan %d/5. Gunakan teknik yang sudah dipelajari." % lesson.progress.snapshot("nila").challenge_catches
	var row := ""
	var y := 126
	for word in info.split(" "):
		var candidate := row+" "+word if not row.is_empty() else word
		if REG.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x > 542 and not row.is_empty():
			txt(row,Vector2(368,y),16,WHITE)
			y += 20
			row = word
		else: row = candidate
	txt(row,Vector2(368,y),16,WHITE)
	if frozen:
		txt("DIJEDA UNTUK BELAJAR",Vector2(368,197),12,MUTED,true)
		if lesson.frozen=="strike":
			draw_arc(Vector2(1120,606),81,0,TAU,64,GOLD,4,true)
		var button := action_rect()
		panel(button,GOLD,GOLD,12)
		center(lesson.action(),button.get_center().x,button.position.y+28,17,Color(.08,.13,.09),true)
		center("Ketuk / Enter",button.get_center().x,button.position.y+47,11,Color(.08,.13,.09))
	if not lesson.storage_warning.is_empty():
		txt(lesson.storage_warning,Vector2(368,233),13,GOLD)
