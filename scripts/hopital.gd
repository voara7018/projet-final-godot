extends Node2D

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("DCE8EF"))
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	await Dialogue.jouer("hopital_2050")
	Transition.aller_vers("res://scenes/intro.tscn")


func _draw() -> void:
	# Chambre d'hôpital lumineuse
	draw_rect(Rect2(0, 0, 1280, 720), Color("DCE8EF"))
	draw_rect(Rect2(0, 0, 1280, 470), Color("EEF4F6"))
	draw_rect(Rect2(0, 470, 1280, 250), Color("B9C9D0"))
	# Fenêtre et lumière du matin
	draw_rect(Rect2(70, 70, 300, 245), Color("9BBCCB"))
	draw_rect(Rect2(85, 85, 270, 215), Color("BFE0E8"))
	draw_line(Vector2(220, 85), Vector2(220, 300), Color.WHITE, 8)
	draw_line(Vector2(85, 190), Vector2(355, 190), Color.WHITE, 8)
	# Rideau
	draw_rect(Rect2(45, 55, 35, 285), Color("7F9DAF"))
	draw_rect(Rect2(360, 55, 35, 285), Color("7F9DAF"))
	# Lit et ombre
	_dessiner_ovale(Vector2(690, 585), Vector2(340, 65), Color("8EA3AD"))
	draw_rect(Rect2(440, 360, 520, 185), Color("F8FAFB"))
	draw_rect(Rect2(440, 520, 520, 45), Color("A9BAC3"))
	draw_rect(Rect2(470, 380, 175, 90), Color("FFFFFF"))
	draw_rect(Rect2(645, 410, 285, 110), Color("B7D4E0"))
	# Mère allongée, silhouette provisoire
	_dessiner_ovale(Vector2(565, 405), Vector2(54, 48), Color("E9B99E"))
	draw_arc(Vector2(565, 402), 54, PI, TAU, 32, Color("5C4650"), 15)
	draw_rect(Rect2(620, 430, 210, 72), Color("E8B7C6"))
	draw_rect(Rect2(620, 430, 210, 18), Color("F5D8E0"))
	# Table de chevet
	draw_rect(Rect2(990, 430, 150, 120), Color("B18C78"))
	draw_rect(Rect2(980, 420, 170, 18), Color("D0AA91"))
	draw_rect(Rect2(1015, 450, 95, 50), Color("E8D8C7"))
	# Moniteur cardiaque
	draw_rect(Rect2(1000, 150, 190, 145), Color("344C5A"))
	draw_rect(Rect2(1012, 162, 166, 112), Color("D8F0E7"))
	draw_line(Vector2(1025, 220), Vector2(1050, 220), Color("58B88D"), 4)
	draw_line(Vector2(1050, 220), Vector2(1070, 190), Color("58B88D"), 4)
	draw_line(Vector2(1070, 190), Vector2(1090, 245), Color("58B88D"), 4)
	draw_line(Vector2(1090, 245), Vector2(1110, 215), Color("58B88D"), 4)
	draw_line(Vector2(1110, 215), Vector2(1165, 215), Color("58B88D"), 4)
	# Pied roulant du moniteur
	draw_line(Vector2(1095, 295), Vector2(1095, 390), Color("657B86"), 8)
	draw_line(Vector2(1050, 390), Vector2(1140, 390), Color("657B86"), 8)
	# Petite chaise près du lit
	draw_rect(Rect2(180, 470, 145, 25), Color("6C8793"))
	draw_rect(Rect2(195, 495, 18, 95), Color("6C8793"))
	draw_rect(Rect2(300, 495, 18, 95), Color("6C8793"))
	draw_rect(Rect2(180, 395, 145, 75), Color("8EA9B5"))
	# Panneau discret
	draw_rect(Rect2(450, 70, 390, 90), Color("FFFFFF", 0.8))
	draw_string(ThemeDB.fallback_font, Vector2(485, 125), "HÔPITAL  •  2050", HORIZONTAL_ALIGNMENT_LEFT, 330, 30, Color("45616F"))


func _dessiner_ovale(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(40):
		var angle := TAU * float(i) / 40.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)
