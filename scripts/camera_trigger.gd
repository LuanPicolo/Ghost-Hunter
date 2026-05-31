extends Area2D

@export_group("Configurações de Câmera")
@export var novo_limite_esquerdo: int = 65
@export var novo_limite_direito: int = 1600
@export var novo_limite_topo: int = 390
@export var novo_limite_fundo: int = 1350
@onready var invisible_wall_collision: CollisionShape2D = $InvisibleWall/InvisibleWallCollision
@export var final_gate: Area2D
@onready var boss: CharacterBody2D = $Boss


@export_group("Configurações de Texto")
@export var mensagem_da_area: String = "O que...? Um túmulo?"

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		# Evita disparar duas vezes
		set_deferred("monitoring", false)
		self.process_mode = Node.PROCESS_MODE_ALWAYS
		
		# Tenta encontrar o HUD para mostrar a mensagem
		# Ajuste o caminho se o HUD estiver em outro lugar no seu Main
		var hud = get_tree().root.find_child("HUD", true, false)
		if hud and hud.has_method("show_message"):
			hud.show_message(mensagem_da_area)
			
		ajustar_camera(body)

func ajustar_camera(player: CharacterBody2D):
	var cam = player.get_node_or_null("Camera2D")
	if not cam: return

	player.velocity = Vector2.ZERO
	var anim = player.get_node_or_null("AnimatedSprite2D")
	if anim: anim.play("idle_up")
	
	# BLOQUEIA o jogador no início
	player.process_mode = Node.PROCESS_MODE_DISABLED
	
	var _smoothing_anterior = cam.position_smoothing_enabled
	cam.position_smoothing_enabled = false
	
	var tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_QUART) 
	tween.set_ease(Tween.EASE_OUT)

	var tempo_camera = 3.0

	tween.tween_property(cam, "limit_left", novo_limite_esquerdo, tempo_camera)
	tween.tween_property(cam, "limit_right", novo_limite_direito, tempo_camera)
	tween.tween_property(cam, "limit_top", novo_limite_topo, tempo_camera)
	tween.tween_property(cam, "limit_bottom", novo_limite_fundo, tempo_camera)
	
	# Quando a câmara terminar de se ajustar...
	tween.finished.connect(func():
		if invisible_wall_collision:
			invisible_wall_collision.set_deferred("disabled", false)
			
		if final_gate and final_gate.has_method("fechar_portao"):
			final_gate.fechar_portao()
			
		# Inicia o aparecimento do Boss ANTES de libertar o jogador
		if boss:
			boss_fade_in(player)
		else:
			# Se não houver inimigo, liberta o jogador imediatamente
			player.process_mode = Node.PROCESS_MODE_INHERIT
			
		monitoring = false
	)

func boss_fade_in(player: CharacterBody2D):
	boss.modulate.a = 0 
	# Garante que o Boss não se mova enquanto aparece
	boss.set_physics_process(false) 
	
	var fade_tween = create_tween()
	# Boss leva 2 segundos para aparecer
	fade_tween.tween_property(boss, "modulate:a", 1.0, 2.0)
	
	# ESTE É O MOMENTO CHAVE:
	fade_tween.finished.connect(func():
		# Só agora o jogador pode mover-se
		player.process_mode = Node.PROCESS_MODE_INHERIT
		# E o boss começa a perseguir
		boss.set_physics_process(true)
		print("Combate Iniciado!")
	)
