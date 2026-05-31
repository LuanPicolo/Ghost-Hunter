extends VideoStreamPlayer

func _input(event: InputEvent) -> void:
	# Use a tecla que preferir, aqui usei a tecla "R"
	if (event is InputEventKey and event.pressed and event.keycode == KEY_R):
		reset_completo_do_jogo()

func reset_completo_do_jogo():
	print("Reiniciando jogo do zero...")
	
	get_tree().change_scene_to_file("res://scenes/SplashVideo.tscn")
