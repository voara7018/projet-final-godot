class_name Sortie
extends Area2D

@export_file("*.tscn") var destination := ""
@export var point_arrivee := "Depart"
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var message_bloque := "Ce passage est fermé pour le moment."
@export var taille := Vector2(160, 160)
## Bâtiment pixel affiché à la place du rectangle (carte). Vide = rectangle classique.
@export_file("*.png") var sprite_chemin := ""

const PANNEAU := preload("res://assets/tri/panneau_or.png")

var _sprite: Texture2D = null


func _ready() -> void:
	var forme: CollisionShape2D = $Forme
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	body_entered.connect(_on_body_entered)
	if sprite_chemin != "":
		_sprite = load(sprite_chemin)
	queue_redraw()


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		Dialogue.dire("", message_bloque)
		return
	if destination == "":
		Dialogue.dire("", "Ce lieu reste à construire.")
		return
	GameState.point_arrivee = point_arrivee
	Transition.aller_vers(destination)


func _draw() -> void:
	if _sprite != null:
		_dessiner_batiment()
		return
	var rect := Rect2(-taille / 2.0, taille)
	draw_rect(rect, Color(0.13, 0.18, 0.46, 0.18))
	draw_rect(rect, Color("222E76"), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(-taille.x / 2.0, 8), libelle,
			HORIZONTAL_ALIGNMENT_CENTER, taille.x, 24, Color("222E76"))


## Bâtiment pixel avec sa pancarte, posée juste sous la façade.
func _dessiner_batiment() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var rect := Rect2(-taille / 2.0, taille)
	draw_texture_rect(_sprite, rect, false)
	var pancarte := Rect2(-taille.x / 2.0 + 20, taille.y / 2.0 + 6, taille.x - 40, 34)
	var style := StyleBoxTexture.new()
	style.texture = PANNEAU
	style.texture_margin_left = 4.0
	style.texture_margin_right = 4.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	draw_style_box(style, pancarte)
	draw_string(ThemeDB.fallback_font, Vector2(pancarte.position.x, pancarte.position.y + 24), libelle,
			HORIZONTAL_ALIGNMENT_CENTER, pancarte.size.x, 22, Color("#3A2440"))
