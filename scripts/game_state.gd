extends Node

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)

var drapeaux: Dictionary = {}
var inventaire: Array[String] = []
var minijeux: Dictionary = {}

const RECOMPENSES := {
	"tri_marche": "photo_1",
	"tri_riviere": "photo_2",
	"tri_colline": "photo_3",
	"tri": "photo_1",
	"cinema": "photo_2",
	"karaoke": "photo_3"
}

const TOTAL_PHOTOS := 3

const TICKET_CINEMA := "ticket_cinema_trouve"

var point_arrivee := ""
var lieu_retour := ""
var minijeu_en_cours := ""


func _ready() -> void:
	_creer_actions()



func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)



func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	objet_ajoute.emit(nom)


func a_objet(nom: String) -> bool:
	return nom in inventaire



func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)

	minijeux[nom] = {
		"reussi": reussi or deja_reussi,
		"score": score
	}

	if reussi:
		poser_drapeau(drapeau_minijeu(nom))

		if RECOMPENSES.has(nom):
			var photo: String = RECOMPENSES[nom]
			ajouter_objet(photo)

			print("Inventaire : ", inventaire)
			print("Photos : ", nombre_photos(), "/", TOTAL_PHOTOS)

			if toutes_photos_obtenues():
				print("Tous les souvenirs sont réunis !")
				

func nombre_photos() -> int:
	var total := 0

	for i in range(1, TOTAL_PHOTOS + 1):
		if a_objet("photo_" + str(i)):
			total += 1

	return total


func toutes_photos_obtenues() -> bool:
	return nombre_photos() == TOTAL_PHOTOS

func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


func obtenir_ticket_cinema() -> void:
	if a_ticket_cinema():
		return

	ajouter_objet(TICKET_CINEMA)
	print("Ticket de cinéma obtenu !")


func a_ticket_cinema() -> bool:
	return a_objet(TICKET_CINEMA)
	

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""

func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
