extends Minijeu
## Mini-jeu du cinéma : retrouver le film correspondant à la lettre.
## Les affiches et les personnages disposent de dessins de remplacement.

const FILMS: Array[Dictionary] = [
	{
		"titre": "L'Écume de nos cœurs",
		"genre": "Romance dramatique",
		"resume": "Deux amoureux séparés par la mer.",
		"indice": "Une histoire d'amour, des larmes et une scène en mer.",
		"couleur": Color("#287C91"),
		"accent": Color("#F4C7B8"),
		"correct": true
	},
	{
		"titre": "Un été à Paris",
		"genre": "Comédie",
		"resume": "Une bande d'amis et leurs vacances folles.",
		"indice": "Une comédie pleine de quiproquos dans la ville.",
		"couleur": Color("#E8A34D"),
		"accent": Color("#FFF0B5"),
		"correct": false
	},
	{
		"titre": "La Dernière Étoile",
		"genre": "Science-fiction",
		"resume": "Une mission spatiale aux confins de l'univers.",
		"indice": "Un équipage cherche une nouvelle planète.",
		"couleur": Color("#373A78"),
		"accent": Color("#9BE4E8"),
		"correct": false
	},
	{
		"titre": "L'Ombre du Phare",
		"genre": "Thriller",
		"resume": "Un mystère trouble un village côtier.",
		"indice": "Une enquête inquiétante dans un vieux village.",
		"couleur": Color("#59634F"),
		"accent": Color("#E4D6A8"),
		"correct": false
	}
]

const POSITIONS := [Vector2(145, 205), Vector2(395, 205), Vector2(645, 205), Vector2(895, 205)]
const TAILLE_AFFICHE := Vector2(220, 360)

var _selection: int = 0
var _mode: String = "choix"
var _message: String = "Quel film correspond aux indices de la lettre ?"
var _feedback: Color = Color.TRANSPARENT
var _temps_feedback: float = 0.0
var _temps_secousse: float = 0.0
var _flash: float = 0.0
var _temps_apparition: float = 0.0
var _son: AudioStreamPlayer
var _ticket_indice: bool = false
var _revelation_lancee: bool = false


func _ready() -> void:
	_ticket_indice = GameState.a_ticket_cinema()
	_creer_lecteur_son()
	queue_redraw()


func _process(delta: float) -> void:
	if _temps_feedback > 0.0:
		_temps_feedback = maxf(0.0, _temps_feedback - delta)
	if _temps_secousse > 0.0:
		_temps_secousse = maxf(0.0, _temps_secousse - delta)
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
	if _temps_apparition > 0.0:
		_temps_apparition = maxf(0.0, _temps_apparition - delta)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _mode != "choix" or Dialogue.actif:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return

	if event.physical_keycode == KEY_LEFT or event.is_action_pressed("gauche"):
		_selection = posmod(_selection - 1, FILMS.size())
		_jouer_son("res://assets/sons/navigation.ogg")
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_RIGHT or event.is_action_pressed("droite"):
		_selection = posmod(_selection + 1, FILMS.size())
		_jouer_son("res://assets/sons/navigation.ogg")
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_E or event.is_action_pressed("interagir"):
		_confirmer_choix()
		get_viewport().set_input_as_handled()


func _confirmer_choix() -> void:
	var film: Dictionary = FILMS[_selection]
	if bool(film["correct"]):
		_mode = "revelation"
		_message = "C'est le bon film !"
		_feedback = Color("#75D69A")
		_temps_feedback = 0.8
		_jouer_son("res://assets/sons/validation.ogg")
		queue_redraw()
		if not _revelation_lancee:
			_revelation_lancee = true
			_reveler_admirateur()
	else:
		_message = "Ce film ne correspond pas aux deux indices. Essaie encore !"
		_feedback = Color("#E66B75")
		_temps_feedback = 0.8
		_temps_secousse = 0.28
		_jouer_son("res://assets/sons/erreur.ogg")
		queue_redraw()


func _reveler_admirateur() -> void:
	await get_tree().create_timer(0.8).timeout
	await Dialogue.jouer("cinema_revelation")
	_mode = "photo"
	_flash = 0.65
	_message = "Un nouveau souvenir vient d'être retrouvé !"
	_jouer_son("res://assets/sons/appareil_photo.ogg")
	queue_redraw()
	await get_tree().create_timer(2.8).timeout
	await Dialogue.jouer("cinema_karaoke")
	terminer(true, 1)


func _creer_lecteur_son() -> void:
	_son = AudioStreamPlayer.new()
	add_child(_son)


func _jouer_son(chemin: String) -> void:
	if ResourceLoader.exists(chemin):
		var flux = load(chemin)
		if flux is AudioStream:
			_son.stream = flux
			_son.play()


func _draw() -> void:
	_dessiner_fond_cinema()
	if _mode == "choix":
		_dessiner_selection_films()
	else:
		_dessiner_revelation()
	if _temps_feedback > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(_feedback.r, _feedback.g, _feedback.b, 0.10))
	if _flash > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, minf(0.95, _flash * 1.8)))


func _dessiner_fond_cinema() -> void:
	# Mur, sol et moulures du cinéma des années 2000.
	draw_rect(Rect2(0, 0, 1280, 720), Color("#342B3B"))
	draw_rect(Rect2(0, 0, 1280, 610), Color("#59404C"))
	draw_rect(Rect2(0, 610, 1280, 110), Color("#342D39"))
	for x in range(0, 1280, 80):
		draw_line(Vector2(x, 610), Vector2(x - 35, 720), Color("#514451"), 2.0)
	draw_rect(Rect2(0, 110, 1280, 12), Color("#D7A66B"))
	draw_rect(Rect2(0, 600, 1280, 10), Color("#D7A66B"))
	# Enseigne lumineuse.
	draw_rect(Rect2(360, 35, 560, 95), Color("#261F2C"))
	draw_rect(Rect2(370, 45, 540, 75), Color("#8E4059"))
	draw_string(ThemeDB.fallback_font, Vector2(420, 96), "CINÉMA • ÉTÉ 2000", HORIZONTAL_ALIGNMENT_CENTER, 440, 36, Color("#FFF0C9"))
	# Guirlande d'ampoules.
	for x in range(390, 910, 32):
		draw_circle(Vector2(x, 43), 4, Color("#F7D98E"))
	# Comptoir latéral et bobines décoratives.
	draw_rect(Rect2(25, 170, 82, 360), Color("#7B4B4B"))
	draw_rect(Rect2(35, 185, 62, 330), Color("#C18B67"))
	draw_circle(Vector2(66, 265), 25, Color("#E7C58A"))
	draw_circle(Vector2(66, 265), 12, Color("#7B4B4B"))
	draw_circle(Vector2(66, 390), 25, Color("#E7C58A"))
	draw_circle(Vector2(66, 390), 12, Color("#7B4B4B"))
	# Appliques murales.
	for x in [175, 1100]:
		draw_rect(Rect2(x, 145, 30, 70), Color("#D49B65"))
		draw_circle(Vector2(x + 15, 180), 20, Color(1.0, 0.78, 0.48, 0.25))
	# Bandeau inférieur.
	draw_rect(Rect2(105, 650, 1070, 48), Color(0.12, 0.09, 0.16, 0.9))
	draw_string(ThemeDB.fallback_font, Vector2(130, 680), "← / →  CHANGER D'AFFICHE                         E  CONFIRMER", HORIZONTAL_ALIGNMENT_CENTER, 1020, 22, Color("#FFF2DB"))


func _dessiner_selection_films() -> void:
	for i in range(FILMS.size()):
		var rect: Rect2 = Rect2(POSITIONS[i], TAILLE_AFFICHE)
		var film: Dictionary = FILMS[i]
		var selectionnee: bool = i == _selection
		if selectionnee:
			rect = rect.grow(8)
			draw_rect(rect.grow(8), Color("#F8D58A"))
		draw_rect(rect.grow(4), Color("#211B29"))
		draw_rect(rect, film["couleur"])
		_dessiner_illustration_film(rect, i, film["accent"])
		draw_rect(Rect2(rect.position.x + 8, rect.position.y + 265, rect.size.x - 16, 82), Color(0.10, 0.08, 0.14, 0.88))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 291), str(film["titre"]), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24, 19, Color.WHITE)
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 320), str(film["genre"]), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24, 15, Color("#F6D9B4"))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 343), str(film["resume"]), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 24, 12, Color("#F3E9E1"))
		if selectionnee:
			draw_rect(rect.grow(2), Color("#FFF0B5"), false, 4.0)
			draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, rect.position.y - 16), "SÉLECTION", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 17, Color("#FFE9A6"))
	# Message et indice du ticket.
	draw_string(ThemeDB.fallback_font, Vector2(150, 175), _message, HORIZONTAL_ALIGNMENT_CENTER, 980, 21, Color("#FFF4E4"))
	if _ticket_indice:
		draw_rect(Rect2(1030, 145, 190, 38), Color("#F4D68D"))
		draw_string(ThemeDB.fallback_font, Vector2(1040, 171), "Indice du ticket : L", HORIZONTAL_ALIGNMENT_CENTER, 170, 18, Color("#49364B"))


func _dessiner_illustration_film(rect: Rect2, index: int, accent: Color) -> void:
	var centre: Vector2 = rect.position + Vector2(rect.size.x / 2.0, 125)
	match index:
		0:
			# Couple devant la mer et vagues.
			draw_circle(centre + Vector2(0, -25), 72, Color("#F2BFA9"))
			for n in range(3):
				draw_arc(centre + Vector2(0, 35 + n * 13), 65 + n * 10, 0.0, PI, 24, Color("#E7F0E9"), 5.0)
			_dessiner_silhouette_simple(centre + Vector2(-30, 5), Color("#493C55"), accent)
			_dessiner_silhouette_simple(centre + Vector2(32, 5), Color("#8B4E61"), Color("#F7D4B4"))
		1:
			# Paris, soleil et ballon.
			draw_circle(centre + Vector2(0, -30), 65, Color("#F8D88A"))
			draw_colored_polygon(PackedVector2Array([centre + Vector2(-75, 75), centre + Vector2(-45, -5), centre + Vector2(-15, 75)]), Color("#8D5D56"))
			draw_colored_polygon(PackedVector2Array([centre + Vector2(-10, 75), centre + Vector2(25, -65), centre + Vector2(62, 75)]), Color("#A96B5B"))
			draw_circle(centre + Vector2(62, -45), 18, Color("#F2A3A3"))
		2:
			# Planète et étoiles.
			draw_circle(centre, 76, Color("#8D85C7"))
			draw_arc(centre, 98, 0.2, 5.6, 48, accent, 9.0)
			for point in [Vector2(-75, -55), Vector2(68, -70), Vector2(75, 50), Vector2(-55, 60)]:
				draw_circle(centre + point, 5, Color.WHITE)
		3:
			# Phare et lune.
			draw_circle(centre + Vector2(55, -58), 28, Color("#F4E4B0"))
			draw_rect(Rect2(centre + Vector2(-25, -50), Vector2(50, 150)), Color("#E9E0C8"))
			draw_colored_polygon(PackedVector2Array([centre + Vector2(-40, -50), centre + Vector2(0, -105), centre + Vector2(40, -50)]), Color("#A85B58"))
			draw_line(centre + Vector2(-70, 15), centre + Vector2(70, 15), accent, 6.0)


func _dessiner_silhouette_simple(position_personnage: Vector2, cheveux: Color, vetement: Color) -> void:
	_dessiner_ovale(position_personnage + Vector2(0, 65), Vector2(23, 8), Color(0.12, 0.10, 0.16, 0.25))
	draw_rect(Rect2(position_personnage + Vector2(-17, 22), Vector2(34, 48)), vetement)
	draw_circle(position_personnage + Vector2(0, 5), 18, Color("#EFC1A5"))
	draw_arc(position_personnage + Vector2(0, 3), 19, PI, TAU, 24, cheveux, 9.0)


func _dessiner_revelation() -> void:
	# Rideau de cinéma et scène romantique.
	draw_rect(Rect2(95, 145, 1090, 460), Color("#211B2A"))
	draw_rect(Rect2(120, 170, 1040, 410), Color("#F1D7B2"))
	_dessiner_ovale(Vector2(640, 560), Vector2(340, 42), Color(0.15, 0.11, 0.16, 0.22))
	_dessiner_personnage(Vector2(535, 290), false)
	_dessiner_personnage(Vector2(745, 290), true)
	if _mode == "photo":
		draw_rect(Rect2(390, 125, 500, 420), Color("#FFF8E9"))
		draw_rect(Rect2(410, 145, 460, 330), Color("#E6C7B1"))
		_dessiner_personnage(Vector2(565, 220), false)
		_dessiner_personnage(Vector2(715, 220), true)
		draw_string(ThemeDB.fallback_font, Vector2(420, 510), "ÉTÉ 2000 • UN SOUVENIR À DEUX", HORIZONTAL_ALIGNMENT_CENTER, 440, 20, Color("#5B4050"))
		draw_string(ThemeDB.fallback_font, Vector2(160, 630), _message, HORIZONTAL_ALIGNMENT_CENTER, 960, 25, Color("#FFF0D6"))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(170, 635), "L'admirateur secret est enfin devant June...", HORIZONTAL_ALIGNMENT_CENTER, 940, 26, Color("#FFF0D6"))


func _dessiner_personnage(centre: Vector2, garcon: bool) -> void:
	var cheveux: Color = Color("#49313B") if not garcon else Color("#4A3028")
	var haut: Color = Color("#E98CA6") if not garcon else Color("#6D8DA8")
	var pantalon: Color = Color("#5A536D") if not garcon else Color("#3F4D63")
	_dessiner_ovale(centre + Vector2(0, 150), Vector2(48, 13), Color(0.12, 0.10, 0.16, 0.22))
	draw_rect(Rect2(centre + Vector2(-25, 75), Vector2(50, 72)), haut)
	draw_rect(Rect2(centre + Vector2(-22, 143), Vector2(18, 47)), pantalon)
	draw_rect(Rect2(centre + Vector2(4, 143), Vector2(18, 47)), pantalon)
	draw_line(centre + Vector2(-25, 88), centre + Vector2(-48, 132), Color("#EFC1A5"), 11.0)
	draw_line(centre + Vector2(25, 88), centre + Vector2(48, 132), Color("#EFC1A5"), 11.0)
	draw_circle(centre + Vector2(0, 45), 29, Color("#EFC1A5"))
	draw_arc(centre + Vector2(0, 40), 30, PI, TAU, 28, cheveux, 12.0)
	draw_circle(centre + Vector2(-9, 47), 2.5, Color("#49313B"))
	draw_circle(centre + Vector2(9, 47), 2.5, Color("#49313B"))
	draw_arc(centre + Vector2(0, 58), 8, 0.2, 2.9, 16, Color("#A85D66"), 2.0)
	draw_rect(Rect2(centre + Vector2(-25, 188), Vector2(23, 9)), Color("#F4E7DC"))
	draw_rect(Rect2(centre + Vector2(3, 188), Vector2(23, 9)), Color("#F4E7DC"))


func _dessiner_ovale(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(40):
		var angle: float = TAU * float(i) / 40.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)
