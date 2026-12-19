extends Area2D

@export var coin_value: int = 1
@export var score_value: int = 10
@export var animated_sprite: AnimatedSprite2D
@export var collision_shape: CollisionShape2D

var is_collected: bool = false

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not is_collected:
		collect()

func collect() -> void:
	is_collected = true
	collision_shape.set_deferred("disabled", true)
	
	GameManager.collect_coin(coin_value, score_value)
	
	animated_sprite.play("collect")
	await animated_sprite.animation_finished
	queue_free()
