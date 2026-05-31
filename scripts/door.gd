extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var colisao: CollisionShape2D = $StaticBody2D/CollisionShape2D 

var corpos_na_area: int = 0

# Configurações de estilo
var opacidade_aberta: float = 0.3
var opacidade_fechada: float = 1.0
var tempo_transicao: float = 0.3

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.name.begins_with("enemy"):
		corpos_na_area += 1
		abrir_porta()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body.name.begins_with("enemy"):
		corpos_na_area -= 1
		if corpos_na_area <= 0:
			corpos_na_area = 0
			fechar_porta()

func abrir_porta():
	colisao.set_deferred("disabled", true)
	
	# Cria o Tween para a animação de opacidade
	var tween = create_tween()
	# "modulate:a" acessa apenas o canal Alpha (transparência)
	tween.tween_property(sprite, "modulate:a", opacidade_aberta, tempo_transicao)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

func fechar_porta():
	colisao.set_deferred("disabled", false)
	
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", opacidade_fechada, tempo_transicao)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
