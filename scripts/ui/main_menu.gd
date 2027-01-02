extends Control

@export_file("*.tscn") var first_level_path: String = GameManager.FIRST_LEVEL_PATH
@export var play_button: BaseButton
@export var audio_button: BaseButton
@export var quit_button: BaseButton
@export var menu_card: Control
@export var audio_settings: Control

func _ready() -> void:
	assert(play_button != null, "%s: 'play_button' обязателен для работы!" % name)
	assert(audio_button != null, "%s: 'audio_button' обязателен для работы!" % name)
	assert(quit_button != null, "%s: 'quit_button' обязателен для работы!" % name)
	assert(audio_settings != null, "%s: 'audio_settings' обязателен для работы!" % name)
	
	get_tree().paused = false
	play_button.pressed.connect(_on_play_pressed)
	audio_button.pressed.connect(_on_audio_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	audio_settings.closed.connect(_on_audio_settings_closed)

func _on_play_pressed() -> void:
	GameManager.start_new_game(first_level_path)

func _on_audio_pressed() -> void:
	if menu_card != null:
		menu_card.visible = false
	audio_settings.open_panel()

func _on_audio_settings_closed() -> void:
	if menu_card != null:
		menu_card.visible = true

func _on_quit_pressed() -> void:
	get_tree().quit()
