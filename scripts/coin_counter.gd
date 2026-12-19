extends Label

func _ready() -> void:
	GameManager.coin_collected.connect(_on_coin_collected)
	_on_coin_collected(GameManager.coins)

func _on_coin_collected(total_coins: int) -> void:
	text = str(total_coins)
