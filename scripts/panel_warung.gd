extends "res://scripts/modal.gd"
## Usaha: Warung kelontong | Kios (usaha sendiri / disewakan) | Peluang (pekerjaan sampingan).

const D = preload("res://scripts/data.gd")
const Biz = preload("res://scripts/biz.gd")
const NAMES: Array = ["Warung", "Kios", "Peluang"]
var tab: int = 0
var sel: int = -1
var _built: bool = false
var _result: String = ""
var _pick_biz: bool = false
var _t: float = 0.0


func setup(t: int = 0, kios_idx: int = -1) -> void:
	tab = t
	sel = kios_idx


func _ready() -> void:
	start("USAHA", Vector2(680, 1040))
	Biz.ensure_offers()


func _tabs() -> void:
	set_tabs(NAMES, tab, func(i: int) -> void:
		tab = i
		sel = -1
		_pick_biz = false
		_result = ""
		_tabs()
		refill())


func _fill() -> void:
	if not _built:
		_built = true
		_tabs()
	match tab:
		0:
			_warung()
		1:
			if sel >= 0:
				_kios_detail(sel)
			else:
				_kios_list()
		_:
			_peluang()


# ------------------------------------------------------------ Warung kelontong
func _warung() -> void:
	var c: VBoxContainer = add_card()
	if G.warung_level <= 0:
		c.add_child(UI.label("Belum punya warung", 26, UI.DEEP))
		c.add_child(UI.label("Warung di perempatan menghasilkan pemasukan harian dan membuat penghuni betah.", 19, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		c.add_child(UI.row("Biaya", G.rp(D.WARUNG_COST)))
		var b: Button = UI.button("BUKA WARUNG", 26, true, Vector2(0, 66))
		b.disabled = G.money < D.WARUNG_COST
		b.pressed.connect(func() -> void:
			if G.buy_warung():
				refill())
		c.add_child(b)
		return
	var lv: Dictionary = D.WARUNG_LEVELS[G.warung_level - 1]
	c.add_child(UI.label(String(lv["name"]), 28, UI.DEEP))
	c.add_child(UI.row("Pendapatan dasar", "%s/hari" % G.rp(int(lv["income"])), UI.MUTED, UI.INK, 20))
	var km: float = Biz.kelontong_mult()
	c.add_child(UI.row("Pendapatan sekarang", "%s/hari" % G.rp(G.warung_income_day()), UI.MUTED, UI.GREEN if km >= 1.0 else UI.RED, 22))
	c.add_child(UI.row("Level", "%d / %d" % [G.warung_level, D.WARUNG_LEVELS.size()]))
	var notes: Array = Biz.kelontong_notes()
	if km < 0.995 or km > 1.005:
		c.add_child(UI.label("Pengaruh kios: %s%d%%" % ["+" if km >= 1.0 else "", int(round((km - 1.0) * 100.0))], 18, UI.RED if km < 1.0 else UI.GREEN))
		for n in notes:
			c.add_child(UI.label(String(n), 16, UI.MUTED))
	if G.warung_level < D.WARUNG_LEVELS.size():
		var nx: Dictionary = D.WARUNG_LEVELS[G.warung_level]
		var u: VBoxContainer = add_card(Color("fff8dc"))
		u.add_child(UI.label("Upgrade: %s" % String(nx["name"]), 24, UI.DEEP))
		u.add_child(UI.row("Pendapatan baru", "%s/hari" % G.rp(int(nx["income"]))))
		var b2: Button = UI.button("UPGRADE  %s" % G.rp_short(int(nx["cost"])), 24, true, Vector2(0, 62))
		b2.disabled = G.money < int(nx["cost"])
		b2.pressed.connect(func() -> void:
			if G.upgrade_warung():
				refill())
		u.add_child(b2)
	else:
		note("Warung sudah level maksimal.", UI.GREEN)
	note("Tip: Minimarket di kios mengurangi pendapatan warung, sedangkan usaha makanan di Kios 1 (sebelah warung) justru menambah pengunjung.")


# ------------------------------------------------------------ Daftar kios
func _kios_list() -> void:
	var top: VBoxContainer = add_card(Color("e8f6ff"))
	var own: int = 0
	var rent: int = 0
	for k in G.kios:
		if String(k["mode"]) == "own":
			own += 1
		elif String(k["mode"]) == "rent":
			rent += 1
	top.add_child(UI.row("Pasar Kampung", "%d / %d kios" % [Biz.built_count(), Biz.N_KIOS], UI.MUTED, UI.DEEP, 24))
	top.add_child(UI.row("Usaha sendiri", "%d  (%s/hari)" % [own, G.rp_short(Biz.own_rate())]))
	top.add_child(UI.row("Disewakan", "%d  (%s/bln)" % [rent, G.rp_short(Biz.rent_month())]))
	top.add_child(UI.label("Kios yang bersebelahan saling mempengaruhi pasar: usaha sejenis bersaing, usaha makanan berkumpul jadi sentra kuliner, ATM menambah pengunjung, minimarket merebut pembeli.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for i in Biz.N_KIOS:
		_kios_card(i)


func _kios_card(i: int) -> void:
	var k: Dictionary = G.kios[i]
	var c: PanelContainer = UI.card(Color("ffffff"), 16, 10)
	content.add_child(c)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	c.add_child(h)
	h.add_child(UI.icon("store" if bool(k["built"]) else "lock", 44))
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var title: String = "Kios %d" % (i + 1)
	var sub: String = ""
	var tag: String = ""
	var tcol: Color = UI.MUTED
	if not bool(k["built"]):
		sub = "Lahan kios dijual %s (Lv %d)" % [G.rp_short(int(Biz.KIOS_COST[i])), int(Biz.KIOS_LVL[i])]
		tag = "DIJUAL"
		tcol = UI.ORANGE
	elif String(k["biz"]) == "":
		sub = "Kosong. Buka usaha sendiri atau sewakan."
		tag = "KOSONG"
	else:
		title += " - " + Biz.tname(String(k["biz"]))
		if String(k["mode"]) == "own":
			sub = "Milik sendiri Lv %d | stok %d%% | %s/hari" % [int(k["lvl"]), int(float(k["stock"])), G.rp_short(Biz.rev_day(i))]
			tag = "STOK HABIS" if float(k["stock"]) <= 0.0 else "BUKA"
			tcol = UI.RED if float(k["stock"]) <= 0.0 else UI.GREEN
		else:
			sub = "Disewa %s | %s/bln | pasar %s" % [String(k["tenant"]), G.rp_short(Biz.rent_value(i)), Biz.market_label(i)]
			tag = "DISEWAKAN"
			tcol = UI.DEEP
	v.add_child(UI.label(title, 22, UI.INK))
	v.add_child(UI.label(sub, 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(UI.label(tag, 16, tcol, HORIZONTAL_ALIGNMENT_RIGHT))
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	UI.tappable(c, func() -> void:
		sel = i
		_pick_biz = false
		refill())


# ------------------------------------------------------------ Detail kios
func _kios_detail(i: int) -> void:
	var k: Dictionary = G.kios[i]
	var back: Button = UI.button("< Semua kios", 18, false, Vector2(0, 44))
	back.pressed.connect(func() -> void:
		sel = -1
		_pick_biz = false
		refill())
	content.add_child(back)
	var hd: VBoxContainer = add_card(Color("e8f6ff"))
	hd.add_child(UI.label("Kios %d" % (i + 1), 28, UI.DEEP))
	if not bool(k["built"]):
		_build_view(i, hd)
		return
	var nb: Array = Biz.neighbor_types(i)
	var names: Array = []
	for t in nb:
		names.append(Biz.tname(String(t)))
	hd.add_child(UI.label("Tetangga: %s" % (", ".join(names) if not names.is_empty() else "tidak ada"), 17, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	if String(k["biz"]) == "":
		if _pick_biz:
			_own_choices(i)
		else:
			_empty_view(i, k)
		return
	if String(k["mode"]) == "own":
		_own_view(i, k)
	else:
		_rent_view(i, k)


func _build_view(i: int, hd: VBoxContainer) -> void:
	hd.add_child(UI.label("Lahan kios dijual. Bangun kios untuk berjualan sendiri atau menyewakannya ke orang lain.", 18, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	hd.add_child(UI.row("Biaya bangun", G.rp(int(Biz.KIOS_COST[i]))))
	hd.add_child(UI.row("Syarat level", "Lv %d" % int(Biz.KIOS_LVL[i]), UI.MUTED, UI.GREEN if G.level >= int(Biz.KIOS_LVL[i]) else UI.RED))
	var why: String = Biz.slot_block(i)
	var b: Button = UI.button("BELI & BANGUN KIOS" if why == "" else "BELI & BANGUN (%s)" % why, 24, true, Vector2(0, 64))
	b.disabled = why != ""
	b.pressed.connect(func() -> void:
		if Biz.build_slot(i):
			G.toast.emit("Kios %d masuk portofolio propertimu" % (i + 1))
			refill())
	hd.add_child(b)


func _empty_view(i: int, k: Dictionary) -> void:
	var a: VBoxContainer = add_card()
	a.add_child(UI.section("Kelola sendiri"))
	a.add_child(UI.label("Buka usaha sendiri: atur harga, belanja stok, promo, dan upgrade. Pendapatan masuk ke tombol AMBIL.", 17, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var b: Button = UI.button("BUKA USAHA SENDIRI", 24, true, Vector2(0, 60))
	b.pressed.connect(func() -> void:
		_pick_biz = true
		refill())
	a.add_child(b)
	var r: VBoxContainer = add_card()
	r.add_child(UI.section("Sewakan ke orang lain"))
	r.add_child(UI.label("Pendapatan pasif tiap bulan. Sewa dipengaruhi kondisi pasar dan tetangga kios.", 17, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var offs: Array = k["offers"]
	if offs.is_empty():
		var s: Button = UI.button("CARI PENYEWA", 22, false, Vector2(0, 56))
		s.pressed.connect(func() -> void:
			Biz.gen_tenants(i)
			refill())
		r.add_child(s)
	else:
		for j in offs.size():
			var o: Dictionary = offs[j]
			var oc: VBoxContainer = add_card(Color("fff8dc"), r)
			oc.add_child(UI.label("%s - %s" % [String(o["tenant"]), Biz.tname(String(o["biz"]))], 22, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
			oc.add_child(UI.row("Sewa", "%s/bln" % G.rp(int(o["rent"])), UI.MUTED, UI.GREEN, 20))
			var tmp_mult: float = _preview_mult(i, String(o["biz"]))
			oc.add_child(UI.row("Prospek pasar", _mult_label(tmp_mult), UI.MUTED, UI.INK, 18))
			var jj: int = j
			var ab: Button = UI.button("TERIMA", 20, true, Vector2(0, 48))
			ab.pressed.connect(func() -> void:
				if Biz.accept_tenant(i, jj):
					refill())
			oc.add_child(ab)
		var rb: Button = UI.button("Cari penyewa lain", 18, false, Vector2(0, 44))
		rb.pressed.connect(func() -> void:
			Biz.gen_tenants(i)
			refill())
		r.add_child(rb)


func _preview_mult(i: int, biz: String) -> float:
	var m: float = 1.0
	for nb in Biz.neighbor_types(i):
		m *= float(Biz.pair(biz, String(nb))[0])
	return m


func _mult_label(m: float) -> String:
	if m >= 1.08:
		return "Sangat bagus (%+d%%)" % int(round((m - 1.0) * 100.0))
	if m >= 0.98:
		return "Normal"
	if m >= 0.85:
		return "Agak bersaing (%d%%)" % int(round((m - 1.0) * 100.0))
	return "Persaingan berat (%d%%)" % int(round((m - 1.0) * 100.0))


func _own_choices(i: int) -> void:
	note("Pilih jenis usaha. Modal sudah termasuk peralatan dan stok awal.")
	for t in Biz.ORDER:
		var td: Dictionary = Biz.TYPES[t]
		var c: VBoxContainer = add_card()
		c.add_child(UI.label(String(td["name"]), 24, UI.DEEP))
		c.add_child(UI.row("Modal", G.rp(int(td["setup"]))))
		c.add_child(UI.row("Pendapatan dasar", "%s/hari" % G.rp_short(int(td["base"])), UI.MUTED, UI.GREEN, 20))
		c.add_child(UI.row("Stok", String(td["stock"]), UI.MUTED, UI.INK, 18))
		var m: float = _preview_mult(i, String(t))
		c.add_child(UI.row("Prospek pasar", _mult_label(m), UI.MUTED, UI.INK, 18))
		var ok: bool = G.level >= int(td["lvl"])
		var b: Button = UI.button("BUKA" if ok else "Butuh Level %d" % int(td["lvl"]), 22, ok, Vector2(0, 52))
		b.disabled = not ok or G.money < int(td["setup"])
		var tt: String = String(t)
		b.pressed.connect(func() -> void:
			if Biz.open_own(i, tt):
				_pick_biz = false
				refill())
		c.add_child(b)
	var cb: Button = UI.button("Batal", 18, false, Vector2(0, 44))
	cb.pressed.connect(func() -> void:
		_pick_biz = false
		refill())
	content.add_child(cb)


func _own_view(i: int, k: Dictionary) -> void:
	var t: String = String(k["biz"])
	var td: Dictionary = Biz.TYPES[t]
	var c: VBoxContainer = add_card()
	c.add_child(UI.label("%s  Lv %d" % [String(td["name"]), int(k["lvl"])], 26, UI.DEEP))
	c.add_child(UI.row("Pendapatan / hari", G.rp(Biz.rev_day(i) if float(k["stock"]) > 0.0 else 0), UI.MUTED, UI.GREEN, 22))
	c.add_child(UI.row("Stok (%s)" % String(td["stock"]), "%d%%" % int(float(k["stock"])), UI.MUTED, UI.RED if float(k["stock"]) < 25.0 else UI.INK, 20))
	c.add_child(UI.bar(float(k["stock"]) / 100.0, UI.RED if float(k["stock"]) < 25.0 else UI.GREEN, 16))
	c.add_child(UI.label("Habis dalam sekitar %.1f hari" % (float(k["stock"]) / maxf(0.1, Biz.burn_day(i))), 16, UI.MUTED))
	var nm: Dictionary = Biz.neighbor_mult(i)
	var pct: int = int(round((float(nm["m"]) - 1.0) * 100.0))
	c.add_child(UI.row("Kondisi pasar", "%s%d%%" % ["+" if pct >= 0 else "", pct], UI.MUTED, UI.GREEN if pct >= 0 else UI.RED, 18))
	for n in (nm["notes"] as Array):
		c.add_child(UI.label(String(n), 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var rc: int = Biz.restock_cost(i)
	var rb: Button = UI.button("BELANJA STOK  %s" % G.rp_short(rc) if rc > 0 else "Stok penuh", 22, true, Vector2(0, 56))
	rb.disabled = rc <= 0 or G.money < rc
	rb.pressed.connect(func() -> void:
		Biz.restock(i)
		refill())
	c.add_child(rb)
	var ab: Button = UI.button("Belanja otomatis: %s" % ("ON" if bool(k["auto"]) else "OFF"), 18, bool(k["auto"]), Vector2(0, 46))
	ab.pressed.connect(func() -> void:
		Biz.toggle_auto(i)
		refill())
	c.add_child(ab)
	var pc: VBoxContainer = add_card()
	pc.add_child(UI.section("Harga jual"))
	var ph: HBoxContainer = HBoxContainer.new()
	ph.add_theme_constant_override("separation", 6)
	pc.add_child(ph)
	for p in 3:
		var pb: Button = UI.button(String(Biz.PRICE_NAMES[p]), 19, int(k["price"]) == p, Vector2(0, 50))
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pp: int = p
		pb.pressed.connect(func() -> void:
			Biz.set_price(i, pp)
			refill())
		ph.add_child(pb)
	pc.add_child(UI.label("Murah: pembeli banyak, untung tipis, stok cepat habis. Mahal: pembeli sedikit tapi untung per porsi tinggi (butuh reputasi baik).", 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var pr: Button = UI.button("PROMO 3 HARI  %s" % G.rp_short(500000 * int(k["lvl"])) if int(k["promo"]) <= 0 else "Promo aktif (%d hari lagi)" % int(k["promo"]), 20, false, Vector2(0, 50))
	pr.disabled = int(k["promo"]) > 0 or G.money < 500000 * int(k["lvl"])
	pr.pressed.connect(func() -> void:
		Biz.promo(i)
		refill())
	pc.add_child(pr)
	if int(k["lvl"]) < 3:
		var uc: VBoxContainer = add_card(Color("fff8dc"))
		uc.add_child(UI.label("Upgrade ke Lv %d: pendapatan x%.1f" % [int(k["lvl"]) + 1, float(Biz.LV_MULT[int(k["lvl"])])], 20, UI.DEEP, HORIZONTAL_ALIGNMENT_LEFT, true))
		var ub: Button = UI.button("UPGRADE  %s" % G.rp_short(Biz.upgrade_cost(i)), 22, true, Vector2(0, 54))
		ub.disabled = G.money < Biz.upgrade_cost(i)
		ub.pressed.connect(func() -> void:
			Biz.upgrade(i)
			refill())
		uc.add_child(ub)
	var cl: Button = UI.color_button("Jual usaha (kembali 50%% modal)", UI.RED, 18, Vector2(0, 46))
	cl.pressed.connect(func() -> void:
		Biz.close_biz(i)
		refill())
	content.add_child(cl)


func _rent_view(i: int, k: Dictionary) -> void:
	var td: Dictionary = Biz.TYPES[String(k["biz"])]
	var c: VBoxContainer = add_card()
	c.add_child(UI.label("%s milik %s" % [String(td["name"]), String(k["tenant"])], 24, UI.DEEP, HORIZONTAL_ALIGNMENT_LEFT, true))
	c.add_child(UI.row("Sewa disepakati", "%s/bln" % G.rp(int(float(k["rent"]) * float(k["rent_mult"]))), UI.MUTED, UI.INK, 20))
	c.add_child(UI.row("Sewa efektif", "%s/bln" % G.rp(Biz.rent_value(i)), UI.MUTED, UI.GREEN, 22))
	c.add_child(UI.row("Kondisi pasar", Biz.market_label(i), UI.MUTED, UI.INK, 20))
	c.add_child(UI.row("Lama menyewa", "%d hari" % (G.day - int(k["since"])), UI.MUTED, UI.INK, 18))
	var nm: Dictionary = Biz.neighbor_mult(i)
	for n in (nm["notes"] as Array):
		c.add_child(UI.label(String(n), 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	if int(k["bad_days"]) > 4:
		c.add_child(UI.label("Penyewa mulai kesulitan (sepi atau sewa terlalu mahal). Bisa menutup usaha.", 16, UI.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	c.add_child(h)
	var dn: Button = UI.button("Turunkan sewa", 17, false, Vector2(0, 48))
	dn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dn.pressed.connect(func() -> void:
		Biz.adjust_rent(i, false)
		refill())
	h.add_child(dn)
	var up: Button = UI.button("Naikkan sewa", 17, false, Vector2(0, 48))
	up.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	up.pressed.connect(func() -> void:
		Biz.adjust_rent(i, true)
		refill())
	h.add_child(up)
	c.add_child(UI.label("Sewa naik di atas 125%% membuat penyewa cepat menyerah.", 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var ev: Button = UI.color_button("Akhiri kontrak", UI.RED, 18, Vector2(0, 46))
	ev.pressed.connect(func() -> void:
		Biz.close_biz(i)
		G.add_rep(-0.5)
		refill())
	content.add_child(ev)


# ------------------------------------------------------------ Peluang
func _peluang() -> void:
	Biz.ensure_offers()
	var top: VBoxContainer = add_card(Color("e8f6ff"))
	top.add_child(UI.row("Peluang selesai", "%d" % G.jobs_done, UI.MUTED, UI.DEEP, 22))
	top.add_child(UI.row("Hari ini", Biz.date_text(G.day), UI.MUTED, UI.INK, 18))
	top.add_child(UI.label("Peluang datang berkala dengan tanggal pasti. Satu tempat (halaman, dapur, unit) hanya bisa dipakai satu acara pada tanggal yang sama. Batal sebelum hari-H: modal kembali 50%.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	if _result != "":
		var r: VBoxContainer = add_card(Color("e6f5e6"))
		r.add_child(UI.label(_result, 19, UI.DEEP, HORIZONTAL_ALIGNMENT_LEFT, true))
	# Jadwal acara
	var js: VBoxContainer = add_card()
	js.add_child(UI.section("Jadwal acara"))
	var act: Dictionary = Biz.active_booking()
	if G.bookings.is_empty():
		js.add_child(UI.label("Belum ada acara terjadwal.", 16, UI.MUTED))
	var order: Array = range(G.bookings.size())
	order.sort_custom(func(a: int, b: int) -> bool: return int(G.bookings[a]["start"]) < int(G.bookings[b]["start"]))
	for bi in order:
		var b: Dictionary = G.bookings[bi]
		var running: bool = not act.is_empty() and act == b
		var st: int = int(b["start"])
		var when: String = Biz.date_text(st) if int(b["dur"]) <= 1 else "%s (%d hari)" % [Biz.date_text(st), int(b["dur"])]
		var cc: VBoxContainer = add_card(Color("fff6e0") if running else Color("f4faff"), js)
		cc.add_child(UI.row(String(b["title"]), "BERLANGSUNG" if running else "H-%d" % (st - G.day), UI.INK, UI.GREEN if running else UI.ORANGE, 19))
		cc.add_child(UI.label("%s | %s | Tempat: %s" % [String(b["label"]), when, ", ".join(PackedStringArray(b["venues"]))], 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		if st > G.day:
			var xb: Button = UI.button("Batalkan", 16, false, Vector2(0, 40))
			var xi: int = bi
			xb.pressed.connect(func() -> void:
				Biz.cancel_booking(xi)
				_result = "Acara dibatalkan."
				refill())
			cc.add_child(xb)
	# Tawaran
	var ofs: VBoxContainer = add_card()
	ofs.add_child(UI.section("Tawaran masuk"))
	if G.offers.is_empty():
		ofs.add_child(UI.label("Belum ada tawaran baru. Tawaran datang tiap beberapa hari, cek lagi nanti.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for idx in G.offers.size():
		var o: Dictionary = G.offers[idx]
		var def: Dictionary = Biz.pool_def(String(o["id"]))
		var c: VBoxContainer = add_card(Color("ffffff"), ofs)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		c.add_child(h)
		h.add_child(UI.icon(String(def["icon"]), 40))
		var tl: Label = UI.label(String(def["title"]), 23, UI.DEEP, HORIZONTAL_ALIGNMENT_LEFT, true)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tl)
		h.add_child(UI.label(Biz.date_text(int(o["start"])), 16, UI.ORANGE, HORIZONTAL_ALIGNMENT_RIGHT))
		c.add_child(UI.label(String(def["desc"]), 17, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		var chs: Array = def["choices"]
		for ci in chs.size():
			var ch: Dictionary = chs[ci]
			var rg: Array = Biz.choice_range(ch)
			var p: float = Biz.choice_p(def, ch)
			var cost: int = Biz.choice_cost(ch)
			var dur: int = Biz.choice_dur(String(o["id"]), ci)
			var cf: String = Biz.conflict(String(o["id"]), ci, int(o["start"]))
			var gtxt: String = "tanpa hasil" if rg[1] <= 0 else ("%s" % G.rp_short(rg[0]) if rg[0] == rg[1] else "%s-%s" % [G.rp_short(rg[0]), G.rp_short(rg[1])])
			var cc2: VBoxContainer = add_card(Color("f4faff"), c)
			cc2.add_child(UI.label(String(ch["label"]), 20, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
			cc2.add_child(UI.label("%d hari di %s | Modal %s | Hasil %s | Berhasil %d%%" % [dur, ", ".join(PackedStringArray(Biz.choice_venues(String(o["id"]), ci))), G.rp_short(cost) if cost > 0 else "0", gtxt, int(p * 100.0)], 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
			if cf != "":
				cc2.add_child(UI.label(cf, 15, UI.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
			var bt: Button = UI.button("PILIH", 19, true, Vector2(0, 44))
			bt.disabled = G.money < cost or cf != ""
			var oi: int = idx
			var cj: int = ci
			bt.pressed.connect(func() -> void:
				var res: Dictionary = Biz.book(oi, cj)
				_result = String(res["text"])
				refill())
			cc2.add_child(bt)
		var dc: Button = UI.button("Tolak", 16, false, Vector2(0, 40))
		var di: int = idx
		dc.pressed.connect(func() -> void:
			Biz.decline(di)
			_result = ""
			refill())
		c.add_child(dc)
	# Riwayat
	if not G.job_log.is_empty():
		var rh: VBoxContainer = add_card()
		rh.add_child(UI.section("Riwayat"))
		for e in G.job_log:
			rh.add_child(UI.label("%s - %s: %s" % [Biz.date_text(int(e.get("d", 0))), String(e.get("t", "")), String(e.get("text", ""))], 15, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
