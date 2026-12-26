extends Node

const QUIT_FLUSH_DELAY: float = 0.15

@export var player_data: PlayerData = PlayerData.new()

var _checkpoint_player_data: PlayerData
var _is_finishing: bool = false

func _ready() -> void:
	save_checkpoint()

func save_checkpoint() -> void:
	_checkpoint_player_data = player_data.duplicate(true) as PlayerData

func restart_after_death() -> void:
	player_data = _checkpoint_player_data.duplicate(true) as PlayerData
	player_data.restore_full_health()
	player_data.broadcast_all()
	get_tree().call_deferred("reload_current_scene")

func change_level(next_scene_path: String) -> void:
	assert(next_scene_path != "", "GameManager: путь к следующей сцене пуст!")
	save_checkpoint()
	get_tree().call_deferred("change_scene_to_file", next_scene_path)

func finish_game() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	
	print("========================================")
	print("ПОБЕДА! Игра успешно пройдена!")
	print("Собрано монет: %d | Набрано очков: %d" % [player_data.coins, player_data.score])
	print("========================================")
	
	await get_tree().create_timer(QUIT_FLUSH_DELAY).timeout
	get_tree().quit()
