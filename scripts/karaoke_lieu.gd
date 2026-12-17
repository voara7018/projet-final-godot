extends Lieu
## Après le karaoké, revenir à la carte pour laisser parler le journal.

func lancer_minijeu() -> void:
	super.lancer_minijeu()
	if GameState.minijeu_en_cours == "karaoke":
		GameState.lieu_retour = "res://scenes/carte.tscn"
