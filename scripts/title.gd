extends Control
## Layar judul (sampul): pulau kontrakan 3D di langit senja, logo besar, tombol utama, dan branding Pak GuruAI Studio.

const UI = preload("res://scripts/ui_kit.gd")
const Cover3D = preload("res://scripts/cover3d.gd")
const PanelSettings = preload("res://scripts/panel_settings.gd")
const PanelSlots = preload("res://scripts/panel_slots.gd")
const PanelGuide = preload("res://scripts/panel_guide.gd")

const GOLD: Color = Color("ffd23f")
const GOLD_DARK: Color = Color("5a3a05")
const NAVY: Color = Color("173a5e")
const CREAM: Color = Color("fff3c9")


## Lencana Pak GuruAI Studio: topi toga + kilau AI di dalam lingkaran emas.
class Emblem extends Control:
	func _init(px: float = 56.0) -> void:
		custom_minimum_size = Vector2(px, px)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s: float = minf(size.x, size.y)
		if s <= 0.0:
			s = custom_minimum_size.x
		var c: Vector2 = Vector2(s, s) * 0.5
		draw_circle(c + Vector2(0, s * 0.04), s * 0.5, Color(0, 0, 0, 0.3))
		draw_circle(c, s * 0.5, Color("ffb800"))
		draw_circle(c, s * 0.44, Color("173a5e"))
		draw_arc(c, s * 0.44, 0.0, TAU, 40, Color("ffd23f"), maxf(1.5, s * 0.03), true)
		# topi toga
		var top: PackedVector2Array = PackedVector2Array([
			c + Vector2(0, -s * 0.2), c + Vector2(s * 0.3, -s * 0.05),
			c + Vector2(0, s * 0.1), c + Vector2(-s * 0.3, -s * 0.05)])
		var base: PackedVector2Array = PackedVector2Array([
			c + Vector2(-s * 0.17, s * 0.03), c + Vector2(0, s * 0.11),
			c + Vector2(s * 0.17, s * 0.03), c + Vector2(s * 0.17, s * 0.15),
			c + Vector2(0, s * 0.24), c + Vector2(-s * 0.17, s * 0.15)])
		draw_colored_polygon(base, Color("e8a400"))
		draw_colored_polygon(top, Color("ffd23f"))
		draw_line(c + Vector2(s * 0.27, -s * 0.03), c + Vector2(s * 0.27, s * 0.2), Color("ffd23f"), maxf(1.5, s * 0.035), true)
		draw_circle(c + Vector2(s * 0.27, s * 0.22), s * 0.04, Color("fff3c9"))
		# kilau AI
		var sp: Vector2 = c + Vector2(s * 0.22, -s * 0.26)
		var r: float = s * 0.12
		var star: PackedVector2Array = PackedVector2Array([
			sp + Vector2(0, -r), sp + Vector2(r * 0.25, -r * 0.25), sp + Vector2(r, 0),
			sp + Vector2(r * 0.25, r * 0.25), sp + Vector2(0, r), sp + Vector2(-r * 0.25, r * 0.25),
			sp + Vector2(-r, 0), sp + Vector2(-r * 0.25, -r * 0.25)])
		draw_colored_polygon(star, Color("ffffff"))


var _hero: Node3D
var _menu: VBoxContainer
var _layer: Control
var _logo: Control
var _col: VBoxContainer
var _t: float = 0.0
var _land: bool = false
var _cta: Button
var _aligned: Array = []         # [Control, HBox/Label] yang rata kiri di lanskap, tengah di potret
var _shade_left: TextureRect
var _shade_bottom: TextureRect
var _intro: float = 0.0
var _l1: Label
var _l2: Label


func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _ready() -> void:
	_fit()
	get_viewport().size_changed.connect(_fit)
	G.in_game = false
	G.game_event.emit("MENU_START")
	G.demo_state()
	_hero = Cover3D.new()
	add_child(_hero)
	_hero.call("setup")
	_build_shades()
	_layer = Control.new()
	_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	var col: VBoxContainer = VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(col)
	_col = col
	_build_header(col)
	_build_logo(col)
	var sp: Control = Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(sp)
	_build_menu(col)
	_build_footer(col)
	get_viewport().size_changed.connect(_fit_col)
	_fit_col()
	G.web_ready()


# ------------------------------------------------------------ Susunan layar
func _grad_rect(from_pt: Vector2, to_pt: Vector2, colors: Array, offs: Array) -> TextureRect:
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array(offs)
	g.colors = PackedColorArray(colors)
	var gt: GradientTexture2D = GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 64
	gt.fill_from = from_pt
	gt.fill_to = to_pt
	var tr: TextureRect = TextureRect.new()
	tr.texture = gt
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_shades() -> void:
	var clear: Color = Color(0.08, 0.04, 0.2, 0.0)
	var dark: Color = Color(0.08, 0.04, 0.2, 0.55)
	# vinyet radial agar mata tertuju ke tengah
	var vig: TextureRect = TextureRect.new()
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	g.colors = PackedColorArray([clear, clear, Color(0.06, 0.03, 0.16, 0.55)])
	var gt: GradientTexture2D = GradientTexture2D.new()
	gt.gradient = g
	gt.width = 128
	gt.height = 128
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	vig.texture = gt
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)
	# gelap tipis di atas (logo) dan bawah (menu), atau kiri (lanskap)
	var top: TextureRect = _grad_rect(Vector2(0, 0), Vector2(0, 1), [Color(0.08, 0.04, 0.2, 0.5), clear, clear], [0.0, 0.3, 1.0])
	add_child(top)
	_shade_bottom = _grad_rect(Vector2(0, 0), Vector2(0, 1), [clear, clear, dark], [0.0, 0.5, 1.0])
	add_child(_shade_bottom)
	_shade_left = _grad_rect(Vector2(0, 0), Vector2(1, 0), [dark, Color(0.08, 0.04, 0.2, 0.4), clear], [0.0, 0.42, 0.62])
	add_child(_shade_left)


func _chip(text: String, bg: Color) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(bg, Color(1, 1, 1, 0.55), 2, 20, Color(0, 0, 0, 0.25), 8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = UI.label(text, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.35))
	l.add_theme_constant_override("outline_size", 4)
	p.add_child(l)
	return p


func _build_header(col: VBoxContainer) -> void:
	# "Pak GuruAI Studio presents" di atas logo
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(Emblem.new(58.0))
	var tv: VBoxContainer = VBoxContainer.new()
	tv.add_theme_constant_override("separation", -4)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(UI.outlined("PAK GURUAI STUDIO", 30, GOLD, GOLD_DARK, 8))
	tv.add_child(UI.outlined("MEMPERSEMBAHKAN", 17, CREAM, NAVY, 5))
	row.add_child(tv)
	col.add_child(row)
	_aligned.append(row)


func _build_logo(col: VBoxContainer) -> void:
	var logo: VBoxContainer = VBoxContainer.new()
	logo.add_theme_constant_override("separation", -10)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(logo)
	var l1: Label = UI.outlined("DJURAGAN", 112, GOLD, GOLD_DARK, 22)
	l1.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	l1.add_theme_constant_override("shadow_offset_y", 8)
	var l2: Label = UI.outlined("KONTRAKAN", 98, Color.WHITE, Color("1d5f9e"), 20)
	l2.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	l2.add_theme_constant_override("shadow_offset_y", 8)
	logo.add_child(l1)
	logo.add_child(l2)
	_logo = logo
	_l1 = l1
	_l2 = l2
	_aligned.append(l1)
	_aligned.append(l2)
	# pita tagline
	var rib: PanelContainer = PanelContainer.new()
	rib.add_theme_stylebox_override("panel", UI.box(Color("e8553d"), GOLD, 3, 26, Color(0, 0, 0, 0.35), 10))
	rib.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rib.add_child(UI.outlined(G.TAGLINE.to_upper(), 25, Color.WHITE, Color("8a1f12"), 6))
	rib.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(rib)
	_aligned.append(rib)
	# keunggulan
	var chips: HBoxContainer = HBoxContainer.new()
	chips.add_theme_constant_override("separation", 10)
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_child(_chip("DUNIA 3D", Color("1d5f9e")))
	chips.add_child(_chip("BISA OFFLINE", Color("2f9e57")))
	chips.add_child(_chip("ANDROID  PC  WEB", Color("8a4fd1")))
	col.add_child(chips)
	_aligned.append(chips)


func _build_menu(col: VBoxContainer) -> void:
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 12)
	col.add_child(_menu)
	var last: int = G.latest_slot()
	if last >= 0:
		var inf: Dictionary = G.slot_info(last)
		var b: Button = UI.button("LANJUTKAN\nLevel %d  -  Bulan %d  -  %s" % [int(inf["level"]), (int(inf["day"]) - 1) / G.MONTH_DAYS + 1, G.rp_short(int(inf["money"]))], 28, true, Vector2(0, 110))
		b.pressed.connect(func() -> void:
			if G.load_slot(last):
				G.main.goto("world"))
		_menu.add_child(b)
		_cta = b
		var nb: Button = UI.button("MULAI BARU", 26, false, Vector2(0, 66))
		nb.pressed.connect(_ask_name)
		_menu.add_child(nb)
	else:
		var b2: Button = UI.button("MAIN SEKARANG", 40, true, Vector2(0, 112))
		b2.pressed.connect(_ask_name)
		_menu.add_child(b2)
		_cta = b2
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_menu.add_child(row)
	_small(row, "MUAT", func() -> void:
		var p: Control = PanelSlots.new()
		p.call("setup", false)
		p.connect("request", _on_req)
		_layer.add_child(p))
	_small(row, "PENGATURAN", func() -> void: _layer.add_child(PanelSettings.new()))
	_small(row, "PANDUAN", func() -> void: _layer.add_child(PanelGuide.new()))
	_small(row, "KELUAR", func() -> void: G.quit_game())


func _small(row: HBoxContainer, text: String, cb: Callable) -> void:
	var b: Button = UI.button(text, 21, false, Vector2(0, 64))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	b.pressed.connect(cb)
	row.add_child(b)


func _build_footer(col: VBoxContainer) -> void:
	var line: ColorRect = ColorRect.new()
	line.color = Color(1, 0.82, 0.25, 0.55)
	line.custom_minimum_size = Vector2(0, 2)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(line)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(Emblem.new(40.0))
	var tv: VBoxContainer = VBoxContainer.new()
	tv.add_theme_constant_override("separation", -2)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(UI.outlined("PAK GURUAI STUDIO", 22, GOLD, GOLD_DARK, 6))
	tv.add_child(UI.outlined("@copyright by. Pak GuruAI", 20, CREAM, NAVY, 6))
	row.add_child(tv)
	var ver: Label = UI.outlined("v%s" % G.VERSION, 18, Color("dbeaf6"), NAVY, 5)
	ver.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ver.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(ver)
	col.add_child(row)



# Potret: kolom memenuhi layar, pulau di tengah antara logo dan menu.
# Lanskap: logo + menu di kiri, pulau 3D di kanan.
func _fit_col() -> void:
	if _col == null:
		return
	var vs: Vector2 = get_viewport_rect().size
	_land = vs.x > vs.y * 1.1
	if _land:
		var w: float = clampf(vs.x * 0.4, 560.0, 760.0)
		var left: float = maxf(40.0, vs.x * 0.05)
		_col.offset_left = left
		_col.offset_right = -(vs.x - left - w)
		_col.offset_top = 34.0
		_col.offset_bottom = -30.0
	else:
		var side: float = maxf(26.0, (vs.x - 680.0) * 0.5)
		_col.offset_left = side
		_col.offset_right = -side
		_col.offset_top = 44.0
		_col.offset_bottom = -34.0
	for n in _aligned:
		_set_align(n as Control, _land)
	_l1.add_theme_font_size_override("font_size", 124 if _land else 112)
	_l2.add_theme_font_size_override("font_size", 108 if _land else 98)
	_shade_left.visible = _land
	_shade_bottom.visible = not _land
	if _hero != null:
		_hero.call("set_layout", _land, vs.x / maxf(vs.y, 1.0))


func _set_align(n: Control, land: bool) -> void:
	if n is Label:
		(n as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if land else HORIZONTAL_ALIGNMENT_CENTER
	else:
		n.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if land else Control.SIZE_SHRINK_CENTER


func _on_req(kind: String, arg: String) -> void:
	if kind == "load":
		if G.load_slot(int(arg)):
			G.main.goto("world")


func _ask_name() -> void:
	var m: Control = preload("res://scripts/modal.gd").new()
	_layer.add_child(m)
	m.call("start", "MULAI BERMAIN", Vector2(620, 640))
	var ct: VBoxContainer = m.get("content") as VBoxContainer
	var names: Array = ["Juragan", "Kontrakan Berkah"]
	ct.add_child(UI.label("Nama Juragan", 22, UI.DEEP))
	ct.add_child(m.call("text_field", names[0], "Nama kamu", 14, "name", func(t: String) -> void: names[0] = t, 30, "NAMA JURAGAN"))
	ct.add_child(UI.label("Nama Kontrakan", 22, UI.DEEP))
	ct.add_child(m.call("text_field", names[1], "Nama kontrakan", 22, "name", func(t: String) -> void: names[1] = t, 30, "NAMA KONTRAKAN"))
	ct.add_child(UI.label("Kedua nama bisa diubah kapan saja di menu Kontrakan > Akun.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var go: Button = UI.button("MULAI!", 30, true, Vector2(0, 76))
	go.pressed.connect(func() -> void:
		G.new_game(String(names[0]), String(names[1]))
		m.call("close")
		G.main.goto("world"))
	ct.add_child(go)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _hero != null:
		var vs: Vector2 = get_viewport_rect().size
		var p: Vector2 = (event as InputEventMouseMotion).position / maxf(vs.x, 1.0)
		_hero.call("set_parallax", Vector2(clampf(p.x * 2.0 - 1.0, -1.0, 1.0), clampf((event as InputEventMouseMotion).position.y / maxf(vs.y, 1.0) * 2.0 - 1.0, -1.0, 1.0)))


func _process(delta: float) -> void:
	_t += delta
	_intro = minf(_intro + delta, 2.0)
	# animasi masuk: tiap bagian muncul bergantian
	if _intro < 1.6 and _col != null:
		var i: int = 0
		for ch in _col.get_children():
			var a: float = clampf((_intro - float(i) * 0.1) / 0.5, 0.0, 1.0)
			(ch as CanvasItem).modulate.a = a
			i += 1
	if _cta != null and is_instance_valid(_cta):
		_cta.pivot_offset = _cta.size * 0.5
		var k: float = 1.0 + 0.025 * sin(_t * 3.2)
		_cta.scale = Vector2(k, k)
