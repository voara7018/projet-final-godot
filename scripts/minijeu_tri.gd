extends Minijeu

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


const TEX_PANNEAU_CREME := preload("res://assets/tri/panneau_creme.png")
const TEX_PANNEAU_SOMBRE := preload("res://assets/tri/panneau_sombre.png")
const TEX_PANNEAU_OR := preload("res://assets/tri/panneau_or.png")
const TEX_PANIER_2000 := preload("res://assets/tri/panier_2000.png")
const TEX_PANIER_2050 := preload("res://assets/tri/panier_2050.png")
const TEX_JUNE_FIN := preload("res://assets/tri/june_fin.png")
const ICONES := {
	"chaussures_2000": preload("res://assets/tri/icone_chaussures_2000.png"),
	"chaussures_2050": preload("res://assets/tri/icone_chaussures_2050.png"),
	"robe_2000": preload("res://assets/tri/icone_robe_2000.png"),
	"robe_2050": preload("res://assets/tri/icone_robe_2050.png"),
	"collier_2000": preload("res://assets/tri/icone_collier_2000.png"),
	"collier_2050": preload("res://assets/tri/icone_collier_2050.png"),
	"boucles_2000": preload("res://assets/tri/icone_boucles_2000.png"),
	"boucles_2050": preload("res://assets/tri/icone_boucles_2050.png"),
	"bracelet_2000": preload("res://assets/tri/icone_bracelet_2000.png"),
	"bracelet_2050": preload("res://assets/tri/icone_bracelet_2050.png"),
}
## Pour une police pixel : déposer un .ttf à ce chemin, le jeu l'utilise automatiquement.
const CHEMIN_POLICE := "res://assets/ui/police_pixel.ttf"
var _police_cache: Font = null


func _police() -> Font:
	if _police_cache == null:
		if ResourceLoader.exists(CHEMIN_POLICE):
			_police_cache = load(CHEMIN_POLICE)
		else:
			_police_cache = ThemeDB.fallback_font
	return _police_cache


func _texte(position_texte: Vector2, texte: String, alignement: int, largeur: float, taille: int, couleur: Color) -> void:
	draw_string(_police(), position_texte, texte, alignement, largeur, taille, couleur)


## Cadre pixel 9-slice (bordure de 4 px) pour les panneaux de l'interface.
func _boite(texture: Texture2D) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = 4.0
	style.texture_margin_right = 4.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	return style


func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dessiner_chambre()
	if _fin:
		_dessiner_fin()
	else:
		_dessiner_interface()
		_dessiner_paniers()
		_dessiner_vetement()
		_dessiner_feedback()


const TEX_MUR := preload("res://assets/chambre/mur_uni.png")
const TEX_SOL := preload("res://assets/chambre/sol_carreaux.png")
const TEX_FENETRE := preload("res://assets/chambre/mur_fenetre.png")
const TEX_LIT := preload("res://assets/chambre/lit.png")
const TEX_PLANTE := preload("res://assets/chambre/plante.png")
const TEX_ARMOIRE := preload("res://assets/chambre/armoire.png")
const TEX_TAPIS := preload("res://assets/chambre/tapis.png")


func _dessiner_chambre() -> void:
	# Mur et sol du tileset de la chambre
	DecorTileset.mosaique(self, TEX_MUR, Rect2(0, 0, 1280, 470))
	DecorTileset.mosaique(self, TEX_SOL, Rect2(0, 470, 1280, 250))
	draw_rect(Rect2(0, 470, 1280, 6), Color(0.25, 0.18, 0.32))
	# Fenêtre, tapis, lit, plante et armoire
	DecorTileset.sprite(self, TEX_FENETRE, Vector2(60, 60), Vector2(250, 245))
	DecorTileset.sprite(self, TEX_TAPIS, Vector2(490, 480), Vector2(300, 220))
	DecorTileset.sprite(self, TEX_LIT, Vector2(40, 330))
	DecorTileset.sprite(self, TEX_PLANTE, Vector2(340, 395))
	DecorTileset.sprite(self, TEX_ARMOIRE, Vector2(1015, 220), Vector2(205, 345))
	# Personnage de la scène
	draw_rect(Rect2(900, 280, 72, 105), Color("#E5B5A7"))
	draw_rect(Rect2(908, 288, 56, 88), Color("#A9DCE4"))
	draw_circle(Vector2(935, 330), 17, Color("#F4C6B5"))
	draw_circle(Vector2(925, 325), 3, Color("#654B55"))
	draw_circle(Vector2(945, 325), 3, Color("#654B55"))


func _dessiner_ellipse(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)


func _dessiner_cadre(rect: Rect2, couleur: Color, titre: String) -> void:
	draw_rect(rect.grow(5), Color("#A66F5E"))
	draw_rect(rect, couleur)
	_texte(rect.position + Vector2(12, 28), titre, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 10, 16, Color("#674B59"))


func _dessiner_interface() -> void:
	draw_style_box(_boite(TEX_PANNEAU_SOMBRE), Rect2(0, 0, 1280, 54))
	_texte(Vector2(28, 36), "LA CHAMBRE DE MAMAN  •  ÉTÉ 2000", HORIZONTAL_ALIGNMENT_LEFT, 720, 25, Color.WHITE)
	_texte(Vector2(900, 35), "SCORE  %d / 10" % _score, HORIZONTAL_ALIGNMENT_LEFT, 330, 24, Color("#FFE7A8"))
	draw_style_box(_boite(TEX_PANNEAU_CREME), Rect2(28, 67, 1224, 12))
	for i in range(int(1212.0 * float(_index) / TOTAL / 12.0)):
		draw_rect(Rect2(34 + i * 12, 70, 8, 6), Color("#78BFA4"))
	_texte(Vector2(28, 108), "VÊTEMENT %d / %d" % [min(_index + 1, TOTAL), TOTAL], HORIZONTAL_ALIGNMENT_LEFT, 300, 19, Color("#65495B"))
	_texte(Vector2(980, 108), "Restants : %d" % (TOTAL - _index), HORIZONTAL_ALIGNMENT_LEFT, 260, 19, Color("#65495B"))
	_texte(Vector2(430, 150), "Dans quelle époque porterait-on cette pièce ?", HORIZONTAL_ALIGNMENT_CENTER, 420, 22, Color("#65495B"))
	_texte(Vector2(28, 690), "←  ANNÉES 2000", HORIZONTAL_ALIGNMENT_LEFT, 300, 24, Color("#65495B"))
	_texte(Vector2(950, 690), "ANNÉES 2050  →", HORIZONTAL_ALIGNMENT_LEFT, 300, 24, Color("#65495B"))
	_texte(Vector2(430, 690), "Flèche gauche / droite pour trier", HORIZONTAL_ALIGNMENT_CENTER, 420, 18, Color("#65495B"))


func _dessiner_paniers() -> void:
	_dessiner_panier(Rect2(60, 300, 270, 245), Color("#E78CA6"), "ANNÉES 2000", "MODE RÉTRO")
	_dessiner_panier(Rect2(950, 300, 270, 245), Color("#7A8DD1"), "ANNÉES 2050", "MODE FUTUR")
	_texte(Vector2(170, 590), "←", HORIZONTAL_ALIGNMENT_CENTER, 60, 48, Color("#FFFFFF"))
	_texte(Vector2(1050, 590), "→", HORIZONTAL_ALIGNMENT_CENTER, 60, 48, Color("#FFFFFF"))


func _dessiner_panier(rect: Rect2, _couleur: Color, titre: String, sous_titre: String) -> void:
	var tex: Texture2D = TEX_PANIER_2000 if titre.contains("2000") else TEX_PANIER_2050
	draw_texture_rect(tex, rect, false)
	_texte(rect.position + Vector2(15, 31), titre, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 30, 22, Color.WHITE)
	_texte(rect.position + Vector2(15, 82), sous_titre, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 30, 16, Color("#FFF4EE"))


func _dessiner_vetement() -> void:
	if _index >= TOTAL:
		return
	var item: Dictionary = _liste[_index]
	var decalage := Vector2(0, sin(Time.get_ticks_msec() / 250.0) * 5.0)
	if _secousse > 0:
		decalage.x = sin(_secousse * 90.0) * 9.0
	draw_style_box(_boite(TEX_PANNEAU_CREME), Rect2(430 + decalage.x, 190 + decalage.y, 420, 390))
	_dessiner_icone_vetement(item, CENTRE + decalage)
	_texte(Vector2(440, 485), item["nom"], HORIZONTAL_ALIGNMENT_CENTER, 400, 25, Color("#5C4654"))
	_texte(Vector2(440, 520), "Observe la forme et le style", HORIZONTAL_ALIGNMENT_CENTER, 400, 17, Color("#9A7884"))
	if _ticket_index == _index and not _ticket_pris:
		_ticket_visible = true
		draw_style_box(_boite(TEX_PANNEAU_OR), ZONE_TICKET)
		_texte(Vector2(778, 305), "TICKET", HORIZONTAL_ALIGNMENT_CENTER, 58, 14, Color("#76513B"))
		_texte(Vector2(782, 329), "★", HORIZONTAL_ALIGNMENT_CENTER, 50, 24, Color("#C37A46"))


func _dessiner_icone_vetement(item: Dictionary, centre: Vector2) -> void:
	var cle := "%s_%s" % [item["type"], item["epoque"]]
	var tex: Texture2D = ICONES.get(cle)
	if tex == null:
		return
	draw_texture_rect(tex, Rect2(centre - Vector2(80, 80), Vector2(160, 160)), false)


func _dessiner_feedback() -> void:
	if _temps_feedback <= 0:
		return
	var couleur := _couleur_feedback
	couleur.a = minf(0.9, _temps_feedback * 1.5)
	var style := _boite(TEX_PANNEAU_CREME)
	style.modulate_color = couleur
	draw_style_box(style, Rect2(390, 605, 500, 45))
	_texte(Vector2(410, 635), _message, HORIZONTAL_ALIGNMENT_CENTER, 460, 20, Color("#493A48"))


func _dessiner_fin() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#F5D5D4"))
	draw_style_box(_boite(TEX_PANNEAU_CREME), Rect2(90, 55, 1100, 610))
	_texte(Vector2(150, 115), "LA TENUE DE MAMAN EN 2000", HORIZONTAL_ALIGNMENT_CENTER, 980, 34, Color("#754B63"))
	draw_texture_rect(TEX_JUNE_FIN, Rect2(544, 196, 192, 384), false)
	_texte(Vector2(160, 610), "Score : %d / 10" % _score, HORIZONTAL_ALIGNMENT_CENTER, 300, 27, Color("#754B63"))
	if _score == TOTAL:
		_texte(Vector2(830, 300), "BRAVO !", HORIZONTAL_ALIGNMENT_CENTER, 250, 35, Color("#65A879"))
		_texte(Vector2(810, 350), "Tu as retrouvé la tenue de maman.", HORIZONTAL_ALIGNMENT_CENTER, 300, 21, Color("#754B63"))
	else:
		_texte(Vector2(820, 300), "Presque !", HORIZONTAL_ALIGNMENT_CENTER, 250, 35, Color("#C56B77"))
		_texte(Vector2(810, 350), "Il faut retrouver les 10 bons choix.", HORIZONTAL_ALIGNMENT_CENTER, 300, 21, Color("#754B63"))
