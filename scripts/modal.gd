extends Control
## Panel melayang (bottom-sheet) ramah portrait. Isi ditambahkan ke `box`.

const UI = preload("res://scripts/ui_kit.gd")

signal closed

var box: VBoxContainer
var panel: PanelContainer
var can_cancel: bool = true
var max_h: float = 1000.0
var max_w: float = 660.0
var _title_lab: Label
var content: VBoxContainer

signal request(kind: String, arg: String)


func build(title: String, panel_size: Vector2 = Vector2(660, 1000)) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	max_w = panel_size.x
	max_h = panel_size.y
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.03, 0.1, 0.18, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(_dim_input)
	add_child(dim)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.box(Color("f4faff"), UI.SKY, 4, 28, Color(0, 0, 0, 0.35), 16))
	add_child(panel)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	box.add_child(head)
	_title_lab = UI.label(title, 32, UI.DEEP, HORIZONTAL_ALIGNMENT_CENTER)
	_title_lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title_lab)
	var x: Button = UI.color_button("X", UI.RED, 24, Vector2(52, 48))
	x.pressed.connect(close)
	head.add_child(x)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _fill() -> void:
	pass


func start(title: String, size: Vector2 = Vector2(660, 1000)) -> void:
	build(title, size)
	content = scroll_box()
	_fill()
	_relayout.call_deferred()


func refill() -> void:
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()
	_fill()
	_relayout.call_deferred()


func _relayout() -> void:
	await get_tree().process_frame
	if is_inside_tree():
		_layout()


func set_title(t: String) -> void:
	_title_lab.text = t


func _layout() -> void:
	if panel == null:
		return
	var vs: Vector2 = get_viewport_rect().size
	var w: float = minf(vs.x - 24.0, max_w)
	var hmax: float = minf(vs.y - 150.0, max_h)
	var need: float = 0.0
	for c in box.get_children():
		if c is ScrollContainer:
			need += content.get_combined_minimum_size().y
		else:
			need += (c as Control).get_combined_minimum_size().y
	need += 10.0 * float(box.get_child_count() - 1) + 40.0
	var h: float = clampf(need, 220.0, hmax)
	panel.custom_minimum_size = Vector2(w, 0)
	panel.size = Vector2(w, h)
	panel.position = Vector2((vs.x - w) * 0.5, (vs.y - h) * 0.5)


# Kotak gulir yang mengisi sisa tinggi panel.
func scroll_box() -> VBoxContainer:
	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(sc)
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	sc.add_child(v)
	return v


func _dim_input(e: InputEvent) -> void:
	if can_cancel and e is InputEventMouseButton and e.pressed:
		close()


func _unhandled_input(event: InputEvent) -> void:
	if can_cancel and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	closed.emit()
	queue_free()


# Kartu putih di dalam konten; mengembalikan VBox isinya.
func add_card(bg: Color = Color("ffffff"), parent: Control = null) -> VBoxContainer:
	var c: PanelContainer = UI.card(bg, 16, 12)
	(parent if parent != null else content).add_child(c)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	c.add_child(v)
	return v


# Baris tab; cb dipanggil dengan indeks.
func add_tabs(names: Array, current: int, cb: Callable) -> void:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	box.add_child(h)
	box.move_child(h, 1)
	for i in names.size():
		var b: Button = UI.button(String(names[i]), 20, i == current, Vector2(0, 48))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: cb.call(i))
		h.add_child(b)


# Baris tab yang bisa diganti isinya tanpa menutup panel. cb dipanggil dengan indeks tab.
var _tab_row: HBoxContainer = null


func set_tabs(names: Array, current: int, cb: Callable, fsize: int = 20) -> void:
	if _tab_row != null:
		box.remove_child(_tab_row)
		_tab_row.queue_free()
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override("separation", 6)
	box.add_child(_tab_row)
	box.move_child(_tab_row, 1)
	for i in names.size():
		var b: Button = UI.button(String(names[i]), fsize, i == current, Vector2(0, 48))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.pressed.connect(func() -> void: cb.call(i))
		_tab_row.add_child(b)


# Kolom isian teks. Di layar sentuh (HP/tablet/web mobile) memakai keyboard layar bawaan game
# karena keyboard sistem sering tidak muncul pada canvas; di PC memakai LineEdit biasa.
# mode: "name" (huruf, angka, spasi) atau "token" (huruf besar, angka, strip).
func text_field(initial: String, placeholder: String, maxlen: int, mode: String, cb: Callable, fsize: int = 28, title: String = "KETIK") -> Control:
	if G.touch_mode:
		var b: Button = UI.button(initial if initial != "" else placeholder, fsize, false, Vector2(0, 62))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		var cur: Array = [initial]
		b.pressed.connect(func() -> void:
			var kb: Control = preload("res://scripts/text_input.gd").new()
			kb.call("setup", title, String(cur[0]), maxlen, mode, func(t: String) -> void:
				cur[0] = t
				b.text = t if t != "" else placeholder
				cb.call(t))
			add_child(kb))
		return b
	var ed: LineEdit = LineEdit.new()
	ed.text = initial
	ed.placeholder_text = placeholder
	ed.max_length = maxlen
	ed.add_theme_font_size_override("font_size", fsize)
	ed.custom_minimum_size = Vector2(0, 58)
	ed.text_changed.connect(func(t: String) -> void:
		if mode == "token":
			var up: String = t.to_upper()
			if up != t:
				var cp: int = ed.caret_column
				ed.text = up
				ed.caret_column = cp
			cb.call(up)
		else:
			cb.call(t))
	return ed


func note(text: String, col: Color = Color("6f8ea8")) -> Label:
	var l: Label = UI.label(text, 19, col, HORIZONTAL_ALIGNMENT_LEFT, true)
	content.add_child(l)
	return l


func time_str(game_min: float) -> String:
	var m: int = int(game_min)
	if m >= 1440:
		return "%d hari %d jam" % [m / 1440, (m % 1440) / 60]
	return "%d jam %d mnt" % [m / 60, m % 60]
