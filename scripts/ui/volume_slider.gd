extends HBoxContainer

const MIN_LINEAR_VOLUME: float = 0.0
const MAX_LINEAR_VOLUME: float = 1.0
const SLIDER_STEP: float = 0.01
const MUTE_THRESHOLD: float = 0.001
const PERCENT_MULTIPLIER: int = 100

@export var bus_name: String = "Master"
@export var title_text: String = "Общая громкость"
@export var preview_stream: AudioStream
@export var title_label: Label
@export var slider: HSlider
@export var percent_label: Label
@export var preview_player: AudioStreamPlayer

var _bus_index: int = -1

func _ready() -> void:
	assert(title_label != null, "%s: 'title_label' обязателен для работы!" % name)
	assert(slider != null, "%s: 'slider' обязателен для работы!" % name)
	assert(percent_label != null, "%s: 'percent_label' обязателен для работы!" % name)
	
	_bus_index = AudioServer.get_bus_index(bus_name)
	assert(_bus_index != -1, "%s: аудио-шина '%s' не найдена в AudioBusLayout!" % [name, bus_name])
	
	title_label.text = title_text
	slider.min_value = MIN_LINEAR_VOLUME
	slider.max_value = MAX_LINEAR_VOLUME
	slider.step = SLIDER_STEP
	
	var current_linear: float = 0.0
	if not AudioServer.is_bus_mute(_bus_index):
		current_linear = clampf(db_to_linear(AudioServer.get_bus_volume_db(_bus_index)), MIN_LINEAR_VOLUME, MAX_LINEAR_VOLUME)
	
	slider.set_value_no_signal(current_linear)
	_update_percent_text(current_linear)
	
	slider.value_changed.connect(_on_slider_value_changed)
	slider.drag_ended.connect(_on_slider_drag_ended)
	
	if preview_player != null:
		preview_player.bus = bus_name

func _on_slider_value_changed(linear_value: float) -> void:
	var is_muted: bool = linear_value <= MUTE_THRESHOLD
	AudioServer.set_bus_mute(_bus_index, is_muted)
	if not is_muted:
		AudioServer.set_bus_volume_db(_bus_index, linear_to_db(linear_value))
	_update_percent_text(linear_value)

func _on_slider_drag_ended(value_changed_flag: bool) -> void:
	if value_changed_flag and preview_player != null and preview_stream != null:
		preview_player.stream = preview_stream
		preview_player.play()

func _update_percent_text(linear_value: float) -> void:
	var percent: int = roundi(linear_value * PERCENT_MULTIPLIER)
	percent_label.text = "%d%%" % percent
