extends "res://scripts/modal.gd"
## Toko: beli Diamond dengan token, tukar Diamond <-> uang, dan barang.

const Tokens = preload("res://scripts/tokens.gd")
const D = preload("res://scripts/data.gd")
var tab: int = 0
var _tabs_built: bool = false
var _code: String = ""
var _pack: int = 0
var _msg: String = ""
var _msg_ok: bool = true


func setup(t: int) -> void:
	tab = t


func _ready() -> void:
	start("TOKO", Vector2(660, 1000))


func _fill() -> void:
	if not _tabs_built:
		_tabs_built = true
		set_tabs(["Diamond", "Tukar", "Barang"], tab, Callable(self, "_retab"))
	var top: VBoxContainer = add_card(Color("e8f6ff"))
	top.add_child(UI.row("Diamond", str(G.diamonds), UI.MUTED, UI.DEEP, 26))
	top.add_child(UI.row("Saldo tunai", G.rp(G.money)))
	match tab:
		0:
			_pack_tab()
		1:
			_swap_tab()
		_:
			_goods_tab()


func _retab(i: int) -> void:
	tab = i
	_pack = 0
	_msg = ""
	set_tabs(["Diamond", "Tukar", "Barang"], tab, Callable(self, "_retab"))
	refill()


# ------------------------------------------------------------ Beli Diamond (token)
func _pack_tab() -> void:
	if _pack > 0:
		_token_form()
		return
	note("Pilih paket Diamond. Pembelian memerlukan TOKEN DIAMOND yang kamu dapat di luar permainan (catatan token). Begitu kode dimasukkan, Diamond otomatis bertambah.")
	for n in D.DIAMOND_PACKS:
		var c: PanelContainer = UI.card(Color("ffffff"), 16, 10)
		content.add_child(c)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		c.add_child(h)
		h.add_child(UI.icon("gem", 54))
		var v: VBoxContainer = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(UI.label("%d Diamond" % int(n), 26, UI.INK))
		v.add_child(UI.label("Senilai %s di permainan" % G.rp_short(int(n) * G.diamond_sell_rate()), 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(v)
		var b: Button = UI.button("BELI", 22, true, Vector2(120, 56))
		var nn: int = int(n)
		b.pressed.connect(func() -> void:
			_pack = nn
			_code = ""
			_msg = ""
			refill())
		h.add_child(b)
	var g: VBoxContainer = add_card(Color("fff8dc"))
	g.add_child(UI.label("Belum punya token?", 20, UI.DEEP))
	g.add_child(UI.label("Token dibuat terpisah oleh Pak GuruAI Studio. Satu token hanya bisa dipakai satu kali.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))


func _token_form() -> void:
	var c: VBoxContainer = add_card(Color("ffffff"))
	c.add_child(UI.label("Paket %d Diamond" % _pack, 28, UI.DEEP))
	c.add_child(UI.label("Masukkan token. Contoh: DJK-%03d-ABCD-1234" % _pack, 18, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var fld: Control = text_field(_code, "Ketuk untuk mengisi token", 18, "token", func(t: String) -> void: _code = t, 26, "MASUKKAN TOKEN")
	c.add_child(fld)
	if _msg != "":
		c.add_child(UI.label(_msg, 20, UI.GREEN if _msg_ok else UI.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var ok: Button = UI.button("TUKAR TOKEN", 24, true, Vector2(0, 62))
	ok.pressed.connect(func() -> void:
		var r: Dictionary = Tokens.redeem(_code, _pack)
		_msg = String(r["msg"])
		_msg_ok = bool(r["ok"])
		if _msg_ok:
			G.toast.emit(_msg)
			_code = ""
			_pack = 0
		else:
			G.sfx("bad")
		refill())
	c.add_child(ok)
	var back: Button = UI.button("Kembali", 20, false, Vector2(0, 52))
	back.pressed.connect(func() -> void:
		_pack = 0
		_msg = ""
		refill())
	c.add_child(back)


# ------------------------------------------------------------ Konversi
func _swap_tab() -> void:
	var sr: int = G.diamond_sell_rate()
	var br: int = G.diamond_buy_rate()
	var r: VBoxContainer = add_card(Color("fff8dc"))
	r.add_child(UI.section("Kurs hari ini (Level %d)" % G.level))
	r.add_child(UI.row("1 Diamond dijual", G.rp(sr), UI.MUTED, UI.GREEN))
	r.add_child(UI.row("1 Diamond dibeli", G.rp(br), UI.MUTED, UI.RED))
	r.add_child(UI.label("Kurs jual naik 10%% tiap level. Beli dengan uang lebih mahal daripada harga jual, jadi Diamond paling untung dipakai sebagai modal saat darurat.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var s: VBoxContainer = add_card()
	s.add_child(UI.section("Tukar Diamond jadi uang"))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	s.add_child(h)
	for n in [1, 5, 10, 50]:
		var nn: int = int(n)
		var b: Button = UI.button("%d\n%s" % [nn, G.rp_short(nn * sr)], 17, true, Vector2(0, 64))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = G.diamonds < nn
		b.pressed.connect(func() -> void:
			G.sell_diamonds(nn)
			refill())
		h.add_child(b)
	var all: Button = UI.button("Tukar semua (%d Diamond)" % G.diamonds, 20, false, Vector2(0, 52))
	all.disabled = G.diamonds <= 0
	all.pressed.connect(func() -> void:
		G.sell_diamonds(G.diamonds)
		refill())
	s.add_child(all)
	var u: VBoxContainer = add_card()
	u.add_child(UI.section("Beli Diamond dengan uang"))
	var h2: HBoxContainer = HBoxContainer.new()
	h2.add_theme_constant_override("separation", 6)
	u.add_child(h2)
	for n2 in [1, 5, 10]:
		var m: int = int(n2)
		var b2: Button = UI.button("%d\n%s" % [m, G.rp_short(m * br)], 17, true, Vector2(0, 64))
		b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b2.disabled = G.money < m * br
		b2.pressed.connect(func() -> void:
			G.buy_diamonds_cash(m)
			refill())
		h2.add_child(b2)


# ------------------------------------------------------------ Barang
func _goods_tab() -> void:
	_item("bolt", "Bonus Pendapatan 2x", "Pendapatan 2x lipat selama 1 hari permainan.", "%d Diamond" % G.BONUS_GEM, G.diamonds >= G.BONUS_GEM, func() -> void: G.activate_bonus())
	_item("worker", "Pekerja Tambahan", "Bangun lebih dari satu kontrakan sekaligus. (%d/%d)" % [G.workers_total, G.MAX_WORKERS], "%d Diamond" % G.WORKER_GEM, G.diamonds >= G.WORKER_GEM and G.workers_total < G.MAX_WORKERS, func() -> void: G.buy_worker())
	_item("gift", "Hadiah Harian", "1 Diamond + Rp 500.000 setiap hari.", "GRATIS", G.gift_day != G.day, func() -> void: G.claim_gift())
	_item("tip", "Tambah Kotak Tips", "Simpan lebih banyak tip dari penghuni. (maks %d)" % G.tips_max, "%s" % G.rp_short(10000000 * G.tips_max), G.tips_max < 5 and G.money >= 10000000 * G.tips_max, func() -> void:
		var cost: int = 10000000 * G.tips_max
		if G.spend(cost, "Tambah kotak tips"):
			G.tips_max += 1
			G.sfx("good"))


func _item(ic: String, title: String, desc: String, price: String, enabled: bool, cb: Callable) -> void:
	var c: PanelContainer = UI.card(Color("ffffff"), 16, 10)
	content.add_child(c)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	c.add_child(h)
	h.add_child(UI.icon(ic, 54))
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UI.label(title, 22, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UI.label(desc, 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	var b: Button = UI.button(price, 18, true, Vector2(150, 56))
	b.disabled = not enabled
	b.pressed.connect(func() -> void:
		cb.call()
		refill())
	h.add_child(b)
