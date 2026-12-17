extends Lieu

func lancer_minijeu() -> void:
	super.lancer_minijeu()
	if GameState.minijeu_en_cours == "cinema":
		GameState.lieu_retour = "res://scenes/carte.tscn"
