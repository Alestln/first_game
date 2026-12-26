class_name KnockbackComponent
extends Node

const ZERO_VELOCITY: float = 0.0

@export var body: CharacterBody2D
@export var hurtbox: Hurtbox
@export var knockback_duration: float = 0.25
@export var knockback_friction: float = 600.0

var _knockback_timer: float = 0.0

var is_active: bool:
	get:
		return _knockback_timer > 0.0

func _ready() -> void:
	assert(body != null, "%s: 'body' обязателен для работы!" % name)
	assert(hurtbox != null, "%s: 'hurtbox' обязателен для работы!" % name)
	
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)

func _physics_process(delta: float) -> void:
	if _knockback_timer > 0.0:
		_knockback_timer = maxf(0.0, _knockback_timer - delta)

func apply_friction(delta: float) -> void:
	body.velocity.x = move_toward(body.velocity.x, ZERO_VELOCITY, knockback_friction * delta)

func _on_hurtbox_hit_received(knockback: Vector2) -> void:
	if knockback == Vector2.ZERO:
		return
	
	body.velocity = knockback
	_knockback_timer = knockback_duration
