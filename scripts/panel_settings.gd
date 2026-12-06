extends "res://scripts/modal.gd"

var _q_buttons: Array = []
var _batt: Button
var _full: Button


func _ready() -> void:
	start("PENGATURAN", Vector2(660, 820))
	_slider_row("Musik", G.music_vol, func(v: float) -> void:
		G.music_vol = v / 100.0
		G.apply_settings())
	_slider_row("Efek Suara", G.sfx_vol, func(v: float) -> void:
		G.sfx_vol = v / 100.0
		G.sfx("coin"))
	_slider_row("Suara Sekitar", G.amb_vol, func(v: float) -> void:
		G.amb_vol = v / 100.0
		G.amb_sfx("bird0", 0.6))
	content.add_child(UI.label("TAMPILAN (batas FPS)", 20, UI.DEEP))
	var qrow: HBoxContainer = HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 8)
	var names: Array = ["Rendah", "Sedang", "Tinggi"]
	for i in 3:
		var b: Button = UI.button(String(names[i]), 20, i == G.quality)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			G.quality = i
			G.apply_settings()
			_refresh())
		qrow.add_child(b)
		_q_buttons.append(b)
	content.add_child(qrow)
	_batt = UI.button("", 20, false)
	_batt.pressed.connect(func() -> void:
		G.battery_save = not G.battery_save
		G.apply_settings()
		_refresh())
	content.add_child(_batt)
	_full = UI.button("", 20, false)
	_full.pressed.connect(func() -> void:
		G.fullscreen = not G.fullscreen
		G.apply_settings()
		_refresh())
	content.add_child(_full)
	var tut: Button = UI.button("Buka Panduan", 20, false)
	tut.pressed.connect(func() -> void:
		G.save_settings()
		request.emit("guide", "")
		queue_free())
	content.add_child(tut)
	content.add_child(UI.label("DJuragan Kontrakan v%s" % G.VERSION, 16, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var back: Button = UI.button("Simpan dan Kembali", 24, true)
	back.pressed.connect(func() -> void:
		G.save_settings()
		close())
	content.add_child(back)
	_refresh()


func _slider_row(label: String, value: float, on_change: Callable) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var l: Label = UI.label(label, 21, UI.INK)
	l.custom_minimum_size = Vector2(170, 0)
	row.add_child(l)
	var s: HSlider = UI.hslider(value * 100.0)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pct: Label = UI.label("%d%%" % int(value * 100.0), 20, UI.DEEP, HORIZONTAL_ALIGNMENT_RIGHT)
	pct.custom_minimum_size = Vector2(64, 0)
	s.value_changed.connect(func(v: float) -> void:
		pct.text = "%d%%" % int(v)
		on_change.call(v))
	row.add_child(s)
	row.add_child(pct)
	content.add_child(row)


func _refresh() -> void:
	for i in _q_buttons.size():
		var b: Button = _q_buttons[i]
		var fresh: Button = UI.button(b.text, 20, i == G.quality)
		for k in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(k, fresh.get_theme_stylebox(k))
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, fresh.get_theme_color(k))
		fresh.free()
	_batt.text = "Hemat baterai: %s (30 FPS)" % ("AKTIF" if G.battery_save else "mati")
	_full.text = "Layar penuh: %s" % ("AKTIF" if G.fullscreen else "mati")
