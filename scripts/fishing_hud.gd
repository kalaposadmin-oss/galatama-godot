extends Control

const REG = preload("res://assets/Inter-Regular.ttf")
const BOLD = preload("res://assets/Inter-Bold.ttf")
const LOGO = preload("res://assets/Montserrat-BoldItalic.ttf")
const WHITE := Color(0.96,0.97,0.91)
const MUTED := Color(0.74,0.82,0.77)
const GOLD := Color(0.98,0.77,0.37)
const DARK := Color(0.04,0.105,0.095,0.84)
var game
var zoom_texture: Texture2D

func _ready() -> void:
	mouse_filter=MOUSE_FILTER_IGNORE

func panel(r: Rect2, fill: Color=DARK, border: Color=Color(0.85,0.97,0.86,0.24), radius: int=16) -> void:
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	draw_style_box(style,r)

func txt(s: String,p: Vector2,px: int=18,col: Color=WHITE,bold: bool=false) -> void:
	draw_string(BOLD if bold else REG,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func center(s: String,x: float,y: float,px: int=18,col: Color=WHITE,bold: bool=false) -> void:
	var f: Font=BOLD if bold else REG
	var w:=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	draw_string(f,Vector2(x-w/2.0,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func circle_btn(p: Vector2,r: float) -> void:
	draw_circle(p,r,Color(0.045,0.10,0.09,0.67))
	draw_arc(p,r,0,TAU,64,Color(0.92,0.96,0.82,0.59),1.5,true)

func arrow(p: Vector2,d: Vector2,sz: float=12) -> void:
	var norm:=d.normalized()
	var v:=norm.orthogonal()
	var poly:=PackedVector2Array([p+norm*sz*0.55,p-norm*sz*0.55+v*sz*0.55,p-norm*sz*0.55-v*sz*0.55])
	draw_colored_polygon(poly,WHITE)

func kg(value: float) -> String:
	return ("%.2f" % value).replace(".",",")+" kg"

func drag_panel(sim: FishingSim) -> void:
	panel(Rect2(980,76,280,46),DARK,Color(.9,.94,.82,.25),12)
	panel(Rect2(985,81,40,36),Color(.87,.92,.80,.09),Color(.87,.92,.80,.19),8)
	panel(Rect2(1215,81,40,36),Color(.87,.92,.80,.09),Color(.87,.92,.80,.19),8)
	center("−",1005,107,24,WHITE,true)
	center("+",1235,107,24,WHITE,true)
	center("DRAG",1120,94,10,MUTED,true)
	center(sim.DRAG_NAMES[sim.drag_setting],1120,112,15,GOLD if sim.drag_setting==2 else WHITE,true)

const LELE_COACH_RECT := Rect2(350,76,580,84)

func pond_title(sim: FishingSim, spot_title: String) -> String:
	return "KOLAM " + sim.species_name().to_upper() + "  ·  " + spot_title.to_upper()

func capture_species(sim: FishingSim) -> String:
	return sim.species_name().to_upper()

func lele_coach() -> void:
	panel(LELE_COACH_RECT,Color(.026,.075,.064,.96),Color(.85,.97,.86,.24),12)
	txt("KAK BIMA  ·  "+game.tutorial_stage(),Vector2(368,101),16,GOLD,true)
	var row := ""
	var y := 125
	for word in String(game.tutorial_hint() if game.help else "Tangkap 5 Lele untuk melanjutkan.").split(" "):
		var candidate := row + (" " if not row.is_empty() else "") + word
		if REG.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x > 542 and not row.is_empty():
			txt(row,Vector2(368,y),16,WHITE)
			y += 20
			row = word
		else:
			row = candidate
	txt(row,Vector2(368,y),16,WHITE)

func result_card(sim: FishingSim) -> void:
	draw_rect(Rect2(0,0,1280,720),Color(.013,.032,.025,.55))
	if sim.result_ok:
		panel(Rect2(230,116,820,508),Color(.026,.075,.064,.98),Color(.95,.78,.42,.85),23)
		center("TANGKAPAN BERHASIL",640,157,18,GOLD,true)
		panel(Rect2(256,183,428,244),Color(.012,.037,.032),Color(.84,.93,.83,.2),12)
		if is_instance_valid(zoom_texture):
			draw_texture_rect(zoom_texture,Rect2(262,190,416,234),false)
		txt(capture_species(sim),Vector2(714,222),26,WHITE,true)
		txt(kg(sim.fish_weight),Vector2(710,280),52,GOLD,true)
		txt("Berat timbang",Vector2(714,305),14,MUTED)
		txt("Pola    "+str(sim.profile.name),Vector2(714,342),15,WHITE,true)
		txt("Spot    "+sim.spot,Vector2(714,367),15,MUTED)
		txt("Fight   %d detik" % roundi(sim.fight_elapsed),Vector2(714,392),15,MUTED)
		txt("Rekor  "+kg(sim.best_weight),Vector2(714,415),15,WHITE,true)
		draw_line(Vector2(256,441),Vector2(1024,441),Color(.8,.9,.8,.14),1)
		center(sim.result_tip,640,466,16,WHITE,true)
		if sim.lele_slot >= 0 and game.has_method("tutorial_result_status"):
			center(game.tutorial_result_status(),640,492,15,GOLD,true)
		else:
			center(("Latihan tercapai" if sim.goal_met else "Target belum tercapai")+": "+sim.goal_label(),640,492,13,Color(.62,.90,.72) if sim.goal_met else MUTED)
		center("Tangkapan sesi %d  /  %d lemparan" % [sim.landed,sim.casts],640,518,13,MUTED)
	else:
		panel(Rect2(250,241,780,383),Color(.025,.074,.064,.98),Color(.86,.92,.80,.32),20)
		center("IKAN LOLOS",640,287,26,GOLD,true)
		center(sim.result,640,351,20,WHITE,true)
		center(sim.result_tip,640,386,16,MUTED)
		if sim.lele_slot >= 0 and game.has_method("tutorial_result_status"):
			center(game.tutorial_result_status(),640,425,15,GOLD,true)
		center("Tangkapan sesi %d  /  %d lemparan" % [sim.landed,sim.casts],640,452,15,MUTED)
	panel(Rect2(450,548,380,58),Color(.91,.72,.34),Color(.98,.88,.58),12)
	center("MANCING LAGI",640,583,19,Color(.09,.14,.10),true)

func book_card(sim: FishingSim) -> void:
	draw_rect(Rect2(0,0,1280,720),Color(.013,.032,.025,.65))
	panel(Rect2(243,103,794,535),Color(.026,.075,.064,.98),Color(.88,.94,.82,.30),21)
	txt("CATATAN SESI",Vector2(268,146),25,WHITE,true)
	txt("Tangkapan %d  ·  Lemparan %d  ·  Rekor %s" % [sim.landed,sim.casts,kg(sim.best_weight)],Vector2(268,174),15,MUTED)
	if sim.log.is_empty():
		center("Belum ada ikan yang didaratkan.",640,343,19,MUTED)
	else:
		for pos in [[272,"BERAT"],[430,"POLA IKAN"],[651,"SPOT"],[812,"DURASI"]]:
			txt(pos[1],Vector2(pos[0],215),12,GOLD,true)
		for i in range(sim.log.size()):
			var entry: Dictionary=sim.log[i]
			var y:=240+i*26
			if i%2==0:
				draw_rect(Rect2(262,y-17,754,26),Color(.8,.94,.84,.047))
			txt(kg(entry.weight),Vector2(272,y),14,WHITE,true)
			txt(str(entry.profile),Vector2(430,y),14,WHITE)
			txt(str(entry.spot),Vector2(651,y),14,MUTED)
			txt("%d detik" % roundi(entry.duration),Vector2(812,y),14,MUTED)
	center("12 tangkapan terbaru · catatan hanya tersimpan selama sesi",640,561,12,MUTED)
	panel(Rect2(476,578,328,43),GOLD,GOLD,11)
	center("KEMBALI",640,606,16,Color(.09,.14,.10),true)

func _draw() -> void:
	if not is_instance_valid(game):
		return
	var sim: FishingSim=game.sim
	draw_set_transform(Vector2.ZERO,0,Vector2(size.x/1280.0,size.y/720.0))
	# Minimal header with actual spot and session record.
	panel(Rect2(20,18,296,45),Color(.035,.08,.075,.76),Color(.88,.94,.82,.16),12)
	draw_string(LOGO,Vector2(32,47),"GALATAMA",HORIZONTAL_ALIGNMENT_LEFT,-1,24,WHITE)
	draw_circle(Vector2(196,39),3.5,GOLD)
	txt("TIRTA DESA",Vector2(207,44),13,MUTED,true)
	var spot_title: String=sim.spot_name(sim.aim) if sim.phase in ["ready","charging"] else sim.spot
	panel(Rect2(500,18,280,45),Color(.035,.08,.075,.78),Color(.88,.94,.82,.15),20)
	center(pond_title(sim,spot_title),640,45,15,WHITE,true)
	if sim.phase=="ready":
		panel(Rect2(800,18,152,45),DARK,Color(.88,.94,.82,.22),13)
		center("CATATAN",876,44,13,WHITE,true)
	panel(Rect2(1008,18,111,45),DARK,Color(.88,.94,.82,.22),13)
	center("BANTUAN "+("ON" if game.help else "OFF"),1063,44,12,MUTED,true)
	panel(Rect2(1125,18,65,45),DARK,Color(.88,.94,.82,.22),13)
	center("SUARA",1158,36,10,MUTED,true)
	center("ON" if game.sound_on else "OFF",1158,51,12,WHITE,true)
	circle_btn(Vector2(1239,40),24)
	draw_rect(Rect2(1232,30,4,20),WHITE)
	draw_rect(Rect2(1242,30,4,20),WHITE)
	if sim.phase in ["ready","charging","fight"]:
		drag_panel(sim)
	if sim.phase in ["ready","charging"] and game.help:
		panel(Rect2(20,76,312,125),DARK,Color(.88,.94,.82,.18),14)
		txt("Bidik titik jatuh umpan",Vector2(34,104),17,WHITE,true)
		txt("Sentuh air atau geser joystick.",Vector2(34,128),14,MUTED)
		txt("Tarik ke belakang, ayun, lepas.",Vector2(34,150),14,MUTED)
		txt("Spot: kiri teduh · dekat tepi",Vector2(34,177),13,GOLD)
		if sim.lele_slot < 0:
			panel(Rect2(980,130,280,71),DARK,Color(.88,.94,.82,.16),12)
			if game.has_method("tutorial_cast_title"):
				txt(game.tutorial_cast_title(),Vector2(994,152),11,GOLD,true)
				var words: PackedStringArray = game.tutorial_cast_message().split(" ")
				var row := ""
				var yy := 174
				for word in words:
					var candidate := row + (" " if not row.is_empty() else "") + word
					if REG.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x > 252 and not row.is_empty():
						txt(row,Vector2(994,yy),12,WHITE)
						yy += 15
						row = word
					else:
						row = candidate
				txt(row,Vector2(994,yy),12,WHITE)
			else:
				txt("LATIHAN PILIHAN",Vector2(994,152),11,MUTED,true)
				txt(sim.goal_label(),Vector2(994,177),13,WHITE,true)
	if sim.lele_slot >= 0 and sim.phase=="ready":
		panel(Rect2(980,130,280,71),DARK,Color(.88,.94,.82,.22),12)
		panel(Rect2(986,138,48,55),Color(.12,.24,.19),Color(.88,.94,.82,.22),9)
		panel(Rect2(1206,138,48,55),Color(.12,.24,.19),Color(.88,.94,.82,.22),9)
		center("−",1010,172,22,WHITE,true)
		center("+",1230,172,22,WHITE,true)
		center("STOPPER",1120,153,11,GOLD,true)
		center("%.2f m" % sim.lele_rig_length,1120,176,20,WHITE,true)
	if game.help and game.has_method("tutorial_cast_title") and sim.phase in ["settle","wait"]:
		panel(Rect2(980,76,280,78),DARK,Color(.88,.94,.82,.16),12)
		txt(game.tutorial_cast_title(),Vector2(994,99),11,GOLD,true)
		var line_text := String(game.tutorial_cast_message())
		var split_at := line_text.rfind(" ",mini(38,line_text.length()-1))
		txt(line_text.substr(0,split_at) if split_at > 0 else line_text,Vector2(994,121),12,WHITE)
		if split_at > 0: txt(line_text.substr(split_at+1),Vector2(994,138),12,WHITE)
	if sim.lele_slot >= 0 and sim.phase!="result" and game.has_method("tutorial_stage"):
		lele_coach()
	var zoom_on: bool=sim.phase not in ["ready","charging","casting","result","landing"]
	if zoom_on:
		var cue: bool=sim.can_strike() and game.help
		panel(Rect2(20,76,312,204),Color(.03,.08,.075,.94),GOLD if cue else Color(.94,.88,.65,.40),12)
		txt("JEJAK IKAN" if sim.phase=="fight" else "KAMBANGAN",Vector2(32,99),13,WHITE,true)
		txt("SENTAK!" if cue else "ZOOM",Vector2(250 if cue else 278,99),11,GOLD,true)
		if is_instance_valid(zoom_texture):
			draw_texture_rect(zoom_texture,Rect2(27,108,298,164),false)
		if sim.phase!="fight" and game.help and absf(sim.current.x)>.012:
			var drift_dir:=Vector2.RIGHT if sim.current.x>0 else Vector2.LEFT
			panel(Rect2(20,288,143,28),DARK,Color(.88,.94,.82,.10),9)
			arrow(Vector2(35,302),drift_dir,10)
			txt("Arus ringan",Vector2(48,307),12,MUTED)
	if sim.phase in ["ready","charging"]:
		var world_point: Vector2=game.camera.unproject_position(sim.aim)
		var pos:=world_point*Vector2(1280.0/size.x,720.0/size.y)
		draw_arc(pos,19,0,TAU,64,GOLD,1.8,true)
		draw_line(pos+Vector2(-26,0),pos+Vector2(-13,0),GOLD,1.5,true)
		draw_line(pos+Vector2(13,0),pos+Vector2(26,0),GOLD,1.5,true)
		draw_line(pos+Vector2(0,-26),pos+Vector2(0,-13),GOLD,1.5,true)
		draw_line(pos+Vector2(0,13),pos+Vector2(0,26),GOLD,1.5,true)
		txt("%.1f m" % absf(sim.aim.z),pos+Vector2(27,-12),13,WHITE,true)
		if game.help and sim.phase=="charging":
			var landing_pos: Vector2=game.camera.unproject_position(sim.predict_landing(sim.power))*Vector2(1280.0/size.x,720.0/size.y)
			draw_arc(landing_pos,12,0,TAU,32,Color(.65,.94,.74),2,true)
			draw_circle(landing_pos,3,Color(.65,.94,.74))
	var left:=Vector2(118,606)
	circle_btn(left,70)
	draw_arc(left,47,0,TAU,64,Color(.91,.97,.88,.12),1,true)
	arrow(left+Vector2(0,-57),Vector2.UP,10)
	arrow(left+Vector2(0,57),Vector2.DOWN,10)
	arrow(left+Vector2(-57,0),Vector2.LEFT,10)
	arrow(left+Vector2(57,0),Vector2.RIGHT,10)
	draw_circle(left+game.stick*42,27,Color(.89,.94,.84,.30))
	draw_arc(left+game.stick*42,27,0,TAU,48,Color(.96,.99,.88,.72),1.7,true)
	center("JORAN" if sim.phase=="fight" else "ARAH",118,699,12,WHITE,true)
	var right:=Vector2(1120,606)
	var action_name:="AYUN"
	var main:="Pilih titik jatuh"
	var detail:="Ketuk air untuk membidik"
	var action_color:=GOLD
	var main_color:=WHITE
	match sim.phase:
		"charging":
			action_name="LEPAS"
			main="Siapkan lemparan"
			detail="Atur tenaga, lalu ayun"
		"casting":
			action_name="AYUN"
			main="Umpan meluncur"
			detail=""
		"settle","wait","approach","taste":
			action_name="SENTAK"
			action_color=MUTED
			main="Amati kambangan"
			detail="Sentakan kecil, belum mantap" if sim.phase=="taste" and game.help else ("Tunggu tarikan yang bertahan" if game.help else "")
		"bite":
			action_name="SENTAK"
			main="Umpan sedang dibawa" if game.help else "Amati kambangan"
			detail="Sentak sekarang" if game.help else ""
			main_color=GOLD if game.help else WHITE
			if sim.lele_slot >= 0 and not sim.can_strike():
				main="Amati kambangan"
				detail="Tunggu tarikan yang jelas" if game.help else ""
				main_color=WHITE
				action_color=MUTED
		"fight":
			action_name="SEROK" if sim.ready_to_net() else "REEL"
			main=sim.load_hint()
			detail="Angkat joran, gulung saat menurunkan" if game.help else ""
			if sim.payout:
				main="Ikan lari · senar keluar"
				detail="Lepas reel, biarkan drag bekerja" if game.help else "Drag melepas senar"
				action_color=Color(1,.57,.31)
				main_color=GOLD
			elif sim.tension<.35:
				main="Senar kendur"
				detail="Gulung untuk ambil kelonggaran" if game.help else ""
			elif game.help:
				if sim.fight_mode=="recover":
					detail="Tarikan reda · angkat lalu gulung"
				elif sim.fight_mode=="toward":
					detail="Ikan mendekat · ambil senar"
				elif sim.fight_mode=="side":
					detail="Ikan ke "+("kanan" if sim.fish_velocity.x>0 else "kiri")+" · arahkan joran"
				elif sim.fight_mode=="dive":
					detail="Ikan menyelam · jaga lenturan joran"
			if sim.line_wear>.70:
				detail="Risiko putus! Lepas reel saat drag berbunyi"
				main_color=Color(1,.66,.44)
			if sim.ready_to_net():
				main="Ikan sudah dekat"
				detail="Hentikan reel, tekan SEROK"
				action_color=Color(.62,.93,.69)
		"landing":
			action_name="SEROK"
			main="Angkat serok"
			detail=""
		"result":
			action_name="ULANG"
	circle_btn(right,76)
	if sim.can_strike() and game.help:
		draw_arc(right,76,0,TAU,64,GOLD,4,true)
	if sim.phase=="fight" and not sim.ready_to_net():
		draw_arc(right,49,-PI*.77,PI*.92,64,action_color,3,true)
		arrow(right+Vector2(-36,34),Vector2(-.7,-.7),14)
		draw_circle(right+Vector2(cos(game.reel_angle),sin(game.reel_angle))*42,14,action_color)
		center("LEPAS" if sim.payout and game.help else "PUTAR",1120,611,16,action_color,true)
	elif sim.phase=="charging":
		draw_arc(right,61,-PI/2,-PI/2+TAU*sim.power,64,GOLD,5,true)
		if game.help:
			var tick_angle: float=-PI/2+TAU*sim.ideal_power()
			var tick_dir:=Vector2(cos(tick_angle),sin(tick_angle))
			draw_line(right+tick_dir*52,right+tick_dir*69,Color(.65,.94,.74),3,true)
		center("%d%%" % int(sim.power*100),1120,613,23,WHITE,true)
	elif action_name=="SEROK":
		draw_arc(right+Vector2(0,-9),27,0,TAU,48,action_color,3,true)
		draw_line(right+Vector2(19,11),right+Vector2(38,34),action_color,5,true)
	else:
		draw_line(right+Vector2(0,30),right+Vector2(0,-24),action_color,4,true)
		var norm:=Vector2.UP
		var perp:=norm.orthogonal()
		draw_colored_polygon(PackedVector2Array([right+Vector2(0,-37),right+Vector2(0,-15)+perp*11,right+Vector2(0,-15)-perp*11]),action_color)
		if action_name=="AYUN":
			arrow(right+Vector2(0,31),Vector2.DOWN,13)
	center(action_name,1120,699,13,action_color,true)
	if sim.phase!="result":
		panel(Rect2(340,570,600,78),Color(.035,.09,.08,.86),Color(.86,.94,.83,.16),17)
		center(main,640,597,22,main_color,true)
		center(detail,640,623,15,MUTED)
	if sim.phase=="fight" and game.help:
		panel(Rect2(414,476,452,78),Color(.035,.09,.08,.88),Color(.87,.94,.80,.20),12)
		txt("TEGANGAN SENAR",Vector2(430,497),11,WHITE,true)
		var value:=clampf(sim.tension/sim.BREAK_LOAD,0,1)
		var col:=Color(.47,.79,.52) if value<.56 else (GOLD if value<.84 else Color(.96,.30,.21))
		draw_rect(Rect2(430,505,420,7),Color(.85,.94,.85,.16))
		draw_rect(Rect2(430,505,420*value,7),col)
		var status: String="DRAG" if sim.payout else ("KENDUR" if sim.tension<.35 else "BERAT" if value>.83 else "AMAN")
		txt(status,Vector2(789,497),11,col,true)
		txt("KONDISI SENAR",Vector2(430,535),10,MUTED,true)
		var wear_col:=Color(.57,.87,.61) if sim.line_wear<.35 else (GOLD if sim.line_wear<.7 else Color(1,.39,.25))
		draw_rect(Rect2(565,526,285,8),Color(.85,.94,.85,.12))
		draw_rect(Rect2(565,526,285*(1-clampf(sim.line_wear,0,1)),8),wear_col)
	if sim.phase in ["ready","charging","wait","taste","approach","bite","fight"]:
		var keyboard_hint := "Laptop · klik air · WASD joran · SPASI aksi · Q/F drag · E serok · R ulang"
		if game.has_method("guided_keys_only") and game.guided_keys_only():
			keyboard_hint = "Laptop · klik air · WASD joran · SPASI aksi · Q/F drag · E serok"
		center(keyboard_hint,640,692,11,Color(.89,.94,.84,.78))
	if sim.phase=="result":
		result_card(sim)
	if game.book_open:
		book_card(sim)
	if game.paused:
		draw_rect(Rect2(0,0,1280,720),Color(.02,.05,.04,.62))
		panel(Rect2(400,190,480,350),DARK,Color(.88,.94,.82,.26),20)
		center("DIJEDA",640,246,28,WHITE,true)
		center("Pilih getar, lalu lanjutkan atau kembali.",640,279,15,MUTED)
		panel(Rect2(514,302,252,44),Color(.10,.17,.14),Color(.88,.94,.82,.24),11)
		center("GETAR  "+("ON" if game.haptics_enabled else "OFF"),640,330,15,WHITE,true)
		panel(Rect2(514,365,252,48),GOLD,GOLD,11)
		center("LANJUT",640,396,16,Color(.08,.13,.09),true)
		panel(Rect2(514,427,252,48),Color(.10,.17,.14),Color(.88,.94,.82,.24),11)
		center("MENU UTAMA",640,458,15,WHITE,true)

