extends CanvasLayer

const FACTIONS = [
	{"name":"Сумеречные Эльфы","short":"ЭЛЬФЫ","color":Color("#36c59d"),"classes":{10:"Следопыт Тени",25:"Лучник Сумерек",50:"Клинок Ночи",100:"Призрачный Охотник",200:"Владыка Вечной Тени"},"stats":"HP x0.95   СТАМИНА x1.25\nБЛИЖНИЙ x1.00   ДАЛЬНИЙ x1.25"},
	{"name":"Железные Орки","short":"ОРКИ","color":Color("#d64d3f"),"classes":{10:"Громила",25:"Крушитель",50:"Берсерк Кузни",100:"Титан Войны",200:"Несокрушимый Колосс"},"stats":"HP x1.35   СТАМИНА x1.05\nБЛИЖНИЙ x1.35   ДАЛЬНИЙ x0.85"},
	{"name":"Неко-Клан","short":"НЕКО","color":Color("#ed83ad"),"classes":{10:"Кошачий Лазутчик",25:"Коготь Тьмы",50:"Прыгун Бездны",100:"Призрачная Кошка",200:"Повелитель Девяти Жизней"},"stats":"HP x0.90   СТАМИНА x1.35\nБЛИЖНИЙ x1.10   ДАЛЬНИЙ x1.10"},
	{"name":"Дворфы","short":"ДВОРФЫ","color":Color("#d99e3a"),"classes":{10:"Оруженосец Кузни",25:"Оружейный Мастер",50:"Арсенальщик",100:"Хранитель Реликвий",200:"Архитектор Арсенала"},"stats":"HP x0.80   СТАМИНА x0.85\nБЛИЖНИЙ x0.90   ДАЛЬНИЙ x1.15"},
	{"name":"Инквизиторы Света","short":"СВЕТ","color":Color("#f0df81"),"classes":{10:"Послушник Ордена",25:"Охотник на Ересь",50:"Каратель",100:"Великий Инквизитор",200:"Воплощение Света"},"stats":"HP x1.10   СТАМИНА x1.05\nБЛИЖНИЙ x1.15   ДАЛЬНИЙ x1.05"},
	{"name":"На’ви","short":"НА’ВИ","color":Color("#4b9be8"),"classes":{10:"Охотник Леса",25:"Воин Пандоры",50:"Наездник Икрана",100:"Страж Эйвы",200:"Дух Дикой Природы"},"stats":"HP x1.05   СТАМИНА x1.25\nБЛИЖНИЙ x1.15   ДАЛЬНИЙ x1.25"}
]
const TIERS = [10,25,50,100,200]
const WEAPONS = [
	[{"name":"Лук Теней","kind":"ДАЛЬНИЙ","icon":"➶","damage":24,"speed":"БЫСТРО"},{"name":"Ночной клинок","kind":"БЛИЖНИЙ","icon":"⚔","damage":38,"speed":"СЕРИЯ"},{"name":"Метательные ножи","kind":"МЕТАТЕЛЬНЫЙ","icon":"✦","damage":18,"speed":"ОЧЕНЬ БЫСТРО"}],
	[{"name":"Топор крушителя","kind":"БЛИЖНИЙ","icon":"⚒","damage":72,"speed":"ТЯЖЕЛО"},{"name":"Молот кузни","kind":"БЛИЖНИЙ","icon":"✚","damage":85,"speed":"ТЯЖЕЛО"},{"name":"Валун","kind":"МЕТАТЕЛЬНЫЙ","icon":"●","damage":58,"speed":"МОЩНО"}],
	[{"name":"Парные когти","kind":"БЛИЖНИЙ","icon":"✧","damage":31,"speed":"СЕРИЯ"},{"name":"Кинжал луны","kind":"БЛИЖНИЙ","icon":"◈","damage":27,"speed":"БЫСТРО"},{"name":"Сюрикены","kind":"МЕТАТЕЛЬНЫЙ","icon":"✳","damage":22,"speed":"ОЧЕНЬ БЫСТРО"}],
	[{"name":"Арбалет","kind":"ДАЛЬНИЙ","icon":"╳","damage":46,"speed":"ТОЧНО"},{"name":"Боевой молот","kind":"БЛИЖНИЙ","icon":"⚒","damage":63,"speed":"ТЯЖЕЛО"},{"name":"Пороховая бомба","kind":"ВЗРЫВНОЙ","icon":"●","damage":90,"speed":"ЗОНА"}],
	[{"name":"Меч света","kind":"БЛИЖНИЙ","icon":"✦","damage":51,"speed":"ТОЧНО"},{"name":"Копьё ордена","kind":"БЛИЖНИЙ","icon":"†","damage":57,"speed":"ДАЛЬНОБОЙНО"},{"name":"Святой болт","kind":"ДАЛЬНИЙ","icon":"➹","damage":44,"speed":"ТОЧНО"}],
	[{"name":"Лук Пандоры","kind":"ДАЛЬНИЙ","icon":"➶","damage":39,"speed":"ТОЧНО"},{"name":"Копьё охотника","kind":"БЛИЖНИЙ","icon":"➹","damage":48,"speed":"ДАЛЬНОБОЙНО"},{"name":"Дротики","kind":"МЕТАТЕЛЬНЫЙ","icon":"↗","damage":29,"speed":"БЫСТРО"}]
]

var selected_index: int = 0
var weapon_index: int = 0
var player_level: int = 1
var wheel_rotation: float = 0.0
var wheel: Control
var level_label: Label
var weapon_name: Label
var weapon_stats: Label
var weapon_info: Label
var class_table: Control
var play_button: Button
var is_open: bool = true

class FactionWheel extends Control:
	var menu: CanvasLayer
	var dragging: bool = false
	var last_y: float = 0.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT:
				dragging = event.pressed
				last_y = event.position.y
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
				menu.shift_faction(-1)
			elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				menu.shift_faction(1)
		elif event is InputEventMouseMotion and dragging:
			var dy: float = event.position.y - last_y
			if abs(dy) > 28.0:
				menu.shift_faction(-1 if dy < 0 else 1)
				last_y = event.position.y

	func _draw() -> void:
		if menu == null:
			return
		var center := Vector2(90, size.y * 0.5)
		var outer: float = 330.0
		var inner: float = 140.0
		var step: float = TAU / float(menu.FACTIONS.size())
		for i in range(menu.FACTIONS.size()):
			var f: Dictionary = menu.FACTIONS[i]
			var a0: float = float(menu.wheel_rotation) - PI * 0.5 + float(i) * step + 0.025
			var a1: float = a0 + step - 0.05
			var color: Color = f["color"] if i == menu.selected_index else f["color"].darkened(0.42)
			var points := PackedVector2Array()
			for p in range(13):
				var t: float = float(p) / 12.0
				var ang: float = lerp(a0, a1, t)
				points.append(center + Vector2(cos(ang), sin(ang)) * outer)
			for p in range(13):
				var t: float = float(p) / 12.0
				var ang: float = lerp(a1, a0, t)
				points.append(center + Vector2(cos(ang), sin(ang)) * inner)
			var colors := PackedColorArray()
			for _idx in range(points.size()):
				colors.append(color)
			draw_polygon(points, colors)
			draw_polyline(points, Color("#0a1116"), 3.0, true)
			var mid: float = (a0 + a1) * 0.5
			var label_pos: Vector2 = center + Vector2(cos(mid), sin(mid)) * 225.0
			if label_pos.x > 15 and label_pos.x < size.x - 25:
				draw_string(ThemeDB.fallback_font, label_pos - Vector2(44, -4), f["short"], HORIZONTAL_ALIGNMENT_CENTER, 88, 15, Color.WHITE)
		draw_circle(center, inner - 7, Color("#101820"))
		draw_arc(center, inner - 7, 0, TAU, 32, Color("#263b46"), 3.0)
		draw_string(ThemeDB.fallback_font, center - Vector2(49, -5), "ФРАКЦИИ", HORIZONTAL_ALIGNMENT_CENTER, 98, 14, Color("#9bb1bd"))

class ClassTable extends Control:
	var menu: CanvasLayer

	func _draw() -> void:
		if menu == null:
			return
		var f: Dictionary = menu.FACTIONS[menu.selected_index]
		var accent: Color = f["color"]
		draw_rect(Rect2(0, 0, size.x, size.y), Color("#101820"), true)
		draw_rect(Rect2(0, 0, size.x, size.y), Color("#314653"), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(18, 28), "УРОВНИ И КЛАССЫ", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#d9e6eb"))
		for i in range(menu.TIERS.size()):
			var y: float = 43.0 + float(i) * 32.0
			var unlocked: bool = menu.player_level >= menu.TIERS[i]
			var row := Rect2(12, y, size.x - 24, 25)
			draw_rect(row, accent.darkened(0.65) if unlocked else Color("#18232b"), true)
			draw_rect(row, accent if unlocked else Color("#34434b"), false, 1.0)
			draw_string(ThemeDB.fallback_font, Vector2(21, y + 17), " %03d" % menu.TIERS[i], HORIZONTAL_ALIGNMENT_LEFT, 35, 12, accent if unlocked else Color("#73818a"))
			draw_string(ThemeDB.fallback_font, Vector2(66, y + 17), f["classes"][menu.TIERS[i]], HORIZONTAL_ALIGNMENT_LEFT, int(size.x - 75), 12, Color("#f3f5f4") if unlocked else Color("#68747b"))

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_refresh()
	open_menu(true)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#070d12")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var content := Control.new()
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(content)
	var title := Label.new()
	title.text = "✦  КОВАНЫЕ ФРАКЦИИ"
	title.position = Vector2(34, 22)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color("#edf4f6"))
	content.add_child(title)
	level_label = Label.new()
	level_label.position = Vector2(36, 62)
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.add_theme_color_override("font_color", Color("#88a5af"))
	content.add_child(level_label)
	wheel = FactionWheel.new()
	wheel.menu = self
	wheel.position = Vector2(-55, 93)
	wheel.size = Vector2(510, 410)
	wheel.clip_contents = true
	content.add_child(wheel)
	var hint := Label.new()
	hint.text = "ПЕРЕТАЩИ КОЛЕСО  •  КОЛЁСИКО МЫШИ"
	hint.position = Vector2(34, 476)
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color("#5f7781"))
	content.add_child(hint)
	var panel := Panel.new()
	panel.position = Vector2(425, 112)
	panel.size = Vector2(380, 245)
	content.add_child(panel)
	var title2 := Label.new()
	title2.text = "ОРУЖЕЙНАЯ  •  ВЫБОР ФРАКЦИИ"
	title2.position = Vector2(20, 16)
	title2.add_theme_font_size_override("font_size", 13)
	title2.add_theme_color_override("font_color", Color("#9db3bb"))
	panel.add_child(title2)
	weapon_name = Label.new()
	weapon_name.position = Vector2(22, 58)
	weapon_name.add_theme_font_size_override("font_size", 25)
	panel.add_child(weapon_name)
	weapon_stats = Label.new()
	weapon_stats.position = Vector2(22, 102)
	weapon_stats.add_theme_font_size_override("font_size", 13)
	tweapon_stats_color(panel)
	var prev := Button.new()
	prev.text = "▲"
	prev.position = Vector2(316, 53)
	prev.size = Vector2(42, 42)
	prev.pressed.connect(func(): shift_weapon(-1))
	panel.add_child(prev)
	var next := Button.new()
	next.text = "▼"
	next.position = Vector2(316, 104)
	next.size = Vector2(42, 42)
	next.pressed.connect(func(): shift_weapon(1))
	panel.add_child(next)
	weapon_info = Label.new()
	weapon_info.position = Vector2(22, 155)
	weapon_info.size = Vector2(330, 64)
	weapon_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	weapon_info.add_theme_font_size_override("font_size", 12)
	weapon_info.add_theme_color_override("font_color", Color("#758d96"))
	panel.add_child(weapon_info)
	var character := Panel.new()
	character.position = Vector2(825, 112)
	character.size = Vector2(285, 245)
	content.add_child(character)
	var char_label := Label.new()
	char_label.text = "ПЕРСОНАЖ"
	char_label.position = Vector2(18, 16)
	char_label.add_theme_font_size_override("font_size", 13)
	char_label.add_theme_color_override("font_color", Color("#9db3bb"))
	character.add_child(char_label)
	var silhouette := Label.new()
	silhouette.text = "◉\n╱╲\n╱  ╲"
	silhouette.position = Vector2(105, 64)
	silhouette.add_theme_font_size_override("font_size", 34)
	silhouette.add_theme_color_override("font_color", Color("#314953"))
	character.add_child(silhouette)
	class_table = ClassTable.new()
	class_table.menu = self
	class_table.position = Vector2(825, 376)
	class_table.size = Vector2(285, 230)
	content.add_child(class_table)
	play_button = Button.new()
	play_button.text = "В  БОЙ  ▶"
	play_button.position = Vector2(425, 390)
	play_button.size = Vector2(380, 58)
	play_button.add_theme_font_size_override("font_size", 20)
	play_button.pressed.connect(close_menu)
	content.add_child(play_button)
	var footer := Label.new()
	footer.text = "TAB — открыть/закрыть меню        ПРОГРЕСС: выбор сохранится перед боем"
	footer.position = Vector2(36, 610)
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", Color("#536b75"))
	content.add_child(footer)

func tweapon_stats_color(panel: Panel) -> void:
	weapon_stats.add_theme_color_override("font_color", Color("#a8bdc5"))
	panel.add_child(weapon_stats)

func shift_faction(delta: int) -> void:
	selected_index = posmod(selected_index + delta, FACTIONS.size())
	weapon_index = 0
	wheel_rotation += float(delta) * (TAU / float(FACTIONS.size()))
	_refresh()

func shift_weapon(delta: int) -> void:
	weapon_index = posmod(weapon_index + delta, WEAPONS[selected_index].size())
	_refresh()

func _refresh() -> void:
	var f: Dictionary = FACTIONS[selected_index]
	var w: Dictionary = WEAPONS[selected_index][weapon_index]
	level_label.text = "УРОВЕНЬ  %03d / 200     •     %s     •     КЛАСС: %s" % [player_level, f["name"].to_upper(), _class_for_level(f)]
	weapon_name.text = "%s  %s" % [w["icon"], w["name"]]
	weapon_name.add_theme_color_override("font_color", f["color"])
	weapon_stats.text = "%s     |     УРОН %d     |     %s" % [w["kind"], w["damage"], w["speed"]]
	weapon_info.text = f["stats"]
	class_table.queue_redraw()
	wheel.queue_redraw()

func _class_for_level(f: Dictionary) -> String:
	var result: String = "Новичок"
	for tier in TIERS:
		if player_level >= tier:
			result = f["classes"][tier]
	return result

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		if is_open:
			close_menu()
		else:
			open_menu(false)

func open_menu(first_launch: bool) -> void:
	is_open = true
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_button.text = "В  БОЙ  ▶" if first_launch else "ПРОДОЛЖИТЬ  ▶"

func close_menu() -> void:
	is_open = false
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
