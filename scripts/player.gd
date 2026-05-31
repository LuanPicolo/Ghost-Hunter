extends CharacterBody2D

signal health_changed(new_health: int)
signal died

const SPEED = 300.0

var last_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false
var alive: bool = true
var max_health: int
var health: int
var strength: int = 20
var can_move: bool = true
var can_attack: bool = true

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var sword_hit_sound: AudioStreamPlayer2D = $"sword hit"
@onready var take_damage_sound: AudioStreamPlayer2D = $TakeDamage
@onready var damage_cooldown: Timer = $DamageCooldown


func _ready() -> void:
	# Carrega vida
	health = PlayerStats.health
	max_health = PlayerStats.max_health

func _physics_process(_delta: float) -> void:
	
	if not can_move:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	# DESATIVA HITBOX ATE QUE UM ATAQUE SEJA EXECUTADO
	hitbox.monitoring = false
	
	if alive:
		if Input.is_action_just_pressed("attack") and not is_attacking:
			attack()

		if is_attacking:
			velocity = Vector2.ZERO
			move_and_slide()
			return
		
		
		process_movement()
		process_animation()
		move_and_slide()



# ---------------------------------------------------------
# MOVIMENTAÇÃO E ANIMAÇÕES
# ---------------------------------------------------------
func process_movement() -> void:
	var direction := Input.get_vector("left", "right", "up", "down")
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
		# Chamamos a nova função de rotação aqui
		update_hitbox_rotation()
	else:
		velocity = Vector2.ZERO

func update_hitbox_rotation() -> void:
	# A função angle() retorna o ângulo em radianos da direção que o jogador está olhando
	# last_direction.angle() aponta: 0 para direita, PI/2 para baixo, etc.
	hitbox.rotation = last_direction.angle()


func process_animation() -> void:
	if is_attacking:
		return
	if velocity != Vector2.ZERO:
		play_animation("run", last_direction)
	else:
		play_animation("idle", last_direction)

func play_animation(prefix : String, dir: Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_right")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_up")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_down")


# ---------------------------------------------------------
# ATAQUE
# ---------------------------------------------------------

func attack() -> void:
	if not can_attack or is_attacking: return
	
	is_attacking = true
	can_attack = false # Trava o ataque
	
	$Hitbox.monitoring = true 
	$Hitbox/CollisionShape2D.disabled = false
	play_animation("attack", last_direction)
	sword_hit_sound.play()
	
	await get_tree().create_timer(0.5).timeout

	$Hitbox.monitoring = false
	$Hitbox/CollisionShape2D.disabled = true
	is_attacking = false
	
	await get_tree().create_timer(0.5).timeout 
	can_attack = true
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if is_attacking:
		is_attacking = false
		
# ---------------------------------------------------------
# HITBOX
# ---------------------------------------------------------

func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_attacking and body.name.begins_with("enemy"):
		body.take_damage(strength, position)
		
		
func take_damage(amount: int, _source_position: Vector2):
	if alive:
		if damage_cooldown.time_left > 0:
			return
		take_damage_sound.play()
		health -= amount
		PlayerStats.health = health
		print(health)
		emit_signal("health_changed", health)
		if health <= 0:
			die()
		# Cooldown de invencibilidade
		damage_cooldown.start()
	
func die() -> void:
	animated_sprite_2d.play("dead")
	alive = false
	await animated_sprite_2d.animation_finished
	died.emit()

func curar(quantidade: int) -> void:
	health += quantidade
	# Impede que a vida ultrapasse o máximo
	if health > 100: 
		health = 100
	# Emite o sinal para a UI de corações atualizar automaticamente
	health_changed.emit(health)
