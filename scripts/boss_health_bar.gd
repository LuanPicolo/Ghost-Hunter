extends Node2D

@export var health_sprite: Sprite2D 

var max_width: float = 0.0

func _ready() -> void:
	if health_sprite:
		# Salva o tamanho original da barra cheia
		max_width = health_sprite.region_rect.size.x
	else:
		print("ERRO: O Health_Sprite não foi arrastado para o Inspector!")

func update_health(current_health: int, max_health: int) -> void:
	if not health_sprite: return
	
	# 1. Calcula a proporção
	var ratio = float(current_health) / float(max_health)
	ratio = clamp(ratio, 0.0, 1.0)
	
	# 2. Calcula a nova largura baseada na proporção
	var new_width = max_width * ratio
	
	# 3. Aplica o novo retângulo de região (x, y, largura, altura)
	# IMPORTANTE: Mantemos o Y e a Altura originais do Sprite
	health_sprite.region_rect = Rect2(
		health_sprite.region_rect.position.x,
		health_sprite.region_rect.position.y,
		new_width,
		health_sprite.region_rect.size.y
	)
