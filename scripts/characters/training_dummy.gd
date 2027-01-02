class_name TrainingDummy
extends CharacterBody2D

const ZERO_VELOCITY: float = 0.0

@export var score_reward: int = 50
@export var animated_sprite: AnimatedSprite2D
@export var health_component: HealthComponent
@export var hurtbox: Hurtbox
@export var hitbox: Hitbox
@export var knockback_component: KnockbackComponent
@export var hurt_sound: AudioStreamPlayer2D
@export var destroy_sound: AudioStreamPlayer2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _is_destroyed: bool = false

func _ready() -> void:
	assert(animated_sprite != null, "%s: 'animated_sprite' обязателен для работы!" % name)
	assert(health_component != null, "%s: 'health_component' обязателен для работы!" % name)
	assert(hurtbox != null, "%s: 'hurtbox' обязателен для работы!" % name)
	assert(hitbox != null, "%s: 'hitbox' обязателен для работы!" % name)
	
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)
	health_component.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if is_knocked_back():
		knockback_component.apply_friction(delta)
	else:
		velocity.x = ZERO_VELOCITY
	
	move_and_slide()
	
	if not _is_destroyed:
		if is_knocked_back():
			animated_sprite.play("hit")
		else:
			animated_sprite.play("idle")

func is_knocked_back() -> bool:
	return knockback_component != null and knockback_component.is_active

func _on_hurtbox_hit_received(_knockback: Vector2) -> void:
	if not _is_destroyed and hurt_sound != null:
		hurt_sound.play()

func _on_died() -> void:
	_is_destroyed = true
	hitbox.set_active(false)
	hurtbox.set_deferred("monitorable", false)
	if score_reward > 0:
		GameManager.player_data.add_score(score_reward)
	
	if destroy_sound != null:
		destroy_sound.play()
	
	animated_sprite.play("destroy")
	await animated_sprite.animation_finished
	animated_sprite.visible = false
	
	if destroy_sound != null and destroy_sound.playing:
		await destroy_sound.finished
	queue_free()
