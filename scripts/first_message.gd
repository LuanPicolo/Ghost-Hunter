extends Area2D

@export_group("Configurações de Texto")
@export var area_1: String = "Finalmente cheguei, essa mansão parece bem abandonada..."

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		set_deferred("monitoring", false)
		var hud = get_tree().root.find_child("HUD", true, false)
		if hud:
			if hud.has_method("show_message"):
				hud.show_message(area_1)
