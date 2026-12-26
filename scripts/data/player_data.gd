class_name PlayerData
extends Resource

const MIN_VALUE: int = 0
const MIN_ALIVE_HEALTH: int = 1
const DEFAULT_MAX_HEALTH: int = 5

@export var coins: int = MIN_VALUE
@export var score: int = MIN_VALUE
@export var max_health: int = DEFAULT_MAX_HEALTH
@export var current_health: int = DEFAULT_MAX_HEALTH
@export_storage var is_health_initialized: bool = false

func add_coins(amount: int = 1) -> void:
	assert(amount > 0, "PlayerData: количество монет должно быть больше 0!")
	coins += amount
	EventBus.coins_changed.emit(coins)

func add_score(points: int) -> void:
	assert(points > 0, "PlayerData: количество очков должно быть больше 0!")
	score += points
	EventBus.score_changed.emit(score)

func sync_health(character_max_health: int) -> int:
	assert(character_max_health > 0, "PlayerData: максимальное здоровье должно быть больше 0!")
	max_health = character_max_health
	if not is_health_initialized:
		current_health = max_health
		is_health_initialized = true
	else:
		current_health = clampi(current_health, MIN_ALIVE_HEALTH, max_health)
	
	EventBus.player_health_changed.emit(current_health, max_health)
	return current_health

func update_health(new_health: int, character_max_health: int) -> void:
	max_health = character_max_health
	current_health = clampi(new_health, MIN_VALUE, max_health)
	EventBus.player_health_changed.emit(current_health, max_health)

func restore_full_health() -> void:
	current_health = max_health

func broadcast_all() -> void:
	EventBus.coins_changed.emit(coins)
	EventBus.score_changed.emit(score)
	EventBus.player_health_changed.emit(current_health, max_health)
