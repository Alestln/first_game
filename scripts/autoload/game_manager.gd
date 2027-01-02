extends Node

const FIRST_LEVEL_PATH: String = "res://scenes/levels/world.tscn"
const MAIN_MENU_PATH: String = "res://scenes/ui/main_menu.tscn"

@export var player_data: PlayerData = PlayerData.new()

var _checkpoint_player_data: PlayerData
var _is_run_ended: bool = false

var is_run_ended: bool:
	get:
		return _is_run_ended

func _ready() -> void:
	save_checkpoint()

func save_checkpoint() -> void:
	_checkpoint_player_data = player_data.duplicate(true) as PlayerData

func start_new_game(level_path: String = FIRST_LEVEL_PATH) -> void:
	assert(level_path != "", "GameManager: путь к стартовому уровню пуст!")
	_is_run_ended = false
	player_data = PlayerData.new()
	save_checkpoint()
	SceneTransition.change_scene(level_path)

func restart_level() -> void:
	_is_run_ended = false
	player_data = _checkpoint_player_data.duplicate(true) as PlayerData
	player_data.restore_full_health()
	player_data.broadcast_all()
	SceneTransition.reload_scene()

func change_level(next_scene_path: String) -> void:
	assert(next_scene_path != "", "GameManager: путь к следующей сцене пуст!")
	_is_run_ended = false
	save_checkpoint()
	SceneTransition.change_scene(next_scene_path)

func return_to_main_menu() -> void:
	_is_run_ended = false
	SceneTransition.change_scene(MAIN_MENU_PATH)

func trigger_game_over() -> void:
	if _is_run_ended:
		return
	_is_run_ended = true
	EventBus.game_over_triggered.emit()

func finish_game() -> void:
	if _is_run_ended:
		return
	_is_run_ended = true
	EventBus.game_won.emit()
