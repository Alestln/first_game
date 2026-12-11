class_name Hurtbox
extends Area2D

signal hit_received(knockback: Vector2)

@export var health_component: HealthComponent

func take_hit(damage: int, knockback: Vector2) -> void:
	if health_component != null:
		if not health_component.take_damage(damage):
			return
	
	hit_received.emit(knockback)
