extends CharacterBody2D

enum State { IDLE, CHASING, DASH_PREP, DASHING, DEAD }
var current_state = State.IDLE
var health: int = 400
var can_dash: bool = true
var is_getting_knockback: bool = false

@export var max_health: int = 400
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar = $BossHealthBar

@export_group("Atributos")
@export var speed_chase: int = 120
@export var dash_speed: int = 450 
@export var dash_duration: float = 0.5
@export var dash_cooldown: float = 2 
@export var knockback_force: int = 200
@export var knockback_friction: int = 500 

@export_group("Combate")
@export var contact_damage: int = 20
@export var dash_damage: int = 40
var can_take_damage: bool = true

var player = null
var dash_direction = Vector2.ZERO

func _ready():
	health = max_health
	# Garante que o estado inicial seja IDLE e limpa travas
	current_state = State.IDLE
	is_getting_knockback = false
	can_dash = true
	
	if health_bar and health_bar.has_method("update_health"):
		health_bar.update_health(health, max_health)

func _physics_process(delta):
	if current_state == State.DEAD: 
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Se estiver em knockback, ele desliza e ignora o resto
	if is_getting_knockback:
		velocity = velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
		move_and_slide()
		return 

	match current_state:
		State.IDLE:
			velocity = velocity.move_toward(Vector2.ZERO, 200 * delta)
			anim.play("idle")
			if player:
				current_state = State.CHASING
			
		State.CHASING:
			if player:
				_movimentar_ate_player(delta)
				if can_dash and global_position.distance_to(player.global_position) < 120:
					_prepare_dash()
			else:
				current_state = State.IDLE
				
		State.DASHING:
			velocity = dash_direction * dash_speed
			
		State.DASH_PREP:
			# Garante que ele fique parado enquanto carrega o bote
			velocity = Vector2.ZERO

	move_and_slide()

# --- SISTEMA DE DANO (BOSS RECEBENDO) ---
func take_damage(amount: int, source_position: Vector2):
	if current_state == State.DEAD or not can_take_damage: return
	
	can_take_damage = false # Inimigo fica invencível temporariamente
	health -= amount
	is_getting_knockback = true
	
	# Aplica o impulso
	var knockback_direction = (global_position - source_position).normalized()
	velocity = knockback_direction * knockback_force
	
	# Feedbacks
	if health_bar: health_bar.update_health(health, max_health)
	var tween = create_tween()
	anim.modulate = Color(10, 10, 10)
	tween.tween_property(anim, "modulate", Color.WHITE, 0.1)
	
	# Usar um Timer mais curto ou um Tween para garantir o reset
	await get_tree().create_timer(0.6).timeout 
	can_take_damage = true
	is_getting_knockback = false
	
	if health <= 0:
		_die()

func _on_hurtbox_area_entered(area: Area2D):
	# O Boss só toma dano se a área se chamar "Hitbox" (sua espada)
	if area.name == "Hitbox":
		take_damage(25, area.global_position)

# --- SISTEMA DE DANO (BOSS CAUSANDO) ---
func _on_hitbox_boss_area_entered(area: Area2D):
	var target = area.get_parent()
	
	# SÓ dá dano se o alvo for do grupo "player" E a área for a "HurtboxPlayer"
	# Isso impede que o Boss tome dano ao encostar na própria Sight ou na sua espada
	if target.is_in_group("player") and area.name == "HurtboxPlayer":
		if target.has_method("take_damage"):
			var damage = dash_damage if current_state == State.DASHING else contact_damage
			target.take_damage(damage, global_position)
			
			# Pequeno cooldown para o dano não repetir todo frame
			$HitboxBoss/CollisionShape2D.set_deferred("disabled", true)
			await get_tree().create_timer(0.5).timeout
			if is_instance_valid($HitboxBoss/CollisionShape2D):
				$HitboxBoss/CollisionShape2D.set_deferred("disabled", false)

func _die():
	current_state = State.DEAD
	
	$HitboxBoss/CollisionShape2D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	
	velocity = Vector2.ZERO
	anim.play("idle")
	
	var tween = create_tween()
	# Transiciona a propriedade 'a' (alpha/transparência) do modulate para 0 em 1.5 segundos
	tween.tween_property(self, "modulate:a", 0, 2.5)
	
	await tween.finished
	
	get_tree().change_scene_to_file("res://scenes/win_video.tscn")
	
	queue_free()

# --- MOVIMENTAÇÃO E AUXILIARES ---
func _movimentar_ate_player(_delta):
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed_chase
	_atualizar_animacao(direction)

func _prepare_dash():
	if current_state == State.DEAD: return
	
	current_state = State.DASH_PREP
	can_dash = false
	velocity = Vector2.ZERO 
	
	if player:
		dash_direction = (player.global_position - global_position).normalized()
		_atualizar_animacao(dash_direction)
	
	await get_tree().create_timer(0.2).timeout
	
	if current_state != State.DEAD:
		current_state = State.DASHING
		_start_dash_timer()

func _start_dash_timer():
	await get_tree().create_timer(dash_duration).timeout
	if current_state != State.DEAD:
		current_state = State.CHASING
		_start_cooldown()

func _start_cooldown():
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true
	
func _on_sight_body_entered(body: Node2D) -> void:
	# Isso vai limpar o console das paredes e focar no que importa
	if body.name == "Player":
		player = body
		current_state = State.CHASING
	else:
		print("Ignorando objeto: ", body.name)

func _on_sight_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		current_state = State.IDLE

func _atualizar_animacao(direction):
	var nome_animacao_lateral = "run_right" 
	if abs(direction.x) > abs(direction.y):
		anim.play(nome_animacao_lateral)
		anim.flip_h = direction.x < 0 
	else:
		anim.flip_h = false 
		if direction.y > 0: anim.play("run_down")
		else: anim.play("run_up")
