extends Node2D


func _ready() -> void:
	# Fond provisoire
	RenderingServer.set_default_clear_color(Color("#17172B"))

	# Attendre la fin de la transition
	while Transition.occupe:
		await get_tree().process_frame

	# Dialogue final
	await Dialogue.jouer("fin_2050")

	# Vérifier que la narration est terminée
	if not GameState.a_drapeau("jeu_termine"):
		push_error("Vérifie fin_2050 et pose_drapeau dans dialogues.json.")
		return

	# Affichage du texte de fin
	var titre := Label.new()
	titre.text = "Summer 2000 — Fin"
	titre.add_theme_font_size_override("font_size", 48)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	add_child(titre)
	titre.size = get_viewport_rect().size
	
	# Bouton retour au menu
	var retour := Button.new()
	retour.text = "Retour au menu"
	retour.size = Vector2(240, 52)
	retour.position = get_viewport_rect().size / 2 + Vector2(-120, 65)

	add_child(retour)

	retour.pressed.connect(_retour_menu)
	retour.grab_focus()
	
func _retour_menu() -> void:
	Transition.aller_vers("res://scenes/menu.tscn")
