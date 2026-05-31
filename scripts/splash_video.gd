extends VideoStreamPlayer

@export var cena_principal: String = "res://scenes/main.tscn"
@onready var fade_rect = $FadeOverlay

func _ready() -> void:
	MusicPlayer.stop_music_with_fade(0)
	fade_rect.modulate.a = 1.0
	var intro_tween = create_tween()
	intro_tween.tween_property(fade_rect, "modulate:a", 0.0, 1.0)
	
	finished.connect(_iniciar_transicao_final)

func _input(event: InputEvent) -> void:
	# APENAS barra de espaço pula o vídeo
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		_iniciar_transicao_final()

func _iniciar_transicao_final() -> void:
	if get_meta("mudando", false): return
	set_meta("mudando", true)
	
	var outro_tween = create_tween()
	outro_tween.tween_property(fade_rect, "modulate:a", 1.0, 0.8)
	
	outro_tween.finished.connect(func():
		get_tree().change_scene_to_file(cena_principal)
	)
