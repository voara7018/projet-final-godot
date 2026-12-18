extends Minijeu

const VIES_DEPART := 5
const Y_VALIDATION := 520.0
const FENETRE_PARFAITE := 0.22
const FENETRE_ERREUR := 0.52

const CHANSONS: Array[Dictionary] = [
	{
		"titre": "Sous les étoiles",
		"artiste": "Luna Belle",
		"difficulte": "FACILE",
		"intervalle": 0.95,
		"vitesse": 245.0,
		"sequence": ["gauche", "haut", "droite", "bas", "gauche", "droite", "haut", "bas", "gauche", "haut", "droite", "bas", "gauche", "droite"],
		"couleur": Color("#ECA8C2")
	},
	{
		"titre": "Un été sans fin",
		"artiste": "The Blue Days",
		"difficulte": "MOYENNE",
		"intervalle": 0.72,
		"vitesse": 285.0,
		"sequence": ["gauche", "droite", "haut", "bas", "haut", "gauche", "bas", "droite", "gauche", "haut", "droite", "bas", "gauche", "bas", "droite", "haut", "gauche", "droite", "bas", "haut"],
		"couleur": Color("#83C6D0")
	},
	{
		"titre": "Battements du cœur",
		"artiste": "Mika Sun",
		"difficulte": "DIFFICILE",
		"intervalle": 0.55,
		"vitesse": 325.0,
		"sequence": ["haut", "gauche", "bas", "droite", "gauche", "haut", "droite", "bas", "haut", "droite", "gauche", "bas", "droite", "haut", "gauche", "bas", "haut", "gauche", "droite", "bas", "gauche", "haut", "bas", "droite", "haut", "gauche"],
		"couleur": Color("#E9B66F")
	}
]

var _mode := "choix"
var _selection := 0
var _chanson: Dictionary = {}
var _notes: Array[Dictionary] = []
var _temps := 0.0
var _vies := VIES_DEPART
var _score := 0
var _message := "Choisis une chanson avec les flèches, puis appuie sur E."
var _feedback := ""
var _feedback_temps := 0.0
var _flash_temps := 0.0
var _photo_lancee := false
var _son: AudioStreamPlayer


func _ready() -> void:
	_creer_lecteur_son()
	queue_redraw()


func _process(delta: float) -> void:
	if _mode == "jeu":
		_temps += delta
		_gerer_notes_manquees()
		_verifier_fin_chanson()
	if _feedback_temps > 0.0:
		_feedback_temps = maxf(0.0, _feedback_temps - delta)
	if _flash_temps > 0.0:
		_flash_temps = maxf(0.0, _flash_temps - delta)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or not event is InputEventKey or not event.pressed or event.echo:
		return
	var touche := event as InputEventKey
	if _mode == "choix":
		if touche.physical_keycode == KEY_LEFT:
			_selection = posmod(_selection - 1, CHANSONS.size())
			_jouer_son("res://assets/sons/navigation.ogg")
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif touche.physical_keycode == KEY_RIGHT:
			_selection = posmod(_selection + 1, CHANSONS.size())
			_jouer_son("res://assets/sons/navigation.ogg")
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif touche.physical_keycode == KEY_E or touche.physical_keycode == KEY_ENTER:
			_demarrer_chanson()
			get_viewport().set_input_as_handled()
	elif _mode == "jeu":
		var direction := _direction_touche(touche.physical_keycode)
		if direction != "":
			_valider_touche(direction)
			get_viewport().set_input_as_handled()
	elif _mode == "echec":
		if touche.physical_keycode == KEY_E or touche.physical_keycode == KEY_ENTER:
			_demarrer_chanson()
			get_viewport().set_input_as_handled()
	elif _mode == "reussite":
		return


func _direction_touche(code: Key) -> String:
	match code:
		KEY_LEFT:
			return "gauche"
		KEY_RIGHT:
			return "droite"
		KEY_UP:
			return "haut"
		KEY_DOWN:
			return "bas"
	return ""


func _demarrer_chanson() -> void:
	_chanson = CHANSONS[_selection]
	_notes.clear()
	_temps = 0.0
	_vies = VIES_DEPART
	_score = 0
	_feedback = ""
	var sequence: Array = _chanson["sequence"]
	var intervalle: float = float(_chanson["intervalle"])
	for i in range(sequence.size()):
		_notes.append({
			"direction": str(sequence[i]),
			"temps": 2.0 + float(i) * intervalle,
			"traitee": false
		})
	_mode = "jeu"
	_message = "Appuie sur la bonne flèche quand elle atteint la ligne !"
	_jouer_son("res://assets/sons/karaoke_rythme.ogg")
	queue_redraw()


func _valider_touche(direction: String) -> void:
	var meilleur_index := -1
	var meilleure_distance := 999.0
	for i in range(_notes.size()):
		if bool(_notes[i]["traitee"]):
			continue
		var distance: float = absf(_temps - float(_notes[i]["temps"]))
		if distance < meilleure_distance:
			meilleure_distance = distance
			meilleur_index = i
	if meilleur_index == -1 or meilleure_distance > FENETRE_ERREUR:
		return

	var note: Dictionary = _notes[meilleur_index]
	note["traitee"] = true
	_notes[meilleur_index] = note
	if str(note["direction"]) == direction and meilleure_distance <= FENETRE_PARFAITE:
		_score += 1
		_feedback = "PERFECT !"
		_feedback_temps = 0.45
		_flash_temps = 0.12
		_jouer_son("res://assets/sons/validation.ogg")
	else:
		_perdre_vie("MISS !")


func _gerer_notes_manquees() -> void:
	for i in range(_notes.size()):
		if bool(_notes[i]["traitee"]):
			continue
		if _temps > float(_notes[i]["temps"]) + 0.30:
			var note: Dictionary = _notes[i]
			note["traitee"] = true
			_notes[i] = note
			_perdre_vie("MISS !")
			if _mode != "jeu":
				return


func _perdre_vie(texte: String) -> void:
	_vies = maxi(0, _vies - 1)
	_feedback = texte
	_feedback_temps = 0.65
	_jouer_son("res://assets/sons/erreur.ogg")
	if _vies <= 0:
		_mode = "echec"
		_message = "Pas grave ! Recommence la chanson pour retenter ta chance."


func _verifier_fin_chanson() -> void:
	if _mode != "jeu":
		return
	for note in _notes:
		if not bool(note["traitee"]):
			return
	var derniere_note: float = float(_notes[_notes.size() - 1]["temps"])
	if _temps >= derniere_note + 1.0:
		if _vies > 0:
			_lancer_reussite()
		else:
			_mode = "echec"


func _lancer_reussite() -> void:
	if _mode != "jeu":
		return
	_mode = "reussite"
	_message = "Bravo ! Il te reste " + str(_vies) + " vie(s)."
	_jouer_son("res://assets/sons/validation.ogg")
	queue_redraw()
	await get_tree().create_timer(1.0).timeout
	await Dialogue.jouer("karaoke_photo")
	_mode = "photo"
	_flash_temps = 0.7
	queue_redraw()
	await get_tree().create_timer(3.0).timeout
	terminer(true, _score)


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
	_dessiner_salle()
	match _mode:
		"choix":
			_dessiner_choix_chanson()
		"jeu":
			_dessiner_jeu()
		"echec":
			_dessiner_echec()
		"reussite":
			_dessiner_reussite()
		"photo":
			_dessiner_photo()
	if _flash_temps > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, minf(0.9, _flash_temps * 1.4)))


const TEX_PHOTO_KARAOKE := preload("res://assets/karaoke/photo/photo_karaoke.png")
const TEX_PUBLIC := preload("res://assets/karaoke/photo/public.png")
const TEX_BRIQUE := preload("res://assets/karaoke/brique.png")
const TEX_MUR_BORD := preload("res://assets/karaoke/mur_bord.png")
const TEX_SOL_PASTEL := preload("res://assets/karaoke/sol_pastel.png")
const TEX_SCENE := preload("res://assets/karaoke/scene.png")
const TEX_PILL_LED := preload("res://assets/karaoke/pill_led.png")
const TEX_SPOT := preload("res://assets/karaoke/spot.png")
const TEX_ENCEINTE := preload("res://assets/karaoke/enceinte.png")
const TEX_HAUT_PARLEUR := preload("res://assets/karaoke/haut_parleur_rond.png")


func _dessiner_salle() -> void:
	# Mur de briques, bordure et sol pastel du tileset karaoké
	DecorTileset.mosaique(self, TEX_BRIQUE, Rect2(0, 0, 1280, 430))
	DecorTileset.mosaique(self, TEX_MUR_BORD, Rect2(0, 430, 1280, 40))
	DecorTileset.mosaique(self, TEX_SOL_PASTEL, Rect2(0, 470, 1280, 250))
	# Scène, enseigne lumineuse et spots
	DecorTileset.sprite(self, TEX_SCENE, Vector2(544, 300))
	DecorTileset.sprite(self, TEX_PILL_LED, Vector2(385, 105), Vector2(510, 88))
	draw_string(ThemeDB.fallback_font, Vector2(455, 160), "SUMMER KARAOKE", HORIZONTAL_ALIGNMENT_CENTER, 370, 32, Color("#53334F"))
	for point in [Vector2(235, 65), Vector2(640, 55), Vector2(1045, 65)]:
		DecorTileset.sprite(self, TEX_SPOT, point - Vector2(26, 26))
	# Enceintes et haut-parleurs
	DecorTileset.sprite(self, TEX_ENCEINTE, Vector2(55, 250), Vector2(100, 185))
	DecorTileset.sprite(self, TEX_ENCEINTE, Vector2(1125, 250), Vector2(100, 185))
	DecorTileset.sprite(self, TEX_HAUT_PARLEUR, Vector2(81, 296))
	DecorTileset.sprite(self, TEX_HAUT_PARLEUR, Vector2(1151, 296))
	# Public stylisé
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect(TEX_PUBLIC, Rect2(0, 580, 1280, 140), false)
	# Micro sur pied
	draw_line(Vector2(640, 365), Vector2(640, 420), Color("#D8DCE7"), 5.0)
	draw_line(Vector2(640, 420), Vector2(615, 430), Color("#D8DCE7"), 4.0)
	draw_circle(Vector2(640, 355), 10, Color("#D8DCE7"))


func _dessiner_choix_chanson() -> void:
	draw_rect(Rect2(180, 205, 920, 350), Color("#171629", 0.94))
	draw_string(ThemeDB.fallback_font, Vector2(250, 245), "CHOISIS TA CHANSON", HORIZONTAL_ALIGNMENT_CENTER, 780, 30, Color("#FFE7B2"))
	for i in range(CHANSONS.size()):
		var rect := Rect2(225.0 + float(i) * 280.0, 285, 250, 190)
		var chanson: Dictionary = CHANSONS[i]
		draw_rect(rect, chanson["couleur"])
		if i == _selection:
			draw_rect(rect.grow(7), Color("#FFF0B5"), false, 6.0)
		draw_circle(rect.position + Vector2(125, 50), 27, Color("#FFF0D2"))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 105), str(chanson["titre"]), HORIZONTAL_ALIGNMENT_CENTER, 226, 20, Color("#29243B"))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 135), str(chanson["artiste"]), HORIZONTAL_ALIGNMENT_CENTER, 226, 16, Color("#29243B"))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(12, 168), str(chanson["difficulte"]), HORIZONTAL_ALIGNMENT_CENTER, 226, 17, Color("#6D3857"))
	draw_string(ThemeDB.fallback_font, Vector2(250, 525), "← / → Changer de chanson     E : confirmer", HORIZONTAL_ALIGNMENT_CENTER, 780, 22, Color.WHITE)


func _dessiner_jeu() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	draw_string(ThemeDB.fallback_font, Vector2(90, 48), str(_chanson["titre"]) + " • " + str(_chanson["difficulte"]), HORIZONTAL_ALIGNMENT_LEFT, 700, 27, Color("#FFF0C5"))
	_dessiner_coeurs()
	draw_rect(Rect2(420, 500, 440, 38), Color("#F4D18A", 0.24))
	draw_line(Vector2(420, Y_VALIDATION), Vector2(860, Y_VALIDATION), Color("#FFE6A6"), 5.0)
	var vitesse: float = float(_chanson["vitesse"])
	for note in _notes:
		if bool(note["traitee"]):
			continue
		var y: float = Y_VALIDATION - (float(note["temps"]) - _temps) * vitesse
		if y < 90.0 or y > 610.0:
			continue
		var x := _x_piste(str(note["direction"]))
		_dessiner_fleche(Vector2(x, y), str(note["direction"]), Color("#F6C6DE"), 27.0)
	for i in range(4):
		var direction: String = ["gauche", "bas", "haut", "droite"][i]
		var x := 500.0 + float(i) * 92.0
		_dessiner_fleche(Vector2(x, Y_VALIDATION), direction, Color("#FFF0B5"), 24.0)
	if _feedback_temps > 0.0:
		var tex: Texture2D = TEX_PERFECT if _feedback == "PERFECT !" else TEX_MISS
		var largeur := HAUTEUR_FEEDBACK * float(tex.get_width()) / float(tex.get_height())
		var alpha := minf(1.0, _feedback_temps * 3.0)
		draw_texture_rect(tex, Rect2(640.0 - largeur * 0.5, 455.0 - HAUTEUR_FEEDBACK * 0.5, largeur, HAUTEUR_FEEDBACK), false, Color(1, 1, 1, alpha))
	draw_string(ThemeDB.fallback_font, Vector2(350, 680), "Utilise les flèches directionnelles au bon moment !", HORIZONTAL_ALIGNMENT_CENTER, 580, 20, Color.WHITE)


func _dessiner_coeurs() -> void:
	for i in range(VIES_DEPART):
		var couleur := Color("#E85C78") if i < _vies else Color("#65505E")
		var x := 1010.0 + float(i) * 43.0
		draw_circle(Vector2(x - 7, 45), 9, couleur)
		draw_circle(Vector2(x + 7, 45), 9, couleur)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 16, 48), Vector2(x + 16, 48), Vector2(x, 68)]), couleur)


func _dessiner_echec() -> void:
	draw_rect(Rect2(250, 190, 780, 350), Color("#211C35", 0.96))
	draw_string(ThemeDB.fallback_font, Vector2(350, 280), "CONTINUE, TU PEUX Y ARRIVER !", HORIZONTAL_ALIGNMENT_CENTER, 580, 32, Color("#F4A9B8"))
	draw_string(ThemeDB.fallback_font, Vector2(350, 350), "Tu as perdu tes 5 vies.", HORIZONTAL_ALIGNMENT_CENTER, 580, 24, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(350, 425), "Appuie sur E pour recommencer cette chanson.", HORIZONTAL_ALIGNMENT_CENTER, 580, 22, Color("#FFE7B2"))


func _dessiner_reussite() -> void:
	draw_rect(Rect2(300, 220, 680, 250), Color("#211C35", 0.94))
	draw_string(ThemeDB.fallback_font, Vector2(380, 320), "BRAVO, JUNE !", HORIZONTAL_ALIGNMENT_CENTER, 520, 46, Color("#F6D48B"))
	draw_string(ThemeDB.fallback_font, Vector2(380, 390), "Vies restantes : " + str(_vies), HORIZONTAL_ALIGNMENT_CENTER, 520, 28, Color.WHITE)


func _dessiner_photo() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	draw_texture_rect(TEX_PHOTO_KARAOKE, Rect2(260, 105, 760, 500), false)
	draw_string(ThemeDB.fallback_font, Vector2(330, 585), "ÉTÉ 2000 • NOTRE PREMIÈRE CHANSON", HORIZONTAL_ALIGNMENT_CENTER, 620, 22, Color("#563C55"))


func _dessiner_personnage(position_p: Vector2, garcon: bool, public: bool) -> void:
	var taille := 0.55 if public else 1.0
	var peau := Color("#E9B99E")
	var cheveux := Color("#49313B") if not garcon else Color("#3B302B")
	var vetement := Color("#E88EAF") if not garcon else Color("#6E9BB2")
	_dessiner_ovale(position_p + Vector2(0, 45 * taille), Vector2(22 * taille, 7 * taille), Color(0.05, 0.04, 0.10, 0.28))
	draw_rect(Rect2(position_p + Vector2(-13, 12) * taille, Vector2(26, 36) * taille), vetement)
	draw_rect(Rect2(position_p + Vector2(-10, 45) * taille, Vector2(8, 24) * taille), Color("#45445B"))
	draw_rect(Rect2(position_p + Vector2(3, 45) * taille, Vector2(8, 24) * taille), Color("#45445B"))
	draw_line(position_p + Vector2(-13, 18) * taille, position_p + Vector2(-24, 38) * taille, peau, 5 * taille)
	draw_line(position_p + Vector2(13, 18) * taille, position_p + Vector2(24, 38) * taille, peau, 5 * taille)
	draw_circle(position_p, 15 * taille, peau)
	draw_arc(position_p + Vector2(0, -2) * taille, 15 * taille, PI, TAU, 20, cheveux, 7 * taille)
	draw_circle(position_p + Vector2(-5, 1) * taille, 1.5 * taille, Color("#352B31"))
	draw_circle(position_p + Vector2(5, 1) * taille, 1.5 * taille, Color("#352B31"))


func _x_piste(direction: String) -> float:
	match direction:
		"gauche": return 500.0
		"bas": return 592.0
		"haut": return 684.0
		"droite": return 776.0
	return 640.0


const TEX_FLECHES := {
	"haut": preload("res://assets/karaoke/ui/fleche_haut.png"),
	"droite": preload("res://assets/karaoke/ui/fleche_droite.png"),
	"bas": preload("res://assets/karaoke/ui/fleche_bas.png"),
	"gauche": preload("res://assets/karaoke/ui/fleche_gauche.png"),
}
const TEX_PERFECT := preload("res://assets/karaoke/ui/perfect.png")
const TEX_MISS := preload("res://assets/karaoke/ui/miss.png")
const FACTEUR_TAILLE_FLECHE := 2.4
const HAUTEUR_FEEDBACK := 80.0


func _dessiner_fleche(position_p: Vector2, direction: String, _couleur: Color, taille: float) -> void:
	var tex: Texture2D = TEX_FLECHES.get(direction)
	if tex == null:
		return
	var cote := taille * FACTEUR_TAILLE_FLECHE
	draw_texture_rect(tex, Rect2(position_p - Vector2(cote, cote) * 0.5, Vector2(cote, cote)), false)


func _dessiner_ovale(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle: float = TAU * float(i) / 32.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)
