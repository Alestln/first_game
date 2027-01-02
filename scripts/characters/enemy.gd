class_name Enemy
extends CharacterBody2D

const ZERO_VELOCITY: float = 0.0
const LEFT_DIRECTION: float = -1.0
const RIGHT_DIRECTION: float = 1.0

@export var patrol_speed: float = 75.0
@export var chase_speed: float = 135.0
@export var chase_memory_duration: float = 1.5
@export var turn_deadzone: float = 18.0
@export var attack_windup: float = 0.25
@export var attack_duration: float = 0.2
@export var attack_cooldown: float = 0.55
@export var score_reward: int = 100
@export var start_facing_left: bool = false

@export var animated_sprite: AnimatedSprite2D
@export var sensors: Node2D
@export var wall_ray: RayCast2D
@export var floor_ray: RayCast2D
@export var vision_ray: RayCast2D
@export var attack_ray: RayCast2D
@export var health_component: HealthComponent
@export var hurtbox: Hurtbox
@export var attack_hitbox: Hitbox
@export var knockback_component: KnockbackComponent
@export var health_bar: Control
@export var attack_sound: AudioStreamPlayer2D
@export var hurt_sound: AudioStreamPlayer2D
@export var death_sound: AudioStreamPlayer2D

enum State {
	IDLE,
	PATROL,
	CHASE,
	WINDUP,
	ATTACK,
	HURT,
	DEAD
}

var current_state: State = State.PATROL
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

var _facing_direction: float = RIGHT_DIRECTION
var _target_player: Player = null
var _chase_timer: float = 0.0
var _windup_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_cooldown_timer: float = 0.0
var _is_dead: bool = false

func _ready() -> void:
	assert(animated_sprite != null, "%s: 'animated_sprite' обязателен для работы!" % name)
	assert(sensors != null, "%s: 'sensors' обязателен для работы!" % name)
	assert(wall_ray != null, "%s: 'wall_ray' обязателен для работы!" % name)
	assert(floor_ray != null, "%s: 'floor_ray' обязателен для работы!" % name)
	assert(vision_ray != null, "%s: 'vision_ray' обязателен для работы!" % name)
	assert(attack_ray != null, "%s: 'attack_ray' обязателен для работы!" % name)
	assert(health_component != null, "%s: 'health_component' обязателен для работы!" % name)
	assert(hurtbox != null, "%s: 'hurtbox' обязателен для работы!" % name)
	assert(attack_hitbox != null, "%s: 'attack_hitbox' обязателен для работы!" % name)
	
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)
	health_component.died.connect(_on_died)
	
	var initial_direction: float = LEFT_DIRECTION if start_facing_left else RIGHT_DIRECTION
	_facing_direction = initial_direction
	_apply_facing_direction()

func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	
	if _is_dead:
		if is_hurt():
			knockback_component.apply_friction(delta)
		else:
			velocity.x = ZERO_VELOCITY
		move_and_slide()
		return
	
	update_timers(delta)
	update_vision()
	
	if is_hurt():
		knockback_component.apply_friction(delta)
	elif is_attacking():
		velocity.x = ZERO_VELOCITY
	elif is_chasing():
		process_chase()
	else:
		process_patrol()
	
	move_and_slide()
	update_state()
	play_animation()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

# --- Патрулирование и датчики RayCast2D ---

func process_patrol() -> void:
	if is_obstacle_ahead():
		set_facing_direction(-_facing_direction)
		if is_obstacle_ahead():
			velocity.x = ZERO_VELOCITY
			return
	
	velocity.x = _facing_direction * patrol_speed

func is_obstacle_ahead() -> bool:
	if wall_ray.is_colliding():
		return true
	if is_on_floor() and not floor_ray.is_colliding():
		return true
	return false

func set_facing_direction(new_direction: float) -> void:
	if _facing_direction == new_direction:
		return
	
	_facing_direction = new_direction
	_apply_facing_direction()
	wall_ray.force_raycast_update()
	floor_ray.force_raycast_update()
	vision_ray.force_raycast_update()
	attack_ray.force_raycast_update()

func _apply_facing_direction() -> void:
	var look_left: bool = _facing_direction < 0.0
	animated_sprite.flip_h = look_left
	if look_left:
		sensors.scale.x = -absf(sensors.scale.x)
		attack_hitbox.scale.x = -absf(attack_hitbox.scale.x)
	else:
		sensors.scale.x = absf(sensors.scale.x)
		attack_hitbox.scale.x = absf(attack_hitbox.scale.x)

# --- Зрение и погоня за игроком ---

func update_vision() -> void:
	if vision_ray.is_colliding() and vision_ray.get_collider() is Player:
		_target_player = vision_ray.get_collider() as Player
		_chase_timer = chase_memory_duration

func is_chasing() -> bool:
	return _chase_timer > 0.0 and is_instance_valid(_target_player)

func process_chase() -> void:
	if attack_ray.is_colliding():
		velocity.x = ZERO_VELOCITY
		if _attack_cooldown_timer <= 0.0:
			start_attack()
		return
	
	var delta_x: float = _target_player.global_position.x - global_position.x
	if absf(delta_x) <= turn_deadzone:
		velocity.x = ZERO_VELOCITY
		return
	
	if delta_x < 0.0:
		set_facing_direction(LEFT_DIRECTION)
	else:
		set_facing_direction(RIGHT_DIRECTION)
	
	if attack_ray.is_colliding():
		velocity.x = ZERO_VELOCITY
		if _attack_cooldown_timer <= 0.0:
			start_attack()
		return
	
	if is_obstacle_ahead():
		velocity.x = ZERO_VELOCITY
		return
	
	velocity.x = _facing_direction * chase_speed

# --- Остановка рядом с игроком и удар с замахом ---

func update_timers(delta: float) -> void:
	if _chase_timer > 0.0:
		_chase_timer = maxf(0.0, _chase_timer - delta)
	
	if _attack_cooldown_timer > 0.0:
		_attack_cooldown_timer = maxf(0.0, _attack_cooldown_timer - delta)
	
	if _windup_timer > 0.0:
		_windup_timer = maxf(0.0, _windup_timer - delta)
		if _windup_timer == 0.0:
			perform_strike()
	elif _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		if _attack_timer == 0.0:
			finish_strike()

func start_attack() -> void:
	_windup_timer = attack_windup
	velocity.x = ZERO_VELOCITY

func perform_strike() -> void:
	_attack_timer = attack_duration
	attack_hitbox.set_active(true)
	if attack_sound != null:
		attack_sound.play()

func finish_strike() -> void:
	_attack_timer = 0.0
	attack_hitbox.set_active(false)
	_attack_cooldown_timer = attack_cooldown

func cancel_attack() -> void:
	_windup_timer = 0.0
	_attack_timer = 0.0
	attack_hitbox.set_active(false)

func is_attacking() -> bool:
	return _windup_timer > 0.0 or _attack_timer > 0.0

# --- Получение урона, состояния и гибель ---

func is_hurt() -> bool:
	return knockback_component != null and knockback_component.is_active

func update_state() -> void:
	if _is_dead:
		current_state = State.DEAD
	elif is_hurt():
		current_state = State.HURT
	elif _windup_timer > 0.0:
		current_state = State.WINDUP
	elif _attack_timer > 0.0:
		current_state = State.ATTACK
	elif absf(velocity.x) == 0.0:
		current_state = State.IDLE
	elif is_chasing():
		current_state = State.CHASE
	else:
		current_state = State.PATROL

func play_animation() -> void:
	match current_state:
		State.IDLE:
			animated_sprite.play("idle")
		State.PATROL, State.CHASE:
			animated_sprite.play("run")
		State.WINDUP:
			animated_sprite.play("windup")
		State.ATTACK:
			animated_sprite.play("attack")
		State.HURT:
			animated_sprite.play("hit")
		State.DEAD:
			animated_sprite.play("death")

func _on_hurtbox_hit_received(knockback: Vector2) -> void:
	cancel_attack()
	if _is_dead:
		return
	
	if hurt_sound != null:
		hurt_sound.play()
	
	if knockback.x > 0.0:
		set_facing_direction(LEFT_DIRECTION)
	elif knockback.x < 0.0:
		set_facing_direction(RIGHT_DIRECTION)

func _on_died() -> void:
	_is_dead = true
	current_state = State.DEAD
	cancel_attack()
	hurtbox.set_deferred("monitorable", false)
	if health_bar != null:
		health_bar.visible = false
	if score_reward > 0:
		GameManager.player_data.add_score(score_reward)
	
	if death_sound != null:
		death_sound.play()
	
	animated_sprite.play("death")
	await animated_sprite.animation_finished
	animated_sprite.visible = false
	
	if death_sound != null and death_sound.playing:
		await death_sound.finished
	queue_free()
