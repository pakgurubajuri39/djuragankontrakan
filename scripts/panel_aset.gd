extends "res://scripts/modal.gd"
## Aset & Fasilitas: properti, fasilitas, cabang.

const D = preload("res://scripts/data.gd")
var tab: int = 0
var _tabs_built: bool = false


func setup(t: int) -> void:
	tab = t


func _ready() -> void:
	start("ASET & FASILITAS", Vector2(660, 1060))


func _fill() -> void:
	if not _tabs_built:
		_tabs_built = true
		add_tabs(["Properti", "Fasilitas", "Cabang"], tab, func(i: int) -> void:
			request.emit("aset", str(i))
			close())
	match tab:
		0:
			_props()
		1:
			_facs()
		_:
			_branches()


func _props() -> void:
	var c: VBoxContainer = add_card(Color("fff8dc"))
	c.add_child(UI.row("Total aset", G.rp(G.total_assets()), UI.MUTED, UI.INK, 24))
	c.add_child(UI.row("Lahan dimiliki", "%d / %d" % [G.owned_count(), D.PLOTS.size()]))
	c.add_child(UI.row("Penghuni", "%d / %d unit" % [G.occupied_count(), G.total_units()]))
	c.add_child(UI.row("Rata-rata kepuasan", "%d%%" % int(G.avg_satisfaction())))
	c.add_child(UI.row("Reputasi", "%d / 100" % int(G.reputation)))
	var sale: Array = []
	for p0 in D.PLOTS:
		if not bool((G.plots[String(p0["id"])] as Dictionary)["owned"]):
			sale.append(p0)
	if not sale.is_empty():
		content.add_child(UI.section("Lahan dijual"))
		for p1 in sale:
			var id1: String = String(p1["id"])
			var locked: bool = G.plot_locked(id1)
			var sc: VBoxContainer = add_card(Color("fff8dc"))
			sc.add_child(UI.row("%s  %s" % [id1, String(D.ZONE_NAMES[String(p1["zone"])])], G.rp(int(p1["price"])), UI.INK, UI.DEEP, 20))
			var sb: Button = UI.button("BELI & MASUKKAN KE PORTOFOLIO" if not locked else "Butuh Level %d" % int(p1["lvl"]), 18, not locked, Vector2(0, 46))
			sb.disabled = locked or G.money < int(p1["price"])
			sb.pressed.connect(func() -> void:
				if G.buy_plot(id1):
					refill())
			sc.add_child(sb)
	content.add_child(UI.section("Properti milikmu"))
	for p in D.PLOTS:
		var id: String = String(p["id"])
		var st: Dictionary = G.plots[id]
		if not bool(st["owned"]):
			continue
		var card: VBoxContainer = add_card()
		var tier: int = int(st["tier"])
		var head: String = "Lahan kosong"
		if float(st["build_left"]) > 0.0:
			head = "Dibangun..."
		elif tier > 0:
			var occ: int = 0
			for u in st["units"]:
				if String(u) != "":
					occ += 1
			head = "%s  %d/%d" % [String(D.TIERS[tier]["name"]), occ, (st["units"] as Array).size()]
		card.add_child(UI.row("%s  %s" % [id, String(D.ZONE_NAMES[String(p["zone"])])], head, UI.INK, UI.DEEP, 20))
		var b: Button = UI.button("Kelola", 19, false, Vector2(0, 44))
		b.pressed.connect(func() -> void:
			request.emit("lahan", id)
			close())
		card.add_child(b)


func _facs() -> void:
	note("Fasilitas berlaku untuk semua kontrakanmu.")
	for f in D.FACILITIES:
		var id: String = String(f["id"])
		var c: VBoxContainer = add_card()
		var own: bool = G.has_fac(id)
		c.add_child(UI.label(String(f["name"]) + ("  (TERPASANG)" if own else ""), 22, UI.GREEN if own else UI.INK))
		c.add_child(UI.label(String(f["desc"]), 18, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		if own:
			continue
		var b: Button = UI.button("BELI  %s" % G.rp_short(int(f["cost"])) if G.level >= int(f["lvl"]) else "Butuh Level %d" % int(f["lvl"]), 21, true, Vector2(0, 52))
		b.disabled = G.level < int(f["lvl"]) or G.money < int(f["cost"])
		b.pressed.connect(func() -> void:
			if G.buy_facility(id):
				refill())
		c.add_child(b)


func _branches() -> void:
	note("Cabang wilayah memberi pendapatan pasif tiap bulan (dikurangi biaya operasional).")
	for b in D.BRANCHES:
		var id: String = String(b["id"])
		var c: VBoxContainer = add_card()
		var own: bool = G.branches.has(id)
		c.add_child(UI.label("Cabang %s%s" % [String(b["name"]), "  (AKTIF)" if own else ""], 24, UI.GREEN if own else UI.INK))
		c.add_child(UI.row("Pendapatan", "%s/bln" % G.rp_short(int(b["income"]))))
		c.add_child(UI.row("Operasional", "%s/bln" % G.rp_short(int(b["bill"]))))
		if own:
			continue
		var bt: Button = UI.button("BUKA  %s" % G.rp_short(int(b["cost"])) if G.level >= int(b["lvl"]) else "Butuh Level %d" % int(b["lvl"]), 21, true, Vector2(0, 52))
		bt.disabled = G.level < int(b["lvl"]) or G.money < int(b["cost"])
		bt.pressed.connect(func() -> void:
			if G.buy_branch(id):
				refill())
		c.add_child(bt)
