extends Node2D

# Referência ao Sprite que vai ficar transparente
@onready var tile_map_layer_room_1: TileMapLayer = $TileMapLayer_Room1


# Valores de opacidade (0.0 a 1.0)
var opacidade_baixa = 0.3
var opacidade_cheia = 1.0
var tempo_transicao = 0.4

func _on_area_2d_body_entered(body):
	# Verifica se quem entrou foi o jogador (ajuste conforme seu grupo/nome)
	if body.name == "player":
		fade_sprite(opacidade_baixa)

func _on_area_2d_body_exited(body):
	if body.name == "player":
		fade_sprite(opacidade_cheia)

func fade_sprite(valor_final: float):
	var tween = create_tween()
	# Interpola a propriedade 'modulate:a' (o canal Alpha da cor)
	tween.tween_property(tile_map_layer_room_1, "modulate:a", valor_final, tempo_transicao)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
