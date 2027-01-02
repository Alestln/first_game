# 🎬 Методический план занятия №14: «Игровой цикл и экраны: Главное меню, меню паузы, экран победы и поражения, плавное затемнение экрана при смене сцен»

**Формат:** Итеративный пошаговый LiveCode для детей (10–15 лет) с простыми жизненными и игровыми аналогиями — *«увидели, чего не хватает игре ➔ разобрали идею на пальцах ➔ собрали сцену и маленький скрипт ➔ сразу нажали `F5` и проверили!»*  
**Продолжительность:** 90 минут (1.5 часа)  
**Движок:** Godot 4.3+ (2D Platformer)  
**Ветка проекта:** `feature/add-game-menus`  
**Золотая схема объяснения каждой механики на уроке:**  
`1. Зачем нам это нужно (какую проблему решаем)?` ➔ `2. Какие узлы и переменные создаём и для чего?` ➔ `3. Алгоритм простыми словами` ➔ `4. Что меняем в проекте и живой тест в F5!`

---

## 🧭 Подготовка преподавателя перед стартом

1. **Быстрый тест уровней:** в сцене `scenes/levels/world.tscn` у узла `IntroPath` проверьте галочку **`Skip Intro = true`** (при этом в скрипте `intro_camera.gd` добавлена страховка на случай, если игрок выйдет в Главное меню прямо во время пролёта камеры).
2. **Что мы переиспользуем с прошлых занятий (показываем детям пользу нашей чистой архитектуры!):**
   - **`EventBus` и `GameManager` + `PlayerData` (Занятие 9):** экраны Победы и Поражения подпишутся на радиоволны `EventBus` и прочитают собранные монеты и очки из `GameManager.player_data` без единого прямого провода к игроку или порталу!
   - **`AudioManager` и окно `AudioSettings` (Занятие 11):** фоновая музыка будет бесшовно звучать прямо с Главного меню, а одно и то же окно ползунков громкости `audio_settings.tscn` мы встроим **и в Главное меню, и в Меню паузы** без дублирования кода!
   - **Фоны гор (`assets/backgrounds/parallax_backgrounds/mountains/`):** используем их для живого красивого фона Главного меню.

---

## ⏱️ Тайминг занятия (90 минут — итеративно, шаг за шагом)

- **00:00 – 00:10 (10 мин) — Шаг 1.** Что такое замкнутый «Игровой цикл» (`Game Loop`) и чем настоящая законченная игра отличается от чернового уровня.
- **00:10 – 00:28 (18 мин) — Шаг 2.** «Театральный занавес»: создаём синглтон плавного затемнения `SceneTransition` (`CanvasLayer` + `ColorRect` + `Tween`) и разбираем 3 главные ловушки (`Layer = 100`, `Mouse Filter`, работа во время паузы) ➔ проверяем на портале в `F5`!
- **00:28 – 00:46 (18 мин) — Шаг 3.** Собираем Главное меню (`MainMenu`), учим окно `AudioSettings` возвращаться назад по кнопке и делаем Главное меню стартовой сценой игры ➔ тест в `F5`!
- **00:46 – 01:04 (18 мин) — Шаг 4.** Собираем полноценное Меню паузы (`PauseMenu`) с продолжением, рестартом уровня, настройками звука и выходом в Главное меню, подключаем в `HUD` ➔ тест в `F5`!
- **01:04 – 01:24 (20 мин) — Шаг 5.** Замыкаем цикл через `EventBus`: собираем Экран поражения (`GameOverScreen`) и Экран победы (`VictoryScreen`) с итоговой статистикой монет и очков (заменяем старый выход в консоль из 9-го урока настоящим финалом!) ➔ полное прохождение игры в `F5`!
- **01:24 – 01:30 (6 мин) — Шаг 6.** Итоги урока, шпаргалка частых ошибок и идея на домашнее задание.

---

## 🔄 Шаг 1 (00:00 – 00:10). Что такое «Игровой цикл» (`Game Loop`)?

> **Слова преподавателя:**  
> *«Ребята, представьте, что вы скачали новую игру в Steam или на телефон — например, *Hollow Knight*, *Celeste* или *Brawl Stars*. Вы запускаете ярлык игры... и вас в ту же долю секунды без предупреждения бьёт дубиной гоблин, а когда вы побеждаете финального босса — окно игры просто молча захлопывается на рабочий стол! Странно, правда?  
> А ведь наш проект до сегодняшнего утра вёл себя именно так! Нажимаем `F5` — сразу бросает на уровень; умираем на шипах — уровень молча дёргается на старт; проходим второй уровень — окно просто закрывается!  
> Сегодня мы превратим набор уровней в **настоящую законченную игру**, которую не стыдно отправить друзьям!»*

### Из каких экранов состоит замкнутый Игровой цикл?
1. **Главное меню (`MainMenu`)** — «парадная дверь» игры: встречает игрока названием, музыкой, настройками звука и кнопками *«Играть»* и *«Выход»*.
2. **Игровой уровень + Меню паузы (`PauseMenu`)** — в любой момент боя по клавише `Esc` можно перевести дух, подкрутить громкость, перезапустить уровень или выйти в меню.
3. **Экран поражения (`GameOverScreen`)** — если здоровье упало до `0`, мир замирает и игра предлагает *«Попробовать снова»* с начала текущего уровня или вернуться в Главное меню.
4. **Экран победы (`VictoryScreen`)** — торжественная награда в финальном портале с подсчётом всех собранных монет и боевых очков!
5. **Плавный занавес переходов (`SceneTransition`)** — мягкое киношное затемнение в чёрный цвет и обратно при любой смене сцены, чтобы экраны не «моргали» резко перед глазами!

```mermaid
flowchart LR
    MM["🏠 Главное меню\n(Играть / Звук / Выход)"] -->|"Затемнение\nstart_new_game()"| L1["⚔️ Уровни 1 и 2\n(+ Пауза по Esc)"]
    L1 -->|"ХП = 0\ngame_over_triggered"| GO["💀 Экран поражения\n(Попробовать снова)"]
    GO -->|"Затемнение\nrestart_level()"| L1
    L1 -->|"Финальный портал\ngame_won"| VIC["🏆 Экран победы\n(Монеты и Очки)"]
    VIC -->|"Играть заново"| L1
    GO -->|"В главное меню"| MM
    VIC -->|"В главное меню"| MM
    L1 -->|"Пауза -> В меню"| MM
```

---

## 🎭 Шаг 2 (00:10 – 00:28). Плавное затемнение экрана (`SceneTransition` — «Театральный занавес»)

**Зачем начинаем именно с него:** Все наши сегодняшние кнопки («Играть», «Заново», «В главное меню», вход в портал) переключают сцены. Если мы сначала построим один универсальный «занавес» в `Autoload`, то все экраны сразу получат красивые плавные переходы одной строчкой кода!

### 2.1. Аналогия из театра и 3 важные хитрости в Godot 4

> **Аналогия — Театральный занавес:**  
> В театре рабочие сцены никогда не таскают деревья и замки на глазах у зрителей!  
> 1. Сначала плавно опускается плотный чёрный занавес (экран темнеет от прозрачного `0.0` до чёрного `1.0`).  
> 2. Пока в зале темнота — за занавесом мгновенно меняют декорации (`change_scene_to_file` или `reload_current_scene`)!  
> 3. Занавес плавно поднимается обратно (`1.0` ➔ `0.0`), и зритель видит уже новый уровень!

**Три секрета, без которых занавес сломает игру у новичков (разбираем заранее!):**
1. **Слой выше всех (`CanvasLayer ➔ Layer = 100`):** обычный `HUD` лежит на слое `1`. Чтобы чёрный прямоугольник перекрывал **вообще всё** (включая полоску ХП и открытые окна меню), ставим нашему `SceneTransition` высокий слой **`Layer = 100`**!
2. **Ловушка заблокированной мышки (`Mouse Filter`):** чёрный прямоугольник `ColorRect` растянут на весь экран! Даже когда он полностью прозрачный (`modulate.a = 0`), по умолчанию он перехватывает все клики мыши — и игрок не сможет нажать ни одну кнопку в меню!  
   - Поэтому в обычном состоянии ставим ему **`Mouse Filter = Ignore` (пропускать клики сквозь себя)**!  
   - А в момент самого затемнения переключаем на **`Mouse Filter = Stop`**, чтобы игрок случайно не кликнул кнопку «Играть» пять раз подряд, пока экран темнеет!
3. **Работа во время паузы (`Process Mode = Always`):** когда игрок нажмёт «В главное меню» из Меню паузы, игра будет стоять на паузе (`paused = true`). Чтобы анимация `Tween` не замёрзла на паузе, ставим сцене `Process Mode = Always`, а твину — `tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`!

---

### 2.2. Собираем сцену `scenes/autoload/scene_transition.tscn` и её скрипт

1. Создаём новую сцену с корневым узлом **`CanvasLayer`**, называем **`SceneTransition`** и сохраняем в `res://scenes/autoload/scene_transition.tscn`:
   - В Инспекторе у `SceneTransition`: **`Layer = 100`**, **`Process ➔ Mode = Always`**.
   - Добавляем дочерний узел **`FadeRect` (`ColorRect`)**:
     - Якоря: **`Full Rect`** (на весь экран), цвет `Color` — чисто чёрный `(0, 0, 0, 1)`.
     - В разделе `Visibility ➔ Modulate` уводим прозрачность `A` в `0` (чтобы в редакторе не видеть чёрный квадрат).
     - В разделе `Mouse` выбираем **`Filter = Ignore`**.

2. **Пишем скрипт `res://scripts/autoload/scene_transition.gd`:**
   - **📦 Какие переменные нам нужны?**
     - Константы прозрачности `const TRANSPARENT_ALPHA: float = 0.0` и `const OPAQUE_ALPHA: float = 1.0`.
     - `@export var fade_duration: float = 0.3` — сколько секунд длится затемнение (`0.3` сек туда и `0.3` сек обратно — быстро и приятно глазу!).
     - `@export var fade_rect: ColorRect` — ссылка на наш чёрный занавес.
     - `var _is_transitioning: bool = false` (и свойство чтения `is_transitioning`) — защита, чтобы нельзя было запустить два перехода одновременно.
   - **🧠 Алгоритм простыми словами:**
     - `change_scene(target_scene_path)`: опускает занавес (`await _begin_transition()`), снимает паузу `get_tree().paused = false`, меняет сцену и поднимает занавес (`await _end_transition()`).
     - `reload_scene()`: делает то же самое для перезагрузки текущего уровня!

```gdscript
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
```

3. Привязываем `FadeRect` в Инспекторе `scene_transition.tscn` и регистрируем сцену в **Project Settings ➔ Globals ➔ Autoload** под именем **`SceneTransition`** (ставим её сразу после `EventBus`, перед `GameManager`!).
4. В `res://scripts/autoload/game_manager.gd` в функции `change_level` заменяем старый резкий вызов `get_tree().call_deferred("change_scene_to_file", next_scene_path)` на **`SceneTransition.change_scene(next_scene_path)`**!

> **🎬 Первый тест в `F5`:**  
> Собираем 5 монет и входим в портал по клавише `E` — вместо резкого рывка экран мягко уходит в темноту и плавно проявляет Уровень 2, а фоновая музыка при этом даже не прерывается!

---

## 🏠 Шаг 3 (00:28 – 00:46). Главное меню (`MainMenu`) и переиспользование окна звука

### 3.1. Превращаем `AudioSettings` с 11-го урока в универсальную вкладку настроек

> **Показываем детям мощь переиспользования сцен:**  
> *«На 11-м занятии мы собрали классное окно с тремя ползунками громкости `audio_settings.tscn`. Тогда оно само ставило игру на паузу.  
> Но сегодня настройки звука будут открываться **из двух разных мест**: из **Главного меню** (где никакой паузы нет) и из **Меню паузы** (где игра уже стоит на паузе, и при закрытии настроек звука игра должна остаться в Меню паузы, а не внезапно сниматься с паузы!).  
> Давайте сделаем `audio_settings.gd` чистой вложенной панелью на 20 строчек с сигналом `signal closed`!»*

1. В сцене **`res://scenes/ui/audio_settings.tscn`** меняем текст нижней кнопки `CloseButton` на **`"Назад [Esc]"`**.
2. Обновляем **`res://scripts/ui/audio_settings.gd`**:
   - Обратите внимание на условие `if visible and event.is_action_pressed("ui_cancel"):` — окно ловит клавишу `Esc` **только тогда, когда оно само открыто на экране**, закрывает себя, сообщает родителю сигнал `closed.emit()` и помечает нажатие `Esc` обработанным (`set_input_as_handled()`), чтобы родительское Меню паузы не закрылось следом!

```gdscript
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
```

---

### 3.2. Дополняем `GameManager` методами старта новой игры и выхода в меню

1. **Вопрос классу:** *«Если игрок прошёл Уровень 1 с 7 монетами, вышел в Главное меню и нажал "Играть" заново — сколько у него должно быть монет и жизней?»* ➔ *«Снова 0 монет и полные жизни!»*.
2. В **`res://scripts/autoload/game_manager.gd`** добавляем константы путей `FIRST_LEVEL_PATH` и `MAIN_MENU_PATH` и чистые методы управления забегом:
   - `start_new_game(level_path)`: создаёт совершенно чистую карточку `player_data = PlayerData.new()`, сохраняет стартовый чекпоинт и плавно переходит на первый уровень через `SceneTransition.change_scene(level_path)`.
   - `restart_level()`: откатывает `player_data` к чекпоинту начала текущего уровня, восстанавливает полное здоровье и перезагружает уровень через `SceneTransition.reload_scene()`.
   - `return_to_main_menu()`: плавно уводит игрока в Главное меню через `SceneTransition.change_scene(MAIN_MENU_PATH)`.

---

### 3.3. Собираем сцену Главного меню `scenes/ui/main_menu.tscn`

1. Создаём сцену **`res://scenes/ui/main_menu.tscn`** (корневой узел **`Control`**, якоря `Full Rect`, имя **`MainMenu`**):
   - **Красивый многослойный фон:** добавляем `TextureRect` для неба (`sky.png`), облаков (`clouds.png`), дальних и ближних гор (`mountains_far.png`, `mountains_near.png`, у всех `Expand Mode = Ignore Size`, `Stretch Mode = Keep Aspect Covered`, `Mouse Filter = Ignore`) + лёгкую полупрозрачную дымку `ShadeOverlay` (`ColorRect`, прозрачность `0.3`), чтобы кнопки в центре читались идеально контрастно!
   - **Карточка меню по центру:** `CenterContainer` ➔ `PanelContainer` (тёмно-синий `StyleBoxFlat` с рамкой и скруглёнными углами) ➔ `VBoxContainer`:
     - Крупный золотой заголовок `TitleLabel` (`"ПУТЬ ГЕРОЯ"`, размер шрифта `22`, чёрная обводка `5`).
     - Подзаголовок `SubtitleLabel` (`"Приключенческий 2D-платформер"`).
     - Три кнопки (`custom_minimum_size = Vector2(190, 28)`, `Focus Mode = None`):
       1. **`PlayButton`** — `"Играть"`
       2. **`AudioButton`** — `"Настройки звука"`
       3. **`QuitButton`** — `"Выйти из игры"`
   - В самый низ дерева `MainMenu` перетаскиваем экземпляр **`res://scenes/ui/audio_settings.tscn`**!

2. **Пишем скрипт `res://scripts/ui/main_menu.gd`:**
   - При нажатии `"Настройки звука"` прячем центральную карточку меню (`menu_card.visible = false`) и открываем `audio_settings.open_panel()`, а по сигналу `audio_settings.closed` снова показываем карточку меню!

```gdscript
extends Control

@export_file("*.tscn") var first_level_path: String = GameManager.FIRST_LEVEL_PATH
@export var play_button: BaseButton
@export var audio_button: BaseButton
@export var quit_button: BaseButton
@export var menu_card: Control
@export var audio_settings: Control

func _ready() -> void:
	assert(play_button != null, "%s: 'play_button' обязателен для работы!" % name)
	assert(audio_button != null, "%s: 'audio_button' обязателен для работы!" % name)
	assert(quit_button != null, "%s: 'quit_button' обязателен для работы!" % name)
	assert(audio_settings != null, "%s: 'audio_settings' обязателен для работы!" % name)
	
	get_tree().paused = false
	play_button.pressed.connect(_on_play_pressed)
	audio_button.pressed.connect(_on_audio_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	audio_settings.closed.connect(_on_audio_settings_closed)

func _on_play_pressed() -> void:
	GameManager.start_new_game(first_level_path)

func _on_audio_pressed() -> void:
	if menu_card != null:
		menu_card.visible = false
	audio_settings.open_panel()

func _on_audio_settings_closed() -> void:
	if menu_card != null:
		menu_card.visible = true

func _on_quit_pressed() -> void:
	get_tree().quit()
```

3. **Назначаем Главное меню стартовой сценой всей игры:**
   - Открываем **Project Settings ➔ Application ➔ Run ➔ Main Scene** и выбираем **`res://scenes/ui/main_menu.tscn`**! *(Напоминаем детям: кнопка `F5` теперь запускает всю игру с Главного меню, а кнопка `F6` позволяет в любой момент быстро протестировать открытый в редакторе уровень!).*

> **🎬 Запускаем `F5` и любуемся!**  
> Игра встречает нас горным пейзажем, музыкой и карточкой Главного меню! Заходим в «Настройки звука», подкручиваем громкость, жмём «Назад», кликаем **«Играть»** — экран плавно темнеет и открывает Уровень 1!

---

## ⏸️ Шаг 4 (00:46 – 01:04). Полноценное Меню паузы (`PauseMenu`) в `HUD`

### 4.1. Собираем сцену `scenes/ui/pause_menu.tscn` и её скрипт

1. Создаём сцену **`res://scenes/ui/pause_menu.tscn`**:
   - Корневой узел: **`Control`**, имя **`PauseMenu`**, якоря `Full Rect`, `Visible = Off`, и обязательно **`Process ➔ Mode = Always`** *(чтобы кнопки паузы работали, когда весь игровой мир заморожен!)*.
   - Дочерние узлы:
     - `DimBackground` (`ColorRect`, полупрозрачный чёрный `(0, 0, 0, 0.5)`).
     - `CenterContainer ➔ PanelContainer ➔ VBoxContainer`:
       - Заголовок `"ПАУЗА"`.
       - Четыре кнопки (у всех **`Focus Mode = None`**!):
         1. **`ResumeButton`** — `"Продолжить [Esc]"`
         2. **`RestartButton`** — `"Начать уровень заново"`
         3. **`AudioButton`** — `"Настройки звука"`
         4. **`MainMenuButton`** — `"В главное меню"`
     - В самый низ `PauseMenu` (ниже `CenterContainer`!) перетаскиваем экземпляр **`res://scenes/ui/audio_settings.tscn`**.

2. **Пишем скрипт `res://scripts/ui/pause_menu.gd`:**
   - **🧠 Важная логика защиты:**
     - Паузу нельзя открыть, если забег уже завершился победой или поражением (`GameManager.is_run_ended`) или прямо сейчас идёт затемнение экрана (`SceneTransition.is_transitioning`)!
     - Почему `Esc` работает как часы даже с вложенными настройками звука? Потому что в Godot событие `_unhandled_input` идёт **снизу вверх по дереву сцены**: если открыто окно `AudioSettings` (оно стоит ниже), оно первым ловит `Esc`, закрывает только себя и возвращает карточки кнопок паузы; а если `AudioSettings` закрыто — `Esc` доходит до `PauseMenu` и включает/выключает паузу!

```gdscript
extends Control

@export var toggle_button: BaseButton
@export var resume_button: BaseButton
@export var restart_button: BaseButton
@export var audio_button: BaseButton
@export var main_menu_button: BaseButton
@export var pause_card: Control
@export var audio_settings: Control

func _ready() -> void:
	assert(resume_button != null, "%s: 'resume_button' обязателен для работы!" % name)
	assert(restart_button != null, "%s: 'restart_button' обязателен для работы!" % name)
	assert(audio_button != null, "%s: 'audio_button' обязателен для работы!" % name)
	assert(main_menu_button != null, "%s: 'main_menu_button' обязателен для работы!" % name)
	assert(audio_settings != null, "%s: 'audio_settings' обязателен для работы!" % name)
	
	visible = false
	if toggle_button != null:
		toggle_button.pressed.connect(toggle_pause)
	
	resume_button.pressed.connect(close_pause)
	restart_button.pressed.connect(_on_restart_pressed)
	audio_button.pressed.connect(_on_audio_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	audio_settings.closed.connect(_on_audio_settings_closed)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if GameManager.is_run_ended or SceneTransition.is_transitioning:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if GameManager.is_run_ended or SceneTransition.is_transitioning:
		return
	if visible:
		close_pause()
	else:
		open_pause()

func open_pause() -> void:
	visible = true
	if pause_card != null:
		pause_card.visible = true
	audio_settings.visible = false
	get_tree().paused = true

func close_pause() -> void:
	audio_settings.visible = false
	visible = false
	get_tree().paused = false

func _on_restart_pressed() -> void:
	GameManager.restart_level()

func _on_audio_pressed() -> void:
	if pause_card != null:
		pause_card.visible = false
	audio_settings.open_panel()

func _on_audio_settings_closed() -> void:
	if pause_card != null:
		pause_card.visible = true

func _on_main_menu_pressed() -> void:
	GameManager.return_to_main_menu()
```

3. **Обновляем `res://scenes/ui/hud.tscn`:**
   - В правом верхнем блоке `RightStats` переименовываем старую кнопку звука в **`PauseButton`** (`text = "Пауза [Esc]"`, `Focus Mode = None`).
   - В корне `HUD` вместо прямого `AudioSettings` ставим экземпляр **`pause_menu.tscn`** и привязываем к его полю `Toggle Button` кнопку `PauseButton`!

> **🎬 Проверяем в `F5`:**  
> Во время прыжка или боя с гоблином нажимаем `Esc` — весь мир застывает в воздухе, открывается стильное Меню паузы! Проверяем переключение в «Настройки звука» и обратно по `Esc`, рестарт уровня и выход в Главное меню!

---

## 🏆💀 Шаг 5 (01:04 – 01:24). Экраны Поражения и Победы через Шину Событий (`EventBus`)

### 5.1. Добавляем сигналы завершения забега в `EventBus` и `GameManager`

1. **Открываем `res://scripts/autoload/event_bus.gd`** и добавляем две новые радиоволны:
   ```gdscript
   # --- Игровой цикл и экраны ---
   @warning_ignore("unused_signal")
   signal game_over_triggered

   @warning_ignore("unused_signal")
   signal game_won
   ```
2. **В `res://scripts/autoload/game_manager.gd`** добавляем флажок `var _is_run_ended: bool = false` (и свойство `is_run_ended`) и два коротких метода:
   - `trigger_game_over()`: поднимает `_is_run_ended = true` и отправляет в радио сигнал `EventBus.game_over_triggered.emit()`.
   - `finish_game()`: вместо старого `print()` и закрытия окна из 9-го урока теперь поднимает `_is_run_ended = true` и отправляет сигнал `EventBus.game_won.emit()`!
   - *(Обязательно спрашиваем детей: «Зачем нам флажок `_is_run_ended`?» — 1. Чтобы игрок не мог одновременно и победить, и погибнуть в один кадр; 2. Чтобы поверх экрана Поражения нельзя было нажать `Esc`, открыть Паузу и продолжить играть с нулём жизней!).*

3. **В `res://scripts/characters/player.gd`** меняем последнюю функцию `_on_died()` на одну строчку:
   ```gdscript
   func _on_died() -> void:
   	GameManager.trigger_game_over()
   ```

---

### 5.2. Собираем Экран поражения (`game_over_screen.tscn`) и Экран победы (`victory_screen.tscn`)

> **Разбираем с классом важную разницу кнопок на двух экранах:**  
> - На **Экране поражения** кнопка **«Попробовать снова»** вызывает **`GameManager.restart_level()`** — если вы погибли на Уровне 2, вам не нужно проходить всю игру с самого первого уровня, вы честно переигрываете Уровень 2 со своими монетами из чекпоинта!  
> - А на **Экране победы** вся игра уже пройдена до конца, поэтому кнопка **«Играть заново»** вызывает **`GameManager.start_new_game()`** — начинает новое приключение с Уровня 1 с чистым счётом!

1. **Экран поражения (`res://scenes/ui/game_over_screen.tscn` + `res://scripts/ui/game_over_screen.gd`):**
   - Корневой `Control` (`Full Rect`, `Visible = Off`, **`Process Mode = Always`**), тёмно-бордовое затемнение, карточка с алой рамкой:
     - Заголовок `"ПОРАЖЕНИЕ"` (`"Герой пал в бою!"`), надпись `StatsLabel` (`"Монеты: 0  |  Очки: 0"`), кнопки `RetryButton` (`"Попробовать снова"`) и `MainMenuButton` (`"В главное меню"`, `Focus Mode = None`).
   - В `_ready()` сам подписывается на радиоволну `EventBus.game_over_triggered`! Когда сигнал прилетает — берёт монеты и очки из `GameManager.player_data`, показывает экран и ставит мир на паузу:

```gdscript
extends Control

@export var stats_label: Label
@export var retry_button: BaseButton
@export var main_menu_button: BaseButton

func _ready() -> void:
	assert(stats_label != null, "%s: 'stats_label' обязателен для работы!" % name)
	assert(retry_button != null, "%s: 'retry_button' обязателен для работы!" % name)
	assert(main_menu_button != null, "%s: 'main_menu_button' обязателен для работы!" % name)
	
	visible = false
	EventBus.game_over_triggered.connect(_on_game_over_triggered)
	retry_button.pressed.connect(_on_retry_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _on_game_over_triggered() -> void:
	var data: PlayerData = GameManager.player_data
	stats_label.text = "Монеты: %d  |  Очки: %d" % [data.coins, data.score]
	visible = true
	get_tree().paused = true

func _on_retry_pressed() -> void:
	GameManager.restart_level()

func _on_main_menu_pressed() -> void:
	GameManager.return_to_main_menu()
```

2. **Экран победы (`res://scenes/ui/victory_screen.tscn` + `res://scripts/ui/victory_screen.gd`):**
   - Та же аккуратная структура (`Process Mode = Always`, `Visible = Off`), но изумрудно-золотая рамка, золотой заголовок `"ПОБЕДА!"` (`"Все испытания пройдены!"`), `StatsLabel`, кнопки `PlayAgainButton` (`"Играть заново"` ➔ `GameManager.start_new_game()`) и `MainMenuButton` (`"В главное меню"` ➔ `GameManager.return_to_main_menu()`), подписан на сигнал **`EventBus.game_won`**:

```gdscript
extends Control

@export var stats_label: Label
@export var play_again_button: BaseButton
@export var main_menu_button: BaseButton

func _ready() -> void:
	assert(stats_label != null, "%s: 'stats_label' обязателен для работы!" % name)
	assert(play_again_button != null, "%s: 'play_again_button' обязателен для работы!" % name)
	assert(main_menu_button != null, "%s: 'main_menu_button' обязателен для работы!" % name)
	
	visible = false
	EventBus.game_won.connect(_on_game_won)
	play_again_button.pressed.connect(_on_play_again_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _exit_tree() -> void:
	if visible and get_tree() != null:
		get_tree().paused = false

func _on_game_won() -> void:
	var data: PlayerData = GameManager.player_data
	stats_label.text = "Собрано монет: %d  |  Очки: %d" % [data.coins, data.score]
	visible = true
	get_tree().paused = true

func _on_play_again_pressed() -> void:
	GameManager.start_new_game()

func _on_main_menu_pressed() -> void:
	GameManager.return_to_main_menu()
```

3. **Подключаем оба экрана в `res://scenes/ui/hud.tscn`:**
   - Просто перетаскиваем `game_over_screen.tscn` и `victory_screen.tscn` в корень `HUD`!  
   - *(Показываем классу чудо нашей архитектуры: так как `HUD` уже стоит на Уровне 1 и Уровне 2, а экраны сами слушают `EventBus`, нам не пришлось настраивать ни одной ссылки на самих уровнях!).*

<details>
<summary><b>📄 Полный итоговый код <code>res://scripts/autoload/game_manager.gd</code> для сверки преподавателя</b></summary>

```gdscript
extends Node

const FIRST_LEVEL_PATH: String = "res://scenes/levels/world.tscn"
const MAIN_MENU_PATH: String = "res://scenes/ui/main_menu.tscn"

@export var player_data: PlayerData = PlayerData.new()

var _checkpoint_player_data: PlayerData
var _is_run_ended: bool = false

var is_run_ended: bool:
	get:
		return _is_run_ended

func _ready() -> void:
	save_checkpoint()

func save_checkpoint() -> void:
	_checkpoint_player_data = player_data.duplicate(true) as PlayerData

func start_new_game(level_path: String = FIRST_LEVEL_PATH) -> void:
	assert(level_path != "", "GameManager: путь к стартовому уровню пуст!")
	_is_run_ended = false
	player_data = PlayerData.new()
	save_checkpoint()
	SceneTransition.change_scene(level_path)

func restart_level() -> void:
	_is_run_ended = false
	player_data = _checkpoint_player_data.duplicate(true) as PlayerData
	player_data.restore_full_health()
	player_data.broadcast_all()
	SceneTransition.reload_scene()

func change_level(next_scene_path: String) -> void:
	assert(next_scene_path != "", "GameManager: путь к следующей сцене пуст!")
	_is_run_ended = false
	save_checkpoint()
	SceneTransition.change_scene(next_scene_path)

func return_to_main_menu() -> void:
	_is_run_ended = false
	SceneTransition.change_scene(MAIN_MENU_PATH)

func trigger_game_over() -> void:
	if _is_run_ended:
		return
	_is_run_ended = true
	EventBus.game_over_triggered.emit()

func finish_game() -> void:
	if _is_run_ended:
		return
	_is_run_ended = true
	EventBus.game_won.emit()
```
</details>

> **🎬 Большой финальный тест полного игрового цикла (`F5`):**  
> 1. Стартуем в **Главном меню** ➔ жмём **«Играть»** ➔ плавное затемнение приводит на **Уровень 1**.  
> 2. Специально прыгаем на шипы до `0` ХП ➔ появляется **Экран поражения**! Жмём **«Попробовать снова»** ➔ мягкий перезапуск уровня.  
> 3. Собираем 5 монет, побеждаем гоблинов, заходим в портал по `E` ➔ плавный переход на **Уровень 2** с сохранением монет, очков и ХП!  
> 4. Собираем 5 монет на втором уровне, заходим в финальный портал по `E` ➔ вспыхивает золотой **Экран победы** с нашим рекордом монет и очков! Выходим **«В главное меню»** — весь игровой цикл замкнулся безупречно!

---

## 💡 Шаг 6 (01:24 – 01:30). Итоги, шпаргалка частых ошибок и идея на ДЗ

### Три вопроса классу на закрепление:
1. *Почему у чёрного прямоугольника `FadeRect` в `SceneTransition` в покое обязательно должен стоять `Mouse Filter = Ignore`?* — Потому что он растянут на весь экран и даже будучи прозрачным перехватывал бы все клики мыши по кнопкам меню!
2. *Почему при выходе из поставленной на паузу игры нужно не забыть выполнить `get_tree().paused = false`?* — Пауза ставится на всё дерево `SceneTree` целиком: если сменить сцену на Главное меню или перезагрузить уровень, не сняв паузу, новая сцена загрузится «замороженной»!
3. *Зачем в `GameManager.start_new_game()` мы заново создаём `player_data = PlayerData.new()`?* — Чтобы сбросить монеты, очки и ранения прошлого забега перед началом новой игры!

### Шпаргалка частых детских ошибок на уроке:

| Что пошло не так у ученика | В чём причина | Как быстро починить |
| :--- | :--- | :--- |
| **В Главном меню ни одна кнопка не нажимается мышкой!** | У `FadeRect` в `scene_transition.tscn` оставили стандартный `Mouse Filter = Stop`. | Выставить у `FadeRect` **`Mouse ➔ Filter = Ignore`** (и включать `Stop` только в коде на время анимации затемнения). |
| **Из Меню паузы нажали «В главное меню» или «Заново» — экран потемнел наполовину или завис!** | У `SceneTransition` оставили `Process Mode = Inherit` (или не вызвали `tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`), и твин остановился из-за паузы. | Поставить корню `SceneTransition` **`Process ➔ Mode = Always`** и добавить `tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)`. |
| **На Экране поражения или Победы кнопки не реагируют на клики** | Игровой мир поставлен на паузу (`get_tree().paused = true`), а у `GameOverScreen` / `VictoryScreen` забыли включить работу во время паузы. | У корневых узлов `PauseMenu`, `GameOverScreen` и `VictoryScreen` выставить **`Process ➔ Mode = Always`**. |
| **Во время затемнения экрана полоска `HUD` торчит поверх чёрного занавеса!** | У `SceneTransition` (`CanvasLayer`) оставили `Layer = 1`, такой же как у `HUD`. | Поставить у `SceneTransition` **`Layer = 100`**, чтобы занавес всегда был самым верхним слоем игры. |
| **На Экране поражения нажали `Esc`, открылась Пауза, нажали «Продолжить» — и мёртвый герой побежал дальше!** | В `PauseMenu` не проверили флаг `if GameManager.is_run_ended: return`. | Проверять `GameManager.is_run_ended` перед открытием паузы. |

> **🏠 Идея для домашнего задания ученикам:**  
> 1. Добавить в Главное меню окно или экран **«Управление / Об авторе»** (подсказка клавиш `A/D`, `Пробел`, `J` — атака, `E` — портал, `Esc` — пауза) по тому же принципу вложенной панели с кнопкой «Назад», что и `AudioSettings`.  
> 2. Добавить плавную анимацию появления карточек Победы и Поражения через `Tween` (например, лёгкое всплытие масштаба `scale` от `0.85` до `1.0` и прозрачности `modulate:a` от `0.0` до `1.0` за `0.25` сек при открытии экрана!).
