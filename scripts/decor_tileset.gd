class_name DecorTileset
extends RefCounted

## Outils de dessin pour les décors des minijeux : tuiles répétées et sprites
## pixel art, toujours en filtrage net. À utiliser uniquement dans _draw().


static func mosaique(toile: CanvasItem, texture: Texture2D, zone: Rect2) -> void:
	toile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	toile.draw_texture_rect(texture, zone, true)


static func sprite(toile: CanvasItem, texture: Texture2D, position_sprite: Vector2,
		taille := Vector2.ZERO) -> void:
	toile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var taille_finale := taille if taille != Vector2.ZERO else texture.get_size()
	toile.draw_texture_rect(texture, Rect2(position_sprite, taille_finale), false)
