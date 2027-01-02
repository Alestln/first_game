extends Control

signal closed

@export var close_button: BaseButton

func _ready() -> void:
	visible = false
	if close_button != null:
		close_button.pressed.connect(close_panel)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_panel()
		get_viewport().set_input_as_handled()

func open_panel() -> void:
	visible = true

func close_panel() -> void:
	visible = false
	closed.emit()
