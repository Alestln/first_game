extends Control

@export var toggle_button: BaseButton
@export var resume_button: BaseButton
@export var restart_button: BaseButton
@export var audio_button: BaseButton
@export var main_menu_button: BaseButton
@export var pause_card: Control
@export var audio_settings: Control

func _ready() -> void:
	assert(resume_button != null, "%s: 'resume_button' обязателен для работы!" % name)
	assert(restart_button != null, "%s: 'restart_button' обязателен для работы!" % name)
	assert(audio_button != null, "%s: 'audio_button' обязателен для работы!" % name)
	assert(main_menu_button != null, "%s: 'main_menu_button' обязателен для работы!" % name)
	assert(audio_settings != null, "%s: 'audio_settings' обязателен для работы!" % name)
	
	visible = false
	if toggle_button != null:
		toggle_button.pressed.connect(toggle_pause)
	
	resume_button.pressed.connect(close_pause)
	restart_button.pressed.connect(_on_restart_pressed)
	audio_button.pressed.connect(_on_audio_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	audio_settings.closed.connect(_on_audio_settings_closed)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if GameManager.is_run_ended or SceneTransition.is_transitioning:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if GameManager.is_run_ended or SceneTransition.is_transitioning:
		return
	if visible:
		close_pause()
	else:
		open_pause()

func open_pause() -> void:
	visible = true
	if pause_card != null:
		pause_card.visible = true
	audio_settings.visible = false
	get_tree().paused = true

func close_pause() -> void:
	audio_settings.visible = false
	visible = false
	get_tree().paused = false

func _on_restart_pressed() -> void:
	GameManager.restart_level()

func _on_audio_pressed() -> void:
	if pause_card != null:
		pause_card.visible = false
	audio_settings.open_panel()

func _on_audio_settings_closed() -> void:
	if pause_card != null:
		pause_card.visible = true

func _on_main_menu_pressed() -> void:
	GameManager.return_to_main_menu()
