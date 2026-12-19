extends HBoxContainer

@export var full_heart_texture: Texture2D
@export var empty_heart_texture: Texture2D

func _ready() -> void:
	assert(full_heart_texture != null, "%s: 'full_heart_texture' обязателен для работы!" % name)
	assert(empty_heart_texture != null, "%s: 'empty_heart_texture' обязателен для работы!" % name)
	
	_ensure_heart_icons(GameManager.player_max_health)
	GameManager.player_health_changed.connect(_on_health_changed)
	_on_health_changed(GameManager.player_health, GameManager.player_max_health)

func _ensure_heart_icons(max_health: int) -> void:
	while get_child_count() < max_health:
		var heart_icon: TextureRect = TextureRect.new()
		heart_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		add_child(heart_icon)

func _on_health_changed(current_health: int, max_health: int) -> void:
	_ensure_heart_icons(max_health)
	for i: int in range(get_child_count()):
		var heart_icon: TextureRect = get_child(i) as TextureRect
		heart_icon.visible = i < max_health
		if i < current_health:
			heart_icon.texture = full_heart_texture
		else:
			heart_icon.texture = empty_heart_texture
