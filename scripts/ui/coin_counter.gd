extends Label

func _ready() -> void:
	EventBus.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(GameManager.player_data.coins)

func _on_coins_changed(total_coins: int) -> void:
	text = str(total_coins)
