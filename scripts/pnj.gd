class_name Pnj
extends Interactif

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var couleur := Color("E4572E")


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 22, couleur)
	draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color("222E76"), 3.0)
	draw_circle(Vector2(-7, -5), 3, Color("222E76"))
	draw_circle(Vector2(7, -5), 3, Color("222E76"))
	_dessiner_texte(nom_affiche, Vector2(0, -34))
	_dessiner_invite()
