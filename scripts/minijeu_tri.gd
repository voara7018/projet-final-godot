extends Minijeu
## Mini-jeu de tri des vêtements de June.
## Les dessins sont provisoires et peuvent être remplacés par des textures.

const TOTAL := 10
const CENTRE := Vector2(640, 315)
const ZONE_TICKET := Rect2(770, 265, 74, 64)

const VETEMENTS := [
	{"nom":"Baskets chunky", "type":"chaussures", "epoque":"2000", "couleur":Color("#F6A6B8"), "detail":Color("#FFFFFF")},
	{"nom":"Bottes holographiques", "type":"chaussures", "epoque":"2050", "couleur":Color("#6FE5E0"), "detail":Color("#DFFFFF")},
	{"nom":"Robe à bretelles", "type":"robe", "epoque":"2000", "couleur":Color("#F07E9D"), "detail":Color("#FFE0E8")},
	{"nom":"Robe lumineuse", "type":"robe", "epoque":"2050", "couleur":Color("#7659C8"), "detail":Color("#74F5EF")},
	{"nom":"Collier papillon", "type":"collier", "epoque":"2000", "couleur":Color("#E8B84D"), "detail":Color("#FF8EB2")},
	{"nom":"Collier connecté", "type":"collier", "epoque":"2050", "couleur":Color("#67D8D5"), "detail":Color("#FFFFFF")},
	{"nom":"Créoles", "type":"boucles", "epoque":"2000", "couleur":Color("#E7B64B"), "detail":Color("#FFF0B0")},
	{"nom":"Puces lumineuses", "type":"boucles", "epoque":"2050", "couleur":Color("#73E7E1"), "detail":Color("#FFFFFF")},
	{"nom":"Bracelet perlé", "type":"bracelet", "epoque":"2000", "couleur":Color("#F08BA9"), "detail":Color("#FFE7A8")},
	{"nom":"Bracelet digital", "type":"bracelet", "epoque":"2050", "couleur":Color("#5B63B9"), "detail":Color("#75F4E8")}
]

var _liste: Array[Dictionary] = []
var _index := 0
var _score := 0
var _actif := false
var _ticket_index := -1
var _ticket_visible := false
var _ticket_pris := false
var _message := "Choisis le panier correspondant à l'époque du vêtement."
var _couleur_feedback := Color.TRANSPARENT
var _temps_feedback := 0.0
var _secousse := 0.0
var _offset_objet := 0.0
var _fin := false


func _ready() -> void:
	randomize()
	_liste.clear()
	for item in VETEMENTS:
		_liste.append(item.duplicate(true))
	_liste.shuffle()
	_ticket_index = randi_range(0, TOTAL - 1)
	_actif = true
	queue_redraw()


func _process(delta: float) -> void:
	if _temps_feedback > 0.0:
		_temps_feedback = maxf(0.0, _temps_feedback - delta)
		queue_redraw()
	if _secousse > 0.0:
		_secousse = maxf(0.0, _secousse - delta)
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _actif or Dialogue.actif:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_LEFT or event.is_action_pressed("gauche"):
			_trier(0)
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_RIGHT or event.is_action_pressed("droite"):
			_trier(1)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _ticket_visible and not _ticket_pris and ZONE_TICKET.has_point(event.position):
			_recuperer_ticket()
			get_viewport().set_input_as_handled()


func _trier(cote: int) -> void:
	if _index >= TOTAL:
		return
	var vetement: Dictionary = _liste[_index]
	var bonne_reponse: bool = (vetement["epoque"] == "2000" and cote == 0) or (vetement["epoque"] == "2050" and cote == 1)
	if bonne_reponse:
		_score += 1
		_message = "Bien joué ! C'est le bon panier."
		_couleur_feedback = Color("#8BD77B")
		retour_succes()
	else:
		_message = "Oups ! Ce vêtement appartient à l'autre époque."
		_couleur_feedback = Color("#F28B91")
		retour_echec()
	_temps_feedback = 0.65
	_index += 1
	_ticket_visible = false
	if _index >= TOTAL:
		_fin_tri()
	else:
		queue_redraw()


func _recuperer_ticket() -> void:
	if _ticket_pris:
		return
	_ticket_pris = true
	_ticket_visible = false
	GameState.obtenir_ticket_cinema()
	_message = "Ticket de cinéma récupéré ! Un indice bonus t'attendra au cinéma."
	_couleur_feedback = Color("#F5CE68")
	_temps_feedback = 1.4
	queue_redraw()


func _fin_tri() -> void:
	_actif = false
	_fin = true
	_message = "Tenue reconstituée !" if _score == TOTAL else "Essaie encore pour retrouver la tenue exacte."
	queue_redraw()
	await get_tree().create_timer(1.2).timeout
	if _score == TOTAL:
		await Dialogue.jouer("lettre_admirateur")
		terminer(true, _score)
	else:
		terminer(false, _score)


func retour_succes() -> void:
	_secousse = 0.0


func retour_echec() -> void:
	_secousse = 0.22


func _draw() -> void:
	_dessiner_chambre()
	if _fin:
		_dessiner_fin()
	else:
		_dessiner_interface()
		_dessiner_paniers()
		_dessiner_vetement()
		_dessiner_feedback()


func _dessiner_chambre() -> void:
	# Mur, lambris et sol
	draw_rect(Rect2(0, 0, 1280, 720), Color("#F7DCCF"))
	draw_rect(Rect2(0, 0, 1280, 470), Color("#F5D5D4"))
	draw_rect(Rect2(0, 0, 1280, 22), Color("#EBAEB8"))
	for x in range(0, 1280, 64):
		draw_line(Vector2(x, 22), Vector2(x, 470), Color(1, 1, 1, 0.16), 2)
	draw_rect(Rect2(0, 470, 1280, 250), Color("#C98F70"))
	for x in range(0, 1280, 80):
		draw_line(Vector2(x, 470), Vector2(x - 40, 720), Color("#B77A60"), 2)
	# Fenêtre et rideaux
	draw_rect(Rect2(65, 75, 235, 190), Color("#A96F72"))
	draw_rect(Rect2(76, 86, 213, 168), Color("#A9DCE4"))
	draw_rect(Rect2(178, 86, 8, 168), Color("#F8E6D4"))
	draw_rect(Rect2(76, 165, 213, 7), Color("#F8E6D4"))
	draw_colored_polygon(PackedVector2Array([Vector2(55,65),Vector2(105,65),Vector2(95,285),Vector2(55,300)]), Color("#E98CA7"))
	draw_colored_polygon(PackedVector2Array([Vector2(260,65),Vector2(310,65),Vector2(320,300),Vector2(270,285)]), Color("#E98CA7"))
	# Affiches
	_dessiner_cadre(Rect2(390, 58, 150, 115), Color("#F8B4C5"), "SUMMER 2000")
	_dessiner_cadre(Rect2(565, 58, 150, 115), Color("#B5A4DC"), "DREAM BIG")
	_dessiner_cadre(Rect2(740, 58, 150, 115), Color("#F5C96D"), "POP STAR")
	# Lit à gauche
	_dessiner_ellipse(Vector2(190, 530), Vector2(180, 62), Color("#9E6E65"))
	draw_rect(Rect2(48, 380, 285, 145), Color("#F1B5C6"))
	draw_rect(Rect2(48, 380, 285, 30), Color("#F8DCE4"))
	draw_rect(Rect2(65, 405, 115, 70), Color("#FFF0E7"))
	draw_rect(Rect2(190, 405, 120, 70), Color("#D5B5D8"))
	draw_line(Vector2(48, 525), Vector2(48, 565), Color("#79564C"), 12)
	draw_line(Vector2(320, 525), Vector2(320, 565), Color("#79564C"), 12)
	# Tapis central
	_dessiner_ellipse(Vector2(640, 585), Vector2(275, 88), Color("#E9B5A9"))
	_dessiner_ellipse(Vector2(640, 585), Vector2(250, 70), Color("#F4D1C2"))
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		draw_circle(Vector2(640, 585) + Vector2(cos(angle) * 210, sin(angle) * 50), 5, Color("#D98FA0"))
	# Armoire droite
	draw_rect(Rect2(1015, 220, 205, 340), Color("#A66F5E"))
	draw_rect(Rect2(1028, 233, 88, 312), Color("#D7A18A"))
	draw_rect(Rect2(1118, 233, 88, 312), Color("#D7A18A"))
	draw_line(Vector2(1118, 233), Vector2(1118, 545), Color("#8B594D"), 5)
	draw_circle(Vector2(1100, 390), 5, Color("#F8D68A"))
	draw_circle(Vector2(1135, 390), 5, Color("#F8D68A"))
	# Coiffeuse et petits objets
	draw_rect(Rect2(875, 390, 120, 18), Color("#A66F5E"))
	draw_rect(Rect2(890, 408, 12, 100), Color("#8B594D"))
	draw_rect(Rect2(970, 408, 12, 100), Color("#8B594D"))
	draw_rect(Rect2(900, 280, 72, 105), Color("#E5B5A7"))
	draw_rect(Rect2(908, 288, 56, 88), Color("#A9DCE4"))
	draw_circle(Vector2(935, 330), 17, Color("#F4C6B5"))
	draw_circle(Vector2(925, 325), 3, Color("#654B55"))
	draw_circle(Vector2(945, 325), 3, Color("#654B55"))
	# Plante et pouf
	draw_rect(Rect2(350, 420, 45, 55), Color("#C9826C"))
	for i in range(5):
		draw_line(Vector2(372, 425), Vector2(345 + i * 13, 355 + abs(2-i)*8), Color("#568C69"), 8)
	_dessiner_ellipse(Vector2(780, 470), Vector2(60, 32), Color("#D77E98"))
	draw_line(Vector2(750, 480), Vector2(745, 520), Color("#8D5E59"), 7)
	draw_line(Vector2(810, 480), Vector2(815, 520), Color("#8D5E59"), 7)


func _dessiner_ellipse(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)


func _dessiner_cadre(rect: Rect2, couleur: Color, titre: String) -> void:
	draw_rect(rect.grow(5), Color("#A66F5E"))
	draw_rect(rect, couleur)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 28), titre, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 10, 16, Color("#674B59"))


func _dessiner_interface() -> void:
	draw_rect(Rect2(0, 0, 1280, 54), Color(0.28, 0.19, 0.34, 0.92))
	draw_string(ThemeDB.fallback_font, Vector2(28, 36), "LA CHAMBRE DE MAMAN  •  ÉTÉ 2000", HORIZONTAL_ALIGNMENT_LEFT, 720, 25, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(900, 35), "SCORE  %d / 10" % _score, HORIZONTAL_ALIGNMENT_LEFT, 330, 24, Color("#FFE7A8"))
	# Progression
	draw_rect(Rect2(28, 67, 1224, 12), Color(1, 1, 1, 0.65))
	draw_rect(Rect2(28, 67, 1224.0 * float(_index) / TOTAL, 12), Color("#78BFA4"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 108), "VÊTEMENT %d / %d" % [min(_index + 1, TOTAL), TOTAL], HORIZONTAL_ALIGNMENT_LEFT, 300, 19, Color("#65495B"))
	draw_string(ThemeDB.fallback_font, Vector2(980, 108), "Restants : %d" % (TOTAL - _index), HORIZONTAL_ALIGNMENT_LEFT, 260, 19, Color("#65495B"))
	draw_string(ThemeDB.fallback_font, Vector2(430, 150), "Dans quelle époque porterait-on cette pièce ?", HORIZONTAL_ALIGNMENT_CENTER, 420, 22, Color("#65495B"))
	draw_string(ThemeDB.fallback_font, Vector2(28, 690), "←  ANNÉES 2000", HORIZONTAL_ALIGNMENT_LEFT, 300, 24, Color("#65495B"))
	draw_string(ThemeDB.fallback_font, Vector2(950, 690), "ANNÉES 2050  →", HORIZONTAL_ALIGNMENT_LEFT, 300, 24, Color("#65495B"))
	draw_string(ThemeDB.fallback_font, Vector2(430, 690), "Flèche gauche / droite pour trier", HORIZONTAL_ALIGNMENT_CENTER, 420, 18, Color("#65495B"))


func _dessiner_paniers() -> void:
	_dessiner_panier(Rect2(60, 300, 270, 245), Color("#E78CA6"), "ANNÉES 2000", "MODE RÉTRO")
	_dessiner_panier(Rect2(950, 300, 270, 245), Color("#7A8DD1"), "ANNÉES 2050", "MODE FUTUR")
	draw_string(ThemeDB.fallback_font, Vector2(170, 590), "←", HORIZONTAL_ALIGNMENT_CENTER, 60, 48, Color("#FFFFFF"))
	draw_string(ThemeDB.fallback_font, Vector2(1050, 590), "→", HORIZONTAL_ALIGNMENT_CENTER, 60, 48, Color("#FFFFFF"))


func _dessiner_panier(rect: Rect2, couleur: Color, titre: String, sous_titre: String) -> void:
	draw_rect(rect.grow(8), Color(0, 0, 0, 0.12))
	draw_rect(rect, couleur)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 48), couleur.darkened(0.18))
	for i in range(6):
		var x := rect.position.x + 18 + i * 43
		draw_line(Vector2(x, rect.position.y + 58), Vector2(x + 18, rect.end.y - 18), couleur.lightened(0.22), 3)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(15, 31), titre, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 30, 22, Color.WHITE)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(15, 82), sous_titre, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 30, 16, Color("#FFF4EE"))


func _dessiner_vetement() -> void:
	if _index >= TOTAL:
		return
	var item: Dictionary = _liste[_index]
	var decalage := Vector2(0, sin(Time.get_ticks_msec() / 250.0) * 5.0)
	if _secousse > 0:
		decalage.x = sin(_secousse * 90.0) * 9.0
	draw_rect(Rect2(430 + decalage.x, 190 + decalage.y, 420, 390), Color(1, 1, 1, 0.87))
	draw_rect(Rect2(430 + decalage.x, 190 + decalage.y, 420, 390).grow(-8), Color("#FFF7F0"))
	_dessiner_icone_vetement(item, CENTRE + decalage)
	draw_string(ThemeDB.fallback_font, Vector2(440, 485), item["nom"], HORIZONTAL_ALIGNMENT_CENTER, 400, 25, Color("#5C4654"))
	draw_string(ThemeDB.fallback_font, Vector2(440, 520), "Observe la forme et le style", HORIZONTAL_ALIGNMENT_CENTER, 400, 17, Color("#9A7884"))
	if _ticket_index == _index and not _ticket_pris:
		_ticket_visible = true
		draw_rect(ZONE_TICKET, Color("#F5D16C"))
		draw_rect(ZONE_TICKET.grow(-5), Color("#FFF0B2"))
		draw_string(ThemeDB.fallback_font, Vector2(778, 305), "TICKET", HORIZONTAL_ALIGNMENT_CENTER, 58, 14, Color("#76513B"))
		draw_string(ThemeDB.fallback_font, Vector2(782, 329), "★", HORIZONTAL_ALIGNMENT_CENTER, 50, 24, Color("#C37A46"))


func _dessiner_icone_vetement(item: Dictionary, centre: Vector2) -> void:
	var couleur: Color = item["couleur"]
	var detail: Color = item["detail"]
	match item["type"]:
		"chaussures":
			_dessiner_ellipse(centre + Vector2(-48, 42), Vector2(55, 20), Color(0, 0, 0, 0.12))
			_dessiner_ellipse(centre + Vector2(42, 42), Vector2(55, 20), Color(0, 0, 0, 0.12))
			draw_colored_polygon(PackedVector2Array([centre+Vector2(-100,15),centre+Vector2(-45,-8),centre+Vector2(-5,22),centre+Vector2(-12,55),centre+Vector2(-105,55)]), couleur)
			draw_colored_polygon(PackedVector2Array([centre+Vector2(5,22),centre+Vector2(45,-8),centre+Vector2(100,15),centre+Vector2(105,55),centre+Vector2(10,55)]), couleur)
			draw_line(centre+Vector2(-75,20), centre+Vector2(-35,30), detail, 6)
			draw_line(centre+Vector2(35,30), centre+Vector2(75,20), detail, 6)
			draw_line(centre+Vector2(-100,56), centre+Vector2(-10,56), Color.WHITE, 5)
			draw_line(centre+Vector2(10,56), centre+Vector2(100,56), Color.WHITE, 5)
		"robe":
			draw_circle(centre + Vector2(0,-72), 24, couleur)
			draw_colored_polygon(PackedVector2Array([centre+Vector2(-20,-52),centre+Vector2(20,-52),centre+Vector2(42,75),centre+Vector2(-42,75)]), couleur)
			draw_line(centre+Vector2(-20,-48), centre+Vector2(-38,0), detail, 8)
			draw_line(centre+Vector2(20,-48), centre+Vector2(38,0), detail, 8)
			draw_line(centre+Vector2(-30,20), centre+Vector2(30,20), detail, 5)
			for i in range(5):
				draw_circle(centre+Vector2(-24+i*12,55), 4, detail)
		"collier":
			draw_arc(centre+Vector2(0,-15), 90, 0.15, PI-0.15, 48, couleur, 12)
			draw_circle(centre+Vector2(0,74), 18, detail)
			draw_colored_polygon(PackedVector2Array([centre+Vector2(0,55),centre+Vector2(-16,72),centre+Vector2(0,91),centre+Vector2(16,72)]), couleur)
		"boucles":
			draw_circle(centre+Vector2(-65,0), 33, couleur, false, 10)
			draw_circle(centre+Vector2(65,0), 33, couleur, false, 10)
			draw_circle(centre+Vector2(-65,38), 8, detail)
			draw_circle(centre+Vector2(65,38), 8, detail)
			draw_line(centre+Vector2(-65,-35), centre+Vector2(-65,-15), detail, 5)
			draw_line(centre+Vector2(65,-35), centre+Vector2(65,-15), detail, 5)
		"bracelet":
			draw_arc(centre, 80, 0, TAU, 48, couleur, 18)
			for i in range(12):
				var a := TAU * float(i) / 12.0
				draw_circle(centre+Vector2(cos(a)*80,sin(a)*80), 7, detail)
	if item["epoque"] == "2050":
		draw_arc(centre, 118, 0.2, TAU - 0.2, 48, Color("#6FEDE8"), 4)
		draw_circle(centre + Vector2(0, -118), 7, Color.WHITE)
		draw_circle(centre + Vector2(118, 0), 5, Color("#6FEDE8"))
	else:
		for point in [Vector2(-118, -85), Vector2(112, -75), Vector2(105, 90)]:
			draw_circle(centre + point, 5, Color("#F4C96C"))
			draw_line(centre + point + Vector2(-9, 0), centre + point + Vector2(9, 0), Color("#F4C96C"), 2)
			draw_line(centre + point + Vector2(0, -9), centre + point + Vector2(0, 9), Color("#F4C96C"), 2)


func _dessiner_feedback() -> void:
	if _temps_feedback <= 0:
		return
	var couleur := _couleur_feedback
	couleur.a = minf(0.9, _temps_feedback * 1.5)
	draw_rect(Rect2(390, 605, 500, 45), couleur)
	draw_string(ThemeDB.fallback_font, Vector2(410, 635), _message, HORIZONTAL_ALIGNMENT_CENTER, 460, 20, Color("#493A48"))


func _dessiner_fin() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#F5D5D4"))
	draw_rect(Rect2(90, 55, 1100, 610), Color("#FFF4EA"))
	draw_string(ThemeDB.fallback_font, Vector2(150, 115), "LA TENUE DE MAMAN EN 2000", HORIZONTAL_ALIGNMENT_CENTER, 980, 34, Color("#754B63"))
	# June, silhouette en pied
	_dessiner_ellipse(Vector2(640, 580), Vector2(105, 24), Color(0, 0, 0, 0.12))
	draw_circle(Vector2(640, 245), 55, Color("#E9B18F"))
	_dessiner_ellipse(Vector2(640, 207), Vector2(58, 43), Color("#49313D"))
	draw_rect(Rect2(586, 260, 108, 150), Color("#E77E9C"))
	draw_colored_polygon(PackedVector2Array([Vector2(586,390),Vector2(694,390),Vector2(730,520),Vector2(550,520)]), Color("#E77E9C"))
	draw_line(Vector2(590, 285), Vector2(540, 385), Color("#E9B18F"), 24)
	draw_line(Vector2(690, 285), Vector2(740, 385), Color("#E9B18F"), 24)
	draw_line(Vector2(600, 515), Vector2(590, 575), Color("#E9B18F"), 23)
	draw_line(Vector2(680, 515), Vector2(690, 575), Color("#E9B18F"), 23)
	draw_rect(Rect2(560, 570, 65, 20), Color("#F6A6B8"))
	draw_rect(Rect2(665, 570, 65, 20), Color("#F6A6B8"))
	draw_arc(Vector2(640, 295), 35, 0.1, PI-0.1, 32, Color("#E8B84D"), 5)
	draw_circle(Vector2(615, 253), 7, Color("#E8B84D"))
	draw_circle(Vector2(665, 253), 7, Color("#E8B84D"))
	draw_string(ThemeDB.fallback_font, Vector2(160, 610), "Score : %d / 10" % _score, HORIZONTAL_ALIGNMENT_CENTER, 300, 27, Color("#754B63"))
	if _score == TOTAL:
		draw_string(ThemeDB.fallback_font, Vector2(830, 300), "BRAVO !", HORIZONTAL_ALIGNMENT_CENTER, 250, 35, Color("#65A879"))
		draw_string(ThemeDB.fallback_font, Vector2(810, 350), "Tu as retrouvé la tenue de maman.", HORIZONTAL_ALIGNMENT_CENTER, 300, 21, Color("#754B63"))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(820, 300), "Presque !", HORIZONTAL_ALIGNMENT_CENTER, 250, 35, Color("#C56B77"))
		draw_string(ThemeDB.fallback_font, Vector2(810, 350), "Il faut retrouver les 10 bons choix.", HORIZONTAL_ALIGNMENT_CENTER, 300, 21, Color("#754B63"))
