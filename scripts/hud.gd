extends CanvasLayer

@onready var message_panel: PanelContainer = $MessagePanel # O nó pai do texto
@onready var message_label: Label = $MessagePanel/MarginContainer/MessageLabel
var player

const HEART_SIZE: int = 20
const HEART_FULL = preload("res://assets/images/UI/heart_full.png")
const HEART_HALF = preload("res://assets/images/UI/heart_half.png")
const HEART_EMPTY = preload("res://assets/images/UI/heart_empty.png")

@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var hearts_container: HBoxContainer = $Hearts

func set_player(p) -> void:
	player = p
	if player:
		player.health_changed.connect(_update_health)
		_update_health(player.health)
 
func _update_health(new_health: int) -> void:
	var hearts = hearts_container.get_children()
	var max_hearts = len(hearts)
	var full = int(new_health / HEART_SIZE)
	var half = 1 if (new_health % HEART_SIZE) > 0 else 0
	var empty = max_hearts - (full + half)

# ATUALIZA CORACAO CHEIO
	for i in full:
		hearts[i].texture = HEART_FULL
	# ATUALIZA MEIO CORACAO
	if half:
		hearts[full].texture = HEART_HALF
	# ATUALIZA CORACAO VAZIO
	for i in empty:
		hearts[len(hearts) - 1 - i].texture = HEART_EMPTY

func fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade_overlay, "modulate:a", to_alpha, 1.5)
	await tween.finished

func show_message(text: String):
	if text == "":
		message_label.text = "AVISO: MENSAGEM VAZIA!"
	else:
		message_label.text = text
		
		message_panel.show()
		message_panel.modulate.a = 1.0
		message_label.show()
		message_label.modulate.a = 1.0
			
		var tween = create_tween()
		tween.tween_property(message_panel, "modulate:a", 1.0, 0.5)
		tween.tween_interval(4.0)
		tween.tween_property(message_panel, "modulate:a", 0.0, 1.0)
		tween.finished.connect(func(): message_panel.hide())
	
