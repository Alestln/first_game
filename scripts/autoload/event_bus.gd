extends Node

# Чистая Шина Событий («Радиостанция»): только глобальные сигналы, без переменных и логики.

# --- Данные игрока и интерфейс ---
@warning_ignore("unused_signal")
signal coins_changed(total_coins: int)

@warning_ignore("unused_signal")
signal score_changed(total_score: int)

@warning_ignore("unused_signal")
signal player_health_changed(current_health: int, max_health: int)

# --- Игровой цикл и экраны ---
@warning_ignore("unused_signal")
signal game_over_triggered

@warning_ignore("unused_signal")
signal game_won
