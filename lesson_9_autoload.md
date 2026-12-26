# 🌐 Методический план занятия №9: «Архитектура проекта: Синглтоны (Autoload), Шина Событий (EventBus) и модульные данные (Resource)»

**Формат:** Итеративный пошаговый LiveCode для детей (10–15 лет) с простыми жизненными и игровыми аналогиями — *«увидели проблему старого подхода своими глазами ➔ разобрали идею на пальцах ➔ написали маленький кусочек кода ➔ сразу нажали `F5` и проверили!»*  
**Продолжительность:** 90 минут (75 мин основная программа + 10–15 мин запасные механики под конец занятия)  
**Движок:** Godot 4.3+ (2D Platformer)  
**Ветка проекта:** `feature/add-game-manager`  
**Золотая схема объяснения каждой механики на уроке:**  
`1. Зачем это нужно (какую проблему решаем)?` ➔ `2. Какие переменные создаём и для чего?` ➔ `3. Алгоритм простыми словами` ➔ `4. Что именно меняем в скриптах и тест в F5!`

---

## 🧭 Подготовка преподавателя перед стартом

1. **Быстрый запуск без ожидания заставки:** в сцене `scenes/levels/world.tscn` выберите узел `IntroPath` и проверьте галочку **`Skip Intro = true`**.
2. **Готовые материалы в проекте для урока:**
   - **Спрайт портала (`assets/animations/portal/portal.png`):** полоска `128×32` px из 4 кадров каменной рунической арки с вращающимся вихрем.
   - **Второй уровень (`scenes/levels/level_2.tscn`):** готовая вторая карта с платформами, монетками, шипами и патрульными гоблинами, чтобы дети вживую перешли через портал с Уровня 1 на Уровень 2 и убедились, что их монеты и оставшееся здоровье в `HealthBar` сохранились!
3. **Распределение времени и нагрузка:**
   - **Ядро урока (Шаги 1–5, ~75 минут):** даём спокойно и подробно! Главная цель занятия — чтобы дети по-настоящему поняли:
     1. Зачем игре нужны **Синглтоны (`Autoload`)** и **Шина Событий (`EventBus`)** и где они используются в больших играх.
     2. Почему **нельзя сваливать всё подряд в один гигантский Синглтон** (влияние на память/производительность + разбиение на чистую радиовышку `EventBus`, режиссёра сцен `GameManager` и маленькие карточки данных `Resource` вроде `PlayerData`).
     3. Практику строим итеративно: перенос монет ➔ перенос ХП героя и полная отвязка `HUD` от ручных проводов ➔ переход через портал по клавише `E` на Уровень 2 с чекпоинтом в 1 строчку и завершением игры на финальном портале!
   - **Дополнительные механики под самый конец урока (Шаг 6А и Шаг 6Б, ~10–15 минут):**
     - **6А.** Боевые очки `Score` (за монеты, манекенов и гоблинов) + перк героя «каждые `200` очков восстанавливают `+1` ХП» (наглядно показываем, как один сигнал `EventBus.score_changed` слушают и `HUD`, и сам `Player`, не засоряя хранилище данных!).
     - **6Б.** Замок портала на сбор монет текущего уровня (`required_coins = 5`).
   - **На домашнее задание:** оставляем ребятам самостоятельное добавление **Счётчика смертей (`deaths`)**.

---

## ⏱️ Тайминг занятия (90 минут — итеративно, шаг за шагом)

- **00:00 – 00:18 (18 мин) — Шаг 1.** Теория без заумных слов: две боли роста игры, разница между `EventBus`, `GameManager` и модульными карточками данных `Resource`, 5 примеров из больших игр и **Золотое правило: почему Синглтон нельзя превращать в свалку!**.
- **00:18 – 00:32 (14 мин) — Шаг 2.** Создаём три маленьких аккуратных файла (`event_bus.gd`, `player_data.gd` с монетами, `game_manager.gd`), подключаем `Autoload` и смотрим живую карточку `PlayerData` в Инспекторе через вкладку `Remote`!
- **00:32 – 00:45 (13 мин) — Шаг 3.** Переводим монетку (`coin.gd`) и счётчик (`coin_counter.gd`) на `PlayerData` + `EventBus`, удаляем старый `CoinWallet` из игрока ➔ проверяем в `F5`!
- **00:45 – 01:00 (15 мин) — Шаг 4.** Добавляем сохранённое ХП героя в `PlayerData`, учим полоску `HealthBar` различать игрока и врага, снимаем `Editable Children` с `HUD` ➔ интерфейс становится полностью автономным!
- **01:00 – 01:15 (15 мин) — Шаг 5.** Чекпоинт всех данных в 1 строчку (`duplicate(true)`), создание `LevelPortal` (правильный слой в Дереве сцены без `Z Index`!, вход по кнопке `E`), переход на `Уровень 2` и завершение игры!
- **01:15 – 01:26 (11 мин, резерв в конце занятия) — Шаг 6.** Ещё две механики на `EventBus`: **6А.** Боевые очки `Score` с лечением героя за каждые `200` очков; **6Б.** Индивидуальный замок портала на монеты текущего уровня!
- **01:26 – 01:30 (4 мин) — Шаг 7.** Итоги урока, шпаргалка частых ошибок и анонс ДЗ.

---

## 🧠 Шаг 1 (00:00 – 00:18). Зачем нам Синглтоны, Шина Событий и карточки данных? (Объясняем на пальцах)

### 1.1. Почему мы внедряем это именно сейчас? Две боли нашего проекта!

> **Живая демонстрация преподавателя (открываем `scenes/levels/world.tscn`):**  
> *«Ребята, за 8 занятий мы собрали классный боевой платформер: герой бегает, рубит манекены и сражается с умными гоблинами, а сверху висит `HUD` с полоской здоровья и счётчиком монет.  
> Кажется — давай скорее делать 10 новых уровней, ловушки, сундуки, звуки и боссов!  
> Но посмотрите на дерево сцены `world.tscn`. Помните, как на 6-м занятии нам пришлось включить жёлтый режим `Editable Children` у `HUD` и `Player`, чтобы вручную протянуть ссылки-провода от игрока к полоске `HealthBar` и счётчику `CoinLabel`?  
> Пока у нас был всего **один** уровень — всё работало. Но сегодня в игре появится **Уровень 2**! И старая схема сразу сломается в двух местах!»*

1. **Боль №1 — «Амнезия при переходе на Уровень 2»:**
   - Спросите класс: *«Где сейчас хранятся собранные монеты и текущее здоровье героя?»* ➔ *«Внутри узла `Player` на первом уровне!»*.
   - А как в Godot работает переход на следующий уровень? Движок **полностью стирает из памяти сцену Уровня 1** вместе со всеми тайлами, побеждёнными врагами и старым узлом `Player`, а затем загружает сцену `Уровня 2`, где создаётся новенький `Player`!
   - И что у него в кармане? **Ноль монет и сброшенная полоска ХП!** Игрок старался весь первый уровень, зашёл в портал — и игра всё забыла!

2. **Боль №2 — «Паутина проводов через всю квартиру»:**
   - Представьте, что в игре 15 уровней. На каждом уровне придётся вручную включать `Editable Children` и привязывать `Player` к `HUD`. Забыли один проводок на 12-м уровне — игра упала с ошибкой!
   - А если мы захотим давать очки за каждого из 50 гоблинов и открывать портал при сборе монет? Неужели от каждой монетки и каждого гоблина тянуть личные провода к `HUD` и к порталу?! Код превратится в клубок спагетти!

---

### 1.2. Как решить обе проблемы и НЕ превратить код в одну гигантскую свалку?

*(Объясняем детям три простых и чётких понятия — у каждого строго своя работа!)*

#### 1️⃣ Синглтон / Автозагрузка (`Autoload`) — «Вечная рубка над сценой театра»
- **Аналогия из театра (и *Minecraft*):**  
  На сцене театра меняются декорации: в первом акте стоит Лес (`World`), во втором акте лес унесли и поставили Горную тропу (`Level2`). А высоко на балконе над сценой весь спектакль сидит **ведущий-режиссёр (`GameManager`)**. Декорации внизу меняются сколько угодно раз, но балкон над сценой не удаляется никогда и существует в **единственном экземпляре** (от англ. *Single* — один ➔ **Синглтон**).  
  Точно так же в *Minecraft*: когда Стив заходит в портал Нижнего мира, обычный мир выгружается из памяти, но инвентарь и жизни Стива не стираются, потому что хранятся «над уровнями»!
- В Godot такие вечные узлы подключаются в **Настройках проекта ➔ `Autoload` (Автозагрузка)**.

#### 2️⃣ Шина Событий (`EventBus`) — «Школьная радиовышка вместо личных звонков»
- **Аналогия из жизни — Громкоговоритель в школе:**
  - **Без радио (старый способ):** монетка должна лично найти игрока, залезть в его кошелёк, а кошелёк по проводу должен позвонить надписи `CoinLabel` на экране. Все привязаны друг к другу!
  - **С Шиной Событий (`EventBus`):** мы ставим отдельную **радиовышку `EventBus`**, внутри которой **нет ни одной переменной и ни одной функции — ТОЛЬКО список радиоволн (`signal`)**!
    - Монетку подобрали — в радиовышку уходит объявление `EventBus.coins_changed.emit(...)`.
    - Счётчик на экране (`CoinLabel`) и запертый портал (`LevelPortal`) просто **слушают эту радиоволну** и сами обновляются! Никто ни про кого напрямую не знает!

#### 3️⃣ Модульные карточки данных (`Resource`: `PlayerData`, в будущем `InventoryData`, `WorldData`) — секрет, почему наши скрипты никогда не разрастутся!
> **Задаём классу взрослый архитектурный вопрос:**  
> *«А давайте подумаем на шаг вперёд! Если мы свалим в один файл `GameManager` и все радиосигналы, и переключение уровней, и монеты, а потом добавим туда инвентарь, оружие, прокачку, открытые сундуки на картах и побеждённых боссов... во что превратится `GameManager` через месяц?»*  
> **Ответ детей:** *«В гигантский файл на тысячу строк, где невозможно ничего найти!»*

Вот поэтому настоящие разработчики в Godot 4 делят обязанности на маленькие независимые кубики:
1. **`EventBus` (`Autoload` №1)** — **только радиосигналы** (`0` переменных, `0` логики!).
2. **`GameManager` (`Autoload` №2)** — **только режиссёр уровней** (переключает сцены, перезапускает уровень после смерти, закрывает игру) и **держит в руках карточки данных**.
3. **Карточки данных (`extends Resource`, папка `scripts/data/`)** — лёгкие файлы-анкеты (как карточки героя и мира в настольной игре!):
   - Сегодня создаём маленькую карточку **`PlayerData`** (монеты, очки и сохранённое ХП героя).
   - Когда в будущем у игрока появится рюкзак с предметами и оружие — мы **не будем** раздувать `PlayerData` на 500 строк, а создадим отдельную маленькую карточку `InventoryData` и вложим её внутрь `PlayerData` одной строчкой!
   - Когда понадобится запоминать состояние игрового мира (какие сундуки уже открыты и какие боссы побеждены) — положим рядом в `GameManager` отдельную карточку `WorldData`!
   - **Два супер-бонуса `Resource` в Godot 4:** вся карточка со всеми вложенными данными копируется в контрольную точку **одной строчкой** (`player_data.duplicate(true)`), а на будущем уроке по сохранениям записывается в файл на диске тоже **одной строчкой** (`ResourceSaver.save(...)`)!

```mermaid
flowchart LR
    Coin["🪙 Монетка / 👹 Гоблин"] -->|"изменяет данные"| PD["📇 PlayerData (Resource)\nМонеты, Очки, ХП"]
    GM["🎬 GameManager (Autoload)\nСмена сцен + Чекпоинт"] ---|"хранит карточку"| PD
    PD -->|"шлёт сигнал в эфир"| EB["📻 EventBus (Autoload)\nТолько глобальные signal"]
    EB -->|"coins_changed"| HUD_Coin["UI: CoinLabel"]
    EB -->|"coins_changed"| Portal["🚪 LevelPortal"]
    EB -->|"player_health_changed"| HUD_HP["UI: HealthBar"]
    EB -->|"score_changed"| HUD_Score["UI: ScoreLabel + Перк героя"]
```

---

### 1.3. 🎮 Где Синглтоны и Шина Событий работают в БОЛЬШИХ известных играх?

1. **🎵 Непрерывная музыка между комнатами и смертями (`AudioManager` — *Celeste*, *Hollow Knight*, *Undertale*):**
   - В *Celeste* игрок умирает на шипах сотни раз, и сцена уровня мгновенно перезагружается. Почему фоновая музыка при смерти **не обрывается и не начинается с нуля**? Потому что музыкальный плеер живёт в вечном Синглтоне `AudioManager` над уровнями!
2. **🏆 Достижения (Ачивки) и квесты (`EventBus` — *Minecraft*, *Brawl Stars*, *Genshin Impact*, игры в *Steam*):**
   - Для ачивки *«Победи 100 гоблинов»* скрипт гоблина не знает ни про Steam, ни про окно квестов! Гоблин при гибели просто шлёт в `EventBus` один сигнал `enemy_defeated("goblin")`, а дневник квестов и система достижений сами тихонько слушают эту радиоволну!
3. **💾 Настройки и сохранения (`Settings / SaveManager` — *Terraria*, *Stardew Valley*):**
   - Вы убавили громкость звука в Главном меню на `40%`, выбрали язык и загрузили профиль персонажа. Главное меню закрылось, загрузилась Ферма, потом Пещера — настройки и карточки данных `Resource` переезжают между сценами через Синглтон!
4. **💥 Синхронные комбо-эффекты удара (`EventBus` — *Dead Cells*, *Katana ZERO*, *Super Smash Bros.*):**
   - При критическом ударе по боссу в `EventBus` летит один сигнал `critical_hit`: от него одновременно трясётся камера, на долю секунды замедляется время (*hitstop*), гремит звук удара и вспыхивает полоска босса — 4 системы сработали слаженно, не зная друг о друге!
5. **🌐 Связь с сервером в мультиплеере (`NetworkManager` — *Among Us*, *Fortnite*, сетевой *Minecraft*):**
   - При переходе игроков из комнаты ожидания (Лобби) на игровую карту сцена Лобби удаляется. Чтобы соединение с сервером не оборвалось, сетевой менеджер всегда живёт в `Autoload`!

---

### 1.4. ⚠️ Золотое правило производительности: почему в Синглтон НЕЛЬЗЯ пихать всё подряд!

> **Обязательно проговариваем с детьми:**  
> *«Синглтон — это как походный рюкзак при переходе из класса в класс: мы берём с собой только дневник и кошелёк, но **не тащим на спине школьные парты и шкафы**!»*

1. **Оперативная память (RAM) занята вечно:** обычная сцена уровня при уходе на следующую карту удаляется и освобождает память компьютера. А всё, что лежит в `Autoload`, **висит в памяти от запуска до закрытия игры**. Тяжёлым текстурам, звукам уровней и толпам врагов там не место!
2. **Бережём процессор (CPU) — никаких лишних `_process(delta)`:** если повесить в Синглтон тяжёлый расчёт в `_process`, он будет крутиться 60 раз в секунду всю игру (даже в меню паузы!). В наших `EventBus`, `PlayerData` и `GameManager` **вообще нет `_process`** — в покое они тратят **`0%` процессора** и срабатывают только в момент события!
3. **Никаких прямых ссылок на узлы уровня:** если сохранить в Синглтон ссылку на гоблина с 1-го уровня, то на 2-м уровне гоблин удалится, а в Синглтоне останется сломанная ссылка на «призрака» (ошибка `previously freed instance`).
4. **Игровые механики живут на персонажах, а не в хранилище данных:** карточки данных только хранят числа и сообщают об их изменении в `EventBus`, а бег, удары, таймеры неуязвимости и боевые перки остаются в компонентах персонажей!

---

## 🛠️ Шаг 2 (00:18 – 00:32). Наводим порядок в папках и создаём `EventBus`, `PlayerData` и `GameManager`

**Зачем делаем этот шаг:** Раз уж сегодня занятие по архитектуре проекта, сначала рассортируем разросшиеся папки `scenes/` и `scripts/` по понятным «полочкам», а затем заложим фундамент из трёх крошечных скриптов (по 10–15 строк каждый!).

### 2.0. Раскладываем сцены и скрипты по тематическим подпапкам

> **⚠️ Важнейшее правило для детей перед перемещением файлов:**  
> *«Ребята, перетаскивать сцены и скрипты по новым папкам нужно **ТОЛЬКО внутри нижней левой панели Файловой системы (`FileSystem`) самого редактора Godot**, а НИ В КОЕМ СЛУЧАЕ не через Проводник Windows! Когда вы перетаскиваете файл внутри Godot, движок сам автоматически обновляет все пути во всех сценах, и ни одна ссылка не ломается!»*

Раскладываем файлы по зеркальным папкам (названия сцен и скриптов совпадают по смыслу):
- **`scenes/`**:
  - `levels/` — карты уровней (`world.tscn`, `level_2.tscn`)
  - `characters/` — персонажи (`player.tscn`, `enemy.tscn`, `training_dummy.tscn`)
  - `objects/` — интерактивные объекты и ловушки (`coin.tscn`, `damage_zone.tscn`, `level_portal.tscn`)
  - `ui/` — интерфейс (`hud.tscn`)
- **`scripts/`**:
  - `autoload/` — вечные глобальные синглтоны (`event_bus.gd`, `game_manager.gd`)
  - `data/` — модульные `Resource`-карточки данных (`player_data.gd`, в будущем — `inventory_data.gd`, `world_data.gd`)
  - `characters/` — логика персонажей (`player.gd`, `enemy.gd`, `training_dummy.gd`)
  - `components/` — универсальные компоненты-кубики (`health_component.gd`, `hitbox.gd`, `hurtbox.gd`, `knockback_component.gd`)
  - `objects/` — скрипты объектов карты (`coin.gd`, `level_portal.gd`)
  - `camera/` — система камеры (`game_camera.gd`, `intro_camera.gd`, `camera_room.gd`, `camera_frame.gd`)
  - `ui/` — виджеты интерфейса (`health_bar.gd`, `coin_counter.gd`, `score_counter.gd`)

---

### 2.1. Пишем радиовышку `scripts/autoload/event_bus.gd` (начинаем с волны монет!)

> **⚠️ Важнейшее правило для детей перед перемещением файлов:**  
> *«Ребята, перетаскивать сцены и скрипты по новым папкам нужно **ТОЛЬКО внутри нижней левой панели Файловой системы (`FileSystem`) самого редактора Godot**, а НИ В КОЕМ СЛУЧАЕ не через Проводник Windows! Когда вы перетаскиваете файл внутри Godot, движок сам автоматически обновляет все пути во всех сценах, и ни одна ссылка не ломается!»*

Раскладываем файлы по зеркальным папкам (названия сцен и скриптов совпадают по смыслу):
- **`scenes/`**:
  - `levels/` — карты уровней (`world.tscn`, `level_2.tscn`)
  - `characters/` — персонажи (`player.tscn`, `enemy.tscn`, `training_dummy.tscn`)
  - `objects/` — интерактивные объекты и ловушки (`coin.tscn`, `damage_zone.tscn`, `level_portal.tscn`)
  - `ui/` — интерфейс (`hud.tscn`)
- **`scripts/`**:
  - `autoload/` — вечные глобальные синглтоны (`event_bus.gd`, `game_manager.gd`)
  - `data/` — модульные `Resource`-карточки данных (`player_data.gd`, в будущем — `inventory_data.gd`, `world_data.gd`)
  - `characters/` — логика персонажей (`player.gd`, `enemy.gd`, `training_dummy.gd`)
  - `components/` — универсальные компоненты-кубики (`health_component.gd`, `hitbox.gd`, `hurtbox.gd`, `knockback_component.gd`)
  - `objects/` — скрипты объектов карты (`coin.gd`, `level_portal.gd`)
  - `camera/` — система камеры (`game_camera.gd`, `intro_camera.gd`, `camera_room.gd`, `camera_frame.gd`)
  - `ui/` — виджеты интерфейса (`health_bar.gd`, `coin_counter.gd`, `score_counter.gd`)

---

### 2.1. Пишем радиовышку `scripts/autoload/event_bus.gd` (начинаем с волны монет!)

1. Создаём скрипт **`res://scripts/autoload/event_bus.gd`** (наследуется от `Node`):
   - Объявляем наш первый глобальный сигнал `signal coins_changed(total_coins: int)`.
   - *(Поясняем детям строчку `@warning_ignore("unused_signal")`: так как сама радиовышка только хранит список волн, а вещают в неё другие скрипты снаружи, эта пометка говорит редактору Godot: «Не переживай, этот сигнал используется из других файлов, не рисуй жёлтое предупреждение!»).*

```gdscript
extends Node

# Чистая Шина Событий («Радиостанция»): только глобальные сигналы, без переменных и логики.

@warning_ignore("unused_signal")
signal coins_changed(total_coins: int)
```

---

### 2.2. Пишем карточку данных игрока `scripts/data/player_data.gd` (пока только монеты!)

1. Создаём папку `res://scripts/data/` и внутри неё скрипт **`res://scripts/data/player_data.gd`** (в окне создания выбираем `Inherits: Resource`!):
   - **📦 Какие переменные создаём?**
     - Здесь мы **пишем** `class_name PlayerData` (`extends Resource`) — ведь это не узел `Autoload`, а тип нашей карточки данных!
     - `const MIN_VALUE: int = 0` и **`@export var coins: int = MIN_VALUE`**.  
       *(Обязательно объясняем детям секрет `@export` в `Resource`: пометка `@export` не только красиво показывает монеты в Инспекторе, но и говорит Godot: «Эту переменную нужно копировать при создании чекпоинта и сохранять в файл сохранения!»).*
   - **🧠 Алгоритм метода `add_coins(amount)`:** прибавляет монеты к `coins` и объявляет новость в радиовышку `EventBus.coins_changed.emit(coins)`.

```gdscript
class_name PlayerData
extends Resource

const MIN_VALUE: int = 0

@export var coins: int = MIN_VALUE

func add_coins(amount: int = 1) -> void:
	assert(amount > 0, "PlayerData: количество монет должно быть больше 0!")
	coins += amount
	EventBus.coins_changed.emit(coins)
```

---

### 2.3. Создаём `scripts/autoload/game_manager.gd`, регистрируем `Autoload` и смотрим вкладку `Remote`!

1. Создаём скрипт **`res://scripts/autoload/game_manager.gd`** (`extends Node`), который держит экземпляр нашей карточки `PlayerData`:

```gdscript
extends Node

@export var player_data: PlayerData = PlayerData.new()
```

> **⚠️ Важная ловушка Godot 4 (предупреждаем детей!):**  
> В `event_bus.gd` и `game_manager.gd` мы **НЕ пишем `class_name`**! Почему? Потому что сейчас в настройках `Autoload` движок сам создаст глобальные имена `EventBus` и `GameManager`. Если продублировать их через `class_name`, имена столкнутся, и Godot выдаст ошибку `Class hides an autoload singleton`!

2. **Подключаем оба синглтона в `Autoload` (важен порядок!):**
   - Открываем **Проект (Project) ➔ Настройки проекта (Project Settings) ➔ Глобальные (Globals) ➔ Автозагрузка (Autoload)**.
   - **Первым** добавляем `res://scripts/autoload/event_bus.gd` с именем **`EventBus`** ➔ **Add** *(радиовышка должна включаться самой первой в игре!)*.
   - **Вторым** добавляем `res://scripts/autoload/game_manager.gd` с именем **`GameManager`** ➔ **Add**.

> **🎬 Запускаем `F5` и показываем детям двойной «рентген» во вкладке `Remote`!**  
> 1. Не закрывая игру, в левой панели **Сцена (Scene)** переключаемся с `Local` на **`Remote`**.  
> 2. Дети видят внутри `root` сразу три соседа: **`EventBus`**, **`GameManager`** и текущий уровень **`World`**!  
> 3. А теперь **кликаем мышкой по `GameManager` во вкладке `Remote`** и смотрим в правую панель **Инспектор**: там лежит настоящая карточка **`Player Data`**, и если её развернуть — внутри видно живое поле **`Coins: 0`**!

---

## 🪙 Шаг 3 (00:32 – 00:45). Переводим монеты на `PlayerData` и `EventBus`

**Зачем делаем этот шаг:** Отрежем старые провода между монеткой, узлом игрока и `HUD`!

### 3.1. Обновляем монетку `scripts/objects/coin.gd` и счётчик `scripts/ui/coin_counter.gd`

1. Открываем **`res://scripts/objects/coin.gd`**:
   - Раньше монетка искала кошелёк внутри узла героя: `player.coin_wallet.add_coins(coin_value)`.
   - Теперь монетка кладёт золото прямо в карточку данных игрока:
     ```gdscript
     GameManager.player_data.add_coins(coin_value)
     ```
2. Открываем **`res://scripts/ui/coin_counter.gd`** (висит на надписи `CoinLabel` в `scenes/ui/hud.tscn`):
   - Стираем `@export var coin_wallet: CoinWallet` и `assert` — счётчику больше не нужны никакие провода из Инспектора!
   - Подключаемся к радиоволне `EventBus.coins_changed` и сразу выводим текущий баланс `GameManager.player_data.coins`:

```gdscript
extends Label

func _ready() -> void:
	EventBus.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(GameManager.player_data.coins)

func _on_coins_changed(total_coins: int) -> void:
	text = str(total_coins)
```

3. **Удаляем старый `CoinWallet`:**
   - В сцене `scenes/characters/player.tscn` удаляем узел `CoinWallet`, в `scripts/characters/player.gd` удаляем `@export var coin_wallet: CoinWallet` и его `assert`, а файл `scripts/coin_wallet.gd` удаляем из проекта.

> **🎬 Запускаем `F5` и проверяем!**  
> Собираем монетки на уровне — счётчик в углу экрана мгновенно растёт, а если заглянуть во вкладку `Remote ➔ GameManager ➔ Player Data`, там прямо на глазах увеличивается число `Coins`!

---

## ❤️ Шаг 4 (00:45 – 01:00). Переводим ХП героя в `PlayerData` и делаем `HUD` полностью независимым!

> **Вопрос классу на понимание архитектуры:**  
> *«Ребята, мы удалили `CoinWallet` из игрока. А нужно ли удалять узел `HealthComponent` из проекта?»*  
> **Ответ:**  
> *«Нет! Всю боевую математику (вычитание урона, таймер неуязвимости `0.8` сек, определение смерти) по-прежнему считает универсальный `HealthComponent` — ведь он работает одинаково и на герое, и на гоблинах, и на манекенах! А карточка `PlayerData` будет лишь **запоминать остаток ХП героя между уровнями** и транслировать сигнал в `EventBus` для экранной полоски `HealthBar`!»*

### 4.1. Добавляем сигнал здоровья в `EventBus` и поля здоровья в `PlayerData`

1. В **`res://scripts/autoload/event_bus.gd`** добавляем радиоволну изменения ХП игрока:
   ```gdscript
   @warning_ignore("unused_signal")
   signal player_health_changed(current_health: int, max_health: int)
   ```
2. В **`res://scripts/data/player_data.gd`**:
   - **📦 Какие переменные нужны и зачем?**
     - Константы `const MIN_ALIVE_HEALTH: int = 1` и `const DEFAULT_MAX_HEALTH: int = 5`.
     - `@export var max_health: int = DEFAULT_MAX_HEALTH` и `@export var current_health: int = DEFAULT_MAX_HEALTH` — максимальное и текущее здоровье героя.
     - `@export_storage var is_health_initialized: bool = false` — скрытый флажок памяти: на самом первом уровне даём герою полное здоровье (`5 из 5`), а при переходе на Уровень 2 (когда флажок уже `true`) не лечим его чудесным образом, а возвращаем тот остаток ХП, с которым он зашёл в портал! *(Пометка `@export_storage` сохраняет переменную при копировании чекпоинта, но не загромождает Инспектор).*
   - **🧠 Алгоритм методов здоровья в `PlayerData`:**
     - `sync_health(character_max_health)`: вызывается героем при появлении на сцене, синхронизирует ХП, вещает сигнал в `EventBus` и возвращает сохранённое число жизней.
     - `update_health(new_health, character_max_health)`: вызывается героем при каждом ранении или лечении, записывает новое ХП в карточку и вещает в `EventBus.player_health_changed`.
     - `restore_full_health()`: восстанавливает `current_health = max_health` при возрождении после смерти.
   - **💻 Дописываем в `res://scripts/data/player_data.gd`:**

```gdscript
const MIN_ALIVE_HEALTH: int = 1
const DEFAULT_MAX_HEALTH: int = 5

@export var max_health: int = DEFAULT_MAX_HEALTH
@export var current_health: int = DEFAULT_MAX_HEALTH
@export_storage var is_health_initialized: bool = false

func sync_health(character_max_health: int) -> int:
	assert(character_max_health > 0, "PlayerData: максимальное здоровье должно быть больше 0!")
	max_health = character_max_health
	if not is_health_initialized:
		current_health = max_health
		is_health_initialized = true
	else:
		current_health = clampi(current_health, MIN_ALIVE_HEALTH, max_health)
	
	EventBus.player_health_changed.emit(current_health, max_health)
	return current_health

func update_health(new_health: int, character_max_health: int) -> void:
	max_health = character_max_health
	current_health = clampi(new_health, MIN_VALUE, max_health)
	EventBus.player_health_changed.emit(current_health, max_health)

func restore_full_health() -> void:
	current_health = max_health
```

---

### 4.2. Подключаем `HealthComponent`, `Player` и полоску `HealthBar`

1. **В `res://scripts/components/health_component.gd`** добавляем публичный метод `set_health(value: int)`, чтобы `Player` при старте уровня мог установить себе сохранённое здоровье из карточки:
   ```gdscript
   func set_health(value: int) -> void:
   	_set_health(value)
   ```
2. **В `res://scripts/characters/player.gd`:**
   - В `_ready()` **сначала** берём сохранённое здоровье из `GameManager.player_data.sync_health(...)` и передаём в `health_component.set_health(saved_health)`, а **потом** подключаем сигнал `health_changed`:
     ```gdscript
     	var saved_health: int = GameManager.player_data.sync_health(health_component.max_health)
     	health_component.set_health(saved_health)
     	
     	health_component.health_changed.connect(_on_health_changed)
     	hurtbox.hit_received.connect(_on_hurtbox_hit_received)
     	health_component.died.connect(_on_died)
     ```
   - Внизу `player.gd` передаём изменения ХП в карточку игрока:
     ```gdscript
     func _on_health_changed(current_health: int, max_health: int) -> void:
     	GameManager.player_data.update_health(current_health, max_health)
     ```
3. **В `res://scripts/ui/health_bar.gd` делаем умный двойной режим (обязательно разбираем с детьми!):**
   - Этим же скриптом `health_bar.gd` работают маленькие полоски ХП **над головами манекенов и гоблинов**!
   - Поэтому пишем чистую развилку:
     - **Если `health_component != null`** (как внутри сцены `enemy.tscn` и `training_dummy.tscn`) — полоска показывает локальное здоровье этого конкретного врага!
     - **А если `health_component == null`** (в нашем экранном `hud.tscn` поле оставлено пустым!) — полоска сама читает `GameManager.player_data` и подписывается на радиоволну `EventBus.player_health_changed`!

```gdscript
func _ready() -> void:
	min_value = HealthComponent.MIN_HEALTH
	if health_component != null:
		max_value = health_component.max_health
		value = health_component.current_health
		health_component.health_changed.connect(_on_health_changed)
	else:
		max_value = GameManager.player_data.max_health
		value = GameManager.player_data.current_health
		EventBus.player_health_changed.connect(_on_health_changed)
```

4. **🎉 Торжественный момент в `scenes/levels/world.tscn`:**
   - Нажимаем правой кнопкой мыши по жёлтому узлу **`HUD`** в дереве `world.tscn` и **выключаем `Editable Children`**! То же самое выключаем у **`Player`**!
   - Теперь `HUD` — полностью автономная сцена: бросаем её на любой новый уровень, и полоска ХП со счётчиком монет работают сами без единого провода!

> **🎬 Запускаем `F5` и проверяем!**  
> Получаем удар от шипов и бьём гоблина: большая полоска `HealthBar` в левом верхнем углу плавно уменьшается через `EventBus`, а мини-полоска над гоблином показывает здоровье именно этого гоблина!

---

## 🚪 Шаг 5 (01:00 – 01:15). Чекпоинт в 1 строчку (`duplicate`), Портал по кнопке `E` и Уровень 2!

**Зачем делаем этот шаг:** Сейчас увидим, ради чего разработчики так любят `Resource`-карточки в Godot 4, и совершим настоящее путешествие через портал с первого уровня на второй!

### 5.1. Дописываем чекпоинт, смену уровней и конец игры в `scripts/autoload/game_manager.gd`

> **Показываем детям суперсилу `Resource.duplicate(true)`:**  
> *«Представьте, что игрок перешёл на Уровень 2 с `6` монетами в кармане. На Уровне 2 он собрал ещё `2` монеты (стало `8`), но упал на шипы и погиб! Уровень 2 перезагружается заново, и эти 2 монетки снова появляются на платформах.  
> Чтобы игрок не мог бесконечно фармить монеты смертями, нам нужно вернуть его карточку к состоянию на момент входа на Уровень 2 (`6` монет).  
> Если бы мы хранили данные кучей обычных переменных, нам пришлось бы вручную копировать каждую переменную туда-обратно (`_checkpoint_coins`, `_checkpoint_ammo`, `_checkpoint_keys`...).  
> А так как `PlayerData` — это карточка `Resource`, мы просто пишем **ОДНУ строчку**: `_checkpoint_player_data = player_data.duplicate(true)` — она делает полную фотокопию всей карточки игрока со всеми её будущими полями и вложенными ресурсами!»*

1. В **`res://scripts/data/player_data.gd`** добавляем вспомогательный метод `broadcast_all()`, чтобы после отката карточки при смерти разом обновить все виджеты в `HUD`:
   ```gdscript
   func broadcast_all() -> void:
   	EventBus.coins_changed.emit(coins)
   	EventBus.player_health_changed.emit(current_health, max_health)
   ```
2. В **`res://scripts/autoload/game_manager.gd`** дописываем управление чекпоинтом, переходами и финалом игры:
   - **`save_checkpoint()`**: делает копию карточки `player_data.duplicate(true)`.
   - **`restart_after_death()`**: восстанавливает карточку из копии `_checkpoint_player_data.duplicate(true)`, полностью лечит ХП героя (`restore_full_health()`), обновляет `HUD` (`broadcast_all()`) и перезагружает текущий уровень! *(В `scripts/characters/player.gd` в методе `_on_died()` ставим вызов `GameManager.restart_after_death()`).*
   - **`change_level(next_scene_path)`**: сохраняет новый чекпоинт перед входом на следующий уровень и переключает сцену командой `get_tree().call_deferred("change_scene_to_file", next_scene_path)`.
   - **`finish_game()`**: печатает победную статистику в консоль, ждёт `0.15` сек (`QUIT_FLUSH_DELAY`), чтобы текст гарантированно успел долететь до панели `Output` редактора, и закрывает игру (`get_tree().quit()`).

```gdscript
extends Node

const QUIT_FLUSH_DELAY: float = 0.15

@export var player_data: PlayerData = PlayerData.new()

var _checkpoint_player_data: PlayerData
var _is_finishing: bool = false

func _ready() -> void:
	save_checkpoint()

func save_checkpoint() -> void:
	_checkpoint_player_data = player_data.duplicate(true) as PlayerData

func restart_after_death() -> void:
	player_data = _checkpoint_player_data.duplicate(true) as PlayerData
	player_data.restore_full_health()
	player_data.broadcast_all()
	get_tree().call_deferred("reload_current_scene")

func change_level(next_scene_path: String) -> void:
	assert(next_scene_path != "", "GameManager: путь к следующей сцене пуст!")
	save_checkpoint()
	get_tree().call_deferred("change_scene_to_file", next_scene_path)

func finish_game() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	
	print("========================================")
	print("ПОБЕДА! Игра успешно пройдена!")
	print("Собрано монет: %d" % player_data.coins)
	print("========================================")
	
	await get_tree().create_timer(QUIT_FLUSH_DELAY).timeout
	get_tree().quit()
```

---

### 5.2. Создаём сцену портала `scenes/objects/level_portal.tscn` с входом по клавише `E`

> **Три важных правила проектирования портала (разбираем с классом!):**  
> 1. **Портал сам знает, куда он ведёт:** добавляем `@export_file("*.tscn") var next_scene_path: String` (в Инспекторе появится выбор файла следующего уровня!) и галочку `@export var is_final_portal: bool = false` для финального выхода из игры.  
> 2. **Вход по кнопке `E`, а не от случайного касания:** чтобы во время боя с гоблином игрок случайно не задел портал спиной и не улетел с уровня против воли, делаем вход осознанным — по клавише взаимодействия **`E` (`"[E] Войти"`)**!  
> 3. **Слои отрисовки через порядок в Дереве сцены (НЕ трогаем `Z Index`!):**  
>    В Godot 2D само **Дерево сцены работает как слои в Photoshop**: узлы выше в списке рисуются дальше на фоне, узлы ниже — поверх них!  
>    Менять вручную цифры `Z Index` опасно: легко забыть, где какое число, а если поставить порталу `Z Index = -1`, он вообще **пропадёт за фоновыми горами `Parallax`** (потому что горы стоят на `0`)!  
>    Поэтому оставляем `Z Index = 0` везде, а `LevelPortal` в дереве уровня просто ставим **сразу после `TileMapLayers`, но ВЫШЕ `Player`, `Dummies` и `Enemies`** — тогда портал виден перед горами, а игрок и враги всегда проходят перед аркой!

1. В **Project Settings ➔ Input Map** создаём действие **`interact`** на клавишу **`E`** (плюс кнопка `Y` на геймпаде).
2. Собираем сцену **`res://scenes/objects/level_portal.tscn`** (`Area2D`, `Collision Layer = 0`, **`Collision Mask = 2` (`Player`)**):
   - Дочерние узлы: `AnimatedSprite` (`4` кадра из `assets/animations/portal/portal.png`, `7 FPS`, `Autoplay = on`), `CollisionShape2D` (`18 × 26` px, `Position = (0, 2)`) и надпись над аркой `HintLabel` (`offset_top = -30`, текст `"[E] Войти"`).
3. Пишем базовый скрипт **`res://scripts/objects/level_portal.gd`**:
   - При входе героя (`body_entered`) показываем надпись `"[E] Войти"`, при выходе (`body_exited`) прячем.
   - При нажатии `"interact"` (`E`) внутри арки вызываем `GameManager.change_level(next_scene_path)` (или `GameManager.finish_game()`, если `is_final_portal == true`).
4. Размещаем `LevelPortal` в конце обоих уровней (**в дереве сцены — сразу под `TileMapLayers` / `LevelBounds`, выше `Player` и `Enemies`!**):
   - На `world.tscn` (`Position = (2336, 256)`, `Scale = (2, 2)`) выбираем **`Next Scene Path = res://scenes/levels/level_2.tscn`**.
   - На `level_2.tscn` (`Position = (880, 256)`, `Scale = (2, 2)`) включаем **`Is Final Portal = true`**.

> **🎬 Главный ВАУ-тест урока (`F5`):**  
> 1. Собираем монетки на Уровне 1, получаем удар от гоблина (полоска `HealthBar` заполнена на `80%`).  
> 2. Подходим к порталу — герой стоит **перед** каменной аркой, сверху горит `"[E] Войти"`. Жмём **`E`**!  
> 3. Загружается **Уровень 2**: в углу экрана **все собранные монеты на месте**, и полоска здоровья `HealthBar` стоит ровно на тех же **`80%`**!  
> 4. Доходим до финального портала 2-го уровня, жмём **`E`** — в консоль `Output` выводится победная рамка, и игра закрывается!

---

## 🌟 Шаг 6 (01:15 – 01:26, резерв под конец занятия). Ещё две механики на `EventBus` без раздувания Синглтона!

*(Разбираем эти две мини-механики в оставшиеся 10–15 минут урока: они идеально закрепляют работу `EventBus` и показывают, как добавлять новые фичи, сохраняя `GameManager` и `PlayerData` маленькими и чистыми!).*

### 6А. Дополнительная механика №1: Боевые очки (`Score`) + перк героя «Лечение за каждые 200 очков»!

> **Показываем детям чистое разделение данных и игровой механики:**  
> *«Давайте начислять очки за подвиги: `+10` за монетку, `+50` за манекен, `+100` за победу над гоблином — а **каждые `200` набранных очков пусть лечат раненому герою `+1` единицу здоровья**!  
> А теперь вопрос на засыпку: **ГДЕ мы напишем правило лечения за 200 очков?** Внутри `PlayerData` или внутри самого `Player`?  
> Внутри **`Player`**! Карточка `PlayerData` должна только считать число `score` и отправлять сигнал `EventBus.score_changed`. А радиоволну `EventBus.score_changed` будут одновременно слушать **два независимых подписчика**: надпись `ScoreLabel` в `HUD` (обновит текст) и сам `Player` (проверит порог `200` очков и подлечит свой `HealthComponent`)! Благодаря этому карточка данных остаётся абсолютно чистой!»*

1. **Добавляем сигнал и поле `score`:**
   - В `scripts/autoload/event_bus.gd`: `@warning_ignore("unused_signal")` + `signal score_changed(total_score: int)`.
   - В `scripts/data/player_data.gd`: `@export var score: int = MIN_VALUE`, метод `add_score(points)` (прибавляет `score` и шлёт `EventBus.score_changed.emit(score)`), плюс добавляем `EventBus.score_changed.emit(score)` в `broadcast_all()` (и вывод очков в `GameManager.finish_game()`).
2. **Кто начисляет очки (отправители):**
   - Монетка (`coin.gd`, `@export var score_value: int = 10`): `if score_value > 0: GameManager.player_data.add_score(score_value)`.
   - Манекен (`training_dummy.gd`, `@export var score_reward: int = 50`) и Гоблин (`enemy.gd`, `@export var score_reward: int = 100`) в `_on_died()`: `if score_reward > 0: GameManager.player_data.add_score(score_reward)`.
3. **Подписчик №1 — счётчик очков в `HUD` (`scenes/ui/hud.tscn` ➔ `ScoreLabel`, скрипт `res://scripts/ui/score_counter.gd`):**
   ```gdscript
   extends Label

   @export var prefix: String = "Очки: "

   func _ready() -> void:
   	EventBus.score_changed.connect(_on_score_changed)
   	_on_score_changed(GameManager.player_data.score)

   func _on_score_changed(total_score: int) -> void:
   	text = prefix + str(total_score)
   ```
4. **Подписчик №2 — перк самоисцеления в `scripts/characters/player.gd`:**
   - Добавляем настройки `@export var score_per_heal: int = 200`, `@export var score_heal_amount: int = 1` и переменную следующей планки `var _next_heal_score: int = 0`.
   - При старте уровня вычисляем ближайшую планку кратную `200` (`((GameManager.player_data.score / score_per_heal) + 1) * score_per_heal` — например, если со старта `0` или `180` очков, планка `200`; если с прошлого уровня уже `230` очков — следующая планка `400`!) и подписываемся на `EventBus.score_changed`:
   ```gdscript
   func _init_score_heal_threshold() -> void:
   	if score_per_heal <= 0:
   		return
   	_next_heal_score = ((GameManager.player_data.score / score_per_heal) + 1) * score_per_heal

   func _on_score_changed(total_score: int) -> void:
   	if score_per_heal <= 0 or health_component.current_health <= HealthComponent.MIN_HEALTH:
   		return
   	
   	while total_score >= _next_heal_score:
   		_next_heal_score += score_per_heal
   		health_component.set_health(health_component.current_health + score_heal_amount)
   ```

---

### 6Б. Дополнительная механика №2: Собственный замок портала на монеты текущего уровня!

> **Почему правила замка хранит сам портал, а не `GameManager`?**  
> *«На Уровне 1 портал может требовать `5` монет, на Уровне 2 — `8` монет, а на арене босса — `0` монет! При этом, если проверять общий баланс `GameManager.player_data.coins >= 5`, то на Уровне 2 портал окажется сразу открыт за счёт старых монет с первого уровня!  
> Поэтому каждый `LevelPortal` при старте сцены запоминает стартовый баланс `_initial_coins = GameManager.player_data.coins`, слушает радиоволну `EventBus.coins_changed` и сам считает собранные именно здесь монеты: **`GameManager.player_data.coins - _initial_coins`**!»*

- Пока `collected_on_level < required_coins`: портал полупрозрачный (`0.45`), над ним горит `"Монет: 2/5"`, вход закрыт.
- Как только собрана 5-я монета на уровне: портал вспыхивает на полную яркость (`1.0`), а при подходе игрока показывает `"[E] Войти"`!

---

### 📄 Полные итоговые скрипты архитектуры для сверки преподавателя

<details>
<summary><b>1. <code>res://scripts/autoload/event_bus.gd</code> (12 строк — чистая Шина Событий)</b></summary>

```gdscript
extends Node

# Чистая Шина Событий («Радиостанция»): только глобальные сигналы, без переменных и логики.

@warning_ignore("unused_signal")
signal coins_changed(total_coins: int)

@warning_ignore("unused_signal")
signal score_changed(total_score: int)

@warning_ignore("unused_signal")
signal player_health_changed(current_health: int, max_health: int)
```
</details>

<details>
<summary><b>2. <code>res://scripts/data/player_data.gd</code> (49 строк — модульная карточка данных игрока)</b></summary>

```gdscript
class_name PlayerData
extends Resource

const MIN_VALUE: int = 0
const MIN_ALIVE_HEALTH: int = 1
const DEFAULT_MAX_HEALTH: int = 5

@export var coins: int = MIN_VALUE
@export var score: int = MIN_VALUE
@export var max_health: int = DEFAULT_MAX_HEALTH
@export var current_health: int = DEFAULT_MAX_HEALTH
@export_storage var is_health_initialized: bool = false

func add_coins(amount: int = 1) -> void:
	assert(amount > 0, "PlayerData: количество монет должно быть больше 0!")
	coins += amount
	EventBus.coins_changed.emit(coins)

func add_score(points: int) -> void:
	assert(points > 0, "PlayerData: количество очков должно быть больше 0!")
	score += points
	EventBus.score_changed.emit(score)

func sync_health(character_max_health: int) -> int:
	assert(character_max_health > 0, "PlayerData: максимальное здоровье должно быть больше 0!")
	max_health = character_max_health
	if not is_health_initialized:
		current_health = max_health
		is_health_initialized = true
	else:
		current_health = clampi(current_health, MIN_ALIVE_HEALTH, max_health)
	
	EventBus.player_health_changed.emit(current_health, max_health)
	return current_health

func update_health(new_health: int, character_max_health: int) -> void:
	max_health = character_max_health
	current_health = clampi(new_health, MIN_VALUE, max_health)
	EventBus.player_health_changed.emit(current_health, max_health)

func restore_full_health() -> void:
	current_health = max_health

func broadcast_all() -> void:
	EventBus.coins_changed.emit(coins)
	EventBus.score_changed.emit(score)
	EventBus.player_health_changed.emit(current_health, max_health)
```
</details>

<details>
<summary><b>3. <code>res://scripts/autoload/game_manager.gd</code> (39 строк — компактный менеджер сцен и чекпоинтов)</b></summary>

```gdscript
extends Node

const QUIT_FLUSH_DELAY: float = 0.15

@export var player_data: PlayerData = PlayerData.new()

var _checkpoint_player_data: PlayerData
var _is_finishing: bool = false

func _ready() -> void:
	save_checkpoint()

func save_checkpoint() -> void:
	_checkpoint_player_data = player_data.duplicate(true) as PlayerData

func restart_after_death() -> void:
	player_data = _checkpoint_player_data.duplicate(true) as PlayerData
	player_data.restore_full_health()
	player_data.broadcast_all()
	get_tree().call_deferred("reload_current_scene")

func change_level(next_scene_path: String) -> void:
	assert(next_scene_path != "", "GameManager: путь к следующей сцене пуст!")
	save_checkpoint()
	get_tree().call_deferred("change_scene_to_file", next_scene_path)

func finish_game() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	
	print("========================================")
	print("ПОБЕДА! Игра успешно пройдена!")
	print("Собрано монет: %d | Набрано очков: %d" % [player_data.coins, player_data.score])
	print("========================================")
	
	await get_tree().create_timer(QUIT_FLUSH_DELAY).timeout
	get_tree().quit()
```
</details>

<details>
<summary><b>4. <code>res://scripts/objects/level_portal.gd</code> (67 строк — портал уровня с замком на монеты)</b></summary>

```gdscript
extends Area2D

const LOCKED_ALPHA: float = 0.45
const UNLOCKED_ALPHA: float = 1.0
const ENTER_PROMPT: String = "[E] Войти"

@export_file("*.tscn") var next_scene_path: String
@export var is_final_portal: bool = false
@export var required_coins: int = 5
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
```
</details>

---

## 💡 Шаг 7 (01:26 – 01:30). Итоги, шпаргалка частых ошибок и идея на ДЗ

### Три главных вопроса классу на закрепление:
1. *Чем отличается `EventBus` от `GameManager`?* — В `EventBus` живут только радиосигналы (`0` переменных и `0` функций), а `GameManager` управляет переходами между уровнями и хранит карточки данных.
2. *Что мы сделаем в будущем, когда нужно будет хранить состояние мира (открытые сундуки, побеждённых боссов) или инвентарь героя, чтобы `PlayerData` не разросся?* — Создадим отдельные маленькие карточки `WorldData` (рядом с `player_data` в `GameManager`) и `InventoryData` (внутри `PlayerData`)!
3. *Почему переменная в `PlayerData` помечена через `@export`?* — Чтобы она была видна в Инспекторе во вкладке `Remote` и автоматически копировалась одной строкой `duplicate(true)` при сохранении чекпоинта!

### Шпаргалка частых детских ошибок на уроке:

| Что пошло не так у ученика | В чём причина | Как быстро починить |
| :--- | :--- | :--- |
| **Ошибка `Class "EventBus" / "GameManager" hides an autoload singleton`** | В начале `event_bus.gd` или `game_manager.gd` написали `class_name`. | Удалить `class_name` из обоих `Autoload`-скриптов (`class_name PlayerData` нужен только у `Resource`-карточки!). |
| **Ошибка `Identifier "EventBus" not declared`** | Забыли добавить `event_bus.gd` в **Project Settings ➔ Autoload** или поставили его ниже `GameManager`. | Добавить `EventBus` в `Autoload` и стрелочкой поднять его на **первое место** выше `GameManager`. |
| **При смерти на Уровне 2 монеты сбрасываются в `0`, а не к началу Уровня 2** | В `PlayerData` у поля `coins` забыли написать `@export`, поэтому `duplicate(true)` его не скопировал! | В `Resource`-карточках все сохраняемые поля обязательно помечать `@export` (или `@export_storage`). |
| **На `world.tscn` при запуске вылетает ошибка старых путей в `HUD`** | В `world.tscn` осталась включённой галочка `Editable Children` со старыми путями к удалённому `CoinWallet`. | Нажать ПКМ по `HUD` и `Player` в `world.tscn` ➔ снять `Editable Children`. |
| **Полоска ХП над головой гоблина показывает здоровье игрока!** | В `enemy.tscn` у локального `HealthBar` врага очистили поле `Health Component`. | У врагов поле `Health Component` указывает на их `HealthComponent`, а пустым остаётся только в `hud.tscn`. |
| **Портал перекрывает игрока (или спрятался за горами)** | Поставили `LevelPortal` в самый низ дерева сцены или поменяли `Z Index` на `-1`. | Оставить `Z Index = 0`, а в дереве сцены поставить `LevelPortal` сразу под `TileMapLayers` (выше `Player` и `Enemies`). |

> **🏠 Идея для домашнего задания ученикам:**  
> Самостоятельно добавить **Счётчик смертей героя (`deaths`)**: добавить сигнал `deaths_changed(total_deaths: int)` в `EventBus`, поле `@export var deaths: int = 0` и метод `add_death()` в `PlayerData`, а в `HUD` вывести независимый виджет `DeathsLabel`. *(Хорошая задачка на смекалку в `GameManager.restart_after_death()`: так как `player_data` откатывается к чекпоинту начала уровня, число смертей нужно запомнить перед откатом и прибавить `+1`, чтобы счётчик попыток никогда не сбрасывался ни при гибели, ни при переходе на Уровень 2!).*
