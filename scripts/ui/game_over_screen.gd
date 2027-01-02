extends Control

@export var stats_label: Label
@export var retry_button: BaseButton
@export var main_menu_button: BaseButton

func _ready() -> void:
	assert(stats_label != null, "%s: 'stats_label' обязателен для работы!" % name)
	assert(retry_button != null, "%s: 'retry_button' обязателен для работы!" % name)
	assert(main_menu_button != null, "%s: 'main_menu_button' обязателен для работы!" % name)
	
	visible = false
	EventBus.game_over_triggered.connect(_on_game_over_triggered)
	retry_button.pressed.connect(_on_retry_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _on_game_over_triggered() -> void:
	var data: PlayerData = GameManager.player_data
	stats_label.text = "Монеты: %d  |  Очки: %d" % [data.coins, data.score]
	visible = true
	get_tree().paused = true

func _on_retry_pressed() -> void:
	GameManager.restart_level()

func _on_main_menu_pressed() -> void:
	GameManager.return_to_main_menu()
