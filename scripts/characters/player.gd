class_name Player
extends CharacterBody2D

const FULL_ALPHA: float = 1.0
const HALF_INTERVAL_FACTOR: float = 0.5

static var instance: Player

@export var SPEED: float = 300.0
@export var JUMP_VELOCITY: float = -400.0
@export var attack_duration: float = 0.2
@export var attack_cooldown: float = 0.35
@export var hit_flash_interval: float = 0.12
@export_range(0.0, 1.0) var hit_flash_alpha: float = 0.35
@export var score_per_heal: int = 200
@export var score_heal_amount: int = 1

@export var animated_sprite: AnimatedSprite2D
@export var health_component: HealthComponent
@export var hurtbox: Hurtbox
@export var knockback_component: KnockbackComponent
@export var attack_hitbox: Hitbox
@export var audio_listener: AudioListener2D
@export var jump_sound: AudioStreamPlayer2D
@export var attack_sound: AudioStreamPlayer2D
@export var hurt_sound: AudioStreamPlayer2D

enum State {
	IDLE,
	RUN,
	JUMP,
	FALL,
	ATTACK,
	HURT
}

var current_state: State = State.IDLE

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var can_move: bool = true

var _attack_timer: float = 0.0
var _attack_cooldown_timer: float = 0.0
var _next_heal_score: int = 0
var _hit_tween: Tween

func _enter_tree() -> void:
	assert(instance == null, "На сцене может быть только один экземпляр Player!")
	instance = self

func _exit_tree() -> void:
	if instance == self:
		instance = null

func _ready() -> void:
	assert(animated_sprite != null, "%s: 'animated_sprite' обязателен для работы!" % name)
	assert(health_component != null, "%s: 'health_component' обязателен для работы!" % name)
	assert(hurtbox != null, "%s: 'hurtbox' обязателен для работы!" % name)
	assert(attack_hitbox != null, "%s: 'attack_hitbox' обязателен для работы!" % name)
	
	if audio_listener != null:
		audio_listener.make_current()
	
	var saved_health: int = GameManager.player_data.sync_health(health_component.max_health)
	health_component.set_health(saved_health)
	_init_score_heal_threshold()
	
	health_component.health_changed.connect(_on_health_changed)
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)
	health_component.died.connect(_on_died)
	EventBus.score_changed.connect(_on_score_changed)

static func set_movement_enabled(enabled: bool) -> void:
	assert(instance != null, "Player: экземпляр игрока отсутствует на сцене!")
	instance.can_move = enabled

func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	update_attack_timers(delta)
	
	var direction: float = 0.0
	if can_move and not is_hurt():
		handle_jump()
		handle_attack()
		direction = Input.get_axis("move_left", "move_right")
	
	handle_movement(direction, delta)
	
	move_and_slide()
	
	handle_flip(direction)
	update_state(direction)
	play_animation()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		if jump_sound != null:
			jump_sound.play()

func handle_movement(direction: float, delta: float) -> void:
	if is_hurt():
		knockback_component.apply_friction(delta)
	else:
		velocity.x = direction * SPEED

func handle_flip(direction: float) -> void:
	if is_attacking():
		return
	
	if direction > 0.0:
		animated_sprite.flip_h = false
		flip_attack_hitbox(false)
	elif direction < 0.0:
		animated_sprite.flip_h = true
		flip_attack_hitbox(true)

# --- Блок атаки ближнего боя (при добавлении оружия заменяется этот блок) ---

func update_attack_timers(delta: float) -> void:
	if _attack_cooldown_timer > 0.0:
		_attack_cooldown_timer = maxf(0.0, _attack_cooldown_timer - delta)
	
	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		if _attack_timer == 0.0:
			stop_attack()

func handle_attack() -> void:
	if Input.is_action_just_pressed("attack") and _attack_cooldown_timer <= 0.0 and not is_attacking():
		start_attack()

func start_attack() -> void:
	_attack_timer = attack_duration
	_attack_cooldown_timer = attack_cooldown
	attack_hitbox.set_active(true)
	if attack_sound != null:
		attack_sound.play()

func stop_attack() -> void:
	_attack_timer = 0.0
	attack_hitbox.set_active(false)

func flip_attack_hitbox(look_left: bool) -> void:
	if look_left:
		attack_hitbox.scale.x = -absf(attack_hitbox.scale.x)
	else:
		attack_hitbox.scale.x = absf(attack_hitbox.scale.x)

func is_attacking() -> bool:
	return _attack_timer > 0.0

# --- Получение урона, мигание и состояния ---

func is_hurt() -> bool:
	return knockback_component != null and knockback_component.is_active

func update_state(direction: float) -> void:
	if is_hurt():
		current_state = State.HURT
	elif is_attacking():
		current_state = State.ATTACK
	elif is_on_floor():
		if direction == 0.0:
			current_state = State.IDLE
		else:
			current_state = State.RUN
	else:
		if velocity.y < 0.0:
			current_state = State.JUMP
		else:
			current_state = State.FALL

func play_animation() -> void:
	match current_state:
		State.IDLE:
			animated_sprite.play("idle")
		State.RUN:
			animated_sprite.play("run")
		State.JUMP:
			animated_sprite.play("jump")
		State.FALL:
			animated_sprite.play("fall")
		State.ATTACK:
			animated_sprite.play("attack")
		State.HURT:
			animated_sprite.play("hit")

func _init_score_heal_threshold() -> void:
	if score_per_heal <= 0:
		return
	_next_heal_score = ((GameManager.player_data.score / score_per_heal) + 1) * score_per_heal

func _on_health_changed(current_health: int, max_health: int) -> void:
	GameManager.player_data.update_health(current_health, max_health)

func _on_score_changed(total_score: int) -> void:
	if score_per_heal <= 0 or health_component.current_health <= HealthComponent.MIN_HEALTH:
		return
	
	while total_score >= _next_heal_score:
		_next_heal_score += score_per_heal
		health_component.set_health(health_component.current_health + score_heal_amount)

func _on_hurtbox_hit_received(_knockback: Vector2) -> void:
	stop_attack()
	if hurt_sound != null:
		hurt_sound.play()
	play_hit_flash()

func play_hit_flash() -> void:
	if _hit_tween != null and _hit_tween.is_running():
		_hit_tween.kill()
	
	animated_sprite.modulate.a = FULL_ALPHA
	if hit_flash_interval <= 0.0 or health_component.invincibility_duration <= 0.0:
		return
	
	var flash_count: int = maxi(1, int(health_component.invincibility_duration / hit_flash_interval))
	var half_step: float = hit_flash_interval * HALF_INTERVAL_FACTOR
	
	_hit_tween = create_tween()
	_hit_tween.set_loops(flash_count)
	_hit_tween.tween_property(animated_sprite, "modulate:a", hit_flash_alpha, half_step)
	_hit_tween.tween_property(animated_sprite, "modulate:a", FULL_ALPHA, half_step)

func _on_died() -> void:
	GameManager.restart_after_death()
