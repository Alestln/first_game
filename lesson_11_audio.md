# 🎧 Методический план занятия №11: «Звуковой дизайн: фоновая музыка, пространственные звуки (AudioStreamPlayer2D), аудио-шины (AudioBus) и настройка громкости»

**Формат:** Итеративный пошаговый LiveCode для детей (10–15 лет) с простыми жизненными и игровыми аналогиями — *«услышали проблему в игре ➔ разобрали идею на пальцах ➔ настроили узел / написали маленький кусочек кода ➔ сразу нажали `F5` и послушали в наушниках!»*  
**Продолжительность:** 90 минут (1.5 часа)  
**Движок:** Godot 4.3+ (2D Platformer)  
**Ветка проекта:** `feature/add-sound-design`  
**Золотая схема объяснения каждой механики на уроке:**  
`1. Зачем нам это нужно (какую проблему решаем)?` ➔ `2. Какие узлы и переменные создаём и для чего?` ➔ `3. Алгоритм простыми словами` ➔ `4. Что меняем в проекте и живой тест в F5!`

---

## 🧭 Подготовка преподавателя перед стартом

1. **Проверьте звук на проекторе / колонках (а детям желательно надеть наушники!):** на Шаге 3 дети будут вживую слушать **стерео-панораму** (как гул портала и удары гоблина перетекают из правого наушника в левый при прыжке через объект!).
2. **Быстрый запуск без заставки:** в сцене `scenes/levels/world.tscn` у узла `IntroPath` проверьте галочку **`Skip Intro = true`**.
3. **Готовые аудио-ассеты проекта (`res://assets/audio/`):**
   - **Музыка (`assets/audio/music/`):** `adventure_theme.wav` — бодрая 16-битная мелодия приключения (бесшовный цикл `Loop Mode = Forward`).
   - **Звуковые эффекты (`assets/audio/sfx/`):**
     - Герой: `jump.wav` (прыжок), `attack_swing.wav` (взмах в бою), `player_hurt.wav` (получение урона).
     - Объекты мира: `coin_pickup.wav` (звон монетки), `portal_hum.wav` (бесшовный магический гул портала для демонстрации 2D-звука!), `portal_enter.wav` (телепортация).
     - Враги и мишени: `dummy_hit.wav` (глухой стук по дереву), `dummy_destroy.wav` (разлёт щепок), `enemy_hit.wav` (попадание по гоблину), `enemy_death.wav` (исчезновение гоблина).

---

## ⏱️ Тайминг занятия (90 минут — итеративно, шаг за шагом)

- **00:00 – 00:14 (14 мин) — Шаг 1.** Зачем игре микшерный пульт? Что такое `AudioBus` и децибелы (`dB`) простыми словами. Настраиваем шины `Master`, `Music` и `SFX` во вкладке `Audio`.
- **00:14 – 00:28 (14 мин) — Шаг 2.** Фоновая музыка без обрывов: почему музыка внутри уровня ломается при смерти, зачем `.wav`-файлу `Loop Mode = Forward` и как создать вечный `AudioManager` в `Autoload` ➔ тест в `F5`!
- **00:28 – 00:50 (22 мин) — Шаг 3.** Пространственный 2D-звук (`AudioStreamPlayer2D`) и «уши героя» (`AudioListener2D`): гудящий портал с радиусом слышимости `Max Distance` + звон монетки без обрыва на `queue_free()` ➔ тест в наушниках в `F5`!
- **00:50 – 01:06 (16 мин) — Шаг 4.** Оживляем боевую систему и побеждаем «эффект робота» с помощью `AudioStreamRandomizer` (`Random Pitch`): озвучиваем героя, манекена и гоблинов ➔ бой в `F5`!
- **01:06 – 01:25 (19 мин) — Шаг 5.** Меню настройки громкости мышкой и по клавише `Esc`: переводим проценты ползунка `0..1` в децибелы (`linear_to_db`), собираем универсальный `VolumeSlider` и окно `AudioSettings` ➔ финальный тест в `F5`!
- **01:25 – 01:30 (5 мин) — Шаг 6.** Итоги занятия, шпаргалка частых детских ошибок и идея на домашнее задание.

---

## 🎚️ Шаг 1 (00:00 – 00:14). Аудио-шины (`AudioBus`) и децибелы: пульт звукорежиссёра

### 1.1. Зачем нам аудио-шины, если можно просто включить звук?

> **Слова преподавателя:**  
> *«Ребята, представьте, что вы запустили наш платформер или выключили звук в *Minecraft* или *Brawl Stars*. Без звука даже самый красивый удар меча ощущается как удар поролоновой подушкой по воздуху! Звук даёт игроку `50%` ощущения удара и опасности: вы ещё не увидели крипера за спиной, но уже услышали его шипение справа!  
> Но прежде чем вешать динамики на героя и гоблинов, подумайте: скоро в нашей игре будет **100 разных звуков** — музыка, монетки, прыжки, удары, гоблины, порталы.  
> А теперь игрок заходит в настройки и говорит: *"Хочу сделать музыку потише, а шаги и удары врагов оставить громкими!"*.  
> Неужели нам придётся писать цикл, который бегает по всем 100 объектам на всех уровнях и меняет громкость каждому динамику вручную?!»*

#### 🎛️ Аналогия из жизни — Микшерный пульт диджея (или трубы с кранами)
Во всех настоящих играх (*Minecraft*, *Counter-Strike 2*, *Genshin Impact*, *Hollow Knight*) звуки никогда не летят в наушники напрямую «кто во что горазд» — они текут по специальным каналам, которые называются **Аудио-шины (`AudioBus`)**:
1. Все мелодии уровней мы направим в канал-трубу **`Music` (Музыка)**.
2. Все короткие звуки мира (прыжки, удары, звон монет, гул портала) мы направим в канал-трубу **`SFX`** *(от англ. Sound Effects — звуковые эффекты)*.
3. А обе эти трубы (`Music` и `SFX`) впадают в главную финальную трубу **`Master` (Общая громкость)**, которая идёт прямо в ваши наушники!

```mermaid
flowchart LR
    BGM["🎵 Фоновая музыка"] --> BusMusic["🎚️ Шина Music\n(Кран музыки)"]
    Coin["🪙 Монетки и Портал"] --> BusSFX["🎚️ Шина SFX\n(Кран эффектов)"]
    Combat["⚔️ Прыжки, Меч, Гоблины"] --> BusSFX
    BusMusic --> BusMaster["🔊 Главная шина Master\n(Общий кран громкости)"]
    BusSFX --> BusMaster
    BusMaster --> Ears["🎧 Наушники игрока"]
```

- Хотим убавить только музыку? Прикручиваем один кран **`Music`**!
- Хотим приглушить всю игру разом? Прикручиваем главный кран **`Master`**!

---

### 1.2. Что за странные числа `dB` (децибелы) на пульте и почему `0` — это максимум?!

> **Обязательно объясняем детям на пальцах (иначе `0 dB` взрывает мозг новичкам!):**  
> *«Откройте в самом низу редактора Godot вкладку **`Аудио` (`Audio`)**. Посмотрите на столбик `Master`: на ползунке написано **`0.0 dB`**!  
> Многие ребята думают: "Раз написано `0`, значит звук выключен, давай подвинем вверх на `+24`!" — и тут колонки начинают страшно хрипеть и орать! Почему?!»*

- В звукорежиссуре громкость измеряется не в процентах от `0` до `100`, а в **децибелах (`dB`)** — это **изменение относительно оригинальной записи**:
  - **`0.0 dB`** — это **`100%` чистой оригинальной громкости** файла (ни тише, ни громче!).
  - **Отрицательные числа (`-6 dB`, `-15 dB`, `-40 dB`)** — делаем звук **тише** (`-6 dB` — примерно в два раза тише по амплитуде, а `-80 dB` — полная тишина!).
  - **Положительные числа (`+6 dB` и выше)** — искусственное переусиление выше оригинала (из-за него звук искажается и хрипит, поэтому выше `0 dB` ползунок почти никогда не поднимают!).

---

### 1.3. Практика: создаём шины `Music` и `SFX` в редакторе

1. В нижней панели редактора открываем вкладку **`Аудио` (`Audio`)**.
2. Нажимаем кнопку **`Добавить шину` (`Add Bus`)** два раза:
   - Первую новую шину переименовываем в **`Music`** (проверяем, что в выпадающем списке внизу шины указан выход `Master`). Опускаем её ползунок чуть ниже, на **`-4.0 dB`** — *чтобы фоновая музыка звучала мягче и никогда не заглушала сочные удары меча и звон монет!*
   - Вторую новую шину переименовываем в **`SFX`** (выход тоже `Master`, громкость `0.0 dB`).
3. Нажимаем **`Сохранить как...` (`Save As`)** и сохраняем раскладку шин в корень проекта под стандартным именем **`res://default_bus_layout.tres`** (именно этот файл Godot автоматически загружает при старте игры).

---

## 🎵 Шаг 2 (00:14 – 00:28). Фоновая музыка без обрывов (`AudioManager` в `Autoload`)

### 2.1. Какую проблему решаем и зачем музыке отдельный Синглтон?

> **Вопрос классу на повторение Занятия 9:**  
> *«Ребята, что произойдёт, если мы просто положим узел проигрывателя музыки внутрь сцены нашего первого уровня `world.tscn`?»*  
> **Ответ детей:**  
> 1. Когда игрок упадёт на шипы и сцена перезагрузится — музыка резко оборвётся на полуслове и начнёт играть с первой секунды!  
> 2. Когда игрок перейдёт через портал на `level_2.tscn` — старая сцена удалится вместе с музыкой!

**И при этом вспоминаем правило чистоты архитектуры:** мы **НЕ сваливаем** музыку внутрь `GameManager`! Для глобального звука создадим крошечную аккуратную сцену-синглтон **`AudioManager`** (`scenes/autoload/audio_manager.tscn`).

---

### 2.2. Настраиваем зацикливание `.wav` и собираем `AudioManager`

1. **Важная тонкость Godot 4 для `.wav`-файлов (показываем вживую!):**
   - Кликаем в панели `FileSystem` по файлу `res://assets/audio/music/adventure_theme.wav`.
   - Переходим в левую верхнюю вкладку **`Импорт` (`Import`)**: по умолчанию у `.wav`-файлов стоит `Loop Mode = Disabled` (сыграет 12 секунд и замолчит!).
   - Переключаем **`Edit ➔ Loop Mode`** в значение **`Forward`** и нажимаем кнопку **`Переимпортировать` (`Reimport`)**! *(То же самое проверяем у `res://assets/audio/sfx/portal_hum.wav` — гул портала тоже должен крутиться бесконечно!).*

2. **Собираем сцену `res://scenes/autoload/audio_manager.tscn`:**
   - Корневой узел: **`Node`**, называем **`AudioManager`**.
   - В Инспекторе у `AudioManager` сразу ставим **`Process ➔ Mode = Always`**!  
     *(Обязательно объясняем детям зачем: в конце урока мы сделаем меню настроек звука по клавише `Esc`, которое ставит игру на паузу. Если не поставить `Mode = Always`, на паузе музыка замолчит, и игрок не услышит, как он регулирует ползунок громкости музыки!).*
   - Добавляем два дочерних узла **`AudioStreamPlayer`** *(обратите внимание: обычный **белый** значок без `2D` — музыка звучит одинаково в обоих наушниках вне зависимости от координат героя!)*:
     1. **`MusicPlayer`**: в `Stream` перетаскиваем `adventure_theme.wav`, включаем галочку **`Autoplay = On`**, а в свойстве **`Bus`** выбираем нашу новую шину **`Music`**!
     2. **`GlobalSfxPlayer`**: свойство **`Bus`** переключаем на **`SFX`** *(этот второй плеер пригодится нам для звуков, которые должны дозвучать даже в момент удаления старого уровня — например, звук телепортации в портал!)*.

3. **Пишем компактный скрипт `res://scripts/autoload/audio_manager.gd`:**
   - **📦 Какие переменные нужны?**
     - `@export var music_player: AudioStreamPlayer` и `@export var global_sfx_player: AudioStreamPlayer`.
   - **🧠 Алгоритм простыми словами:**
     - `play_music(stream)`: если новый уровень попросит включить трек (например, музыку босса), проверяем — если этот же трек **уже играет**, ничего не перезапускаем (пусть играет дальше без шва!), а если трек другой — переключаем пластинку!
     - `play_global_sfx(stream)`: проигрывает звук поверх смены сцен.
     - Подписка `_on_music_finished`: страховка на случай, если кто-то забудет включить `Loop Mode` у нового трека.

```gdscript
extends Node

@export var music_player: AudioStreamPlayer
@export var global_sfx_player: AudioStreamPlayer

func _ready() -> void:
	assert(music_player != null, "%s: 'music_player' обязателен для работы!" % name)
	assert(global_sfx_player != null, "%s: 'global_sfx_player' обязателен для работы!" % name)
	
	music_player.finished.connect(_on_music_finished)

func play_music(stream: AudioStream) -> void:
	if stream == null:
		return
	if music_player.stream == stream and music_player.playing:
		return
	
	music_player.stream = stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_global_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	global_sfx_player.stream = stream
	global_sfx_player.play()

func _on_music_finished() -> void:
	if music_player.stream != null:
		music_player.play()
```

4. Привязываем `MusicPlayer` и `GlobalSfxPlayer` в Инспекторе `audio_manager.tscn`, сохраняем сцену и добавляем **`res://scenes/autoload/audio_manager.tscn`** в **Project Settings ➔ Globals ➔ Autoload** под именем **`AudioManager`**!

> **🎬 Запускаем `F5` и проверяем!**  
> С первых секунд играет приключенческая музыка! Специально прыгаем на шипы до гибели героя — уровень перезапускается, а мелодия продолжает играть ровно с той же ноты без единого щелчка!

---

## 📍 Шаг 3 (00:28 – 00:50). Пространственные звуки (`AudioStreamPlayer2D`) и «уши героя» (`AudioListener2D`)

### 3.1. Чем синий `AudioStreamPlayer2D` отличается от обычного динамика?

> **Объясняем на жизненном примере:**  
> *«Фоновая музыка играет как будто в плеере у вас в голове — куда ни повернись, она звучит одинаково.  
> А теперь представьте, что в конце коридора гудит магический портал, а справа к вам бежит гоблин!  
> Если вы стоите за километр от портала — вы не должны его слышать. Когда вы подходите к порталу слева — он должен гудеть **в правом наушнике**, всё громче и громче! А если вы перепрыгнули портал и встали справа от него — звук должен перетечь **в левый наушник**!  
> Именно это автоматически делает синий узел **`AudioStreamPlayer2D`**!»*

#### 👂 Зачем герою узел «Уши» (`AudioListener2D`)?
- Спросите детей: *«А откуда движок знает, где находятся УШИ нашего игрока?»*
- По умолчанию Godot считает, что «уши» висят ровно в центре экрана камеры (`Camera2D`). Но вспомните нашу финальную комнату-арену `CameraRoom` на первом уровне! Когда герой заходит на арену, камера останавливается в центре комнаты, а сам герой бежит дальше вправо к порталу!
- Если «уши» останутся на застывшей камере позади, портал будет казаться далёким даже тогда, когда герой стоит прямо в нём!
- **Решение за 10 секунд:** открываем сцену игрока `res://scenes/characters/player.tscn`, добавляем внутрь `Player` узел **`AudioListener2D`**, привязываем его через `@export var audio_listener: AudioListener2D` в `player.gd` и в `_ready()` включаем одной командой `audio_listener.make_current()`! Теперь уши прикреплены прямо к нашему герою!

---

### 3.2. Лучшая живая демонстрация 2D-звука — гудящий Портал (`level_portal.tscn`)

1. Открываем сцену портала **`res://scenes/objects/level_portal.tscn`**.
2. Добавляем внутрь `LevelPortal` синий узел **`AudioStreamPlayer2D`** и называем его **`HumSound`**:
   - **`Stream`**: `res://assets/audio/sfx/portal_hum.wav`.
   - **`Autoplay`**: **`On`** (портал тихонько гудит магией сам по себе с момента старта уровня!).
   - **`Max Distance`**: ставим **`360.0` px** *(обратите внимание детей на 2D-окно сцены: вокруг портала появился синий круг радиусом `360` пикселей! За пределами этого круга портал не слышно совсем, а внутри круга звук плавно нарастает к центру!)*.
   - **`Attenuation`** (кривая затухания): ставим **`1.5`** для мягкого реалистичного нарастания громкости.
   - **`Bus`**: обязательно выбираем **`SFX`**!
3. **А как озвучить сам момент телепортации по кнопке `E`?**
   - Когда игрок нажимает `E`, сцена уровня тут же выгружается! Если включить звук входа локальным узлом внутри портала, он оборвётся через миллисекунду.
   - Поэтому в `res://scripts/objects/level_portal.gd` добавляем `@export var enter_sound: AudioStream` (назначаем в Инспекторе `portal_enter.wav`), а в функции `_enter_portal()` передаём его нашему вечному менеджеру:
     ```gdscript
     func _enter_portal() -> void:
     	_is_entering = true
     	AudioManager.play_global_sfx(enter_sound)
     	if is_final_portal:
     		GameManager.finish_game()
     	else:
     		GameManager.change_level(next_scene_path)
     ```

> **🎬 ВАУ-тест в наушниках (`F5`):**  
> Подбегаем к концу карты! На подходе к финальной арене в **правом** наушнике плавно появляется таинственный магический гул. Прыгаем через портал влево-вправо — дети в восторге слышат, как звук переливается из правого уха в левое!

---

### 3.3. Звон монетки и классическая ловушка `queue_free()` (`coin.tscn` / `coin.gd`)

> **Разбираем с детьми самую частую ошибку со звуком в геймдеве:**  
> *«Представьте, что ученик написал в монетке две строчки подряд:  
> `pickup_sound.play()`  
> `queue_free()`  
> Что услышит игрок? **ТИШИНУ!** Почему? Потому что `play()` только даёт команду начать воспроизведение, а следующая строчка `queue_free()` через `0.001` секунды уничтожает монетку **вместе с её динамиком**!»*

1. В сцене **`res://scenes/objects/coin.tscn`** добавляем дочерний узел **`PickupSound` (`AudioStreamPlayer2D`)**:
   - `Stream` = `res://assets/audio/sfx/coin_pickup.wav`, `Max Distance = 500.0`, **`Bus = SFX`**.
2. В скрипте **`res://scripts/objects/coin.gd`**:
   - Добавляем `@export var pickup_sound: AudioStreamPlayer2D` (привязываем в Инспекторе `coin.tscn`).
   - В `collect()` запускаем звук вместе с анимацией сбора, после конца анимации прячем картинку монетки (`animated_sprite.visible = false`) и, если звук вдруг ещё доигрывает, честно ждём его завершения `await pickup_sound.finished` перед `queue_free()`!

```gdscript
func collect() -> void:
	is_collected = true
	collision_shape.set_deferred("disabled", true)
	
	GameManager.player_data.add_coins(coin_value)
	if score_value > 0:
		GameManager.player_data.add_score(score_value)
	
	if pickup_sound != null:
		pickup_sound.play()
	
	animated_sprite.play("collect")
	await animated_sprite.animation_finished
	animated_sprite.visible = false
	
	if pickup_sound != null and pickup_sound.playing:
		await pickup_sound.finished
	queue_free()
```

---

## ⚔️ Шаг 4 (00:50 – 01:06). Боевые звуки и секрет живого звучания (`AudioStreamRandomizer`)

### 4.1. Почему одинаковый звук быстро надоедает («эффект пулемёта»)?

> **Эксперимент для слуха детей:**  
> *«В реальной жизни ударьте карандашом по столу 5 раз подряд. Каждый удар звучит чуточку выше или ниже по тону! А если в игре 50 раз подряд проиграть один и тот же файл взмаха меча с абсолютно одинаковой высотой тона, уши устают за минуту — звук кажется пластиковым и роботизированным!  
> В старых движках для этого писали специальный код случайной высоты тона, а в Godot 4 есть волшебная обёртка прямо в Инспекторе — **`AudioStreamRandomizer`**!»*

#### Как за 15 секунд настроить `AudioStreamRandomizer` в Инспекторе (показываем на герое):
1. Открываем сцену игрока **`res://scenes/characters/player.tscn`**.
2. Чтобы в дереве игрока был идеальный порядок, создаём пустой узел-папку **`Sounds` (`Node2D`)**, а внутрь него добавляем три узла **`AudioStreamPlayer2D`** (у всех трёх сразу ставим **`Bus = SFX`**!):
   - **`JumpSound`**
   - **`AttackSound`**
   - **`HurtSound`**
3. Кликаем на `AttackSound` ➔ в поле **`Stream`** вместо обычного файла выбираем **`Новый AudioStreamRandomizer`**:
   - Раскрываем его: нажимаем `Add Element` в списке `Streams` и выбираем `res://assets/audio/sfx/attack_swing.wav`.
   - Параметр **`Random Pitch`** ставим **`1.12`** (движок при каждом ударе будет случайно менять высоту тона в пределах `±12%`!).
   - Точно так же оборачиваем `jump.wav` (`Random Pitch = 1.08`) для `JumpSound` и `player_hurt.wav` (`Random Pitch = 1.08`) для `HurtSound`!

---

### 4.2. Подключаем звуки в скриптах `Player`, `TrainingDummy` и `Enemy`

1. **Герой (`res://scripts/characters/player.gd`):**
   - Добавляем три ссылки:
     ```gdscript
     @export var jump_sound: AudioStreamPlayer2D
     @export var attack_sound: AudioStreamPlayer2D
     @export var hurt_sound: AudioStreamPlayer2D
     ```
   - Вызываем `.play()` в трёх местах:
     - В `handle_jump()` сразу после `velocity.y = JUMP_VELOCITY`: `if jump_sound != null: jump_sound.play()`
     - В `start_attack()`: `if attack_sound != null: attack_sound.play()`
     - В `_on_hurtbox_hit_received()`: `if hurt_sound != null: hurt_sound.play()`

2. **Тренировочный манекен (`scenes/characters/training_dummy.tscn` и `scripts/characters/training_dummy.gd`):**
   - Добавляем папку `Sounds` (`Node2D`) с двумя `AudioStreamPlayer2D` (`Max Distance = 420.0`, **`Bus = SFX`**):
     - `HurtSound` (`AudioStreamRandomizer` с `dummy_hit.wav`, `Random Pitch = 1.12`)
     - `DestroySound` (`dummy_destroy.wav`)
   - В `training_dummy.gd` добавляем `@export var hurt_sound: AudioStreamPlayer2D` и `@export var destroy_sound: AudioStreamPlayer2D`, подписываемся на `hurtbox.hit_received` (играем стук по дереву), а в `_on_died()` играем треск разлёта щепок (и дожидаемся `await destroy_sound.finished` после скрытия спрайта перед `queue_free()`).

3. **Гоблин (`scenes/characters/enemy.tscn` и `scripts/characters/enemy.gd`):**
   - Добавляем папку `Sounds` (`Node2D`) с тремя `AudioStreamPlayer2D` (**`Max Distance = 420.0`**, **`Bus = SFX`**):
     - `AttackSound` (`AudioStreamRandomizer` с `attack_swing.wav`, `Random Pitch = 1.12`)
     - `HurtSound` (`AudioStreamRandomizer` с `enemy_hit.wav`, `Random Pitch = 1.10`)
     - `DeathSound` (`enemy_death.wav`)
   - *(Обращаем внимание детей на пользу `Max Distance = 420.0` у врагов: мы слышим только тех гоблинов, которые дерутся рядом с нами, а не врагов за три экрана от нас!).*
   - В `enemy.gd` вызываем `attack_sound.play()` в `perform_strike()`, `hurt_sound.play()` в `_on_hurtbox_hit_received()` и `death_sound.play()` в `_on_died()`.

> **🎬 Запускаем `F5` и устраиваем настоящий бой!**  
> Игра буквально ожила: каждый прыжок пружинит, меч свистит каждый раз с новым оттенком, деревянный манекен глухо стучит и с треском разлетается на щепки, а выпад гоблина справа сразу слышен в правом ухе!

---

## 🎛️ Шаг 5 (01:06 – 01:25). Настройка громкости в игре (`VolumeSlider` и меню `AudioSettings`)

### 5.1. Как перевести проценты ползунка (`0% .. 100%`) в децибелы (`dB`)?

> **Объясняем главную математическую хитрость ползунка громкости:**  
> *«Игроку неудобно двигать ползунок в странных децибелах от `-80` до `0` — игрок привык к понятным процентам от **`0%` (`0.0`)** до **`100%` (`1.0`)**!  
> Но наш микшерный пульт `AudioServer` принимает громкость шины в децибелах (`set_bus_volume_db`). Если напрямую передать туда число с ползунка от `0` до `1`, звук почти не изменится, а если от `0` до `100` — `+100 dB` оглушат игрока!  
> К счастью, в Godot 4 встроены две специальные функции-переводчики:  
> - **`linear_to_db(значение_от_0_до_1)`** — переводит положение ползунка в правильные децибелы!  
> - **`db_to_linear(децибелы)`** — переводит текущие децибелы шины обратно в положение ползунка при открытии меню!»*

---

### 5.2. Собираем один универсальный компонент ползунка `VolumeSlider` (вместо трёх копий кода!)

> **Принцип чистой архитектуры:**  
> У нас три шины: `Master`, `Music` и `SFX`. Мы **не будем** копировать один и тот же код три раза! Сделаем одну маленькую сцену-строчку **`VolumeSlider`** с настройкой `@export var bus_name: String = "Master"`, а потом поставим три таких кубика в наше меню!

1. **Собираем сцену `res://scenes/ui/volume_slider.tscn`:**
   - Корневой узел: **`HBoxContainer`**, имя **`VolumeSlider`**.
   - Дочерние узлы:
     1. **`TitleLabel` (`Label`)**: минимальная ширина `custom_minimum_size.x = 115`, текст `"Общая громкость"`.
     2. **`Slider` (`HSlider`)**: растягиваем по горизонтали (`Size Flags ➔ Horizontal = Fill + Expand`), ставим `Min Value = 0.0`, **`Max Value = 1.0`**, **`Step = 0.01`**.  
        - **⚠️ Важный лайфхак UI для платформеров:** в разделе `Focus` ставим **`Focus Mode = None`**! *(Поясняем детям: если кнопка или ползунок в UI перехватит фокус клавиатуры, то когда игрок нажмёт `Пробел` для прыжка или `A`/`D` для бега, он будет случайно двигать ползунок в интерфейсе!).*
     3. **`PercentLabel` (`Label`)**: минимальная ширина `40`, выравнивание вправо, текст `"100%"`.
     4. **`PreviewPlayer` (`AudioStreamPlayer`)**: маленький динамик для проверки громкости эффектов — когда игрок отпустит мышку на ползунке `SFX`, прозвучит короткий тестовый «дзынь!», чтобы сразу услышать новую громкость эффектов даже на паузе!

2. **Пишем скрипт `res://scripts/ui/volume_slider.gd`:**
   - **📦 Какие переменные нам нужны?**
     - Именованные константы границ `MIN_LINEAR_VOLUME = 0.0`, `MAX_LINEAR_VOLUME = 1.0`, `SLIDER_STEP = 0.01`, `MUTE_THRESHOLD = 0.001` (порог полного выключения звука `Mute`), `PERCENT_MULTIPLIER = 100`.
     - `@export var bus_name: String = "Master"` — имя шины из вкладки `Audio`, которой управляет этот ползунок!
     - `@export var title_text: String` — подпись слева, `@export var preview_stream: AudioStream` — необязательный тестовый звук при отпускании ползунка.
     - Ссылки на дочерние узлы `title_label`, `slider`, `percent_label`, `preview_player` и номер шины `var _bus_index: int = -1`.
   - **🧠 Алгоритм простыми словами:**
     - В `_ready()` просим у глобального звукового сервера Godot номер нашей шины по её имени: `_bus_index = AudioServer.get_bus_index(bus_name)` (и проверяем через `assert(_bus_index != -1)`, не опечатались ли мы в названии шины!).
     - Считываем текущую громкость шины через `db_to_linear(...)` и выставляем ползунок на нужное место (благодаря этому при переходе на Уровень 2 ползунки сразу помнят выбранную громкость!).
     - Когда игрок двигает ползунок мышкой (`value_changed`): если ползунок сдвинут в самый ноль (`<= 0.001`) — включаем на шине тишину `AudioServer.set_bus_mute(_bus_index, true)`; иначе снимаем `mute` и ставим громкость `AudioServer.set_bus_volume_db(_bus_index, linear_to_db(linear_value))`, обновляя текст процентов `"75%"`!

```gdscript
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
```

---

### 5.3. Собираем окно настроек звука `AudioSettings` и подключаем в `HUD`

1. **Собираем сцену `res://scenes/ui/audio_settings.tscn`:**
   - Корневой узел: **`Control`** (`Full Rect`, `Visible = Off`, и обязательно **`Process ➔ Mode = Always`**, чтобы меню работало, пока гоблины вокруг стоят на паузе!).
   - Внутри: полупрозрачный затемняющий фон `DimBackground` (`ColorRect`), по центру `CenterContainer ➔ PanelContainer ➔ VBoxContainer`:
     - Заголовок `"Настройки звука"`.
     - **Три экземпляра `volume_slider.tscn`** (меняем им в Инспекторе только 2 поля!):
       1. `MasterVolume`: `Bus Name = "Master"`, `Title Text = "Общая (Master)"`
       2. `MusicVolume`: `Bus Name = "Music"`, `Title Text = "Музыка (Music)"`
       3. `SfxVolume`: `Bus Name = "SFX"`, `Title Text = "Эффекты (SFX)"`, `Preview Stream = coin_pickup.wav`
     - Кнопка `CloseButton` (`"Продолжить [Esc]"`, `Focus Mode = None`).
2. **Пишем скрипт `res://scripts/ui/audio_settings.gd`:**
   - Открывает и закрывает окно как кликом мышки по кнопке в `HUD`, так и нажатием стандартной клавиши **`Esc`** (`"ui_cancel"`), аккуратно включая паузу игрового мира (`get_tree().paused = true`), чтобы гоблин не покусал героя, пока игрок двигает мышкой ползунки громкости!

```gdscript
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
```

3. **Подключаем одним движением в `res://scenes/ui/hud.tscn`:**
   - В правый верхний блок `RightStats` добавляем кнопку **`AudioButton`** (`text = "Звук [Esc]"`, `Focus Mode = None`).
   - В корень `HUD` перетаскиваем сцену **`audio_settings.tscn`** и в её поле **`Toggle Button`** указываем нашу кнопку `AudioButton`! *(Так как `HUD` уже стоит и на Уровне 1, и на Уровне 2, меню звука автоматически появилось сразу на всех уровнях игры!).*

> **🎬 Финальный тест всего урока (`F5`):**  
> 1. Нажимаем **`Esc`** (или кликаем мышкой по кнопке **`Звук [Esc]`** в правом верхнем углу): гоблины замирают на паузе, а фоновая музыка продолжает играть!  
> 2. Плавно двигаем мышкой ползунок **`Музыка (Music)`** до `30%` — прямо вживую слышим, как музыка становится мягкой и тихой!  
> 3. Двигаем ползунок **`Эффекты (SFX)`** и отпускаем кнопку мыши — звучит контрольный «дзынь!» на новой громкости эффектов! Двигаем **`Общая (Master)`** в `0%` — наступает полная тишина!  
> 4. Закрываем окно, проходим через гудящий портал на **Уровень 2** — музыка не прервалась ни на секунду, а выставленный нами баланс громкости `Music` и `SFX` полностью сохранился на новом уровне!

---

## 💡 Шаг 6 (01:25 – 01:30). Итоги, шпаргалка частых ошибок и идея на ДЗ

### Три вопроса классу на 1 минуту для закрепления:
1. *Когда мы выбираем обычный `AudioStreamPlayer`, а когда `AudioStreamPlayer2D`?* — Обычный для фоновой музыки и звуков интерфейса (звучат одинаково в обоих ушах), а `2D` — для объектов на карте, которым нужны расстояние и левый/правый наушник!
2. *Зачем на ползунке громкости нужна функция `linear_to_db()`?* — Потому что ползунок выдаёт линейные числа от `0.0` до `1.0`, а микшерный пульт `AudioServer` работает в логарифмических децибелах `dB`!
3. *Почему фоновую музыку мы вынесли в `AudioManager` (`Autoload`), а звуки гоблинов и портала оставили на самих сценах?* — Музыка должна пережить перезагрузку и смену уровней без обрыва, а пространственные звуки привязаны к координатам конкретных объектов на уровне и выгружаются из памяти вместе с ними!

### Шпаргалка частых детских ошибок на уроке:

| Что пошло не так у ученика | В чём причина | Как быстро починить |
| :--- | :--- | :--- |
| **Ползунок `Music` или `SFX` двигается, но громкость звука в игре вообще не меняется!** | У узла `AudioStreamPlayer` / `AudioStreamPlayer2D` забыли переключить свойство **`Bus`** со стандартного `Master` на `Music` или `SFX`. | Выбрать узел динамика и в Инспекторе выставить `Bus = Music` (для музыки) или `Bus = SFX` (для эффектов). |
| **Фоновая музыка сыграла один раз (12 секунд) и замолчала** | У `.wav`-файла во вкладке **`Import`** осталась настройка `Loop Mode = Disabled` (и не подключён сигнал `finished`). | Выбрать `.wav` ➔ вкладка **Import** ➔ `Edit / Loop Mode = Forward` ➔ нажать **Reimport**. |
| **При подборе монетки или разрушении манекена звук не слышен (или обрывается щелчком)** | Вызвали `queue_free()` сразу после `play()`, удалив узел вместе с динамиком. | Сначала скрыть спрайт, дождаться `if sound.playing: await sound.finished`, и только потом вызывать `queue_free()`. |
| **Открыли меню звука по `Esc`, но кнопки и ползунки не нажимаются мышкой!** | Игра встала на паузу (`get_tree().paused = true`), а у корня `AudioSettings` оставили `Process Mode = Inherit`. | У узла `AudioSettings` (и у `AudioManager`) выставить **`Process ➔ Mode = Always`**. |
| **После закрытия меню звука нажатие `Пробел` (прыжок) снова открывает или закрывает меню!** | Кнопка в `HUD` осталась в клавиатурном фокусе, а `Пробел` в UI считается нажатием кнопки. | У кнопок и ползунков в `HUD` поставить **`Focus ➔ Mode = None`**. |
| **В комнате арены `CameraRoom` портал звучит тихо, даже когда герой стоит вплотную к нему** | Забыли добавить `AudioListener2D` в сцену `Player` или не вызвали у него `make_current()`. | В `player.tscn` добавить `AudioListener2D` и в `Player._ready()` вызвать `audio_listener.make_current()`. |

> **🏠 Идея для домашнего задания ученикам:**  
> 1. Озвучить **шаги героя при беге по земле** (`FootstepSound: AudioStreamPlayer2D` с `AudioStreamRandomizer` на шине `SFX`, проигрывая короткий шаг по таймеру каждые `~0.28` сек, только когда герой бежит по полу `current_state == State.RUN`!).  
> 2. Добавить в меню `AudioSettings` галочку **`CheckBox` «Без звука (Mute)»**, которая одним кликом выключает и включает звук всей игры через `AudioServer.set_bus_mute(0, toggled_on)`!
