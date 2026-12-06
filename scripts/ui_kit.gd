extends RefCounted
## Perangkat UI DJuragan Kontrakan: palet cerah, kartu membulat, pil, tombol, ikon vektor.

const YELLOW: Color = Color("ffd23f")
const YELLOW_DARK: Color = Color("d98e04")
const SKY: Color = Color("4fb6e8")
const DEEP: Color = Color("1d5f9e")
const NAVY: Color = Color("173a5e")
const CARD: Color = Color("fbfdff")
const CARD_EDGE: Color = Color("bfe0f5")
const INK: Color = Color("24415c")
const MUTED: Color = Color("6f8ea8")
const GREEN: Color = Color("3fbf63")
const RED: Color = Color("ff5a4e")
const ORANGE: Color = Color("ff9a2e")
const WHITE: Color = Color("ffffff")
# alias agar kode panel lama tetap terbaca
const GOLD: Color = YELLOW
const CREAM: Color = CARD
const CYAN: Color = SKY


static func box(bg: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, radius: int = 12, shadow: Color = Color(0, 0, 0, 0), pad: int = -1) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	if shadow.a > 0.0:
		s.shadow_color = shadow
		s.shadow_size = 3
		s.shadow_offset = Vector2(0, 3)
	if pad >= 0:
		s.content_margin_left = pad
		s.content_margin_right = pad
		s.content_margin_top = pad
		s.content_margin_bottom = pad
	return s


static func card(bg: Color = CARD, radius: int = 18, pad: int = 12, border: Color = CARD_EDGE) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, border, 2, radius, Color(0.05, 0.2, 0.35, 0.28), pad))
	return p


static func button(text: String, fsize: int = 24, primary: bool = true, minsize: Vector2 = Vector2(0, 58)) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = minsize
	b.add_theme_font_size_override("font_size", fsize)
	if primary:
		_skin(b, YELLOW, Color("ffe58a"), Color("f0b400"), YELLOW_DARK, INK)
	else:
		_skin(b, Color("e8f4fc"), Color("f4fbff"), Color("cfe6f5"), CARD_EDGE, INK)
	b.add_theme_color_override("font_disabled_color", Color("9fb3c4"))
	b.add_theme_stylebox_override("disabled", box(Color("d6dfe6"), Color("c1ccd6"), 2, 16, Color(0, 0, 0, 0), 8))
	b.pressed.connect(func() -> void: G.sfx("click"))
	return b


static func color_button(text: String, col: Color, fsize: int = 24, minsize: Vector2 = Vector2(0, 58), font: Color = Color.WHITE) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = minsize
	b.add_theme_font_size_override("font_size", fsize)
	_skin(b, col, col.lightened(0.15), col.darkened(0.12), col.darkened(0.3), font)
	b.add_theme_color_override("font_disabled_color", Color("9fb3c4"))
	b.add_theme_stylebox_override("disabled", box(Color("d6dfe6"), Color("c1ccd6"), 2, 16, Color(0, 0, 0, 0), 8))
	b.pressed.connect(func() -> void: G.sfx("click"))
	return b


static func _skin(b: Button, n: Color, h: Color, p: Color, edge: Color, font: Color) -> void:
	b.add_theme_stylebox_override("normal", box(n, edge, 3, 16, edge, 8))
	b.add_theme_stylebox_override("hover", box(h, edge, 3, 16, edge, 8))
	b.add_theme_stylebox_override("pressed", box(p, edge, 3, 16, Color(0, 0, 0, 0), 8))
	b.add_theme_stylebox_override("focus", box(h, Color.WHITE, 3, 16, edge, 8))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, font)


static func label(text: String, fsize: int = 22, col: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func outlined(text: String, fsize: int = 22, col: Color = Color.WHITE, outline: Color = NAVY, ow: int = 6) -> Label:
	var l: Label = label(text, fsize, col)
	l.add_theme_color_override("font_outline_color", outline)
	l.add_theme_constant_override("outline_size", ow)
	return l


static func spacer(h: float) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


static func hslider(value: float) -> HSlider:
	var s: HSlider = HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 5
	s.value = value
	s.custom_minimum_size = Vector2(200, 40)
	s.focus_mode = Control.FOCUS_NONE
	s.add_theme_stylebox_override("slider", box(Color("d3e6f3"), Color(0, 0, 0, 0), 0, 8, Color(0, 0, 0, 0), 5))
	s.add_theme_stylebox_override("grabber_area", box(YELLOW, Color(0, 0, 0, 0), 0, 8, Color(0, 0, 0, 0), 5))
	s.add_theme_stylebox_override("grabber_area_highlight", box(Color("ffe58a"), Color.WHITE, 2, 8, Color(0, 0, 0, 0), 5))
	return s


static func bar(ratio: float, col: Color = GREEN, h: int = 16) -> ProgressBar:
	var b: ProgressBar = ProgressBar.new()
	b.min_value = 0.0
	b.max_value = 1.0
	b.value = clampf(ratio, 0.0, 1.0)
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, h)
	b.add_theme_stylebox_override("background", box(Color("d5e6f2"), Color(0, 0, 0, 0), 0, h / 2, Color(0, 0, 0, 0), 0))
	b.add_theme_stylebox_override("fill", box(col, Color(0, 0, 0, 0), 0, h / 2, Color(0, 0, 0, 0), 0))
	return b


static func set_bar(b: ProgressBar, ratio: float) -> void:
	b.value = clampf(ratio, 0.0, 1.0)


# Pil: ikon + teks. Label diambil lewat pill.get_meta("lab").
static func pill(kind: String, text: String, bg: Color = Color("ffffffee"), fcol: Color = INK, fsize: int = 20) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, CARD_EDGE, 2, 22, Color(0.05, 0.2, 0.35, 0.22), 6))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(h)
	if kind != "":
		h.add_child(icon(kind, fsize + 8))
	var l: Label = label(text, fsize, fcol)
	h.add_child(l)
	p.set_meta("lab", l)
	return p


static func set_pill(p: Control, text: String) -> void:
	var l: Label = p.get_meta("lab")
	l.text = text


static func badge(n: int, size: int = 30) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(RED, Color.WHITE, 2, size / 2, Color(0, 0, 0, 0), 2))
	p.custom_minimum_size = Vector2(size, size)
	var l: Label = label(str(n) if n < 100 else "99+", int(size * 0.62), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	p.set_meta("lab", l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func icon(kind: String, size: int = 28, col: Color = Color(0, 0, 0, 0)) -> Control:
	var ic: Ico = Ico.new()
	ic.kind = kind
	ic.tint = col
	ic.custom_minimum_size = Vector2(size, size)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return ic


class Ico extends Control:
	var kind: String = "coin"
	var tint: Color = Color(0, 0, 0, 0)

	func _p(x: float, y: float) -> Vector2:
		return Vector2(x * size.x, y * size.y)

	func _poly(pts: Array, col: Color) -> void:
		var arr: PackedVector2Array = PackedVector2Array()
		for q in pts:
			arr.append(_p(float(q[0]), float(q[1])))
		draw_colored_polygon(arr, col)

	func _circ(x: float, y: float, r: float, col: Color) -> void:
		draw_circle(_p(x, y), r * size.x, col)

	func _rect(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(_p(x, y), Vector2(w * size.x, h * size.y)), col)

	func _ln(x1: float, y1: float, x2: float, y2: float, col: Color, w: float = 0.1) -> void:
		draw_line(_p(x1, y1), _p(x2, y2), col, w * size.x, true)

	func _draw() -> void:
		var c: Color = tint
		match kind:
			"coin":
				_circ(0.5, 0.5, 0.46, Color("d98e04"))
				_circ(0.5, 0.5, 0.36, Color("ffd23f"))
				_ln(0.5, 0.28, 0.5, 0.72, Color("d98e04"), 0.1)
				_ln(0.38, 0.4, 0.62, 0.4, Color("d98e04"), 0.08)
			"gem":
				_poly([[0.5, 0.92], [0.06, 0.38], [0.24, 0.1], [0.76, 0.1], [0.94, 0.38]], Color("35b9f0"))
				_poly([[0.5, 0.92], [0.28, 0.38], [0.72, 0.38]], Color("8fe1ff"))
				_ln(0.06, 0.38, 0.94, 0.38, Color("1c85b8"), 0.05)
			"bell":
				_poly([[0.2, 0.74], [0.3, 0.3], [0.5, 0.14], [0.7, 0.3], [0.8, 0.74]], Color("ffc233"))
				_rect(0.14, 0.72, 0.72, 0.1, Color("e09a00"))
				_circ(0.5, 0.88, 0.09, Color("e09a00"))
			"star":
				var pts: Array = []
				for k in 10:
					var a: float = -PI / 2.0 + TAU * float(k) / 10.0
					var r: float = 0.46 if k % 2 == 0 else 0.2
					pts.append([0.5 + cos(a) * r, 0.52 + sin(a) * r])
				_poly(pts, Color("ffd23f"))
			"quest":
				_rect(0.2, 0.1, 0.6, 0.8, Color("fff3c9"))
				_rect(0.2, 0.1, 0.6, 0.8, Color(0, 0, 0, 0))
				draw_rect(Rect2(_p(0.2, 0.1), Vector2(0.6 * size.x, 0.8 * size.y)), Color("d98e04"), false, 0.06 * size.x)
				_ln(0.32, 0.32, 0.68, 0.32, Color("d98e04"), 0.07)
				_ln(0.32, 0.5, 0.68, 0.5, Color("d98e04"), 0.07)
				_ln(0.32, 0.68, 0.55, 0.68, Color("d98e04"), 0.07)
			"shop":
				_rect(0.16, 0.4, 0.68, 0.5, Color("ff7a5c"))
				_poly([[0.1, 0.4], [0.2, 0.14], [0.8, 0.14], [0.9, 0.4]], Color("ffb347"))
				_rect(0.4, 0.58, 0.2, 0.32, Color("fff3c9"))
			"user":
				_poly([[0.14, 0.4], [0.3, 0.12], [0.5, 0.34], [0.7, 0.12], [0.86, 0.4], [0.8, 0.52], [0.2, 0.52]], Color("ffd23f"))
				_circ(0.5, 0.66, 0.2, Color("f2b88a"))
				_rect(0.26, 0.84, 0.48, 0.12, Color("3a7bd5"))
			"home":
				_poly([[0.08, 0.5], [0.5, 0.12], [0.92, 0.5]], Color("e8553d"))
				_rect(0.2, 0.48, 0.6, 0.42, Color("fff3c9"))
				_rect(0.42, 0.62, 0.16, 0.28, Color("b9770e"))
			"people":
				_circ(0.32, 0.32, 0.16, Color("f2b88a"))
				_circ(0.68, 0.32, 0.16, Color("e8a67a"))
				_poly([[0.06, 0.9], [0.12, 0.58], [0.52, 0.58], [0.58, 0.9]], Color("3a7bd5"))
				_poly([[0.44, 0.9], [0.5, 0.58], [0.9, 0.58], [0.96, 0.9]], Color("ef5b6e"))
			"trophy":
				_poly([[0.26, 0.1], [0.74, 0.1], [0.68, 0.5], [0.5, 0.64], [0.32, 0.5]], Color("ffd23f"))
				_rect(0.44, 0.62, 0.12, 0.16, Color("e09a00"))
				_rect(0.28, 0.78, 0.44, 0.12, Color("b9770e"))
				draw_arc(_p(0.2, 0.28), 0.12 * size.x, PI * 0.5, PI * 1.5, 8, Color("e09a00"), 0.05 * size.x)
				draw_arc(_p(0.8, 0.28), 0.12 * size.x, -PI * 0.5, PI * 0.5, 8, Color("e09a00"), 0.05 * size.x)
			"building":
				_rect(0.2, 0.14, 0.6, 0.76, Color("6aa7d8"))
				for r in 4:
					for q in 2:
						_rect(0.3 + q * 0.24, 0.22 + r * 0.17, 0.12, 0.1, Color("fff3c9"))
			"chart":
				_rect(0.14, 0.56, 0.16, 0.34, Color("3fbf63"))
				_rect(0.42, 0.36, 0.16, 0.54, Color("3fbf63"))
				_rect(0.7, 0.14, 0.16, 0.76, Color("3fbf63"))
			"brush":
				_ln(0.76, 0.14, 0.34, 0.6, Color("b9770e"), 0.14)
				_circ(0.3, 0.7, 0.2, Color("ff5a7e"))
			"chat":
				_poly([[0.08, 0.16], [0.92, 0.16], [0.92, 0.66], [0.5, 0.66], [0.28, 0.9], [0.3, 0.66], [0.08, 0.66]], Color("ffffff"))
				_circ(0.3, 0.4, 0.06, Color("3a7bd5"))
				_circ(0.5, 0.4, 0.06, Color("3a7bd5"))
				_circ(0.7, 0.4, 0.06, Color("3a7bd5"))
			"store":
				_rect(0.14, 0.44, 0.72, 0.46, Color("fff3c9"))
				for q in 4:
					_rect(0.14 + q * 0.18, 0.18, 0.18, 0.28, Color("e8553d") if q % 2 == 0 else Color.WHITE)
				_rect(0.4, 0.6, 0.2, 0.3, Color("b9770e"))
			"bank":
				_poly([[0.5, 0.1], [0.92, 0.36], [0.08, 0.36]], Color("8fb5d9"))
				for q in 4:
					_rect(0.16 + q * 0.19, 0.42, 0.1, 0.36, Color("dbeaf6"))
				_rect(0.08, 0.8, 0.84, 0.1, Color("8fb5d9"))
			"invest":
				_ln(0.1, 0.8, 0.4, 0.5, Color("3fbf63"), 0.1)
				_ln(0.4, 0.5, 0.58, 0.64, Color("3fbf63"), 0.1)
				_ln(0.58, 0.64, 0.9, 0.2, Color("3fbf63"), 0.1)
				_poly([[0.9, 0.1], [0.96, 0.38], [0.68, 0.28]], Color("3fbf63"))
			"lock":
				draw_arc(_p(0.5, 0.36), 0.2 * size.x, PI, TAU, 12, Color("8a95a0"), 0.09 * size.x)
				_rect(0.2, 0.4, 0.6, 0.48, Color("ffc233"))
				_circ(0.5, 0.62, 0.07, Color("8a5a00"))
			"plus":
				_circ(0.5, 0.5, 0.46, GREEN_C)
				_ln(0.28, 0.5, 0.72, 0.5, Color.WHITE, 0.14)
				_ln(0.5, 0.28, 0.5, 0.72, Color.WHITE, 0.14)
			"tools":
				_ln(0.2, 0.8, 0.62, 0.38, Color("8a95a0"), 0.14)
				_circ(0.7, 0.3, 0.2, Color("8a95a0"))
				_circ(0.74, 0.26, 0.08, Color(0, 0, 0, 0))
			"menu":
				for r in 3:
					_rect(0.16, 0.22 + r * 0.24, 0.68, 0.12, Color("3a5f80"))
			"tip":
				_circ(0.34, 0.36, 0.22, Color("ff5a7e"))
				_circ(0.66, 0.36, 0.22, Color("ff5a7e"))
				_poly([[0.14, 0.46], [0.86, 0.46], [0.5, 0.9]], Color("ff5a7e"))
			"worker":
				_poly([[0.14, 0.52], [0.2, 0.22], [0.5, 0.1], [0.8, 0.22], [0.86, 0.52]], Color("ffc233"))
				_rect(0.1, 0.5, 0.8, 0.1, Color("e09a00"))
				_circ(0.5, 0.74, 0.18, Color("f2b88a"))
			"bolt":
				_poly([[0.58, 0.04], [0.2, 0.56], [0.46, 0.56], [0.36, 0.96], [0.82, 0.38], [0.54, 0.38]], Color("ffd23f"))
			"pin":
				_circ(0.5, 0.38, 0.28, Color("e8553d"))
				_poly([[0.28, 0.5], [0.72, 0.5], [0.5, 0.94]], Color("e8553d"))
				_circ(0.5, 0.38, 0.1, Color.WHITE)
			"check":
				_circ(0.5, 0.5, 0.46, Color("3fbf63"))
				_ln(0.28, 0.52, 0.45, 0.68, Color.WHITE, 0.13)
				_ln(0.45, 0.68, 0.74, 0.34, Color.WHITE, 0.13)
			"clock":
				_circ(0.5, 0.5, 0.46, Color("6aa7d8"))
				_circ(0.5, 0.5, 0.36, Color.WHITE)
				_ln(0.5, 0.5, 0.5, 0.26, Color("24415c"), 0.07)
				_ln(0.5, 0.5, 0.66, 0.58, Color("24415c"), 0.07)
			"cal":
				_rect(0.12, 0.2, 0.76, 0.7, Color.WHITE)
				_rect(0.12, 0.2, 0.76, 0.2, Color("e8553d"))
				_rect(0.26, 0.5, 0.14, 0.12, Color("6f8ea8"))
				_rect(0.6, 0.5, 0.14, 0.12, Color("6f8ea8"))
				_rect(0.26, 0.7, 0.14, 0.12, Color("6f8ea8"))
			"sun":
				_circ(0.5, 0.5, 0.24, Color("ffc233"))
				for k in 8:
					var a2: float = TAU * float(k) / 8.0
					_ln(0.5 + cos(a2) * 0.34, 0.5 + sin(a2) * 0.34, 0.5 + cos(a2) * 0.46, 0.5 + sin(a2) * 0.46, Color("ffc233"), 0.07)
			"rain":
				_circ(0.36, 0.4, 0.2, Color("9fb3c4"))
				_circ(0.6, 0.36, 0.24, Color("b4c5d3"))
				_rect(0.24, 0.42, 0.58, 0.16, Color("b4c5d3"))
				for q in 3:
					_ln(0.3 + q * 0.2, 0.68, 0.24 + q * 0.2, 0.88, Color("3a7bd5"), 0.07)
			"moon":
				_circ(0.5, 0.5, 0.38, Color("ffe58a"))
				_circ(0.64, 0.4, 0.32, Color("173a5e"))
			"cloud":
				_circ(0.36, 0.52, 0.2, Color("dbe6ee"))
				_circ(0.6, 0.46, 0.26, Color("e8f0f6"))
				_rect(0.24, 0.52, 0.56, 0.2, Color("e8f0f6"))
			"arrow":
				_poly([[0.2, 0.3], [0.5, 0.7], [0.8, 0.3]], Color("3a5f80"))
			"gift":
				_rect(0.14, 0.4, 0.72, 0.5, Color("ef5b6e"))
				_rect(0.1, 0.28, 0.8, 0.16, Color("ff8a9e"))
				_rect(0.44, 0.28, 0.12, 0.62, Color("ffd23f"))
			"cake":
				_rect(0.16, 0.5, 0.68, 0.38, Color("ffb3c6"))
				_rect(0.16, 0.5, 0.68, 0.1, Color("ffffff"))
				_rect(0.46, 0.22, 0.08, 0.28, Color("ffd23f"))
				_circ(0.5, 0.18, 0.07, Color("ff9a2e"))
			"heart":
				_circ(0.34, 0.36, 0.2, Color("ff5a7a"))
				_circ(0.66, 0.36, 0.2, Color("ff5a7a"))
				_poly([[0.16, 0.44], [0.84, 0.44], [0.5, 0.86]], Color("ff5a7a"))
			"book":
				_rect(0.14, 0.18, 0.72, 0.68, Color("3a7bd5"))
				_rect(0.2, 0.24, 0.6, 0.56, Color("fff3c9"))
				_rect(0.48, 0.18, 0.04, 0.68, Color("3a7bd5"))
			"home2":
				_poly([[0.06, 0.52], [0.5, 0.1], [0.94, 0.52]], Color("3a7bd5"))
				_rect(0.2, 0.5, 0.6, 0.4, Color("fff3c9"))
			_:
				_circ(0.5, 0.5, 0.4, Color("6f8ea8"))
		if c.a > 0.0:
			pass

	const GREEN_C: Color = Color("3fbf63")


# ---------------------------------------------------------------- Pembantu tata letak
static func ignore_mouse(n: Node) -> void:
	if n is Control:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in n.get_children():
		ignore_mouse(c)


static func row(left: String, right: String, lcol: Color = MUTED, rcol: Color = INK, fsize: int = 22) -> HBoxContainer:
	var h: HBoxContainer = HBoxContainer.new()
	var l: Label = label(left, fsize, lcol)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var r: Label = label(right, fsize, rcol, HORIZONTAL_ALIGNMENT_RIGHT)
	h.add_child(r)
	return h


static func section(text: String) -> Label:
	var l: Label = label(text, 24, DEEP)
	return l


static func tappable(c: Control, cb: Callable) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			G.sfx("click")
			cb.call())


# Tombol persegi dengan ikon + keterangan (menu samping / navigasi bawah).
static func tile(icon_kind: String, text: String, size: Vector2 = Vector2(100, 92), fsize: int = 17, locked: bool = false) -> Button:
	var b: Button = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = size
	var bg: Color = Color("fbfdff") if not locked else Color("dfe6ec")
	b.add_theme_stylebox_override("normal", box(bg, CARD_EDGE, 2, 20, Color(0.05, 0.2, 0.35, 0.3), 4))
	b.add_theme_stylebox_override("hover", box(Color("ffffff"), SKY, 2, 20, Color(0.05, 0.2, 0.35, 0.3), 4))
	b.add_theme_stylebox_override("pressed", box(Color("d5ebfa"), SKY, 2, 20, Color(0, 0, 0, 0), 4))
	var v: VBoxContainer = VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ic: Control = icon("lock" if locked else icon_kind, int(size.y * 0.46))
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var l: Label = label(text, fsize, INK if not locked else MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	b.set_meta("lab", l)
	b.pressed.connect(func() -> void: G.sfx("click"))
	return b


static func add_badge(host: Control, n: int) -> PanelContainer:
	var bd: PanelContainer = badge(n, 30)
	bd.position = Vector2(host.custom_minimum_size.x - 26, -8)
	host.add_child(bd)
	bd.visible = n > 0
	return bd


static func set_badge(bd: PanelContainer, n: int) -> void:
	bd.visible = n > 0
	(bd.get_meta("lab") as Label).text = str(n) if n < 100 else "99+"


# Grafik garis mini. vals = Array angka.
class Spark extends Control:
	var vals: Array = []
	var col: Color = Color("3fbf63")

	func _draw() -> void:
		if vals.size() < 2:
			return
		var mn: float = float(vals[0])
		var mx: float = mn
		for v in vals:
			mn = minf(mn, float(v))
			mx = maxf(mx, float(v))
		var rg: float = maxf(mx - mn, 0.0000001)
		var pts: PackedVector2Array = PackedVector2Array()
		for i in vals.size():
			var x: float = size.x * float(i) / float(vals.size() - 1)
			var y: float = size.y - 4.0 - (size.y - 8.0) * (float(vals[i]) - mn) / rg
			pts.append(Vector2(x, y))
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.93, 0.97, 1.0))
		draw_polyline(pts, col, 3.0, true)


static func spark(vals: Array, col: Color, h: int = 64) -> Control:
	var s: Spark = Spark.new()
	s.vals = vals
	s.col = col
	s.custom_minimum_size = Vector2(0, h)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s
