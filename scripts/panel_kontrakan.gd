extends "res://scripts/modal.gd"
## Kontrakan: ringkasan | penghuni | level | akun.

const D = preload("res://scripts/data.gd")
const Strategy = preload("res://scripts/strategy.gd")
const Kos = preload("res://scripts/kos.gd")
const NAMES: Array = ["Ringkasan", "Penghuni", "Level", "Iuran", "Satpam", "Akun"]
var tab: int = 0
var _built: bool = false
var _sel: String = ""


func setup(t: int) -> void:
	tab = t


func _ready() -> void:
	start(G.kontrakan_name.to_upper(), Vector2(680, 1040))


func _tabs() -> void:
	set_tabs(NAMES, tab, func(i: int) -> void:
		tab = i
		_sel = ""
		_tabs()
		refill(), 16)


func _fill() -> void:
	if not _built:
		_built = true
		_tabs()
	set_title(G.kontrakan_name.to_upper())
	match tab:
		0:
			_ringkasan()
		1:
			_penghuni()
		2:
			_level()
		3:
			_iuran()
		4:
			_satpam()
		_:
			_akun()


# ------------------------------------------------------------ Ringkasan
func _ringkasan() -> void:
	var total: int = 0
	for id in G.plots:
		var p: Dictionary = G.plots[id]
		if int(p["tier"]) > 0:
			total += (p["units"] as Array).size()
	var occ: int = G.occupied_count()
	var k: VBoxContainer = add_card(Color("e8f6ff"))
	k.add_child(UI.section("Kondisi kos"))
	k.add_child(UI.row("Unit terisi", "%d / %d" % [occ, total], UI.MUTED, UI.DEEP, 22))
	k.add_child(UI.bar(float(occ) / float(maxi(1, total)), UI.SKY, 14))
	k.add_child(UI.row("Lahan dimiliki", "%d / %d" % [G.owned_count(), D.PLOTS.size()]))
	k.add_child(UI.row("Fasilitas", "%d / %d" % [G.facilities.size(), D.FACILITIES.size()]))
	k.add_child(UI.row("Kepuasan rata-rata", "%d%%" % int(G.avg_satisfaction())))
	k.add_child(UI.bar(G.avg_satisfaction() / 100.0, UI.GREEN, 14))
	k.add_child(UI.row("Tunggakan sewa", G.rp(_arrears_total()), UI.MUTED, UI.RED if _arrears_total() > 0 else UI.INK))
	var reg: Button = UI.button("Pendaftaran penghuni: BUKA" if G.registration_open else "Pendaftaran penghuni: TUTUP", 20, G.registration_open, Vector2(0, 52))
	reg.pressed.connect(func() -> void:
		G.set_registration(not G.registration_open)
		refill())
	k.add_child(reg)
	var m: VBoxContainer = add_card()
	var bb: Dictionary = G.bills_breakdown()
	m.add_child(UI.section("Rincian uang per bulan"))
	m.add_child(UI.row("Sewa penghuni", "+" + G.rp(G.rent_per_month()), UI.MUTED, UI.GREEN))
	m.add_child(UI.row("Warung", "+" + G.rp(G.warung_income_day() * G.MONTH_DAYS), UI.MUTED, UI.GREEN))
	m.add_child(UI.row("Cabang", "+" + G.rp(G.branch_income_month()), UI.MUTED, UI.GREEN))
	m.add_child(UI.row("Perawatan bangunan", "-" + G.rp(int(bb["maint"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Listrik & air", "-" + G.rp(int(bb["util"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Cicilan bank", "-" + G.rp(int(bb["bank"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Cicilan pinjol", "-" + G.rp(int(bb["pinjol"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Operasional cabang", "-" + G.rp(int(bb["branch"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Satpam", "-" + G.rp(int(bb["satpam"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Iuran RT (rutin)", "-" + G.rp(int(bb["iuran"])), UI.MUTED, UI.RED))
	m.add_child(UI.row("Perawatan fasilitas", "-" + G.rp(int(bb["fasil"])), UI.MUTED, UI.RED))
	var net: int = G.rent_per_month() + G.warung_income_day() * G.MONTH_DAYS + G.branch_income_month() - G.bills_month()
	m.add_child(UI.row("Perkiraan bersih", ("+" if net >= 0 else "-") + G.rp(absi(net)), UI.INK, UI.GREEN if net >= 0 else UI.RED, 24))
	var r: VBoxContainer = add_card()
	r.add_child(UI.section("Reputasi"))
	r.add_child(UI.row("Reputasi", "%d / 100  (%s)" % [int(G.reputation), _rep_label()], UI.MUTED, UI.DEEP))
	r.add_child(UI.bar(G.reputation / 100.0, UI.GREEN, 16))
	r.add_child(UI.label("Reputasi tinggi menarik calon penghuni yang lebih baik. Turun bila tagihan tertunggak, masalah diabaikan, atau penghuni tidak puas.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))


func _rep_label() -> String:
	var r: float = G.reputation
	if r >= 85.0:
		return "Legendaris"
	if r >= 65.0:
		return "Terpercaya"
	if r >= 45.0:
		return "Cukup baik"
	if r >= 25.0:
		return "Kurang baik"
	return "Buruk"


func _arrears_total() -> int:
	var n: int = 0
	for tid in G.tenants:
		n += int((G.tenants[tid] as Dictionary).get("arrears", 0))
	return n


# ------------------------------------------------------------ Penghuni
func _penghuni() -> void:
	if _sel != "" and G.tenants.has(_sel):
		_detail(G.tenants[_sel])
		return
	_sel = ""
	if G.tenants.is_empty():
		note("Belum ada penghuni.", UI.MUTED)
		return
	for tid in G.tenants:
		var t: Dictionary = G.tenants[tid]
		var c: PanelContainer = UI.card(Color("ffffff"), 16, 10)
		content.add_child(c)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		c.add_child(h)
		h.add_child(UI.icon("people", 44))
		var v: VBoxContainer = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		h.add_child(v)
		v.add_child(UI.label(String(t["name"]), 22, UI.INK))
		v.add_child(UI.label("%s | Unit %s-%d | puas %d%%" % [String(t["job"]), String(t["plot"]), int(t["unit"]) + 1, int(t["sat"])], 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		var ar: int = int(t.get("arrears", 0))
		h.add_child(UI.label("NUNGGAK" if ar > 0 else "Lancar", 16, UI.RED if ar > 0 else UI.GREEN, HORIZONTAL_ALIGNMENT_RIGHT))
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		var id2: String = String(tid)
		UI.tappable(c, func() -> void:
			_sel = id2
			refill())


func _detail(t: Dictionary) -> void:
	var b: VBoxContainer = add_card(Color("e8f6ff"))
	b.add_child(UI.label(String(t["name"]), 28, UI.DEEP))
	b.add_child(UI.section("Biodata"))
	b.add_child(UI.row("Pekerjaan", String(t["job"])))
	b.add_child(UI.row("Keluarga", "%d orang" % int(t.get("fam", 1))))
	b.add_child(UI.row("Ulang tahun", G.bday_text(t)))
	b.add_child(UI.row("Unit", "%s-%d (%s)" % [String(t["plot"]), int(t["unit"]) + 1, String(D.TIERS[int((G.plots[String(t["plot"])] as Dictionary)["tier"])]["name"])]))
	b.add_child(UI.row("Sifat", G.tenant_traits_text(t) if bool(t["revealed"]) else "Belum diketahui"))
	var s: VBoxContainer = add_card()
	s.add_child(UI.section("Kepuasan"))
	s.add_child(UI.row("Kepuasan", "%d%%" % int(t["sat"])))
	s.add_child(UI.bar(float(t["sat"]) / 100.0, UI.SKY, 14))
	s.add_child(UI.row("Kedekatan", "%s (%d)" % [G.bond_label(float(t["bond"])), int(t["bond"])]))
	s.add_child(UI.bar(float(t["bond"]) / 100.0, UI.ORANGE, 14))
	var p: VBoxContainer = add_card()
	var ar: int = int(t.get("arrears", 0))
	var paid: int = int(t.get("paid_n", 0))
	var late: int = int(t.get("late_n", 0))
	p.add_child(UI.section("Pembayaran sewa"))
	p.add_child(UI.row("Sewa per bulan", G.rp(G.tenant_rent(t))))
	p.add_child(UI.row("Budget maksimal", G.rp(int(t["budget"]))))
	p.add_child(UI.row("Tepat waktu", "%d kali" % paid, UI.MUTED, UI.GREEN))
	p.add_child(UI.row("Terlambat", "%d kali" % late, UI.MUTED, UI.RED if late > 0 else UI.INK))
	p.add_child(UI.row("Tunggakan", G.rp(ar), UI.MUTED, UI.RED if ar > 0 else UI.GREEN))
	var tid: String = _sel
	var talk: Button = UI.button("Ajak Ngobrol", 22, true, Vector2(0, 56))
	talk.pressed.connect(func() -> void:
		request.emit("ngobrol", tid)
		close())
	content.add_child(talk)
	var back: Button = UI.button("Kembali", 20, false, Vector2(0, 50))
	back.pressed.connect(func() -> void:
		_sel = ""
		refill())
	content.add_child(back)


# ------------------------------------------------------------ Level
func _level() -> void:
	var c: VBoxContainer = add_card(Color("fff8dc"))
	c.add_child(UI.label("Level %d  |  %s" % [G.level, G.title_str()], 28, UI.DEEP))
	c.add_child(UI.bar(float(G.xp) / float(maxi(1, G.lvl_xp_need())), UI.SKY, 18))
	c.add_child(UI.label("XP %d / %d" % [G.xp, G.lvl_xp_need()], 18, UI.MUTED))
	var tp: Button = UI.button("Tips naik level", 20, true, Vector2(0, 50))
	tp.pressed.connect(func() -> void:
		request.emit("go", "tips")
		close())
	c.add_child(tp)
	content.add_child(UI.section("Tingkatan pemain"))
	var steps: Array = [1, 10, 20, 30, 45, 60]
	for lv in steps:
		var now: bool = G.level >= int(lv) and (int(lv) == 60 or G.level < int(steps[steps.find(lv) + 1]))
		var k: VBoxContainer = add_card(Color("e6f5e6") if now else (Color("ffffff") if G.level < int(lv) else Color("f1f6fa")))
		k.add_child(UI.label("%s%s" % [D.title_for(int(lv)), "   (kamu di sini)" if now else ""], 22, UI.DEEP if now else UI.INK))
		k.add_child(UI.label("Mulai Level %d" % int(lv), 16, UI.MUTED))
		var ul: Array = []
		var top: int = int(steps[steps.find(lv) + 1]) - 1 if int(lv) < 60 else 60
		for l2 in range(int(lv), top + 1):
			ul.append_array(Strategy.unlocks_at(l2))
		if not ul.is_empty():
			k.add_child(UI.label("Membuka: " + ", ".join(ul), 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))


# ------------------------------------------------------------ Akun
func _akun() -> void:
	var c: VBoxContainer = add_card(Color("fff8dc"))
	c.add_child(UI.label(G.title_str().to_upper(), 20, UI.YELLOW_DARK))
	c.add_child(UI.label("Nama Juragan", 18, UI.MUTED))
	c.add_child(text_field(G.player_name, "Nama kamu", 14, "name", func(t: String) -> void:
		if t.strip_edges() != "":
			G.player_name = t.strip_edges()
			G.mark(), 28, "NAMA JURAGAN"))
	c.add_child(UI.label("Nama Kontrakan", 18, UI.MUTED))
	c.add_child(text_field(G.kontrakan_name, "Nama kontrakan", 22, "name", func(t: String) -> void:
		if t.strip_edges() != "":
			G.kontrakan_name = t.strip_edges()
			set_title(G.kontrakan_name.to_upper())
			G.mark(), 28, "NAMA KONTRAKAN"))
	c.add_child(UI.label("Ketuk kolom untuk mengubah nama. Perubahan langsung tersimpan.", 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	_portofolio()
	var s: VBoxContainer = add_card()
	s.add_child(UI.section("Statistik"))
	s.add_child(UI.row("Peringkat", "#%d" % G.my_rank()))
	s.add_child(UI.row("Hari bermain", "%d" % G.day))
	s.add_child(UI.row("Total aset", G.rp_short(G.total_assets())))
	s.add_child(UI.row("Lahan", "%d / %d" % [G.owned_count(), D.PLOTS.size()]))
	s.add_child(UI.row("Penghuni", "%d" % G.occupied_count()))
	s.add_child(UI.row("Total sewa diambil", "%d kali" % int(G.stats["collected"])))
	s.add_child(UI.row("Pemasukan total", G.rp_short(int(G.stats["income"]))))
	s.add_child(UI.row("Diamond", "%d" % G.diamonds))
	var r: VBoxContainer = add_card()
	r.add_child(UI.row("Reputasi", "%d / 100" % int(G.reputation)))
	r.add_child(UI.bar(G.reputation / 100.0, UI.GREEN, 16))
	var sv: Button = UI.button("Simpan Permainan", 22, true, Vector2(0, 56))
	sv.pressed.connect(func() -> void:
		request.emit("save", "")
		close())
	content.add_child(sv)


# ------------------------------------------------------------ Portofolio juragan
func _portofolio() -> void:
	var Biz: GDScript = preload("res://scripts/biz.gd")
	var prop: int = G.building_value()
	var usaha: int = int(Biz.asset_value())
	var inv: int = G.invest_value()
	var debt: int = 0
	for l in G.loans:
		debt += G.loan_remaining(l)
	var net: int = G.money + int(G.pending) + prop + usaha + inv - debt
	var c: VBoxContainer = add_card(Color("e8f6ff"))
	c.add_child(UI.section("Portofolio & kekayaan"))
	c.add_child(UI.row("Kekayaan bersih", G.rp(net), UI.MUTED, UI.DEEP if net >= 0 else UI.RED, 24))
	c.add_child(UI.row("Uang tunai", G.rp(G.money)))
	c.add_child(UI.row("Pendapatan menunggu", G.rp(int(G.pending))))
	c.add_child(UI.row("Properti (lahan & bangunan)", G.rp(prop)))
	c.add_child(UI.row("Usaha (kios)", G.rp(usaha)))
	c.add_child(UI.row("Investasi", G.rp(inv)))
	c.add_child(UI.row("Diamond", "%d" % G.diamonds))
	c.add_child(UI.row("Total pinjaman", "-" + G.rp(debt), UI.MUTED, UI.RED if debt > 0 else UI.INK))
	var iv: VBoxContainer = add_card()
	iv.add_child(UI.section("Investasi"))
	var any: bool = false
	for d in D.INVEST:
		var id: String = String(d["id"])
		if G.hold_units(id) <= 0.0:
			continue
		any = true
		var val: int = int(G.hold_value(id))
		var pl: int = val - int(G.hold_cost(id))
		iv.add_child(UI.row(String(d["name"]), "%s  (%s%s)" % [G.rp_short(val), "+" if pl >= 0 else "-", G.rp_short(absi(pl))], UI.MUTED, UI.GREEN if pl >= 0 else UI.RED, 18))
	if not any:
		iv.add_child(UI.label("Belum ada investasi.", 17, UI.MUTED))
	var pr: VBoxContainer = add_card()
	pr.add_child(UI.section("Properti"))
	for p in D.PLOTS:
		var pid: String = String(p["id"])
		var st: Dictionary = G.plots[pid]
		if not bool(st["owned"]):
			continue
		var tier: int = int(st["tier"])
		pr.add_child(UI.row("Lahan %s" % pid, String(D.TIERS[tier]["name"]) if tier > 0 else "Lahan kosong", UI.MUTED, UI.INK, 18))
	for i in Biz.N_KIOS:
		var k: Dictionary = G.kios[i]
		if bool(k["built"]):
			var lab: String = "kosong"
			if String(k["biz"]) != "":
				lab = "%s (%s)" % [Biz.tname(String(k["biz"])), "sendiri" if String(k["mode"]) == "own" else "disewakan"]
			pr.add_child(UI.row("Kios %d" % (i + 1), lab, UI.MUTED, UI.INK, 18))
	if G.warung_level > 0:
		pr.add_child(UI.row("Warung", String(D.WARUNG_LEVELS[G.warung_level - 1]["name"]), UI.MUTED, UI.INK, 18))
	var kc: VBoxContainer = add_card()
	var inc: int = 0
	var out: int = 0
	for e in G.ledger:
		if int(e["d"]) > G.day - G.MONTH_DAYS:
			if String(e["k"]) == "in":
				inc += int(e["a"])
			else:
				out += int(e["a"])
	kc.add_child(UI.section("Keuangan 30 hari terakhir"))
	kc.add_child(UI.row("Pemasukan", "+" + G.rp_short(inc), UI.MUTED, UI.GREEN))
	kc.add_child(UI.row("Pengeluaran", "-" + G.rp_short(out), UI.MUTED, UI.RED))
	kc.add_child(UI.row("Pendapatan harian (est.)", G.rp_short(G.income_per_day())))
	kc.add_child(UI.row("Usaha dari kios", "%s/hari + sewa %s/bln" % [G.rp_short(int(Biz.own_rate())), G.rp_short(int(Biz.rent_month()))], UI.MUTED, UI.INK, 17))
	var bk: Button = UI.button("Buka Buku Keuangan", 20, true, Vector2(0, 50))
	bk.pressed.connect(func() -> void:
		request.emit("go", "buku")
		close())
	kc.add_child(bk)


# ---------------------------------------------------------------- Iuran RT & preman
func _iuran() -> void:
	var c: VBoxContainer = add_card()
	c.add_child(UI.section("Iuran RT / kampung (tiap bulan)"))
	var lst: Array = Kos.iuran_list()
	if lst.is_empty():
		c.add_child(UI.label("Belum ada bangunan. Iuran mulai ditagih setelah kontrakan berdiri.", 18, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for it in lst:
		c.add_child(UI.row(String(it["name"]), "-" + G.rp(int(it["amt"])), UI.INK, UI.RED))
		c.add_child(UI.label(String(it["note"]), 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var se: Dictionary = Kos.seasonal(Kos.month_of_year(false))
	var nxt: String = "Bulan ini: tidak ada iuran musiman."
	if not se.is_empty():
		nxt = "Bulan ini ada: %s (%s) - ditagih akhir bulan." % [String(se["name"]), G.rp(int(se["amt"]))]
	c.add_child(UI.label(nxt, 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	c.add_child(UI.label("Iuran musiman: THR/Lebaran (bulan 4), 17-an (bulan 8), tahun baru (bulan 12).", 15, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var p: VBoxContainer = add_card()
	p.add_child(UI.section("Jatah preman / uang keamanan"))
	if not Kos.preman_active():
		var why: String = "Sedang aman (laporan polisi berhasil)." if G.day < G.preman_free_until else "Belum ada yang mengincar. Preman muncul setelah usahamu berkembang."
		p.add_child(UI.label(why, 17, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	else:
		p.add_child(UI.row("Permintaan jatah", G.rp(Kos.preman_demand()) + " / bln", UI.INK, UI.RED))
		p.add_child(UI.row("Tingkat panas", "%d" % G.preman_heat, UI.MUTED, UI.INK))
		p.add_child(UI.label("Bayar: aman tapi rutin. Tolak: gratis, tetapi berisiko perusakan, teror penghuni, atau warung dikuras. Satpam mengurangi jatah dan risikonya.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		var b1: Button = UI.button("Kebijakan: BAYAR" if G.preman_policy == "bayar" else "Kebijakan: TOLAK", 20, G.preman_policy == "bayar", Vector2(0, 52))
		b1.pressed.connect(func() -> void:
			Kos.set_policy("tolak" if G.preman_policy == "bayar" else "bayar")
			refill())
		p.add_child(b1)
		var b2: Button = UI.button("Nego (Rp 300rb)", 20, false, Vector2(0, 52))
		b2.pressed.connect(func() -> void:
			G.toast.emit(Kos.nego())
			refill())
		p.add_child(b2)
		var b3: Button = UI.button("Lapor polisi", 20, false, Vector2(0, 52))
		b3.pressed.connect(func() -> void:
			G.toast.emit(Kos.report_police())
			refill())
		p.add_child(b3)
	var h: VBoxContainer = add_card()
	h.add_child(UI.section("Kejadian terakhir"))
	if G.kos_log.is_empty():
		h.add_child(UI.label("Belum ada kejadian.", 16, UI.MUTED))
	for e in G.kos_log:
		h.add_child(UI.label("Hari %d: %s" % [int(e["d"]), String(e["t"])], 16, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))


# ---------------------------------------------------------------- Satpam
func _satpam() -> void:
	var c: VBoxContainer = add_card()
	c.add_child(UI.section("Petugas keamanan"))
	c.add_child(UI.label("Jumlah satpam mengikuti wilayah yang kamu miliki (blok bangunan + Pasar Kampung). Gaji %s per orang per bulan dipotong otomatis." % G.rp(Kos.SALARY), 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	c.add_child(UI.row("Wilayah dijaga", "%d" % Kos.zones().size(), UI.MUTED, UI.INK))
	c.add_child(UI.row("Jumlah satpam", "%d orang" % Kos.guard_count(), UI.MUTED, UI.INK))
	c.add_child(UI.row("Gaji total", "-" + G.rp(Kos.guard_cost()) + " / bln", UI.MUTED, UI.RED))
	c.add_child(UI.row("Skor keamanan", "%d%%" % int(Kos.score() * 100.0), UI.MUTED, UI.GREEN))
	c.add_child(UI.bar(Kos.score(), UI.GREEN, 16))
	for lv in 3:
		var b: Button = UI.button("%s%s" % [String(Kos.SEC_NAMES[lv]), "  (aktif)" if G.security_lvl == lv else ""], 18, G.security_lvl == lv, Vector2(0, 50))
		b.pressed.connect(func() -> void:
			G.security_lvl = lv
			G.security_manual = true
			G.mark()
			refill())
		c.add_child(b)
	var r: VBoxContainer = add_card()
	r.add_child(UI.section("Daftar jaga"))
	var ro: Array = Kos.roster()
	if ro.is_empty():
		r.add_child(UI.label("Tidak ada satpam bertugas.", 16, UI.MUTED))
	for g in ro:
		r.add_child(UI.row("%s (%s, %s)" % [String(g["name"]), String(g["zone"]), String(g["shift"])], String(g["task"]), UI.INK, UI.GREEN if bool(g["on"]) else UI.MUTED, 15))
