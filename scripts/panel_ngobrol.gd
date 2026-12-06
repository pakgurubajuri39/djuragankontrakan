extends "res://scripts/modal.gd"
## Ajak ngobrol penghuni.

const D = preload("res://scripts/data.gd")
var tid: String = ""
var _bubbles: Array = []   # {"who": "me"/"them", "text": String}
var _fx: String = ""
var _extra: String = ""


func setup(t: String) -> void:
	tid = t


func _ready() -> void:
	start("NGOBROL", Vector2(660, 1040))
	if G.tenants.has(tid):
		_bubbles.append({"who": "them", "text": G.talk_greeting(G.tenants[tid])})
		refill()


func _fill() -> void:
	if not G.tenants.has(tid):
		note("Penghuni tidak ditemukan.")
		return
	var t: Dictionary = G.tenants[tid]
	var hd: VBoxContainer = add_card(Color("e8f6ff"))
	hd.add_child(UI.label(String(t["name"]), 28, UI.DEEP))
	hd.add_child(UI.label("%s  |  Unit %s-%d" % [String(t["job"]), String(t["plot"]), int(t["unit"]) + 1], 18, UI.MUTED))
	if G.is_birthday(t):
		hd.add_child(UI.label("HARI INI ULANG TAHUNNYA!", 20, UI.ORANGE))
	hd.add_child(UI.row("Kedekatan", "%s (%d)" % [G.bond_label(float(t["bond"])), int(t["bond"])], UI.MUTED, UI.DEEP, 20))
	hd.add_child(UI.bar(float(t["bond"]) / 100.0, UI.ORANGE, 14))
	hd.add_child(UI.row("Kepuasan", "%d%%" % int(t["sat"]), UI.MUTED, UI.INK, 20))
	hd.add_child(UI.bar(float(t["sat"]) / 100.0, UI.SKY, 14))
	var left: int = G.talks_left(t)
	hd.add_child(UI.label("Sisa obrolan hari ini: %d" % left, 18, UI.GREEN if left > 0 else UI.RED))
	var start: int = maxi(0, _bubbles.size() - 4)
	for i in range(start, _bubbles.size()):
		var b: Dictionary = _bubbles[i]
		var me: bool = String(b["who"]) == "me"
		var c: PanelContainer = UI.card(Color("d5ebfa") if me else Color("ffffff"), 18, 10)
		content.add_child(c)
		c.add_child(UI.label(("Kamu: " if me else String(t["name"]).split(" ")[0] + ": ") + String(b["text"]), 20, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if _fx != "":
		content.add_child(UI.label(_fx, 18, UI.GREEN, HORIZONTAL_ALIGNMENT_LEFT, true))
	if _extra != "":
		content.add_child(UI.label(_extra, 18, UI.ORANGE, HORIZONTAL_ALIGNMENT_LEFT, true))
	content.add_child(UI.section("Pilih topik"))
	for tp in D.TALKS:
		var cost: int = int(tp["cost"])
		var lab: String = String(tp["label"]) + ("   (%s)" % G.rp_short(cost) if cost > 0 else "")
		var btn: Button = UI.button(lab, 20, true, Vector2(0, 54))
		btn.disabled = left <= 0 or G.money < cost
		var topic: String = String(tp["id"])
		btn.tooltip_text = String(tp["desc"])
		btn.pressed.connect(func() -> void:
			var r: Dictionary = G.talk_to(tid, topic)
			if bool(r.get("ok", false)):
				_bubbles.append({"who": "me", "text": _line(topic)})
				_bubbles.append({"who": "them", "text": String(r["reply"])})
				_fx = String(r["fx"])
				_extra = String(r["extra"])
			refill())
		content.add_child(btn)
		content.add_child(UI.label(String(tp["desc"]), 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))


func _line(id: String) -> String:
	match id:
		"sapa": return "Selamat, apa kabar hari ini?"
		"kerja": return "Gimana kerjaan belakangan ini?"
		"ngopi": return "Ngopi bareng yuk, saya traktir!"
		"kado": return "Ini ada hadiah kecil buat kamu."
		"curhat": return "Ada yang mau diceritakan? Saya dengarkan."
		"keluhan": return "Ada keluhan atau saran buat kontrakan?"
		"bantu": return "Ada yang bisa saya bantu?"
		"jalan": return "Jalan pagi atau futsal yuk!"
	return "Boleh kenal lebih dekat?"
