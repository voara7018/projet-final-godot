extends Lieu

## Salle de karaoké, vue du dessus. Décor construit avec le tileset karaoké
## (assets/karaoke/, sprites doublés en ×2) : sol pastel, mur de briques,
## scène violette avec écran de paroles, enceintes et boule disco.

const DOSSIER := "res://assets/karaoke/"
const HAUTEUR_MUR := 68.0
const HAUTEUR_BORDURE := 40.0


func _ready() -> void:
	_construire_decor()
	super._ready()


func lancer_minijeu() -> void:
	super.lancer_minijeu()
	if GameState.minijeu_en_cours == "karaoke":
		GameState.lieu_retour = "res://scenes/carte.tscn"


func _construire_decor() -> void:
	var decor := Node2D.new()
	decor.name = "Decor"
	decor.z_index = -10
	add_child(decor)
	move_child(decor, 0)

	# Sol pastel sur toute la salle
	_mosaique(decor, "sol_pastel.png", Vector2.ZERO, Vector2(1280, 720))

	# Mur de briques en haut, bordure violette en dessous
	_mosaique(decor, "brique.png", Vector2.ZERO, Vector2(1280, HAUTEUR_MUR))
	_mosaique(decor, "mur_bord.png", Vector2(0, HAUTEUR_MUR), Vector2(1280, HAUTEUR_BORDURE))

	# Scène au centre du mur, avec écran de paroles et projecteurs
	_ajouter(decor, "scene.png", Vector2(544, 108))
	_ajouter(decor, "ecran_paroles.png", Vector2(576, 130))
	_ajouter(decor, "pill_led.png", Vector2(576, 200))
	_ajouter(decor, "spot.png", Vector2(500, 112))
	_ajouter(decor, "spot.png", Vector2(728, 112))
	_ajouter(decor, "boule_disco.png", Vector2(1000, 0))

	# Enceintes de chaque côté
	_ajouter(decor, "enceinte.png", Vector2(80, 120))
	_ajouter(decor, "enceinte.png", Vector2(1140, 120))

	# Piste de danse au centre (4 tuiles violettes)
	for x in [520, 592]:
		for y in [380, 452]:
			_ajouter(decor, "panneau_violet.png", Vector2(x, y))

	# Objets dispersés
	_ajouter(decor, "boombox.png", Vector2(700, 430))
	_ajouter(decor, "livre_paroles.png", Vector2(1060, 420))
	_ajouter(decor, "disque_or.png", Vector2(300, 420))
	_ajouter(decor, "vinyle.png", Vector2(1180, 500))
	_ajouter(decor, "ballon.png", Vector2(150, 520))
	_ajouter(decor, "ballon.png", Vector2(1090, 520))
	_ajouter(decor, "note.png", Vector2(1190, 150))
	_ajouter(decor, "haut_parleur_rond.png", Vector2(240, 250))
	_ajouter(decor, "anneau.png", Vector2(1050, 300))
	_ajouter(decor, "banc.png", Vector2(120, 330))
	_ajouter(decor, "banc.png", Vector2(1020, 560))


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
