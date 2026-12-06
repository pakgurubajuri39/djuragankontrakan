extends "res://scripts/modal.gd"
## Keuangan: ringkasan, pinjaman, investasi.

const D = preload("res://scripts/data.gd")
var tab: int = 0
var _tabs_built: bool = false


func setup(t: int) -> void:
	tab = t


func _ready() -> void:
	start("KEUANGAN", Vector2(660, 1060))


const NAMES: Array = ["Ringkasan", "Pinjaman", "Investasi", "Catatan", "Hutang"]
var _filter: int = 0   # 0 semua, 1 masuk, 2 keluar
var _sel_asset: String = ""


func _fill() -> void:
	if not _tabs_built:
		_tabs_built = true
		_tabs()
	match tab:
		0:
			_summary()
		1:
			_loans()
		2:
			_invest()
		3:
			_ledger()
		_:
			_debt()


func _tabs() -> void:
	set_tabs(NAMES, tab, func(i: int) -> void:
		tab = i
		_sel_asset = ""
		_tabs()
		refill(), 17)


func _summary() -> void:
	var c: VBoxContainer = add_card()
	c.add_child(UI.row("Saldo tunai", G.rp(G.money), UI.MUTED, UI.INK, 24))
	c.add_child(UI.row("Pendapatan terkumpul", G.rp(int(G.pending))))
	c.add_child(UI.row("Total aset", G.rp(G.total_assets())))
	c.add_child(UI.row("Investasi", G.rp(G.invest_value())))
	if G.overdue > 0:
		c.add_child(UI.row("Tagihan tertunggak", G.rp(G.overdue), UI.RED, UI.RED))
	var d: VBoxContainer = add_card()
	d.add_child(UI.section("Proyeksi bulanan"))
	d.add_child(UI.row("Sewa penghuni", G.rp(G.rent_per_month())))
	d.add_child(UI.row("Warung", G.rp(G.warung_income_day() * G.MONTH_DAYS)))
	d.add_child(UI.row("Cabang", G.rp(G.branch_income_month())))
	d.add_child(UI.row("Tagihan bulan depan", "-" + G.rp(G.bills_month()), UI.MUTED, UI.RED))
	d.add_child(UI.label("Tagihan dipotong otomatis tiap hari ke-30: listrik, air, perawatan, dan cicilan.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var e: VBoxContainer = add_card()
	e.add_child(UI.section("Bulan ini"))
	e.add_child(UI.row("Pemasukan", G.rp(int(G.stats["m_income"])), UI.MUTED, UI.GREEN))
	e.add_child(UI.row("Pengeluaran", G.rp(int(G.stats["m_expense"])), UI.MUTED, UI.RED))
	if not G.history.is_empty():
		var f: VBoxContainer = add_card()
		f.add_child(UI.section("Riwayat bulanan"))
		var mx: int = 1
		for h in G.history:
			mx = maxi(mx, maxi(int(h["income"]), int(h["expense"])))
		var cols: HBoxContainer = HBoxContainer.new()
		cols.custom_minimum_size = Vector2(0, 150)
		cols.add_theme_constant_override("separation", 10)
		cols.alignment = BoxContainer.ALIGNMENT_CENTER
		f.add_child(cols)
		var start: int = maxi(0, G.history.size() - 6)
		for i in range(start, G.history.size()):
			var h: Dictionary = G.history[i]
			var v: VBoxContainer = VBoxContainer.new()
			v.alignment = BoxContainer.ALIGNMENT_END
			var bars: HBoxContainer = HBoxContainer.new()
			bars.alignment = BoxContainer.ALIGNMENT_CENTER
			bars.size_flags_vertical = Control.SIZE_EXPAND_FILL
			for kv in [["income", UI.GREEN], ["expense", UI.RED]]:
				var wrap: VBoxContainer = VBoxContainer.new()
				wrap.alignment = BoxContainer.ALIGNMENT_END
				var r: ColorRect = ColorRect.new()
				r.color = kv[1]
				r.custom_minimum_size = Vector2(18, maxf(3.0, 110.0 * float(h[String(kv[0])]) / float(mx)))
				wrap.add_child(r)
				bars.add_child(wrap)
			v.add_child(bars)
			v.add_child(UI.label("B%d" % (int(h["month"]) + 1), 15, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
			cols.add_child(v)


func _pay(d: Dictionary) -> int:
	return int(float(d["amount"]) * (1.0 + float(d["interest"])) / float(d["months"]))


func _loan_card(l: Dictionary, i: int) -> void:
	var d: Dictionary = D.loan_def(String(l["id"]))
	var pj: bool = G.loan_kind(l) == "pinjol"
	var c: VBoxContainer = add_card(Color("ffe3df") if pj else Color("fff8dc"))
	c.add_child(UI.label(("[PINJOL] " if pj else "[BANK] ") + String(d["name"]), 23, UI.RED if pj else UI.INK))
	c.add_child(UI.row("Cicilan", "%s/bln" % G.rp(int(l["pay"]))))
	if int(l.get("penalty", 0)) > 0:
		c.add_child(UI.row("Denda menumpuk", G.rp(int(l["penalty"])), UI.RED, UI.RED))
	c.add_child(UI.row("Sisa", "%d bulan (%s)" % [int(l["left"]), G.rp_short(G.loan_remaining(l))]))
	var b: Button = UI.button("LUNASI %s" % G.rp_short(G.loan_remaining(l)), 21, false, Vector2(0, 52))
	b.disabled = G.money < G.loan_remaining(l)
	b.pressed.connect(func() -> void:
		if G.repay_loan(i):
			refill())
	c.add_child(b)


func _loans() -> void:
	if not G.loans.is_empty():
		content.add_child(UI.section("Pinjaman aktif"))
		for i in G.loans.size():
			_loan_card(G.loans[i], i)
	content.add_child(UI.section("Bank"))
	note("Bunga rendah, cicilan dipotong otomatis tiap akhir bulan. Maksimal %d aktif (%d terpakai)." % [D.MAX_LOANS, G.loan_count("bank")])
	for d in D.LOANS:
		_offer(d, false)
	content.add_child(UI.section("PINJOL (Pinjaman Online)"))
	var w: VBoxContainer = add_card(Color("ffe3df"))
	w.add_child(UI.label("BAHAYA! Cair instan tanpa syarat level, tapi bunga sangat tinggi plus biaya admin dipotong di muka.", 18, UI.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	w.add_child(UI.label("Gagal bayar: denda %d%% menumpuk, reputasi anjlok, dan 2 bulan gagal beruntun = 20%% uang tunai disita serta teror penagih. Maksimal %d aktif." % [int(D.PINJOL_PENALTY * 100.0), D.MAX_PINJOL], 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for d2 in D.PINJOL:
		_offer(d2, true)


func _offer(d: Dictionary, pj: bool) -> void:
	var c2: VBoxContainer = add_card(Color("fff1ef") if pj else Color("ffffff"))
	c2.add_child(UI.label("%s  %s" % [String(d["name"]), G.rp_short(int(d["amount"]))], 23, UI.INK))
	c2.add_child(UI.row("Tenor / bunga", "%d bln / %d%%" % [int(d["months"]), int(float(d["interest"]) * 100.0)], UI.MUTED, UI.RED if pj else UI.INK))
	var fee: int = int(float(d["amount"]) * float(d.get("fee", 0.0)))
	if pj:
		c2.add_child(UI.row("Biaya admin", G.rp_short(fee), UI.MUTED, UI.RED))
		c2.add_child(UI.row("Uang diterima", G.rp_short(int(d["amount"]) - fee)))
	c2.add_child(UI.row("Cicilan", "%s/bln" % G.rp_short(_pay(d))))
	c2.add_child(UI.row("Total dibayar", G.rp_short(_pay(d) * int(d["months"]))))
	var did: String = String(d["id"])
	var active: bool = false
	for l in G.loans:
		if String(l["id"]) == did:
			active = true
	var full: bool = G.loan_count("pinjol") >= D.MAX_PINJOL if pj else G.loan_count("bank") >= D.MAX_LOANS
	var b2: Button = UI.button(("AMBIL PINJOL" if pj else "AMBIL PINJAMAN") if G.level >= int(d["lvl"]) else "Butuh Level %d" % int(d["lvl"]), 21, not pj, Vector2(0, 52))
	if pj:
		b2 = UI.color_button("AMBIL PINJOL", UI.RED, 21, Vector2(0, 52))
	b2.disabled = G.level < int(d["lvl"]) or active or full
	b2.pressed.connect(func() -> void:
		if G.take_loan(did):
			refill())
	c2.add_child(b2)


# ------------------------------------------------------------ Investasi
func _invest() -> void:
	var tot: VBoxContainer = add_card(Color("e8f6ff"))
	var inv: int = G.invest_value()
	var cost: int = 0
	for id in G.holdings:
		cost += int(G.hold_cost(String(id)))
	var pnl: int = inv - cost
	tot.add_child(UI.row("Nilai portofolio", G.rp(inv), UI.MUTED, UI.DEEP, 24))
	tot.add_child(UI.row("Untung / rugi", ("+" if pnl >= 0 else "-") + G.rp(absi(pnl)), UI.MUTED, UI.GREEN if pnl >= 0 else UI.RED))
	tot.add_child(UI.row("Sentimen pasar", _mood(), UI.MUTED, UI.INK, 20))
	note("Harga bergerak setiap hari mengikuti sentimen pasar dan kabar. Semua aset terbuka sejak Level 1. Jual dikenai biaya sesuai aset.")
	if not G.market_news.is_empty():
		var n: VBoxContainer = add_card(Color("fff8dc"))
		n.add_child(UI.section("Kabar pasar"))
		for i in mini(3, G.market_news.size()):
			var nw: Dictionary = G.market_news[i]
			n.add_child(UI.label("Hari %d: %s" % [int(nw["d"]), String(nw["text"])], 16, UI.GREEN if bool(nw["up"]) else UI.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for d in D.INVEST:
		_asset(d)


func _mood() -> String:
	if G.market_mood > 0.4:
		return "Bullish (optimis)"
	if G.market_mood < -0.4:
		return "Bearish (panik)"
	return "Netral"


func _pct(x: float) -> String:
	return "%s%.2f%%" % ["+" if x >= 0.0 else "", x * 100.0]


func _asset(d: Dictionary) -> void:
	var id: String = String(d["id"])
	var price: float = G.asset_price(id)
	var ch: float = G.asset_change(id, 1)
	var c: VBoxContainer = add_card()
	var top: HBoxContainer = HBoxContainer.new()
	c.add_child(top)
	var nm: Label = UI.label(String(d["name"]), 24, UI.INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(nm)
	top.add_child(UI.label(String(d["tag"]), 16, UI.ORANGE, HORIZONTAL_ALIGNMENT_RIGHT))
	c.add_child(UI.row("Harga / %s" % String(d["unit"]), G.rp(int(price)), UI.MUTED, UI.INK, 20))
	c.add_child(UI.row("Hari ini", _pct(ch), UI.MUTED, UI.GREEN if ch >= 0.0 else UI.RED, 20))
	c.add_child(UI.row("30 hari", _pct(G.asset_change(id, 30)), UI.MUTED, UI.GREEN if G.asset_change(id, 30) >= 0.0 else UI.RED, 18))
	var hist: Array = G.asset_hist(id)
	var shown: Array = hist.slice(maxi(0, hist.size() - 30))
	c.add_child(UI.spark(shown, UI.GREEN if G.asset_change(id, 30) >= 0.0 else UI.RED, 60))
	var units: float = G.hold_units(id)
	if units > 0.0:
		var val: int = int(G.hold_value(id))
		var pl: int = val - int(G.hold_cost(id))
		c.add_child(UI.row("Dimiliki", "%.4g %s" % [units, String(d["unit"])], UI.MUTED, UI.INK, 18))
		c.add_child(UI.row("Nilai sekarang", G.rp(val), UI.MUTED, UI.DEEP, 20))
		c.add_child(UI.row("Untung / rugi", ("+" if pl >= 0 else "-") + G.rp(absi(pl)), UI.MUTED, UI.GREEN if pl >= 0 else UI.RED, 20))
	if _sel_asset != id:
		var op: Button = UI.button("Beli / Jual", 20, true, Vector2(0, 48))
		op.pressed.connect(func() -> void:
			_sel_asset = id
			refill())
		c.add_child(op)
		return
	c.add_child(UI.label(String(d["desc"]), 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	c.add_child(h)
	for amt in [1000000, 5000000, 25000000, 100000000]:
		var a: int = int(amt)
		var b: Button = UI.button("+%s" % G.rp_short(a), 16, true, Vector2(0, 50))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = G.money < a
		b.pressed.connect(func() -> void:
			if G.invest_buy(id, a):
				refill())
		h.add_child(b)
	var h2: HBoxContainer = HBoxContainer.new()
	h2.add_theme_constant_override("separation", 6)
	c.add_child(h2)
	for fr in [0.25, 0.5, 1.0]:
		var f: float = float(fr)
		var s: Button = UI.button("Jual %d%%" % int(f * 100.0), 16, false, Vector2(0, 48))
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.disabled = units <= 0.0
		s.pressed.connect(func() -> void:
			G.invest_sell(id, f)
			refill())
		h2.add_child(s)
	if float(d["fee"]) > 0.0:
		c.add_child(UI.label("Biaya jual %.1f%%" % (float(d["fee"]) * 100.0), 15, UI.MUTED))
	var cl: Button = UI.button("Tutup", 18, false, Vector2(0, 42))
	cl.pressed.connect(func() -> void:
		_sel_asset = ""
		refill())
	c.add_child(cl)


# ------------------------------------------------------------ Catatan keuangan
func _ledger() -> void:
	var inc: int = 0
	var out: int = 0
	var cats: Dictionary = {}
	for e in G.ledger:
		if int(e["d"]) > G.day - G.MONTH_DAYS:
			if String(e["k"]) == "in":
				inc += int(e["a"])
			else:
				out += int(e["a"])
				cats[String(e["c"])] = int(cats.get(String(e["c"]), 0)) + int(e["a"])
	var t: VBoxContainer = add_card(Color("e8f6ff"))
	t.add_child(UI.section("30 hari terakhir"))
	t.add_child(UI.row("Pemasukan", "+" + G.rp(inc), UI.MUTED, UI.GREEN))
	t.add_child(UI.row("Pengeluaran", "-" + G.rp(out), UI.MUTED, UI.RED))
	t.add_child(UI.row("Selisih", ("+" if inc >= out else "-") + G.rp(absi(inc - out)), UI.INK, UI.GREEN if inc >= out else UI.RED, 24))
	if not cats.is_empty():
		var keys: Array = cats.keys()
		keys.sort_custom(func(a: Variant, b: Variant) -> bool: return int(cats[a]) > int(cats[b]))
		var k: VBoxContainer = add_card()
		k.add_child(UI.section("Pengeluaran terbesar"))
		for i in mini(5, keys.size()):
			k.add_child(UI.row(String(keys[i]), G.rp_short(int(cats[keys[i]])), UI.MUTED, UI.RED, 18))
	var f: HBoxContainer = HBoxContainer.new()
	f.add_theme_constant_override("separation", 6)
	content.add_child(f)
	for i in 3:
		var b: Button = UI.button(["Semua", "Masuk", "Keluar"][i], 18, _filter == i, Vector2(0, 46))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ii: int = i
		b.pressed.connect(func() -> void:
			_filter = ii
			refill())
		f.add_child(b)
	var shown: int = 0
	for e in G.ledger:
		var isin: bool = String(e["k"]) == "in"
		if (_filter == 1 and not isin) or (_filter == 2 and isin):
			continue
		shown += 1
		if shown > 60:
			break
		var c: PanelContainer = UI.card(Color("ffffff"), 12, 8)
		content.add_child(c)
		var h: HBoxContainer = HBoxContainer.new()
		c.add_child(h)
		var v: VBoxContainer = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		h.add_child(v)
		v.add_child(UI.label(String(e["c"]), 18, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		v.add_child(UI.label("Hari %d, %02d:00" % [int(e["d"]), int(e["h"])] + ("  " + String(e["n"]) if String(e.get("n", "")) != "" else ""), 14, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(UI.label(("+" if isin else "-") + G.rp_short(int(e["a"])), 20, UI.GREEN if isin else UI.RED, HORIZONTAL_ALIGNMENT_RIGHT))
	if shown == 0:
		note("Belum ada catatan.", UI.MUTED)


# ------------------------------------------------------------ Buku hutang
func _debt() -> void:
	var total: int = 0
	for l in G.loans:
		total += G.loan_remaining(l)
	var arr: int = 0
	for tid in G.tenants:
		arr += int((G.tenants[tid] as Dictionary).get("arrears", 0))
	var t: VBoxContainer = add_card(Color("fff8dc"))
	t.add_child(UI.section("Ringkasan hutang"))
	t.add_child(UI.row("Total sisa pinjaman", G.rp(total), UI.MUTED, UI.RED if total > 0 else UI.GREEN, 24))
	t.add_child(UI.row("Tagihan tertunggak", G.rp(G.overdue), UI.MUTED, UI.RED if G.overdue > 0 else UI.GREEN))
	t.add_child(UI.row("Piutang (tunggakan penghuni)", G.rp(arr), UI.MUTED, UI.ORANGE if arr > 0 else UI.INK))
	t.add_child(UI.row("Cicilan bulan depan", G.rp(int(G.bills_breakdown()["bank"]) + int(G.bills_breakdown()["pinjol"]))))
	if G.overdue > 0:
		var pay: Button = UI.button("LUNASI TUNGGAKAN %s" % G.rp_short(G.overdue), 20, true, Vector2(0, 52))
		pay.disabled = G.money < G.overdue
		pay.pressed.connect(func() -> void:
			if G.spend(G.overdue, "Lunasi tagihan tertunggak"):
				G.overdue = 0
				G.mark()
			refill())
		t.add_child(pay)
	if G.loans.is_empty():
		note("Tidak ada hutang pinjaman. Bagus!", UI.GREEN)
	for i in G.loans.size():
		_loan_card(G.loans[i], i)
	if arr > 0:
		var p: VBoxContainer = add_card()
		p.add_child(UI.section("Penghuni menunggak"))
		for tid in G.tenants:
			var tn: Dictionary = G.tenants[tid]
			if int(tn.get("arrears", 0)) > 0:
				p.add_child(UI.row(String(tn["name"]), G.rp(int(tn["arrears"])), UI.MUTED, UI.RED, 18))
