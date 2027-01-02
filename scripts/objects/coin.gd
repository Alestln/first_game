extends Area2D

@export var coin_value: int = 1
@export var score_value: int = 10
@export var animated_sprite: AnimatedSprite2D
@export var collision_shape: CollisionShape2D
@export var pickup_sound: AudioStreamPlayer2D

var is_collected: bool = false

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not is_collected:
		collect()

func collect() -> void:
	is_collected = true
	collision_shape.set_deferred("disabled", true)
	
	GameManager.player_data.add_coins(coin_value)
	if score_value > 0:
		GameManager.player_data.add_score(score_value)
	
	if pickup_sound != null:
		pickup_sound.play()
	
	animated_sprite.play("collect")
	await animated_sprite.animation_finished
	animated_sprite.visible = false
	
	if pickup_sound != null and pickup_sound.playing:
		await pickup_sound.finished
	queue_free()
