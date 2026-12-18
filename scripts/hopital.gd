extends Node2D

## Chambre d'hôpital 2050 : fond pixel art cyberpunk (assets/hopital/) dessiné
## à la résolution 320×180 et agrandi ×4. Par-dessus : pluie derrière la fenêtre,
## ECG qui défile sur le moniteur et enseigne néon qui clignote.
## Les coordonnées de dessin sont celles de la scène (1280×720).

const FOND := "res://assets/hopital/hopital_fond.png"
const ECRAN_MONITEUR := Rect2(1012, 162, 166, 112)
const VITRE := Rect2(85, 85, 270, 215)
const NB_GOUTTES := 60
const PERIODE_BATTEMENT := 83.0
const LARGEUR_ECG := 166.0

var _fond: Texture2D
var _temps := 0.0
var _gouttes := PackedVector2Array()


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("0B1024"))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fond = load(FOND)

	var rng := RandomNumberGenerator.new()
	rng.seed = 2050
	for i in NB_GOUTTES:
		_gouttes.append(Vector2(rng.randf() * VITRE.size.x, rng.randf() * VITRE.size.y))

	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	await Dialogue.jouer("hopital_2050")
	Transition.aller_vers("res://scenes/intro.tscn")


func _process(delta: float) -> void:
	_temps += delta
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(_fond, Rect2(0, 0, 1280, 720), false)
	_dessiner_pluie()
	_dessiner_ecg()
	_dessiner_enseigne()


func _dessiner_pluie() -> void:
	var couleur := Color(0.6, 0.9, 1.0, 0.45)
	for goutte in _gouttes:
		var y := fmod(goutte.y + _temps * 240.0, VITRE.size.y)
		var x := VITRE.position.x + goutte.x
		var haut := Vector2(x, VITRE.position.y + y)
		draw_line(haut, haut + Vector2(-3, 10), couleur, 2.0)


func _dessiner_ecg() -> void:
	var ligne_de_base := ECRAN_MONITEUR.position.y + ECRAN_MONITEUR.size.y * 0.5
	var decalage := fmod(_temps * 150.0, LARGEUR_ECG)
	var points := PackedVector2Array()
	var x := ECRAN_MONITEUR.position.x
	while x <= ECRAN_MONITEUR.end.x:
		var t := fmod(x - ECRAN_MONITEUR.position.x + decalage, LARGEUR_ECG)
		var u := fmod(t, PERIODE_BATTEMENT) / PERIODE_BATTEMENT
		var v := 0.0
		# pic R puis petite onde T
		v -= 28.0 * maxf(0.0, 1.0 - absf(u - 0.33) * 20.0)
		v += 6.0 * maxf(0.0, 1.0 - absf(u - 0.6) * 10.0)
		points.append(Vector2(x, ligne_de_base + v))
		x += 3.0
	draw_polyline(points, Color(0.4, 1.0, 0.7), 2.0)


func _dessiner_enseigne() -> void:
	var lueur := 0.75 + 0.25 * sin(_temps * 6.0)
	draw_string(ThemeDB.fallback_font, Vector2(485, 125), "HÔPITAL  •  2050",
			HORIZONTAL_ALIGNMENT_LEFT, 330, 30, Color(1.0, 0.18, 0.58, lueur))
