extends "res://scripts/modal.gd"
## Misi harian, mingguan, bulanan.

const D = preload("res://scripts/data.gd")
const SC: Array = ["d", "w", "m"]
var tab: int = 0
var _built: bool = false


func _ready() -> void:
	start("MISI", Vector2(660, 960))


func _tabs() -> void:
	var nm: Array = []
	for k in 3:
		var sc2: String = String(SC[k])
		var cl: int = G.missions_claimable_scope(sc2)
		var base: String = ["Harian", "Mingguan", "Bulanan"][k]
		nm.append(base + (" (%d!)" % cl if cl > 0 else (" \u2713" if G.missions_open_scope(sc2) == 0 else "")))
	set_tabs(nm, tab, func(i: int) -> void:
		tab = i
		_tabs()
		refill())


func _fill() -> void:
	if not _built:
		_built = true
		_tabs()
	var sc: String = String(SC[tab])
	var list: Array = G.mission_list(sc)
	var left: String = ""
	match sc:
		"d":
			left = "Misi harian diganti setiap hari."
		"w":
			left = "Misi mingguan diganti tiap 7 hari. Hadiah lebih besar."
		_:
			left = "Misi bulanan diganti tiap awal bulan. Hadiah terbesar."
	var rem: int = 0
	match sc:
		"d":
			rem = 1
		"w":
			rem = 7 - ((G.day - 1) % 7)
		_:
			rem = G.MONTH_DAYS - ((G.day - 1) % G.MONTH_DAYS)
	note(left + ("  Ganti dalam %d hari." % rem if sc != "d" else "  Ganti besok.") + ("  Selesai semua: misi lanjutan muncul otomatis!" if G.missions_open_scope(sc) > 0 else "  Semua selesai! Misi baru muncul di periode berikutnya."))
	for i in list.size():
		var m: Dictionary = list[i]
		var d: Dictionary = D.mission_def(String(m["id"]))
		var tg: int = G.mission_target(m)
		var money_t: bool = String(d.get("ev", "")) == "earn" or d.has("money_t")
		var c: VBoxContainer = add_card(Color("ffffff") if not bool(m["claimed"]) else Color("e6f5e6"))
		var done: bool = G.mission_done(m)
		var tag: String = "[DIKLAIM] " if bool(m["claimed"]) else ("[SELESAI] " if done else ("[LANJUTAN] " if bool(m.get("bonus", false)) else ""))
		c.add_child(UI.label(tag + String(d["text"]).replace("{t}", G.rp_short(tg) if money_t else str(tg)), 22, UI.GREEN if (done or bool(m["claimed"])) else UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		c.add_child(UI.bar(float(m["prog"]) / float(maxi(1, tg)), UI.SKY, 16))
		var rw: String = "%d Diamond" % int(d["gem"])
		if int(d["money"]) > 0:
			rw += " + %s" % G.rp_short(int(d["money"]))
		c.add_child(UI.row("Hadiah", "%s, %d XP" % [rw, int(d["xp"])], UI.MUTED, UI.DEEP, 18))
		var prog: String = "%s / %s" % [G.rp_short(int(m["prog"])), G.rp_short(tg)] if money_t else "%d / %d" % [int(m["prog"]), tg]
		var b: Button = UI.button("\u2713 SUDAH DIKLAIM" if bool(m["claimed"]) else ("KLAIM HADIAH" if G.mission_done(m) else prog), 22, G.mission_done(m), Vector2(0, 52))
		b.disabled = bool(m["claimed"]) or not G.mission_done(m)
		var idx: int = i
		b.pressed.connect(func() -> void:
			G.claim_mission(idx, sc)
			_tabs()
			refill())
		c.add_child(b)
	if tab == 0:
		var g: VBoxContainer = add_card(Color("fff8dc"))
		g.add_child(UI.label("Hadiah Harian", 24, UI.DEEP))
		g.add_child(UI.label("1 Diamond + Rp 500.000", 20, UI.MUTED))
		var gb: Button = UI.button("AMBIL HADIAH" if G.gift_day != G.day else "Sudah diambil hari ini", 22, true, Vector2(0, 56))
		gb.disabled = G.gift_day == G.day
		gb.pressed.connect(func() -> void:
			G.claim_gift()
			refill())
		g.add_child(gb)
