extends Area2D

@export var cura_quantidade: int = 20

func _on_body_entered(body: Node2D) -> void:
	# Verifica se o Player entrou na área
	if body.name == "Player" or body.has_method("curar"):
		body.curar(cura_quantidade)
		queue_free()
