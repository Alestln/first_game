extends Label

@export var prefix: String = "Очки: "

func _ready() -> void:
	EventBus.score_changed.connect(_on_score_changed)
	_on_score_changed(GameManager.player_data.score)

func _on_score_changed(total_score: int) -> void:
	text = prefix + str(total_score)
