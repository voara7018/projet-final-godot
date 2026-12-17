extends Lieu

func _draw() -> void:
	# Chambre d'adolescente en 2000 : décor top-down stylisé.
	draw_rect(Rect2(0, 0, 1280, 720), Color("F2D9CB"))
	draw_rect(Rect2(0, 0, 1280, 500), Color("F5D8D8"))
	draw_rect(Rect2(0, 500, 1280, 220), Color("C99579"))
	for x in range(0, 1280, 72):
		draw_line(Vector2(x, 500), Vector2(x - 45, 720), Color("B87E67"), 2)
	# Fenêtre
	draw_rect(Rect2(65, 75, 250, 190), Color("9D6E6B"))
	draw_rect(Rect2(78, 88, 224, 164), Color("A8D8E2"))
	draw_line(Vector2(190, 88), Vector2(190, 252), Color("FFF2E8"), 7)
	draw_line(Vector2(78, 170), Vector2(302, 170), Color("FFF2E8"), 7)
	draw_rect(Rect2(48, 65, 35, 215), Color("E78FA9"))
	draw_rect(Rect2(300, 65, 35, 215), Color("E78FA9"))
	# Affiches murales
	_draw_poster(Rect2(405, 65, 145, 105), Color("F4A6B8"), "POP 2000")
	_draw_poster(Rect2(570, 65, 145, 105), Color("A9A0D2"), "DREAM")
	_draw_poster(Rect2(735, 65, 145, 105), Color("F1C66E"), "SUMMER")
	# Lit
	_dessiner_ovale(Vector2(195, 530), Vector2(180, 58), Color("A8796D"))
	draw_rect(Rect2(45, 365, 300, 165), Color("EFAFC2"))
	draw_rect(Rect2(60, 380, 125, 75), Color("FFF0E8"))
	draw_rect(Rect2(195, 380, 135, 135), Color("D8B5D9"))
	draw_rect(Rect2(45, 510, 300, 25), Color("B77D79"))
	# Tapis
	_dessiner_ovale(Vector2(630, 580), Vector2(270, 82), Color("E8B1A8"))
	_dessiner_ovale(Vector2(630, 580), Vector2(245, 65), Color("F5D6C8"))
	for i in range(12):
		var a := TAU * float(i) / 12.0
		draw_circle(Vector2(630, 580) + Vector2(cos(a) * 205, sin(a) * 48), 5, Color("D88FA0"))
	# Armoire
	draw_rect(Rect2(1010, 215, 215, 330), Color("966653"))
	draw_rect(Rect2(1024, 230, 91, 300), Color("D3A18A"))
	draw_rect(Rect2(1120, 230, 91, 300), Color("D3A18A"))
	draw_line(Vector2(1117, 230), Vector2(1117, 530), Color("805344"), 5)
	draw_circle(Vector2(1100, 380), 6, Color("F8D78B"))
	draw_circle(Vector2(1135, 380), 6, Color("F8D78B"))
	# Bureau et miroir
	draw_rect(Rect2(780, 385, 190, 25), Color("A87560"))
	draw_rect(Rect2(795, 410, 18, 100), Color("8B5D50"))
	draw_rect(Rect2(935, 410, 18, 100), Color("8B5D50"))
	draw_rect(Rect2(825, 235, 105, 135), Color("C18F86"))
	draw_rect(Rect2(835, 245, 85, 115), Color("A7D7E0"))
	draw_circle(Vector2(877, 300), 20, Color("F4C6B5"))
	# Plante et pouf
	draw_rect(Rect2(385, 425, 48, 55), Color("C9826C"))
	for i in range(5):
		draw_line(Vector2(409, 430), Vector2(380 + i * 14, 350 + abs(2-i) * 9), Color("568C69"), 8)
	_dessiner_ovale(Vector2(720, 430), Vector2(65, 34), Color("D77E98"))
	# Ombre et silhouette de June
	_dessiner_ovale(Vector2(630, 355), Vector2(30, 12), Color(0.25, 0.18, 0.2, 0.22))
	draw_rect(Rect2(613, 326, 34, 45), Color("E88EA6"))
	draw_circle(Vector2(630, 310), 17, Color("EBC0A8"))
	draw_arc(Vector2(630, 309), 18, PI, TAU, 24, Color("59404A"), 7)
	draw_line(Vector2(614, 340), Vector2(602, 366), Color("EBC0A8"), 9)
	draw_line(Vector2(646, 340), Vector2(658, 366), Color("EBC0A8"), 9)
	draw_line(Vector2(620, 369), Vector2(616, 389), Color("5B5268"), 8)
	draw_line(Vector2(640, 369), Vector2(644, 389), Color("5B5268"), 8)
	# Étiquette de lieu
	draw_rect(Rect2(430, 190, 420, 42), Color(0.28, 0.19, 0.34, 0.82))
	draw_string(ThemeDB.fallback_font, Vector2(455, 219), "CHAMBRE DE MAMAN  •  ÉTÉ 2000", HORIZONTAL_ALIGNMENT_LEFT, 370, 20, Color.WHITE)


func _draw_poster(rect: Rect2, couleur: Color, texte: String) -> void:
	draw_rect(rect.grow(5), Color("A87560"))
	draw_rect(rect, couleur)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(10, 28), texte, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 12, 16, Color("674B59"))


func _dessiner_ovale(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		points.append(centre + Vector2(cos(angle) * rayons.x, sin(angle) * rayons.y))
	draw_colored_polygon(points, couleur)
