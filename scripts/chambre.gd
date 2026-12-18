extends Lieu

## Chambre de maman, vue du dessus : sol plein écran, mur sur le bord haut,
## mobilier disposé le long des murs. Sprites pastel dans assets/chambre/.
## Les positions correspondent au coin haut-gauche de chaque sprite.

const DOSSIER := "res://assets/chambre/"
const HAUTEUR_MUR := 120.0


func _ready() -> void:
	_construire_decor()
	super._ready()


func _construire_decor() -> void:
	var decor := Node2D.new()
	decor.name = "Decor"
	decor.z_index = -10
	add_child(decor)
	move_child(decor, 0)

	# Sol en carreaux sur toute la pièce
	_mosaique(decor, "sol_carreaux.png", Vector2.ZERO, Vector2(1280, 720))

	# Mur du fond : éléments (porte, fenêtre, posters) puis mur uni
	_ajouter(decor, "mur_porte.png", Vector2(0, 0), Vector2(84, HAUTEUR_MUR))
	_ajouter(decor, "mur_fenetre.png", Vector2(84, 0), Vector2(128, HAUTEUR_MUR))
	_ajouter(decor, "mur_posters.png", Vector2(212, 0), Vector2(176, HAUTEUR_MUR))
	_mosaique(decor, "mur_uni.png", Vector2(388, 0), Vector2(892, HAUTEUR_MUR))
	# Liseré sombre sous le mur pour marquer le bord de la pièce
	var liseret := ColorRect.new()
	liseret.color = Color(0.25, 0.18, 0.32)
	liseret.position = Vector2(0, HAUTEUR_MUR)
	liseret.size = Vector2(1280, 6)
	decor.add_child(liseret)

	# Tapis au centre, avec le pouf dessus
	_ajouter(decor, "tapis.png", Vector2(482, 343), Vector2(315, 234))
	_ajouter(decor, "pouf.png", Vector2(560, 500))

	# Mobilier le long des murs
	_ajouter(decor, "lit.png", Vector2(60, 150))
	_ajouter(decor, "chevet_lampe.png", Vector2(350, 170))
	_ajouter(decor, "meuble_tv.png", Vector2(520, 150))
	_ajouter(decor, "lampe_lave.png", Vector2(700, 160))
	_ajouter(decor, "bureau_chaise.png", Vector2(980, 150))
	_ajouter(decor, "bibliotheque.png", Vector2(20, 400))
	_ajouter(decor, "armoire.png", Vector2(1100, 400))

	# Petits objets au sol
	_ajouter(decor, "ourson.png", Vector2(940, 520))
	_ajouter(decor, "radio.png", Vector2(300, 560))
	_ajouter(decor, "plante.png", Vector2(1190, 625))


## Pose un sprite. Si taille_cible est fournie, il est étiré à cette taille.
func _ajouter(parent: Node2D, fichier: String, position_sprite: Vector2,
		taille_cible := Vector2.ZERO) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(DOSSIER + fichier)
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = position_sprite
	if taille_cible != Vector2.ZERO:
		sprite.scale = taille_cible / sprite.texture.get_size()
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
