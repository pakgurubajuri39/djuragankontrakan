extends "res://scripts/modal.gd"
## Beli lahan, bangun, upgrade, dan kelola unit satu kavling.

const D = preload("res://scripts/data.gd")
const Kos = preload("res://scripts/kos.gd")

var plot_id: String = ""
var _upd: float = 0.0


func setup(id: String) -> void:
	plot_id = id


func _ready() -> void:
	start("KAVLING %s" % plot_id, Vector2(660, 1040))
	G.plots_changed.connect(refill)


func _process(delta: float) -> void:
	_upd -= delta
	if _upd <= 0.0:
		_upd = 0.5
		if float((G.plots[plot_id] as Dictionary)["build_left"]) > 0.0:
			refill()


func _fill() -> void:
	var p: Dictionary = G.plots[plot_id]
	var def: Dictionary = D.plot_def(plot_id)
	if not bool(p["owned"]):
		_fill_sale(def)
	elif float(p["build_left"]) > 0.0:
		_fill_building(p)
	elif int(p["tier"]) <= 0:
		_fill_empty()
	else:
		_fill_built(p)


func _fill_sale(def: Dictionary) -> void:
	set_title("LAHAN DIJUAL %s" % plot_id)
	var c: VBoxContainer = add_card()
	c.add_child(UI.label(String(D.ZONE_NAMES[String(def["zone"])]), 22, UI.DEEP))
	c.add_child(UI.row("Ukuran", "12 x 10 m"))
	c.add_child(UI.row("Harga", G.rp(int(def["price"])), UI.MUTED, UI.INK, 24))
	c.add_child(UI.row("Syarat level", "Lv %d" % int(def["lvl"]), UI.MUTED, UI.GREEN if G.level >= int(def["lvl"]) else UI.RED))
	c.add_child(UI.row("Saldo tunai", G.rp(G.money)))
	var locked: bool = G.plot_locked(plot_id)
	if locked:
		note("Lahan ini masih terkunci. Naikkan levelmu dengan mengambil pendapatan, membangun, dan menyelesaikan masalah penghuni.", UI.RED)
	var b: Button = UI.button("BELI LAHAN  %s" % G.rp_short(int(def["price"])), 26, true, Vector2(0, 70))
	b.disabled = locked or G.money < int(def["price"])
	b.pressed.connect(func() -> void:
		if G.buy_plot(plot_id):
			refill())
	content.add_child(b)
	if not locked and G.money < int(def["price"]):
		note("Saldo belum cukup.", UI.RED)


func _fill_empty() -> void:
	set_title("BANGUN DI %s" % plot_id)
	note("Pilih tipe kontrakan. Pembangunan memakai satu Pekerja (%d/%d tersedia)." % [G.workers_total - G.busy_workers(), G.workers_total])
	for t in range(1, 4):
		_tier_card(t)


func _tier_card(t: int) -> void:
	var td: Dictionary = D.TIERS[t]
	var c: VBoxContainer = add_card()
	c.add_child(UI.label("Tier %d: %s" % [t, String(td["name"])], 26, UI.DEEP))
	c.add_child(UI.row("Jumlah unit", "%d unit" % int(td["units"])))
	c.add_child(UI.row("Sewa per unit", "%s/bln" % G.rp_short(int(td["rent"]))))
	c.add_child(UI.row("Biaya bangun", G.rp(int(td["cost"]))))
	c.add_child(UI.row("Waktu", time_str(float(td["time"]))))
	var why: String = G.build_block_reason(plot_id, t)
	var can: bool = (t == 1) and why == ""
	var b: Button = UI.button("BANGUN" if t == 1 else "Buka setelah Tier %d" % (t - 1), 22, can, Vector2(0, 56))
	if t == 1:
		b.disabled = why != ""
		if why != "":
			b.text = "BANGUN  (%s)" % why
	else:
		b.disabled = true
	b.pressed.connect(func() -> void:
		if G.start_build(plot_id, t):
			refill())
	c.add_child(b)


func _fill_building(p: Dictionary) -> void:
	var tier: int = int(p["build_to"])
	set_title("DIBANGUN %s" % plot_id)
	var total: float = float(D.TIERS[tier]["time"])
	var left: float = float(p["build_left"])
	var c: VBoxContainer = add_card()
	c.add_child(UI.label("%s sedang dibangun" % String(D.TIERS[tier]["name"]), 26, UI.DEEP))
	c.add_child(UI.bar(1.0 - left / total, UI.GREEN, 24))
	c.add_child(UI.row("Sisa waktu", time_str(left)))
	var b: Button = UI.button("PERCEPAT  (%d Diamond)" % G.rush_cost(plot_id), 24, true, Vector2(0, 66))
	b.disabled = G.diamonds < G.rush_cost(plot_id)
	b.pressed.connect(func() -> void:
		if G.rush_build(plot_id):
			refill())
	content.add_child(b)


func _fill_built(p: Dictionary) -> void:
	var tier: int = int(p["tier"])
	var td: Dictionary = D.TIERS[tier]
	set_title("%s - %s" % [plot_id, String(td["name"]).to_upper()])
	var us: Array = p["units"]
	var occ: int = 0
	for u in us:
		if String(u) != "":
			occ += 1
	var c: VBoxContainer = add_card()
	c.add_child(UI.row("Terisi", "%d / %d unit" % [occ, us.size()], UI.MUTED, UI.INK, 24))
	c.add_child(UI.row("Sewa dasar", "%s/unit/bln" % G.rp_short(int(td["rent"]))))
	c.add_child(UI.row("Perawatan", "%s/bln" % G.rp_short(int(td["maint"]))))
	var empty_n: int = us.size() - occ
	if empty_n > 0:
		var b: Button = UI.button("CARI PENGHUNI (%d unit kosong)" % empty_n, 22, true, Vector2(0, 56))
		b.pressed.connect(func() -> void:
			request.emit("penghuni", "")
			close())
		content.add_child(b)
	var open_msgs: int = 0
	for m in G.open_messages():
		if String(m["plot"]) == plot_id:
			open_msgs += 1
	if open_msgs > 0:
		var mb: Button = UI.color_button("LIHAT PESAN PENGHUNI (%d)" % open_msgs, UI.RED, 22, Vector2(0, 56))
		mb.pressed.connect(func() -> void:
			request.emit("pesan", "")
			close())
		content.add_child(mb)
	_fasilitas()
	# upgrade
	if tier < 3:
		var nt: int = tier + 1
		var why: String = G.build_block_reason(plot_id, nt)
		var u: VBoxContainer = add_card(Color("fff8dc"))
		u.add_child(UI.label("Upgrade ke %s" % String(D.TIERS[nt]["name"]), 24, UI.DEEP))
		u.add_child(UI.label("%d unit, sewa %s/unit/bln" % [int(D.TIERS[nt]["units"]), G.rp_short(int(D.TIERS[nt]["rent"]))], 19, UI.MUTED))
		var ub: Button = UI.button("UPGRADE  %s" % G.rp_short(int(D.TIERS[nt]["cost"])), 22, true, Vector2(0, 56))
		ub.disabled = why != ""
		if why != "":
			ub.text = "UPGRADE  (%s)" % why
		ub.pressed.connect(func() -> void:
			if G.start_build(plot_id, nt):
				refill())
		u.add_child(ub)
	# daftar unit
	content.add_child(UI.section("Unit & Penghuni"))
	for i in us.size():
		_unit_card(i, String(us[i]))


func _unit_card(i: int, tid: String) -> void:
	var c: VBoxContainer = add_card()
	if tid == "":
		c.add_child(UI.label("Unit %d: KOSONG" % (i + 1), 22, UI.MUTED))
	else:
		var t: Dictionary = G.tenants[tid]
		c.add_child(UI.label("Unit %d: %s" % [i + 1, String(t["name"])], 23, UI.INK))
		c.add_child(UI.label("%s, keluarga %d orang" % [String(t["job"]), int(t["fam"])], 18, UI.MUTED))
		var tr: String = G.tenant_traits_text(t) if bool(t["revealed"]) else "belum dikenali"
		c.add_child(UI.row("Sifat", tr, UI.MUTED, UI.INK, 19))
		c.add_child(UI.row("Sewa", "%s/bln" % G.rp_short(G.tenant_rent(t)), UI.MUTED, UI.INK, 19))
		var sat: float = float(t["sat"])
		c.add_child(UI.bar(sat / 100.0, UI.GREEN if sat >= 55.0 else (UI.ORANGE if sat >= 30.0 else UI.RED), 14))
		c.add_child(UI.label("Kepuasan %d%%" % int(sat), 16, UI.MUTED))
		if int(t.get("arrears", 0)) > 0:
			c.add_child(UI.label("MENUNGGAK %s" % G.rp(int(t["arrears"])), 19, UI.RED))
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		c.add_child(h)
		var hb: Button = UI.button("Hias Unit", 19, false, Vector2(0, 46))
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.pressed.connect(func() -> void:
			request.emit("hias", "%s:%d" % [plot_id, i])
			close())
		h.add_child(hb)
		var eb: Button = UI.color_button("Usir", UI.RED, 19, Vector2(100, 46))
		eb.pressed.connect(func() -> void:
			G.evict_tenant(tid)
			G.add_rep(-1.0)
			refill())
		h.add_child(eb)


func _fasilitas() -> void:
	var have: int = Kos.installed(plot_id).size()
	var need: int = Kos.expect(plot_id)
	var c: VBoxContainer = add_card(Color("eef7ee"))
	c.add_child(UI.section("Fasilitas Gedung"))
	c.add_child(UI.row("Terpasang", "%d  (penghuni mengharapkan min. %d)" % [have, need], UI.MUTED, UI.RED if have < need else UI.GREEN, 18))
	c.add_child(UI.row("Efek kepuasan / sewa", "%+d / %+d%%" % [int(Kos.amen_sat(plot_id)), int(Kos.amen_rent(plot_id) * 100.0)], UI.MUTED, UI.INK, 18))
	c.add_child(UI.row("Biaya operasional", "-%s/bln" % G.rp_short(Kos.upkeep_plot(plot_id)), UI.MUTED, UI.RED, 18))
	if have < need:
		c.add_child(UI.label("Hunian kelas ini diharapkan lengkap. Tanpa fasilitas cukup, kepuasan dan sewa turun.", 15, UI.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for a in Kos.AMEN:
		var id: String = String(a["id"])
		var inst: bool = Kos.has(plot_id, id)
		var cc: VBoxContainer = add_card(Color("ffffff"), c)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		cc.add_child(h)
		h.add_child(UI.icon(String(a["icon"]), 32))
		var tl: Label = UI.label(String(a["name"]), 19, UI.DEEP, HORIZONTAL_ALIGNMENT_LEFT, true)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tl)
		cc.add_child(UI.label("%s | Pasang %s | Operasional %s/bln | Puas +%d, sewa +%d%%" % [String(a["desc"]), G.rp_short(Kos.cost_of(plot_id, a)), G.rp_short(Kos.upkeep_of(plot_id, a)), int(a["sat"]), int(float(a["rent"]) * 100.0)], 14, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		if inst:
			var sb: Button = UI.button("Terpasang - bongkar (30%)", 15, false, Vector2(0, 38))
			sb.pressed.connect(func() -> void:
				Kos.sell(plot_id, id)
				refill())
			cc.add_child(sb)
		else:
			var why: String = Kos.block_reason(plot_id, a)
			var bb: Button = UI.button("PASANG" if why == "" else "PASANG (%s)" % why, 17, why == "", Vector2(0, 42))
			bb.disabled = why != ""
			bb.pressed.connect(func() -> void:
				Kos.buy(plot_id, id)
				refill())
			cc.add_child(bb)
