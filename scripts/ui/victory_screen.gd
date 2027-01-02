extends Control

@export var stats_label: Label
@export var play_again_button: BaseButton
@export var main_menu_button: BaseButton

func _ready() -> void:
	assert(stats_label != null, "%s: 'stats_label' обязателен для работы!" % name)
	assert(play_again_button != null, "%s: 'play_again_button' обязателен для работы!" % name)
	assert(main_menu_button != null, "%s: 'main_menu_button' обязателен для работы!" % name)
	
	visible = false
	EventBus.game_won.connect(_on_game_won)
	play_again_button.pressed.connect(_on_play_again_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _on_game_won() -> void:
	var data: PlayerData = GameManager.player_data
	stats_label.text = "Собрано монет: %d  |  Очки: %d" % [data.coins, data.score]
	visible = true
	get_tree().paused = true

func _on_play_again_pressed() -> void:
	GameManager.start_new_game()

func _on_main_menu_pressed() -> void:
	GameManager.return_to_main_menu()
