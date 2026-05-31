extends Area2D

@export var sprite_fechado: Texture2D
@export var sprite_aberto: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	sprite.texture = sprite_fechado

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		abrir_portao()

func abrir_portao():
	sprite.texture = sprite_aberto

func fechar_portao():
	sprite.texture = sprite_fechado
