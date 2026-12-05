# ⚔️ Методический план занятия №7: «Боевая система: атака ближнего боя, Хитбоксы и Хёртбоксы, получение урона и отталкивание»

**Формат:** Итеративный пошаговый LiveCode для детей (10–15 лет) — *«увидели проблему в игре ➔ обсудили решение ➔ написали маленький кусочек ➔ сразу нажали `F5` и проверили!»*  
**Продолжительность:** 90 минут (1.5 часа)  
**Движок:** Godot 4.3+ (2D Platformer)  
**Ветка проекта:** `feature/add-base-battle-system`  
**Золотая схема объяснения каждой механики на уроке:**  
`1. Зачем нам это нужно?` ➔ `2. Какие переменные создаём и для чего?` ➔ `3. Алгоритм простыми словами` ➔ `4. Пишем код и жмём F5!`

---

## 🧭 Подготовка преподавателя перед стартом

1. **Быстрый запуск без ожидания заставки:** в сцене `scenes/world.tscn` выберите узел `IntroPath` и проверьте галочку **`Skip Intro = true`**.
2. **Включите «рентген» столкновений:** в верхнем меню редактора выберите **Отладка (Debug) ➔ Отображать формы столкновений (Visible Collision Shapes)**. Без этой галочки дети не увидят цветные зоны удара и мишени!
3. **Спрайты занятия:**
   - **Герой (`assets/animations/pink_man/`):** `hit.png` (поза боли), `attack.png` (боевой выпад), `slash.png` (голубая дуга удара).
   - **Манекен (`assets/animations/training_dummy/`):** `idle.png` (целый манекен), `hit.png` (шатнулся от удара), `destroy.png` (полоска из 5 кадров разлёта на щепки).

---

## ⏱️ Тайминг занятия (90 минут — итеративно, шаг за шагом)

- **00:00 – 00:12 (12 мин) — Шаг 1.** Теория на примере лазертага и любимых игр: что такое Хитбокс и Хёртбокс, зачем персонажу три разные рамки и как настроить слои «Свой — Чужой».
- **00:12 – 00:25 (13 мин) — Шаг 2.** Первая связка: превращаем шипы в `Hitbox`, даём игроку `Hurtbox` ➔ запускаем `F5` и видим, что урон проходит!
- **00:25 – 00:35 (10 мин) — Шаг 3.** Герой стоит на шипах с каменным лицом: добавляем анимацию получения урона `"hit"` ➔ запускаем `F5`!
- **00:35 – 00:52 (17 мин) — Шаг 4.** Герой застрял на колючках: создаём отдельный кубик отталкивания `KnockbackComponent` и учим героя мигать во время неуязвимости (подробно разбираем `Tween`) ➔ запускаем `F5`!
- **00:52 – 01:10 (18 мин) — Шаг 5.** Учим героя бить: назначаем кнопку атаки на клавиатуре (без мышки!), добавляем удар `AttackHitbox` и выделяем в коде чистый блок под будущее оружие ➔ запускаем `F5`!
- **01:10 – 01:25 (15 мин) — Шаг 6.** Кого бить? Собираем тренировочный манекен в 3 итерации: сначала ловим удар в консоли ➔ добавляем ХП и разлёт на щепки ➔ вешаем полоску здоровья, отталкивание и шипастые плечи!
- **01:25 – 01:30 (5 мин) — Шаг 7.** Итоги, шпаргалка частых ошибок и анонс Занятия 8 (живые враги с лучами зрения `RayCast2D`).

---

## 🎯 Шаг 1 (00:00 – 00:12). Хитбоксы и Хёртбоксы: объясняем на пальцах

### 1.1. Зачем персонажу три разные рамки? (Пример из жизни и игр)

> **Слова преподавателя:**  
> *«Ребята, на прошлом уроке шипы проверяли касание с обычным физическим телом нашего героя. Пока герой умел только бегать и прыгать — этого хватало.  
> Но сегодня мы научим героя драться! А теперь представьте ситуацию: герой ударил кулаком монстра. Если вокруг героя всего одна общая рамка и вокруг монстра одна рамка — они просто стукнулись лбами! Как компьютер поймёт: это **герой ударил монстра** (и жизнь надо отнять у монстра) или это **монстр укусил героя за ногу** (и жизнь надо отнять у героя)?  
> Чтобы компьютер никогда не путался, в настоящих играх используют три невидимые коробки!»*

#### 🔫 Пример из реальной жизни: игра в Лазертаг (или фехтование)
Представьте, что вы бегаете с друзьями по арене лазертага:
1. **Ваши ноги и кроссовки (`CollisionShape2D` у `CharacterBody2D`)** — нужны только для того, чтобы стоять на полу и не проходить сквозь стены. За попадание в кроссовок очки не снимают!
2. **Жилет с датчиками на груди (`Hurtbox` — от англ. *Hurt*, «больно»)** — это ваша **мишень (болевая зона)**. Только если луч попал в жилет — вам засчитывают ранение!
3. **Луч вашего бластера или удар кулака (`Hitbox` — от англ. *Hit*, «бить»)** — это **зона удара**. Ей самой не бывает больно, она ищет только чужие жилеты-мишени!

#### 🎮 Примеры из игр:
- **Hollow Knight, Celeste и Brawl Stars:**  
  Разработчики делают маленькую хитрость в пользу игрока: зелёную рамку-мишень (`Hurtbox`) внутри героя делают на пару пикселей **у́же**, чем нарисован сам человечек! Если шип слегка задел самый краешек шапки или плаща — игра «прощает» вас и не отнимает сердечко. Игрок думает: *«Во я мастер, еле увернулся!»*. А вот красную рамку удара героя (`Hitbox`) делают чуть шире, чтобы попадать по врагам было приятно и легко!

---

### 1.2. Настраиваем слои физики: «Свой — Чужой»

> **Вопрос классу:**  
> *«Сейчас мы наденем на героя мишень `Hurtbox`, а перед его кулаком повесим зону удара `Hitbox`. Что произойдёт при первом же ударе, если кулак бьёт вообще по любым мишеням вокруг?»*  
> **Ответ детей:** *«Герой даст в нос сам себе!»*

Чтобы герой бил только врагов, а враги — только героя, добавим всего один новый слой физики:
- **`Layer` (Слой)** — это бейджик **«КТО Я?»**.
- **`Mask` (Маска)** — это очки **«КОГО Я ИЩУ?»**.

**Настраиваем вместе в редакторе:**
1. Открываем **Проект (Project) ➔ Настройки проекта (Project Settings) ➔ Имена слоёв (Layer Names) ➔ 2D Физика (2D Physics)**.
2. У нас уже есть: `1: Environment` (земля), `2: Player` (игрок), `3: Interactive Objects` (монетки).
3. В **Слой 4** пишем название **`Enemies`** (Враги и мишени).

---

## 🌵 Шаг 2 (00:12 – 00:25). Превращаем шипы в Хитбокс, а игроку даём Хёртбокс

**Зачем делаем этот шаг:** Прежде чем писать сложные отскоки и удары, проверим саму идею! Сделаем самые простые скрипты `Hurtbox` и `Hitbox` (по 10 строк!), переведём на них наши шипы и убедимся, что урон по-прежнему отнимает сердечки в HUD.

### 2.1. Пишем простой скрипт мишени `scripts/hurtbox.gd`

1. **📦 Какие переменные нам нужны и зачем?**
   - `@export var health_component: HealthComponent` — ссылка на компонент здоровья, чтобы мишень знала, у кого отнимать жизни при попадании. *(Причём сделаем проверку `if health_component != null:` без жёсткой ошибки — чуть позже увидите, как круто это пригодится для мишеней и рычагов без ХП!).*
2. **🧠 Алгоритм простыми словами:**
   - Когда по мишени кто-то попал, он вызывает функцию `take_hit(damage)`.
   - Если к мишени подключён компонент здоровья — передаём этот урон в `health_component.take_damage(damage)`.
3. **💻 Создаём `res://scripts/hurtbox.gd`:**

```gdscript
class_name Hurtbox
extends Area2D

@export var health_component: HealthComponent

func take_hit(damage: int) -> void:
	if health_component != null:
		health_component.take_damage(damage)
```

4. **Надеваем `Hurtbox` на игрока в `scenes/player.tscn`:**
   - Внутри `Player` создаём узел **`Area2D`**, называем **`Hurtbox`** и вешаем скрипт `hurtbox.gd`.
   - В Инспекторе перетаскиваем узел `HealthComponent` в ячейку **Health Component**.
   - В разделе `Collision`: ставим **`Layer = 2` (`Player`)**, а **`Mask` полностью очищаем** (мишень никого не ищет, поэтому и галочку `Monitoring` выключаем).
   - Внутрь `Hurtbox` добавляем `CollisionShape2D` с прямоугольником **`12 × 20` px** (`Position = (0, 4)` — чуть меньше физического тела `16 × 24`!). В **Debug Color** выбираем полупрозрачный **зелёный цвет**.

---

### 2.2. Пишем простой скрипт удара `scripts/hitbox.gd` и ставим на шипы

1. **📦 Какие переменные нам нужны и зачем?**
   - `@export var damage: int = 1` — сколько единиц здоровья отнимает удар.
2. **🧠 Алгоритм простыми словами:**
   - В каждом физическом кадре (`_physics_process`) проверяем: пересекается ли наша зона удара с какими-нибудь другими зонами `Area2D`?
   - Если да — перебираем их циклом. Если найденная зона — это мишень `Hurtbox` (и её владелец `owner` — не мы сами!), вызываем у неё `take_hit(damage)`.
3. **💻 Создаём `res://scripts/hitbox.gd`:**

```gdscript
class_name Hitbox
extends Area2D

@export var damage: int = 1

func _physics_process(_delta: float) -> void:
	if not has_overlapping_areas():
		return
	
	for area: Area2D in get_overlapping_areas():
		if area is Hurtbox and (owner == null or area.owner != owner):
			var hurtbox: Hurtbox = area as Hurtbox
			hurtbox.take_hit(damage)
```

4. **Обновляем шипы `scenes/damage_zone.tscn`:**
   - На корневой узел `DamageZone` вместо старого `damage_zone.gd` вешаем наш новый **`scripts/hitbox.gd`** *(старый файл `scripts/damage_zone.gd` удаляем за ненадобностью!)*.
   - Проверяем `Collision`: `Layer` пустой, **`Mask = 2` (`Player`)**.

> **🎬 Запускаем `F5` и смотрим!**  
> Наступаем на шипы: красная коробка шипов касается зелёного жилета `Hurtbox` игрока, и сердечко в левом верхнем углу гаснет! Первая сцепка работает!

---

## 😣 Шаг 3 (00:25 – 00:35). Добавляем анимацию получения урона

> **Находим проблему вместе с классом:**  
> *«Посмотрите на героя, когда он наступил на шипы: сердечки гаснут, а он стоит на острых колючках и спокойно улыбается! Давайте добавим ему реакцию на боль — анимацию `"hit"`, а если жизни упали до нуля — перезапуск уровня!»*

### 3.1. Учим `HealthComponent` и `Hurtbox` сообщать о ранении и гибели

1. **Зачем меняем `scripts/health_component.gd`?**  
   На прошлом уроке мы сделали защиту на `0.8` секунды после укола (`_is_invincible`). Значит, не каждое касание шипа реально отнимает жизнь! Чтобы герой реагировал **только когда урон действительно прошёл**, функция `take_damage` будет возвращать ответ `bool`: `true` (ранили!) или `false` (сработала защита!). А когда здоровье стало равно `0`, компонент отправит сигнал `died`.
2. **💻 Редактируем `scripts/health_component.gd`:**
   - В начале файла добавляем сигнал `signal died`.
   - Обновляем `take_damage(amount: int) -> bool`:
     ```gdscript
     func take_damage(amount: int) -> bool:
     	assert(amount > 0, "%s: урон должен быть больше 0 (передано: %d)!" % [name, amount])
     	
     	if _is_invincible or _current_health <= MIN_HEALTH:
     		return false
     	
     	_set_health(_current_health - amount)
     	if _current_health == MIN_HEALTH:
     		died.emit()
     	else:
     		_start_invincibility()
     	
     	return true
     ```
3. **💻 Редактируем `scripts/hurtbox.gd`:**
   - Добавляем наверху сигнал `signal hit_received` — мишень подаст этот сигнал персонажу, только если урон прошёл:
     ```gdscript
     signal hit_received

     @export var health_component: HealthComponent

     func take_hit(damage: int) -> void:
     	if health_component != null:
     		if not health_component.take_damage(damage):
     			return
     	
     	hit_received.emit()
     ```

---

### 3.2. Подключаем анимацию `"hit"` в `player.tscn` и `player.gd`

1. В сцене **`scenes/player.tscn`** выбираем `AnimatedSprite`, создаём новую анимацию **`"hit"`** (`5 FPS`) и добавляем кадр `assets/animations/pink_man/hit.png`.
2. **Готовим изменения в `scripts/player.gd`:**
   - **📦 Какие переменные нужны сейчас и зачем?**
     - `@export var health_component: HealthComponent` и `@export var hurtbox: Hurtbox` — ссылки на наши узлы здоровья и мишени, чтобы слушать их сигналы.
     - Состояние **`HURT`** в списке состояний `enum State`.
     - Временный секундомер `var _hurt_timer: float = 0.0`, чтобы подержать гримасу боли на экране четверть секунды (`0.25` с). *(На следующем шаге этот секундомер переедет в полноценный компонент отталкивания!).*
   - **🧠 Алгоритм простыми словами:**
     - В `_ready()` подписываемся на `hurtbox.hit_received` (заводим секундомер на `0.25` с) и `health_component.died` (перезагружаем сцену через `call_deferred`, чтобы физический движок спокойно закончил текущий кадр).
     - Пока секундомер больше нуля — в `update_state()` ставим состояние `State.HURT`, а в `play_animation()` включаем анимацию `"hit"`.
   - **💻 Дописываем это в `player.gd`**, назначаем `HealthComponent` и `Hurtbox` в Инспекторе `Player`.

> **🎬 Запускаем `F5` и проверяем!**  
> Наступаем на шипы — герой зажмуривается от боли (`"hit"`), а когда кончаются все 5 сердечек — уровень перезапускается!

---

## 💥 Шаг 4 (00:35 – 00:52). Отталкивание (`KnockbackComponent`) и мигание неуязвимости

> **Смотрим на экран и обсуждаем следующую проблему:**  
> *«Герой зажмурился от боли, но остался стоять прямо на шипах! В *Mario*, *Minecraft* и *Hollow Knight* удар как пружиной **отбрасывает персонажа в сторону** из опасного места, а сам герой начинает **мигать**, показывая игроку: "У тебя сейчас щит неуязвимости 0.8 секунды — беги!".  
> Причём подумайте: отлетать от ударов в нашей игре должен не только игрок, но и манекены, и будущие монстры! А вот деревянный сундук или огромный каменный босс отлетать **не должны**.  
> Поэтому мы сделаем отталкивание отдельным маленьким кубиком — **`KnockbackComponent`**! Хотим, чтобы объект отлетал — кладём в него этот кубик. Не хотим — просто не кладём!»*

*(Также коротко поясняем детям, почему нельзя пихать отталкивание прямо в `Hurtbox`: мишень `Hurtbox` может висеть на неподвижном деревянном ящике `StaticBody2D`, у которого вообще нет скорости `velocity`!).*

### 4.1. Учим `Hitbox` считать, куда и с какой силой толкать мишень

1. **📦 Какие переменные добавим в `scripts/hitbox.gd` и зачем?**
   - `@export var knockback_force: float = 220.0` — сила толчка вбок (влево или вправо).
   - `@export var knockback_up_force: float = 180.0` — сила подбрасывания вверх (чтобы от удара отлетали по красивой дуге-параболе, а не ехали подошвами по траве!).
   - Константы направлений `const LEFT_DIRECTION: float = -1.0` и `const RIGHT_DIRECTION: float = 1.0` (никаких «магических цифр»!).
2. **🧠 Алгоритм простыми словами:**
   - Как понять, толкать жертву влево или вправо? Сравниваем координату `X` центра бьющего (`global_position.x`) и центра мишени (`target_position.x`).
   - По умолчанию берём направление вправо (`1.0`). Но если мишень стоит **левее** нас (`target_position.x < global_position.x`) — меняем направление на влево (`-1.0`).
   - По оси `Y` даём толчок вверх со знаком минус (`-knockback_up_force`), потому что в 2D-играх ось `Y` смотрит вниз.
   - Передаём получившийся вектор `knockback` в `hurtbox.take_hit(damage, knockback)`, а `Hurtbox` пересылает его дальше в сигнале `hit_received(knockback)`.
3. **💻 Обновляем `scripts/hitbox.gd` и `scripts/hurtbox.gd`:**

```gdscript
# В scripts/hurtbox.gd:
class_name Hurtbox
extends Area2D

signal hit_received(knockback: Vector2)

@export var health_component: HealthComponent

func take_hit(damage: int, knockback: Vector2) -> void:
	if health_component != null:
		if not health_component.take_damage(damage):
			return
	
	hit_received.emit(knockback)
```

```gdscript
# В scripts/hitbox.gd добавляем расчёт вектора:
const LEFT_DIRECTION: float = -1.0
const RIGHT_DIRECTION: float = 1.0

@export var damage: int = 1
@export var knockback_force: float = 220.0
@export var knockback_up_force: float = 180.0
```
```gdscript
func get_knockback_vector(target_position: Vector2) -> Vector2:
	var direction_x: float = RIGHT_DIRECTION
	if target_position.x < global_position.x:
		direction_x = LEFT_DIRECTION
	return Vector2(direction_x * knockback_force, -knockback_up_force)
```
*(И передаём `knockback` при вызове `hurtbox.take_hit(damage, knockback)`).*

---

### 4.2. Создаём компонент отталкивания `scripts/knockback_component.gd`

> **Важная физическая тонкость (почему просто `velocity = knockback` не сработает без торможения?):**  
> Если просто один раз задать скорость отскока, то в следующем же кадре обычная ходьба игрока (`velocity.x = direction * SPEED`) затрёт её нулём (`0 * 300 = 0`), и герой вообще не сдвинется вбок! Значит, на четверть секунды полёта нужно отключить обычную ходьбу и плавно гасить скорость отскока силой трения!

1. **📦 Какие переменные нужны в `scripts/knockback_component.gd` и зачем?**
   - `@export var body: CharacterBody2D` — физическое тело владельца, которое мы будем толкать и тормозить.
   - `@export var hurtbox: Hurtbox` — мишень владельца, от которой приходит сигнал с вектором удара.
   - `@export var knockback_duration: float = 0.25` — сколько секунд длится полёт от толчка.
   - `@export var knockback_friction: float = 600.0` — сила трения (насколько быстро гасится боковая скорость полёта).
   - `var _knockback_timer: float = 0.0` — внутренний секундомер полёта, и удобное свойство `is_active` (`_knockback_timer > 0.0`), чтобы персонаж мог в любой момент спросить: *«Меня сейчас отбрасывает?»*.
2. **🧠 Алгоритм простыми словами:**
   1. В `_ready()` подписываемся на сигнал `hurtbox.hit_received`.
   2. Когда прилетел удар: если сила толчка не нулевая, записываем её прямо в `body.velocity = knockback` и запускаем секундомер `_knockback_timer = knockback_duration`.
   3. В `_physics_process(delta)` секундомер сам тикает вниз до нуля.
   4. Делаем простую функцию `apply_friction(delta)`, которую персонаж вызывает в своём движении: она плавно приближает горизонтальную скорость `body.velocity.x` к `0` с помощью команды `move_toward(текущая_скорость, цель_0, шаг_торможения)`.
3. **💻 Пишем `res://scripts/knockback_component.gd`:**

```gdscript
class_name KnockbackComponent
extends Node

const ZERO_VELOCITY: float = 0.0

@export var body: CharacterBody2D
@export var hurtbox: Hurtbox
@export var knockback_duration: float = 0.25
@export var knockback_friction: float = 600.0

var _knockback_timer: float = 0.0

var is_active: bool:
	get:
		return _knockback_timer > 0.0

func _ready() -> void:
	assert(body != null, "%s: 'body' обязателен для работы!" % name)
	assert(hurtbox != null, "%s: 'hurtbox' обязателен для работы!" % name)
	
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)

func _physics_process(delta: float) -> void:
	if _knockback_timer > 0.0:
		_knockback_timer = maxf(0.0, _knockback_timer - delta)

func apply_friction(delta: float) -> void:
	body.velocity.x = move_toward(body.velocity.x, ZERO_VELOCITY, knockback_friction * delta)

func _on_hurtbox_hit_received(knockback: Vector2) -> void:
	if knockback == Vector2.ZERO:
		return
	
	body.velocity = knockback
	_knockback_timer = knockback_duration
```

4. **Подключаем `KnockbackComponent` к игроку (зацените, как чисто в `player.gd`!):**
   - В `scenes/player.tscn` добавляем дочерний узел `Node` с именем **`KnockbackComponent`**, вешаем скрипт и указываем `Body = Player`, `Hurtbox = Hurtbox`.
   - В `scripts/player.gd` убираем временный `_hurt_timer`, добавляем `@export var knockback_component: KnockbackComponent` и пишем буквально две понятные функции:
     ```gdscript
     func is_hurt() -> bool:
     	return knockback_component != null and knockback_component.is_active

     func handle_movement(direction: float, delta: float) -> void:
     	if is_hurt():
     		knockback_component.apply_friction(delta)
     	else:
     		velocity.x = direction * SPEED
     ```
     *(В `_physics_process` также ставим `if can_move and not is_hurt():`, чтобы во время полёта нельзя было перебить отскок кнопками `A`/`D`).*

> **🎬 Проверяем в `F5`:** Наступаем на шипы — героя подкидывает и отбрасывает в сторону красивой дугой!

---

### 4.3. Добавляем игроку мигание на время неуязвимости (подробно разбираем `Tween`!)

> **Слова преподавателя:**  
> *«Мигание прозрачностью — это особая фишка именно главного героя, чтобы живой игрок за монитором понимал, сколько ещё длится его `0.8` секунды защиты после ранения. Врагам такое долгое мигание не нужно, поэтому напишем его прямо в `player.gd` и разберём каждую строчку!»*

1. **📦 Какие переменные нам нужны в `scripts/player.gd` и для чего?**
   - `@export var hit_flash_interval: float = 0.12` — сколько секунд занимает одно полное мигание («потускнеть + снова стать ярким»).
   - `@export_range(0.0, 1.0) var hit_flash_alpha: float = 0.35` — до какой прозрачности тускнеет герой. Объясняем детям шкалу прозрачности: **`1.0`** — полностью плотная картинка, **`0.0`** — полная невидимка, **`0.35`** — полупрозрачный призрак!
   - `var _hit_tween: Tween` — переменная для хранения «аниматора свойств» `Tween`, чтобы можно было остановить старое мигание, если понадобится.
   - Именованные константы `const FULL_ALPHA: float = 1.0` и `const HALF_INTERVAL_FACTOR: float = 0.5`.

2. **🧠 Алгоритм простыми словами:**
   1. Если прошлое мигание ещё идёт — останавливаем его и делаем картинку полностью видимой (`1.0`).
   2. Считаем, сколько раз герой успеет мигнуть за время защиты: делим длительность неуязвимости (`0.8` с) на время одного мигания (`0.12` с) — получаем `6` миганий!
   3. Делим время одного мигания пополам (`0.06` с): первые `0.06` с плавно опускаем прозрачность до `0.35`, вторые `0.06` с плавно поднимаем обратно до `1.0` — и просим аниматор повторить эту пару шагов `6` раз подряд!

3. **💻 Пишем `play_hit_flash()` в `scripts/player.gd` (без склеенных через точку длинных цепочек!):**

```gdscript
func play_hit_flash() -> void:
	if _hit_tween != null and _hit_tween.is_running():
		_hit_tween.kill()
	
	animated_sprite.modulate.a = FULL_ALPHA
	if hit_flash_interval <= 0.0 or health_component.invincibility_duration <= 0.0:
		return
	
	var flash_count: int = maxi(1, int(health_component.invincibility_duration / hit_flash_interval))
	var half_step: float = hit_flash_interval * HALF_INTERVAL_FACTOR
	
	_hit_tween = create_tween()
	_hit_tween.set_loops(flash_count)
	_hit_tween.tween_property(animated_sprite, "modulate:a", hit_flash_alpha, half_step)
	_hit_tween.tween_property(animated_sprite, "modulate:a", FULL_ALPHA, half_step)
```

**Обязательно объясняем детям каждую команду `Tween` простым языком:**
- **`create_tween()`** — создаёт нового помощника-аниматора, который умеет плавно менять числа во времени.
- **`_hit_tween.set_loops(flash_count)`** — говорит аниматору: *«Повтори список команд, который я дам ниже, ровно `flash_count` раз по кругу!»*.
- **`_hit_tween.tween_property(1, 2, 3, 4)`** — главная команда плавного изменения, в скобках всегда **4 ответа на вопросы**:
  1. **`animated_sprite`** — *у какого узла* меняем настройку? (у картинки героя);
  2. **`"modulate:a"`** — *какое именно свойство* меняем? В Инспекторе у спрайта есть цвет окраски `Modulate` из четырёх каналов `(r, g, b, a)`. Запись `:a` через двоеточие означает: *«Цвета не трогай, крути только букву `a` — прозрачность!»*;
  3. **`hit_flash_alpha`** (а во второй строке `FULL_ALPHA`) — *до какого числа* плавно довести прозрачность (`0.35`, а затем обратно `1.0`);
  4. **`half_step`** — *за сколько секунд* выполнить этот переход (`0.06` с).
- Вызываем `play_hit_flash()` внутри `_on_hurtbox_hit_received(_knockback)`.

> **🎬 Запускаем `F5` и любуемся!**  
> Герой наступает на шипы, отлетает по дуге назад и ровно `0.8` секунды мигает как в классических платформерах!

---

## ⚔️ Шаг 5 (00:52 – 01:10). Атака ближнего боя (герой учится бить!)

> **Педагогический акцент:**  
> Сейчас мы не перегружаем игру сложным инвентарём с мечами и луками — представим, что наш герой просто делает резкий удар перед собой! Но код атаки в `player.gd` мы специально соберём в отдельный аккуратный блок из маленьких функций, чтобы в будущем, если мы захотим дать герою разное оружие, было с первого взгляда понятно, какие 3 строчки поменять!

### 5.1. Привязываем кнопку удара на клавиатуре (почему БЕЗ мышки!)

1. Открываем **Проект ➔ Настройки проекта ➔ Карта ввода (Input Map)**.
2. Добавляем новое действие **`attack`**.
3. Нажимаем **`+`** и привязываем клавишу **`J`** на клавиатуре (плюс кнопку `X` / `Joypad Button 2` для геймпада).

> **Объясняем детям правило хорошего тона:**  
> *«Почему мы НЕ вешаем удар на левую кнопку мыши? Потому что в следующих уроках у нас на экране появятся кнопки интерфейса: пауза, настройки, магазин! Если удар висит на мышке, то при каждом нажатии курсором на кнопку "Пауза" герой будет драться с воздухом! Поэтому мышку оставляем исключительно для интерфейса, а дерёмся с клавиатуры!»*

---

### 5.2. Учим `Hitbox` включаться только в момент удара и собираем `AttackHitbox`

1. **Зачем дорабатывать `scripts/hitbox.gd`?**  
   Шипы включены всегда, а удар игрока должен появляться перед ним только на **`0.2` секунды** после нажатия клавиши `J` и сразу исчезать!
2. **📦 Какие переменные добавим в `scripts/hitbox.gd`?**
   - `@export var active_by_default: bool = true` — включена ли зона со старта игры? У шипов галочка остаётся `true`, а у удара героя мы её снимем (`false`).
   - `@export var collision_shape: CollisionShape2D` — ссылка на коллайдер, чтобы отключать его, когда герой не бьёт.
3. **💻 Добавляем метод `set_active(active: bool)` в `scripts/hitbox.gd`:**
   - В `_ready()` вызываем `set_active(active_by_default)`, а в начале `_physics_process` проверяем `if not monitoring or not has_overlapping_areas(): return`.
   - Сам метод включения/выключения:
     ```gdscript
     func set_active(active: bool) -> void:
     	monitoring = active
     	visible = active
     	if collision_shape != null:
     		collision_shape.set_deferred("disabled", not active)
     ```
4. **Собираем `AttackHitbox` в сцене `scenes/player.tscn`:**
   - В `AnimatedSprite` добавляем анимацию **`"attack"`** (`5 FPS`) с кадром `assets/animations/pink_man/attack.png`.
   - В корень `Player` (строго в координаты `(0, 0)`) добавляем узел **`Area2D`** с именем **`AttackHitbox`**:
     - Вешаем на него скрипт **`scripts/hitbox.gd`**.
     - Снимаем галочку **`Active By Default = false`** (до нажатия `J` удар выключен и невидим!).
     - В `Collision`: `Layer = 0`, а в **`Mask` включаем только Слой 4 (`Enemies`)**!
   - Внутрь `AttackHitbox` добавляем два узла и оба сдвигаем вперёд от груди героя на **`Position = Vector2(18, 2)`**:
     1. **`SlashSprite` (`Sprite2D`)** с текстурой волны удара `assets/animations/pink_man/slash.png`.
     2. **`CollisionShape2D`** с прямоугольником `20 × 22` px (красный `Debug Color`) — и назначаем его в поле **Collision Shape** у `AttackHitbox`.

---

### 5.3. Пишем блок атаки в `scripts/player.gd`

1. **📦 Какие переменные нам понадобятся и зачем?**
   - `@export var attack_hitbox: Hitbox` — ссылка на нашу зону удара `AttackHitbox`.
   - `@export var attack_duration: float = 0.2` — сколько секунд длится сам выпад (пока видна голубая дуга и наносится урон).
   - `@export var attack_cooldown: float = 0.35` — перезарядка между ударами (пауза перед следующим ударом, чтобы при бешеном стуке по клавише `J` дуга удара не висела в воздухе вечно!).
   - `var _attack_timer: float = 0.0` и `var _attack_cooldown_timer: float = 0.0` — два секундомера: один отсчитывает время самого удара (`0.2` с), второй — перезарядку (`0.35` с).
   - Новое состояние **`ATTACK`** в `enum State`.

2. **🧠 Алгоритм простыми словами:**
   1. Если нажата кнопка `"attack"`, герой сейчас не бьёт и секундомер перезарядки дошёл до `0` — запускаем `start_attack()`: заводим оба секундомера и включаем `attack_hitbox.set_active(true)`.
   2. В `update_attack_timers(delta)` оба секундомера уменьшаются. Как только `_attack_timer` дотикал до `0` — вызываем `stop_attack()` и прячем удар `attack_hitbox.set_active(false)`. (Также вызываем `stop_attack()`, если героя ранили посередине замаха!).
   3. В `handle_flip(direction)` при повороте героя влево/вправо вызываем `flip_attack_hitbox()`, которая зеркалит `attack_hitbox.scale.x` на отрицательный (влево) или положительный (вправо). Пока идёт сам короткий удар (`0.2` с), разворачиваться не даём.
   4. В `update_state()` ставим проверку `elif is_attacking(): current_state = State.ATTACK` сразу после `is_hurt()`.

3. **💻 Добавляем изолированный блок атаки в `scripts/player.gd`:**

```gdscript
# --- Блок атаки ближнего боя (при добавлении оружия заменяется этот блок) ---

func update_attack_timers(delta: float) -> void:
	if _attack_cooldown_timer > 0.0:
		_attack_cooldown_timer = maxf(0.0, _attack_cooldown_timer - delta)
	
	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		if _attack_timer == 0.0:
			stop_attack()

func handle_attack() -> void:
	if Input.is_action_just_pressed("attack") and _attack_cooldown_timer <= 0.0 and not is_attacking():
		start_attack()

func start_attack() -> void:
	_attack_timer = attack_duration
	_attack_cooldown_timer = attack_cooldown
	attack_hitbox.set_active(true)

func stop_attack() -> void:
	_attack_timer = 0.0
	attack_hitbox.set_active(false)

func flip_attack_hitbox(look_left: bool) -> void:
	if look_left:
		attack_hitbox.scale.x = -absf(attack_hitbox.scale.x)
	else:
		attack_hitbox.scale.x = absf(attack_hitbox.scale.x)

func is_attacking() -> bool:
	return _attack_timer > 0.0
```
*(Обращаем внимание учеников на `absf`: эта функция берёт положительный модуль числа, чтобы при смене знака `+` / `-` случайно не сбросить масштаб узла, если мы увеличили его в Инспекторе! А сам выделенный комментарием блок показывает: если в будущем мы добавим сменное оружие, нам нужно будет поменять только `start_attack`, `stop_attack` и `flip_attack_hitbox`!).*

> **🎬 Запускаем `F5` и проверяем!**  
> Бегаем влево и вправо, жмём клавишу `J` — герой делает резкий выпад, перед ним на `0.2` с вспыхивает голубая дуга и красная зона удара!

---

## 🪵 Шаг 6 (01:10 – 01:25). Кого бить? Итеративно собираем тренировочный манекен!

> **Слова преподавателя:**  
> *«Удар у героя крутой, но махать по пустому воздуху неинтересно — нужна груша для битья! Искусственный интеллект и ходячих монстров мы сделаем на следующем занятии, а сейчас шаг за шагом соберём **Тренировочный манекен (`TrainingDummy`)** из наших готовых кубиков!»*

### 6.1. Итерация А: Ставим манекен ТОЛЬКО с `Hurtbox` и проверяем попадание!

1. Создаём новую сцену **`res://scenes/training_dummy.tscn`** с корнем **`CharacterBody2D`** (`TrainingDummy`):
   - В `Collision`: ставим **`Layer = 4` (`Enemies`)**, **`Mask = 1` (`Environment`)** — манекен стоит на траве, но не преграждает дорогу игроку как стена.
   - Добавляем `AnimatedSprite2D` (`AnimatedSprite`) с анимацией `"idle"` (`assets/animations/training_dummy/idle.png`) и `CollisionShape2D` (`14 × 28` px, `Position = (0, 2)`).
   - Добавляем дочерний узел **`Hurtbox`** (`Area2D` со скриптом `hurtbox.gd`, **`Layer = 4` (`Enemies`)**, `Mask = 0`, зелёный коллайдер `18 × 28` px). *Поле `Health Component` пока оставляем пустым!*
2. Создаём маленький проверочный скрипт **`res://scripts/training_dummy.gd`**, чтобы убедиться, что наш удар вообще долетает до мишени:

```gdscript
class_name TrainingDummy
extends CharacterBody2D

@export var hurtbox: Hurtbox

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	move_and_slide()

func _on_hurtbox_hit_received(_knockback: Vector2) -> void:
	print("Бум! Манекен получил удар!")
```

3. Ставим экземпляр `training_dummy.tscn` (`Scale = (2, 2)`) на уровень `scenes/world.tscn` рядом со стартом героя.

> **🎬 Запускаем `F5` и смотрим в консоль!**  
> Подходим к манекену, жмём `J` — в консоли при каждом ударе печатается `"Бум! Манекен получил удар!"`! *(Попутно замечаем: точно так же без ХП в играх делают рычаги и кнопки, которые переключаются от удара игрока!).*

---

### 6.2. Итерация Б: Даём манекену ХП (`HealthComponent`) и анимацию разрушения!

Теперь сделаем так, чтобы у манекена было 3 жизни: сначала увидим в консоли, как они тают, и научим его красиво разлетаться на щепки при `0` ХП!

1. В `scenes/training_dummy.tscn` добавляем узел **`HealthComponent`** (`Max Health = 3`, `Invincibility Duration = 0.25`) и перетаскиваем его в поле **Health Component** у узла `Hurtbox`!
2. В `AnimatedSprite` манекена добавляем две анимации:
   - **`"hit"`** (`5 FPS`) — кадр `hit.png`.
   - **`"destroy"`** (`11 FPS`) — нарезаем через решётку спрайт-лист `destroy.png` на **5 кадров по горизонтали (`5 × 1`)** и **обязательно выключаем значок повтора `Loop`**!
3. **Готовим доработку `scripts/training_dummy.gd`:**
   - **📦 Какие переменные добавим и зачем?**
     - `@export var animated_sprite: AnimatedSprite2D` и `@export var health_component: HealthComponent`.
     - `var _is_destroyed: bool = false` — флажок «манекен разбит», чтобы пока летят щепки, анимация не переключилась обратно в `"idle"`.
   - **🧠 Алгоритм простыми словами:**
     - При ударе выводим в консоль остаток жизней `print("ХП манекена: ", health_component.current_health)`.
     - Когда жизни дошли до `0`, срабатывает сигнал `health_component.died`: ставим `_is_destroyed = true`, отключаем мишень `hurtbox.set_deferred("monitorable", false)` (чтобы нельзя было бить пустое место), запускаем анимацию `"destroy"`, ждём её завершения строчкой `await animated_sprite.animation_finished` и удаляем узел `queue_free()`.

> **🎬 Запускаем `F5` и проверяем!**  
> Бьём манекен трижды: в консоли видим `ХП манекена: 2` ➔ `1` ➔ `0`, и после третьего удара манекен с треском рассыпается на дощечки и облачка пыли!

---

### 6.3. Итерация В: Вешаем полоску ХП, подключаем `KnockbackComponent` и шипастые плечи!

> **Момент триумфа нашей компонентной архитектуры:**  
> *«Игрок не видит консоль! Давайте повесим над головой манекена полоску здоровья и научим его отлетать от наших ударов. Сколько новых компонентов нам нужно для этого программировать? **НОЛЬ!** Оба кубика у нас уже готовы!»*

1. **Полоска ХП над шлемом манекена:**
   - В `scenes/training_dummy.tscn` добавляем узел **`TextureProgressBar`** (`HealthBar`), настраиваем те же картинки `bar_under.png`, `bar_progress.png`, `bar_over.png` (`Offset = (3, 3)`, `Step = 0.01`), уменьшаем `Scale = (0.333, 0.333)` и ставим над головой `Offset = (-16, -22)`.
   - Прикрепляем наш готовый скрипт **`scripts/health_bar.gd` с 6-го занятия** и указываем `HealthComponent` манекена!
2. **Подключаем отталкивание `KnockbackComponent` и шипастые плечи `Hitbox`:**
   - Добавляем внутрь `TrainingDummy` узел **`KnockbackComponent`** (`Body = TrainingDummy`, `Hurtbox = Hurtbox`, `Knockback Friction = 650.0`).
   - Добавляем внутрь `TrainingDummy` узел **`Hitbox`** (`Area2D` со скриптом `hitbox.gd`, **`Mask = 2` (`Player`)**, красный коллайдер `16 × 22` px) — если игрок набежит на манекен вплотную без удара, шипастые плечи манекена уколют и оттолкнут героя!
3. **💻 Смотрим на итоговый чистый `scripts/training_dummy.gd` (всего 48 простых строк, убираем `print`):**

```gdscript
class_name TrainingDummy
extends CharacterBody2D

const ZERO_VELOCITY: float = 0.0

@export var animated_sprite: AnimatedSprite2D
@export var health_component: HealthComponent
@export var hurtbox: Hurtbox
@export var hitbox: Hitbox
@export var knockback_component: KnockbackComponent

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _is_destroyed: bool = false

func _ready() -> void:
	assert(animated_sprite != null, "%s: 'animated_sprite' обязателен для работы!" % name)
	assert(health_component != null, "%s: 'health_component' обязателен для работы!" % name)
	assert(hurtbox != null, "%s: 'hurtbox' обязателен для работы!" % name)
	assert(hitbox != null, "%s: 'hitbox' обязателен для работы!" % name)
	
	health_component.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if is_knocked_back():
		knockback_component.apply_friction(delta)
	else:
		velocity.x = ZERO_VELOCITY
	
	move_and_slide()
	
	if not _is_destroyed:
		if is_knocked_back():
			animated_sprite.play("hit")
		else:
			animated_sprite.play("idle")

func is_knocked_back() -> bool:
	return knockback_component != null and knockback_component.is_active

func _on_died() -> void:
	_is_destroyed = true
	hitbox.set_active(false)
	hurtbox.set_deferred("monitorable", false)
	
	animated_sprite.play("destroy")
	await animated_sprite.animation_finished
	queue_free()
```

> **Классный эксперимент для показа детям в Инспекторе:**  
> Показываем, что поле `knockback_component` проверяется безопасно (`knockback_component != null`). Если у какого-нибудь будущего сундука или тяжёлого босса просто **не создавать** узел `KnockbackComponent` — он будет принимать урон, но стоять на месте как скала!  
> **🎬 Финальный запуск `F5`:** Проверяем весь бой целиком — урон от плеч манекена, удары клавишей `J` с безопасной дистанции, плавное уменьшение полоски ХП над манекеном, его отскоки и эффектный разлёт на щепки на третьем ударе!

---

## 💡 Шаг 7 (01:25 – 01:30). Шпаргалка частых ошибок и анонс Занятия 8

| Симптом ошибки у ученика | В чём причина | Как исправить |
| :--- | :--- | :--- |
| **Герой при нажатии `J` бьёт и отбрасывает сам себя** | У `AttackHitbox` в `Mask` случайно включили Слой 2 (`Player`). | Оставить у `Player/AttackHitbox` в `Mask` **только Слой 4 (`Enemies`)**. |
| **Персонаж вообще не отлетает от ударов** | В `KnockbackComponent` забыли назначить `Body` или `Hurtbox`, либо не передали компонент в скрипт персонажа. | Проверить связи в Инспекторе у `KnockbackComponent` и у корневого узла (`Player` / `TrainingDummy`). |
| **Герой повернулся влево, а дуга удара вспыхивает справа за спиной** | Повернули только `animated_sprite.flip_h`, забыв вызвать `flip_attack_hitbox(true)`. | В `handle_flip` вызывать `flip_attack_hitbox(false)` при движении вправо и `flip_attack_hitbox(true)` влево. |
| **Голубая дуга удара висит перед героем постоянно со старта игры** | У `AttackHitbox` осталась включённой галочка `Active By Default`. | Снять галочку **`Active By Default = false`** у `Player/AttackHitbox`. |
| **Манекен при `0` ХП бесконечно взрывается на месте и не исчезает** | У анимации `"destroy"` не выключили повтор `Loop`. | На панели `SpriteFrames` выключить кнопку зацикливания **`Loop`** у анимации `"destroy"`. |

> **Анонс Занятия №8:**  
> *«Сегодня мы построили полноценную боевую систему из удобных кубиков-компонентов! А на следующем уроке наши противники оживут: мы создадим настоящих врагов, научим их патрулировать платформы, проверять стены и край пропасти с помощью лучей `RayCast2D`, замечать игрока и преследовать его!»*
