extends CenterContainer


func _ready() -> void:
	# Fond provisoire
	RenderingServer.set_default_clear_color(Color("#17172B"))

	# Occuper tout l'écran
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Conteneur vertical
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 24)
	add_child(colonne)

	# Titre du jeu
	var titre := Label.new()
	titre.text = "Summer 2000"
	titre.add_theme_font_size_override("font_size", 48)
	colonne.add_child(titre)

	# Bouton nouvelle partie
	var jouer := Button.new()
	jouer.text = "Nouvelle partie"
	jouer.custom_minimum_size.y = 52
	colonne.add_child(jouer)

	# Connexion du bouton
	jouer.pressed.connect(_nouvelle_partie)
	jouer.grab_focus()


func _nouvelle_partie() -> void:
	# Empêcher plusieurs transitions simultanées
	if Transition.occupe:
		return

	# Réinitialiser la progression
	GameState.reinitialiser()

	# Lancer l'introduction
	Transition.aller_vers("res://scenes/hopital.tscn")
