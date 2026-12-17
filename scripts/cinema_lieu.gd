extends Lieu
## Le mini-jeu du cinéma se termine sur la carte pour afficher le journal.

func lancer_minijeu() -> void:
	super.lancer_minijeu()
	if GameState.minijeu_en_cours == "cinema":
		GameState.lieu_retour = "res://scenes/carte.tscn"
