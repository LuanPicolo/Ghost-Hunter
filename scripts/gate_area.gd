extends Area2D

func _on_body_entered(body: Node2D) -> void:
	# Verifica se quem entrou foi o Player
	# Se o seu player estiver em um grupo chamado "player", use a segunda opção
	if body.name == "Player" or body.is_in_group("player"):
		# Deleta o objeto do jogo instantaneamente
		queue_free()
