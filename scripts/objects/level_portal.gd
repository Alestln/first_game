extends Area2D

const LOCKED_ALPHA: float = 0.45
const UNLOCKED_ALPHA: float = 1.0
const ENTER_PROMPT: String = "[E] Войти"

@export_file("*.tscn") var next_scene_path: String
@export var is_final_portal: bool = false
@export var required_coins: int = 5
@export var enter_sound: AudioStream
@export var animated_sprite: AnimatedSprite2D
@export var hint_label: Label

var _initial_coins: int = 0
var _is_unlocked: bool = false
var _is_player_inside: bool = false
var _is_entering: bool = false

func _ready() -> void:
	assert(is_final_portal or next_scene_path != "", "%s: укажите 'next_scene_path' или включите 'is_final_portal'!" % name)
	
	_initial_coins = GameManager.player_data.coins
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.coins_changed.connect(_on_coins_changed)
	_update_portal_visuals()

func _process(_delta: float) -> void:
	if _is_player_inside and _is_unlocked and not _is_entering:
		if Input.is_action_just_pressed("interact"):
			_enter_portal()

func _enter_portal() -> void:
	_is_entering = true
	AudioManager.play_global_sfx(enter_sound)
	if is_final_portal:
		GameManager.finish_game()
	else:
		GameManager.change_level(next_scene_path)

func _on_coins_changed(_total_coins: int) -> void:
	_update_portal_visuals()

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_is_player_inside = true
		_update_portal_visuals()

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_is_player_inside = false
		_update_portal_visuals()

func _update_portal_visuals() -> void:
	var collected_on_level: int = maxi(0, GameManager.player_data.coins - _initial_coins)
	_is_unlocked = collected_on_level >= required_coins
	
	if animated_sprite != null:
		animated_sprite.modulate.a = UNLOCKED_ALPHA if _is_unlocked else LOCKED_ALPHA
	
	if hint_label != null:
		if not _is_unlocked:
			hint_label.visible = true
			hint_label.text = "Монет: %d/%d" % [collected_on_level, required_coins]
		elif _is_player_inside:
			hint_label.visible = true
			hint_label.text = ENTER_PROMPT
		else:
			hint_label.visible = false
