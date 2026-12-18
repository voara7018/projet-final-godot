extends Lieu

## Hall du cinéma, vu du dessus. Décor construit avec le tileset cinéma
## (assets/cinema/, sprites doublés en ×2) : moquette violette, allée rouge
## centrale, écran au mur du fond, rangées de canapés face à l'écran.

const DOSSIER := "res://assets/cinema/"
const HAUTEUR_MUR := 40.0


func _ready() -> void:
	_construire_decor()
	super._ready()


func lancer_minijeu() -> void:
	super.lancer_minijeu()
	if GameState.minijeu_en_cours == "cinema":
		GameState.lieu_retour = "res://scenes/carte.tscn"


func _construire_decor() -> void:
	var decor := Node2D.new()
	decor.name = "Decor"
	decor.z_index = -10
	add_child(decor)
	move_child(decor, 0)

	# Moquette violette sur toute la salle, allée rouge au centre
	_mosaique(decor, "sol_violet.png", Vector2.ZERO, Vector2(1280, 720))
	_mosaique(decor, "tapis_rouge.png", Vector2(580, HAUTEUR_MUR), Vector2(120, 720 - HAUTEUR_MUR))

	# Mur du fond avec bordure, liseré sous le mur
	_mosaique(decor, "mur_bord.png", Vector2.ZERO, Vector2(1280, HAUTEUR_MUR))

	# Rideaux sur les côtés, écran au centre, lampes et affiches
	_ajouter(decor, "rideau_mur.png", Vector2(6, 50))
	_ajouter(decor, "rideau_mur.png", Vector2(1210, 50))
	_ajouter(decor, "ecran.png", Vector2(542, 44))
	_ajouter(decor, "lampe_mur.png", Vector2(480, 60))
	_ajouter(decor, "lampe_mur.png", Vector2(728, 60))
	_ajouter(decor, "affiche.png", Vector2(330, 50))
	_ajouter(decor, "affiche.png", Vector2(894, 50))

	# Comptoir et popcorn au coin droit
	_ajouter(decor, "comptoir.png", Vector2(1000, 50))
	_ajouter(decor, "machine_pop.png", Vector2(1120, 560))
	_ajouter(decor, "pop_corn.png", Vector2(1030, 470))
	_ajouter(decor, "boite_violette.png", Vector2(20, 580))
	_ajouter(decor, "bobine.png", Vector2(1210, 420))
	_ajouter(decor, "anneau.png", Vector2(1210, 300))

	# Canapés en rangées de part et d'autre de l'allée, fauteuils aux bords
	for rangee in [200, 300, 400, 500]:
		for colonne in [180, 340, 760, 920]:
			_ajouter(decor, "canape.png", Vector2(colonne, rangee))
	for rangee in [300, 400]:
		_ajouter(decor, "fauteuil.png", Vector2(100, rangee))
		_ajouter(decor, "fauteuil.png", Vector2(1100, rangee))


## Pose un sprite pixel art à sa taille native.
func _ajouter(parent: Node2D, fichier: String, position_sprite: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(DOSSIER + fichier)
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = position_sprite
	parent.add_child(sprite)


## Répète une texture pour remplir une zone rectangulaire.
func _mosaique(parent: Node2D, fichier: String, position_zone: Vector2,
		taille_zone: Vector2) -> void:
	var zone := TextureRect.new()
	zone.texture = load(DOSSIER + fichier)
	zone.stretch_mode = TextureRect.STRETCH_TILE
	zone.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	zone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	zone.position = position_zone
	zone.size = taille_zone
	parent.add_child(zone)
