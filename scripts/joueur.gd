class_name Joueur
extends CharacterBody2D

## Joueur : sprite animé (feuille 3×4 de 64 px) qui suit la direction du mouvement.
## Lignes de la feuille : 0 = face, 1 = gauche, 2 = droite, 3 = dos.

@export var vitesse := 240.0

const FEUILLE := "res://assets/joueur/joueur_sheet.png"
const TAILLE_CASE := 64
const VITESSE_ANIMATION := 6.0
## Ordre des images pour la marche : posture, pas gauche, posture, pas droit
const SEQUENCE_MARCHE := [0, 1, 0, 2]
const LIGNES := {"bas": 0, "gauche": 1, "droite": 2, "haut": 3}

var sprite: AnimatedSprite2D


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_creer_sprite()
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()
	_animer(velocity)


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


## Crée le sprite animé à partir de la feuille, avec une animation par direction.
func _creer_sprite() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = _creer_animations()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	# Les pieds tombent près du bas de la zone de collision (rayon 16)
	sprite.position = Vector2(0, -18)
	sprite.animation = "bas"
	add_child(sprite)


func _creer_animations() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var feuille: Texture2D = load(FEUILLE)
	for direction in LIGNES:
		frames.add_animation(direction)
		frames.set_animation_speed(direction, VITESSE_ANIMATION)
		frames.set_animation_loop(direction, true)
		for colonne in SEQUENCE_MARCHE:
			var image := AtlasTexture.new()
			image.atlas = feuille
			image.region = Rect2(colonne * TAILLE_CASE, LIGNES[direction] * TAILLE_CASE,
					TAILLE_CASE, TAILLE_CASE)
			frames.add_frame(direction, image)
	return frames


## Choisit la ligne selon la direction dominante et joue la marche, ou fige la posture.
func _animer(deplacement: Vector2) -> void:
	if deplacement.length() < 1.0:
		sprite.stop()
		sprite.frame = 0
		return
	var direction := "bas"
	if absf(deplacement.x) > absf(deplacement.y):
		direction = "droite" if deplacement.x > 0 else "gauche"
	else:
		direction = "bas" if deplacement.y > 0 else "haut"
	if sprite.animation != direction or not sprite.is_playing():
		sprite.play(direction)
