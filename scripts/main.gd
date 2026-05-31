extends Node2D

@onready var hud: CanvasLayer = $HUD

var level: int = 1
var current_level_root: Node = null


func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)
	MusicPlayer.play_music_with_fade(2.5)

# ORGANIZADOR DE NIVEIS

func _load_level(level_number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
		
	# MUDA NIVEIS
	var level_path = "res://scenes/levels/level_%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	
func _setup_level(level_root: Node) -> void:
	# Conecta Player
	var player = level_root.get_node("Player")
	$HUD.set_player(player)
	player.died.connect(_on_player_died)
	
		
	# CONECTA EXIT
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		var inimigo = current_level_root.get_node_or_null("enemy_slime")
		
		if inimigo == null:
			# Se o nó não existe (já foi dado queue_free), o caminho está livre
			level += 1
			call_deferred("_load_level", level)
		else:
			# Se o inimigo ainda estiver lá, mostra o aviso
			hud.show_message("Derrote todos os fantasmas para avançar!")

func _on_player_died() -> void:
	# Pausa de 1 segundo antes de resetar
	await get_tree().create_timer(1.0).timeout
	await hud.fade(1.0)
	PlayerStats.reset()
	_load_level(level)
	await hud.fade(0.0)

func _input(event: InputEvent) -> void:
	# Use a tecla que preferir, aqui usei a tecla "R"
	if (event is InputEventKey and event.pressed and event.keycode == KEY_R):
		reset_completo_do_jogo()

func reset_completo_do_jogo():
	print("Reiniciando jogo do zero...")
	
	get_tree().change_scene_to_file("res://scenes/SplashVideo.tscn")
