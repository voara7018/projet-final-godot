extends Node2D

var _photo_index := 0
var _fin_affichee := false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#E9E0D8"))
	while Transition.occupe:
		await get_tree().process_frame

	# La fin est protégée : les trois souvenirs doivent réellement exister.
	if not GameState.toutes_photos_obtenues():
		push_warning("La scène finale est inaccessible : il manque une ou plusieurs photos.")
		Transition.aller_vers("res://scenes/carte.tscn")
		return

	# Présentation successive des trois photos récupérées dans GameState.
	for i in range(GameState.TOTAL_PHOTOS):
		_photo_index = i
		queue_redraw()
		await get_tree().create_timer(1.35).timeout

	await Dialogue.jouer("fin_2050")
	if not GameState.a_drapeau("jeu_termine"):
		push_error("Le dialogue fin_2050 n'a pas posé le drapeau jeu_termine.")
		return

	_fin_affichee = true
	queue_redraw()
	_creer_bouton_menu()


const TEX_SALON := preload("res://assets/fin/fin_salon.png")
const TEX_PHOTOS := [
	preload("res://assets/fin/photo_0.png"),
	preload("res://assets/fin/photo_1.png"),
	preload("res://assets/fin/photo_2.png"),
]
const TEX_PANNEAU_CREME := preload("res://assets/tri/panneau_creme.png")
const TEX_PANNEAU_SOMBRE := preload("res://assets/tri/panneau_sombre.png")
const TEX_PANNEAU_OR := preload("res://assets/tri/panneau_or.png")


## Cadre pixel 9-slice (bordure de 4 px), comme dans le minijeu de tri.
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
	# Salon de la maison en 2050, avec June et sa mère.
	draw_texture_rect(TEX_SALON, Rect2(0, 0, 1280, 720), false)

	# Le cadre représente la photo réellement obtenue, identifiée par GameState.
	var noms := ["PHOTO 1 • PHOTO DE CLASSE", "PHOTO 2 • AU CINÉMA", "PHOTO 3 • AU KARAOKÉ"]
	draw_texture_rect(TEX_PHOTOS[_photo_index], Rect2(480, 65, 320, 264), false)
	draw_string(ThemeDB.fallback_font, Vector2(500, 315), noms[_photo_index], HORIZONTAL_ALIGNMENT_CENTER, 280, 17, Color("#59434A"))

	if _fin_affichee:
		draw_style_box(_boite(TEX_PANNEAU_CREME), Rect2(280, 35, 720, 55))
		draw_string(ThemeDB.fallback_font, Vector2(320, 72), "SUMMER 2000 • LES SOUVENIRS RESTENT", HORIZONTAL_ALIGNMENT_CENTER, 640, 26, Color("#6D4A58"))


func _dessiner_personne(position_p: Vector2, vetement: Color, cheveux: Color) -> void:
	# Ombre, corps, jambes, bras et visage avec détails.
	_dessiner_ovale(position_p + Vector2(0, 155), Vector2(48, 12), Color(0.12, 0.09, 0.10, 0.20))
	draw_rect(Rect2(position_p + Vector2(-24, 70), Vector2(48, 75)), vetement)
	draw_rect(Rect2(position_p + Vector2(-20, 140), Vector2(17, 45)), Color("#514A5A"))
	draw_rect(Rect2(position_p + Vector2(4, 140), Vector2(17, 45)), Color("#514A5A"))
	draw_line(position_p + Vector2(-23, 85), position_p + Vector2(-43, 125), Color("#E9B99E"), 12.0)
	draw_line(position_p + Vector2(23, 85), position_p + Vector2(43, 125), Color("#E9B99E"), 12.0)
	draw_circle(position_p + Vector2(0, 38), 28, Color("#E9B99E"))
	draw_arc(position_p + Vector2(0, 35), 29, PI, TAU, 28, cheveux, 12.0)
	draw_circle(position_p + Vector2(-9, 40), 2.5, Color("#49313B"))
	draw_circle(position_p + Vector2(9, 40), 2.5, Color("#49313B"))
	draw_arc(position_p + Vector2(0, 50), 7, 0.2, 2.9, 16, Color("#A85D66"), 2.0)


func _dessiner_souvenir(index: int) -> void:
	match index:
		0:
			# Photo de classe : quelques élèves devant un tableau.
			draw_rect(Rect2(515, 105, 250, 130), Color("#F3E6D7"))
			for i in range(5):
				var x := 540.0 + float(i) * 45.0
				draw_circle(Vector2(x, 150), 12, Color("#E9B99E"))
				draw_rect(Rect2(x - 10, 164, 20, 35), Color("#8B6F91"))
		2:
			# Photo de karaoké : personnages et public.
			draw_rect(Rect2(515, 105, 250, 130), Color("#44304F"))
			for i in range(5):
				draw_circle(Vector2(540 + i * 45, 210), 10, Color("#E9B99E"))
				draw_rect(Rect2(530 + i * 45, 220, 20, 15), Color("#D18BAB"))
			_dessiner_ovale(Vector2(640, 150), Vector2(25, 25), Color("#F4D18A"))
		1:
			# Photo du cinéma : couple devant l'écran.
			draw_rect(Rect2(515, 105, 250, 130), Color("#4B536E"))
			draw_rect(Rect2(540, 120, 200, 90), Color("#8EBCC5"))
			draw_circle(Vector2(610, 165), 18, Color("#E9B99E"))
			draw_circle(Vector2(670, 165), 18, Color("#E9B99E"))
			draw_rect(Rect2(590, 185, 40, 28), Color("#E88EAF"))
			draw_rect(Rect2(650, 185, 40, 28), Color("#6E9BB2"))


func _dessiner_ovale(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle: float = TAU * float(i) / 32.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)


func _creer_bouton_menu() -> void:
	var bouton := Button.new()
	bouton.text = "Retour au menu"
	bouton.size = Vector2(240, 54)
	bouton.position = Vector2(520, 625)
	bouton.add_theme_font_size_override("font_size", 22)
	bouton.add_theme_stylebox_override("normal", _boite(TEX_PANNEAU_OR))
	bouton.add_theme_stylebox_override("focus", _boite(TEX_PANNEAU_OR))
	bouton.add_theme_stylebox_override("hover", _boite(TEX_PANNEAU_CREME))
	bouton.add_theme_stylebox_override("pressed", _boite(TEX_PANNEAU_SOMBRE))
	bouton.add_theme_color_override("font_color", Color("#3A2440"))
	bouton.add_theme_color_override("font_hover_color", Color("#3A2440"))
	bouton.add_theme_color_override("font_pressed_color", Color.WHITE)
	add_child(bouton)
	bouton.pressed.connect(_retour_menu)
	bouton.grab_focus()


func _retour_menu() -> void:
	Transition.aller_vers("res://scenes/menu.tscn")
