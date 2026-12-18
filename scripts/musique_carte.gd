extends AudioStreamPlayer

## Musique principale de la carte : jouée en boucle, arrêtée automatiquement
## quand la scène change (le nœud disparaît avec la carte).


func _ready() -> void:
	if stream is AudioStreamMP3:
		stream.loop = true
	play()
