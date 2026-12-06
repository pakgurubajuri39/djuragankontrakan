extends "res://scripts/modal.gd"
## Pop-up drama: satu pesan penghuni beserta pilihan tindakan.

const D = preload("res://scripts/data.gd")

var mid: int = 0
var _result: String = ""
var _result_good: bool = true
var _answered: bool = false


func setup(message_id: int) -> void:
	mid = message_id


func _msg() -> Dictionary:
	for m in G.messages:
		if int(m["id"]) == mid:
			return m
	return {}


func _ready() -> void:
	var m: Dictionary = _msg()
	var ev: Dictionary = D.event_def(String(m.get("ev", "")))
	start(String(ev.get("title", "PESAN")).to_upper(), Vector2(620, 900))
	can_cancel = true
	m["read"] = true
	G.mark()


func _avatar(initial: String, col: Color) -> PanelContainer:
	var a: PanelContainer = PanelContainer.new()
	a.add_theme_stylebox_override("panel", UI.box(col, Color.WHITE, 3, 34, Color(0, 0, 0, 0), 4))
	a.custom_minimum_size = Vector2(68, 68)
	var l: Label = UI.label(initial, 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	a.add_child(l)
	return a


func _bubble(text: String, bg: Color, right: bool = false) -> Control:
	var h: HBoxContainer = HBoxContainer.new()
	var b: PanelContainer = PanelContainer.new()
	b.add_theme_stylebox_override("panel", UI.box(bg, UI.CARD_EDGE, 2, 20, Color(0, 0, 0, 0), 14))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_child(UI.label(text, 22, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if right:
		h.alignment = BoxContainer.ALIGNMENT_END
	h.add_child(b)
	return h


func _fill() -> void:
	var m: Dictionary = _msg()
	if m.is_empty():
		close()
		return
	var ev: Dictionary = D.event_def(String(m["ev"]))
	var who: Array = m["who"]
	var name_s: String = "Pak RT / Lingkungan"
	var sub: String = "Pesan lingkungan"
	var col: Color = UI.DEEP
	if who.size() > 0 and G.tenants.has(String(who[0])):
		var t: Dictionary = G.tenants[String(who[0])]
		name_s = String(t["name"])
		sub = "%s, unit %s-%d" % [String(t["job"]), String(t["plot"]), int(t["unit"]) + 1]
		col = UI.SKY if not bool(t["female"]) else Color("ef5b8a")
	elif who.size() > 0:
		name_s = "Mantan penghuni"
	var hd: HBoxContainer = HBoxContainer.new()
	hd.add_theme_constant_override("separation", 12)
	hd.add_child(_avatar(name_s.substr(0, 1), col))
	var hv: VBoxContainer = VBoxContainer.new()
	hv.add_child(UI.label(name_s, 26, UI.INK))
	hv.add_child(UI.label(sub, 18, UI.MUTED))
	hd.add_child(hv)
	content.add_child(hd)
	content.add_child(_bubble(String(m["text"]), Color("ffffff")))
	if String(m["state"]) != "open" or _answered:
		var res: String = _result if _answered else String(m["result"])
		content.add_child(_bubble(res, Color("e6f5e6") if (_result_good or not _answered) else Color("ffe9e6"), true))
		var ok: Button = UI.button("OK", 24, true, Vector2(0, 62))
		ok.pressed.connect(close)
		content.add_child(ok)
		return
	content.add_child(UI.label("Pilih tindakan:", 20, UI.DEEP))
	var opts: Array = ev["options"]
	for i in opts.size():
		var cost: int = G.option_cost(m, i)
		var b: Button = UI.button(String((opts[i] as Dictionary)["label"]), 21, i == 0, Vector2(0, 62))
		b.disabled = cost > G.money
		var idx: int = i
		b.pressed.connect(func() -> void:
			var r: Dictionary = G.resolve_message(mid, idx)
			if r.is_empty() or not bool(r.get("ok", false)):
				return
			_result = String(r["text"])
			_result_good = bool(r["good"])
			_answered = true
			refill())
		content.add_child(b)
	if bool(m["urgent"]):
		note("Pesan mendesak: segera ditangani!", UI.RED)
