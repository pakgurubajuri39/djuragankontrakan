extends "res://scripts/modal.gd"
## Pesan: kotak masuk drama tetangga + ajak ngobrol penghuni.

const D = preload("res://scripts/data.gd")
var tab: int = 0
var _built: bool = false


func setup(t: int) -> void:
	tab = t


func _ready() -> void:
	start("PESAN", Vector2(660, 1040))


func _tabs() -> void:
	set_tabs(["Kotak Masuk", "Ngobrol"], tab, func(i: int) -> void:
		tab = i
		_tabs()
		refill())


func _fill() -> void:
	if not _built:
		_built = true
		_tabs()
	if tab == 1:
		_talk_list()
		return
	if G.messages.is_empty():
		note("Belum ada pesan. Penghuni akan menghubungimu bila ada masalah.", UI.MUTED)
		return
	var shown: int = 0
	for m in G.messages:
		if String(m["state"]) != "open" and shown >= 14:
			continue
		shown += 1
		_row(m)


func _talk_list() -> void:
	if G.tenants.is_empty():
		note("Belum ada penghuni untuk diajak ngobrol.", UI.MUTED)
		return
	note("Ajak penghuni ngobrol: naikkan kepuasan & kedekatan, dapat XP, ucapan ulang tahun, hadiah, dan kabar terbaru mereka.")
	var ids: Array = G.tenants.keys()
	ids.sort_custom(func(a: Variant, b: Variant) -> bool:
		var ta: Dictionary = G.tenants[a]
		var tb: Dictionary = G.tenants[b]
		var ba: int = 1 if G.is_birthday(ta) else 0
		var bb: int = 1 if G.is_birthday(tb) else 0
		if ba != bb:
			return ba > bb
		return String(ta["name"]) < String(tb["name"]))
	for tid in ids:
		var t: Dictionary = G.tenants[tid]
		var c: PanelContainer = UI.card(Color("ffffff"), 16, 10, UI.ORANGE if G.is_birthday(t) else UI.CARD_EDGE)
		content.add_child(c)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		c.add_child(h)
		h.add_child(UI.icon("cake" if G.is_birthday(t) else "chat", 44))
		var v: VBoxContainer = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		h.add_child(v)
		v.add_child(UI.label(String(t["name"]), 22, UI.INK))
		var sub: String = "%s | %s | puas %d%%" % [String(t["job"]), G.bond_label(float(t["bond"])), int(t["sat"])]
		if G.is_birthday(t):
			sub = "ULANG TAHUN HARI INI! " + sub
		v.add_child(UI.label(sub, 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(UI.label("%dx" % G.talks_left(t), 22, UI.GREEN if G.talks_left(t) > 0 else UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT))
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		var id2: String = String(tid)
		UI.tappable(c, func() -> void:
			request.emit("ngobrol", id2)
			close())


func _row(m: Dictionary) -> void:
	var ev: Dictionary = D.event_def(String(m["ev"]))
	var open: bool = String(m["state"]) == "open"
	var c: PanelContainer = UI.card(Color("ffffff") if open else Color("eef3f7"), 16, 10, UI.RED if (open and bool(m["urgent"])) else UI.CARD_EDGE)
	content.add_child(c)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	c.add_child(h)
	h.add_child(UI.icon(String(ev.get("icon", "chat")), 44))
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	v.add_child(UI.label(String(ev["title"]), 22, UI.INK if open else UI.MUTED))
	var txt: String = String(m["text"])
	if txt.length() > 70:
		txt = txt.substr(0, 68) + "..."
	v.add_child(UI.label(txt, 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var tag: String = "BARU" if (open and not bool(m["read"])) else ("Buka" if open else ("Diabaikan" if String(m["state"]) == "ignored" else "Selesai"))
	var col: Color = UI.RED if tag == "BARU" else (UI.DEEP if open else UI.MUTED)
	h.add_child(UI.label(tag, 18, col, HORIZONTAL_ALIGNMENT_RIGHT))
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	var mid: int = int(m["id"])
	UI.tappable(c, func() -> void:
		request.emit("dialog", str(mid))
		close())
