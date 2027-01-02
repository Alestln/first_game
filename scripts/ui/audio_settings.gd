extends Control

@export var toggle_button: BaseButton
@export var close_button: BaseButton

func _ready() -> void:
	visible = false
	if toggle_button != null:
		toggle_button.pressed.connect(toggle_menu)
	if close_button != null:
		close_button.pressed.connect(close_menu)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_menu()
		get_viewport().set_input_as_handled()

func toggle_menu() -> void:
	if visible:
		close_menu()
	else:
		open_menu()

func open_menu() -> void:
	visible = true
	get_tree().paused = true

func close_menu() -> void:
	visible = false
	get_tree().paused = false
