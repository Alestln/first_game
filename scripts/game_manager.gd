extends Node

signal coin_collected(total_coins: int)
signal score_changed(total_score: int)
signal player_health_changed(new_health: int, max_health: int)
signal player_heal_requested(amount: int)

const MIN_VALUE: int = 0
const MIN_ALIVE_HEALTH: int = 1
const DEFAULT_MAX_HEALTH: int = 5
const SCORE_PER_HEAL: int = 200
const HEAL_AMOUNT: int = 1
const QUIT_FLUSH_DELAY: float = 0.15

var coins: int = MIN_VALUE
var score: int = MIN_VALUE
var player_max_health: int = DEFAULT_MAX_HEALTH
var player_health: int = DEFAULT_MAX_HEALTH

var _is_health_initialized: bool = false
var _checkpoint_coins: int = MIN_VALUE
var _checkpoint_score: int = MIN_VALUE
var _next_heal_score: int = SCORE_PER_HEAL
var _checkpoint_next_heal: int = SCORE_PER_HEAL
var _is_finishing: bool = false

func collect_coin(amount: int = 1, score_bonus: int = 0) -> void:
	assert(amount > 0, "GameManager: количество монет должно быть больше 0!")
	coins += amount
	coin_collected.emit(coins)
	if score_bonus > 0:
		add_score(score_bonus)

func add_score(points: int) -> void:
	assert(points > 0, "GameManager: количество очков должно быть больше 0!")
	score += points
	score_changed.emit(score)
	
	while score >= _next_heal_score:
		_next_heal_score += SCORE_PER_HEAL
		player_heal_requested.emit(HEAL_AMOUNT)

func sync_player_health(max_health_value: int) -> int:
	assert(max_health_value > 0, "GameManager: максимальное здоровье должно быть больше 0!")
	player_max_health = max_health_value
	if not _is_health_initialized:
		player_health = player_max_health
		_is_health_initialized = true
	else:
		player_health = clampi(player_health, MIN_ALIVE_HEALTH, player_max_health)
	
	player_health_changed.emit(player_health, player_max_health)
	return player_health

func update_player_health(new_health: int, max_health_value: int) -> void:
	player_max_health = max_health_value
	player_health = clampi(new_health, MIN_VALUE, player_max_health)
	player_health_changed.emit(player_health, player_max_health)

func restart_after_death() -> void:
	coins = _checkpoint_coins
	score = _checkpoint_score
	_next_heal_score = _checkpoint_next_heal
	player_health = player_max_health
	
	coin_collected.emit(coins)
	score_changed.emit(score)
	player_health_changed.emit(player_health, player_max_health)
	get_tree().call_deferred("reload_current_scene")

func change_level(next_scene_path: String) -> void:
	assert(next_scene_path != "", "GameManager: путь к следующей сцене пуст!")
	_checkpoint_coins = coins
	_checkpoint_score = score
	_checkpoint_next_heal = _next_heal_score
	get_tree().call_deferred("change_scene_to_file", next_scene_path)

func finish_game() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	
	print("========================================")
	print("ПОБЕДА! Игра успешно пройдена!")
	print("Собрано монет: %d | Набрано очков: %d" % [coins, score])
	print("========================================")
	
	await get_tree().create_timer(QUIT_FLUSH_DELAY).timeout
	get_tree().quit()
