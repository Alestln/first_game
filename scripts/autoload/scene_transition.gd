extends CanvasLayer

const TRANSPARENT_ALPHA: float = 0.0
const OPAQUE_ALPHA: float = 1.0

@export var fade_duration: float = 0.3
@export var fade_rect: ColorRect

var _is_transitioning: bool = false

var is_transitioning: bool:
	get:
		return _is_transitioning

func _ready() -> void:
	assert(fade_rect != null, "%s: 'fade_rect' обязателен для работы!" % name)
	fade_rect.modulate.a = TRANSPARENT_ALPHA
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func change_scene(target_scene_path: String) -> void:
	assert(target_scene_path != "", "SceneTransition: путь к сцене не должен быть пустым!")
	if _is_transitioning:
		return
	
	await _begin_transition()
	get_tree().paused = false
	get_tree().change_scene_to_file(target_scene_path)
	await _end_transition()

func reload_scene() -> void:
	if _is_transitioning:
		return
	
	await _begin_transition()
	get_tree().paused = false
	get_tree().reload_current_scene()
	await _end_transition()

func _begin_transition() -> void:
	_is_transitioning = true
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	await _animate_fade(OPAQUE_ALPHA)

func _end_transition() -> void:
	await _animate_fade(TRANSPARENT_ALPHA)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false

func _animate_fade(target_alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fade_rect, "modulate:a", target_alpha, fade_duration)
	await tween.finished
