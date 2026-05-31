extends CharacterBody2D

const SPEED: int = 130
const KNOCKBACK_FORCE: int = 60

var is_alive: bool = true
var health: int = 60
var strength: int = 10
var target = null
var target_in_range: bool = false

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: Node2D = $HealthBar
@onready var attack_timer: Timer = $AttackTimer

func _ready() -> void:
	# Inicia a animação idle e garante que ela rode em loop
	animated_sprite_2d.play("idle")

func _physics_process(delta: float) -> void:
	if not is_alive:
		return

	if target:
		_follow_target(delta)
	else:
		# Desacelera suavemente quando perde o alvo
		velocity = velocity.move_toward(Vector2.ZERO, SPEED * delta)
		move_and_slide()

func _follow_target(_delta: float) -> void:
	var direction = (target.global_position - global_position).normalized()
	velocity = direction * SPEED
	move_and_slide()
	# Mantém a animação idle mesmo atacando/movendo como solicitado
	animated_sprite_2d.play("idle")

func take_damage(damage: int, attacker_position: Vector2) -> void:
	if not is_alive: return
	
	health -= damage
	health_bar.update_health(health)
	
	if health <= 0:
		_die()
	else:
		# Knockback baseado em velocidade para respeitar colisões
		var knockback_direction = (position - attacker_position).normalized()
		var target_position = position + knockback_direction * KNOCKBACK_FORCE
		
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "position", target_position, 0.5)
		move_and_slide()

func _die() -> void:
	is_alive = false
	
	# Desabilita colisões imediatamente
	$CollisionShape2D.set_deferred("disabled", true)
	if has_node("Sight/CollisionShape2D"):
		$Sight/CollisionShape2D.set_deferred("disabled", true)
	
	# EFEITO DE OPACIDADE GRADUAL (Fade Out)
	var tween = create_tween()
	# Diminui o alpha (modulate:a) de 1.0 para 0.0 em 1.5 segundos
	tween.tween_property(animated_sprite_2d, "modulate:a", 0.0, 1.0)
	
	# Opcional: Remove o inimigo do jogo após sumir completamente
	tween.finished.connect(queue_free)

# --- SINAIS ---

func _on_sight_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target = body

func _on_sight_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		target = null

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target_in_range = true
		body.take_damage(strength, global_position)
		attack_timer.start()

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		target_in_range = false
		attack_timer.stop()

func _on_attack_timer_timeout() -> void:
	if is_alive and target and target_in_range:
		target.take_damage(strength, global_position)
