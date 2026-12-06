extends Control
## Panel bawah untuk "Hias Kontrakan" (tidak menutup tampilan 3D interior).

const UI = preload("res://scripts/ui_kit.gd")
const Interior = preload("res://scripts/interior3d.gd")

signal done

var interior: Node3D
var _tab: int = 0
var _body: VBoxContainer
var _info: Label
var _sheet: PanelContainer
var _spent: int = 0
var _tab_btns: Array = []


func setup(inter: Node3D) -> void:
	interior = inter


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# bar atas
	var top: PanelContainer = UI.card(Color("fbfdff"), 20, 10)
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_right = -12
	top.offset_top = 12
	add_child(top)
	var th: HBoxContainer = HBoxContainer.new()
	th.add_theme_constant_override("separation", 10)
	top.add_child(th)
	var tv: VBoxContainer = VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(tv)
	tv.add_child(UI.label("HIAS UNIT %s-%d" % [interior.plot_id, interior.unit + 1], 26, UI.DEEP))
	_info = UI.label("", 18, UI.MUTED)
	tv.add_child(_info)
	var fin: Button = UI.button("SELESAI", 22, true, Vector2(150, 56))
	fin.pressed.connect(_finish)
	th.add_child(fin)
	# lembar bawah
	_sheet = UI.card(Color("fbfdff"), 26, 10)
	_sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_sheet.anchor_top = 1.0
	_sheet.offset_left = 12
	_sheet.offset_right = -12
	_sheet.offset_bottom = -12
	_sheet.offset_top = -430
	add_child(_sheet)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_sheet.add_child(v)
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	v.add_child(tabs)
	var names: Array = ["Furnitur", "Dinding", "Lantai"]
	for i in 3:
		var b: Button = UI.button(String(names[i]), 20, i == _tab, Vector2(0, 46))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			_tab = i
			_restyle_tabs()
			_fill_body())
		tabs.add_child(b)
		_tab_btns.append(b)
	_body = VBoxContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_body)
	interior.item_tapped.connect(func(_i: int) -> void: _update_info())
	interior.cell_tapped.connect(func(_x: int, _z: int) -> void: _update_info())
	_fill_body()
	_update_info()


func _restyle_tabs() -> void:
	for i in _tab_btns.size():
		var b: Button = _tab_btns[i]
		var fresh: Button = UI.button(b.text, 20, i == _tab, Vector2(0, 46))
		for k in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(k, fresh.get_theme_stylebox(k))
		fresh.free()


func _update_info() -> void:
	var n: int = (interior.data["items"] as Array).size()
	var sel: String = ""
	if interior.selected >= 0:
		var it: Dictionary = (interior.data["items"] as Array)[interior.selected]
		sel = "  |  Dipilih: %s" % String(Interior.catalog_def(String(it["id"]))["name"])
	_info.text = "Perabot %d  |  Kepuasan +%d%%  |  Sewa +%d%%%s" % [n, mini(10, int(float(n) * 1.2)), mini(10, int(float(n) * 1.2 * 1.0)), sel]


func _fill_body() -> void:
	for c in _body.get_children():
		c.queue_free()
	match _tab:
		0:
			_furn()
		1:
			_swatches(Interior.WALL_COLORS, "wall")
		_:
			_swatches(Interior.FLOOR_COLORS, "floor")


func _furn() -> void:
	var act: HBoxContainer = HBoxContainer.new()
	act.add_theme_constant_override("separation", 8)
	_body.add_child(act)
	var rot: Button = UI.button("Putar", 19, false, Vector2(0, 46))
	rot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rot.pressed.connect(func() -> void:
		if not interior.rotate_selected():
			G.toast.emit("Pilih perabot dulu / tidak muat")
		_update_info())
	act.add_child(rot)
	var del: Button = UI.color_button("Hapus", UI.RED, 19, Vector2(0, 46))
	del.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	del.pressed.connect(func() -> void:
		var sel: int = interior.selected
		if sel < 0:
			G.toast.emit("Ketuk perabot untuk memilih")
			return
		var it: Dictionary = (interior.data["items"] as Array)[sel]
		var d: Dictionary = Interior.catalog_def(String(it["id"]))
		G.add_money(int(d["cost"]) / 2)
		interior.remove_selected()
		_update_info())
	act.add_child(del)
	var hint: Label = UI.label("Ketuk perabot lalu ketuk lantai kosong untuk memindahkan.", 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true)
	_body.add_child(hint)
	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(sc)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	sc.add_child(h)
	for d in Interior.CATALOG:
		var id: String = String(d["id"])
		var cost: int = int(d["cost"])
		var b: Button = UI.button("%s\n%s" % [String(d["name"]), G.rp_short(cost)], 17, G.money >= cost, Vector2(130, 100))
		b.disabled = G.money < cost
		b.pressed.connect(func() -> void: _add(id, cost))
		h.add_child(b)


func _add(id: String, cost: int) -> void:
	var cc: Vector2i = interior.cursor_cell
	var best: Vector2i = Vector2i(-1, -1)
	var best_d: int = 9999
	for z in Interior.GD:
		for x in Interior.GW:
			if interior.can_place(id, x, z, 0):
				var dd: int = absi(x - cc.x) + absi(z - cc.y)
				if dd < best_d:
					best_d = dd
					best = Vector2i(x, z)
	if best.x < 0:
		G.toast.emit("Ruangan sudah penuh")
		return
	if not G.spend(cost, "Dekorasi unit"):
		return
	_spent += cost
	interior.add_item(id, best.x, best.y, 0)
	G.sfx("good")
	_update_info()


func _swatches(cols: Array, key: String) -> void:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	_body.add_child(h)
	_body.add_child(UI.label("Pilih warna %s." % ("dinding" if key == "wall" else "lantai"), 18, UI.MUTED))
	for i in cols.size():
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(100, 100)
		b.focus_mode = Control.FOCUS_NONE
		var sel: bool = int(interior.data.get(key, 0)) == i
		for k in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(k, UI.box(cols[i], UI.YELLOW_DARK if sel else UI.CARD_EDGE, 5 if sel else 2, 18, Color(0, 0, 0, 0), 4))
		b.pressed.connect(func() -> void:
			if key == "wall":
				interior.set_wall(i)
			else:
				interior.set_floor(i)
			G.sfx("click")
			_fill_body())
		h.add_child(b)


func _finish() -> void:
	interior.commit()
	G.toast.emit("Dekorasi tersimpan")
	done.emit()
