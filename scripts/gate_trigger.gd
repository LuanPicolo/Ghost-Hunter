extends Area2D

@export var sprite_aberto: Texture2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var static_body_colisao: CollisionShape2D = $"../StaticBody2D/CollisionShape2D"

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		sprite.texture = sprite_aberto
		# Desativa a colisão da parede para o player passar
		static_body_colisao.set_deferred("disabled", true)
		# Desativa esta área para não repetir o código
		set_deferred("monitoring", false)
