extends "res://scripts/modal.gd"
## Seleksi calon penghuni.

const D = preload("res://scripts/data.gd")
var _choosing: int = -1


func _ready() -> void:
	start("CALON PENGHUNI", Vector2(660, 1040))
	G.changed.connect(_on_changed)


func _on_changed() -> void:
	pass


func _fill() -> void:
	if _choosing >= 0:
		_fill_choose()
		return
	var rg: Button = UI.button("Pendaftaran: BUKA (ketuk untuk menutup)" if G.registration_open else "Pendaftaran: TUTUP (ketuk untuk membuka)", 20, G.registration_open, Vector2(0, 54))
	rg.pressed.connect(func() -> void:
		G.set_registration(not G.registration_open)
		refill())
	content.add_child(rg)
	if not G.registration_open:
		note("Pendaftaran ditutup. Tidak ada calon penghuni baru yang datang. Buka kembali bila ada unit kosong yang ingin diisi.", UI.RED)
		return
	var empties: Array = G.empty_units()
	if empties.is_empty():
		note("Semua unit sudah terisi. Beli lahan lalu bangun kontrakan baru, atau upgrade ke tier lebih tinggi.", UI.DEEP)
		return
	note("Unit kosong: %d. Pilih penghuni dengan bijak: sifat aslinya tersembunyi sampai kamu cek latar belakang atau mengenalnya selama seminggu." % empties.size())
	for i in G.candidates.size():
		_card(i)
	if G.candidates.is_empty():
		note("Belum ada calon penghuni baru. Coba lagi besok.", UI.MUTED)


func _card(i: int) -> void:
	var c0: Dictionary = G.candidates[i]
	var c: VBoxContainer = add_card()
	var tier: int = int(c0["tier"])
	c.add_child(UI.label(String(c0["name"]), 26, UI.INK))
	c.add_child(UI.label("%s, keluarga %d orang" % [String(c0["job"]), int(c0["fam"])], 20, UI.MUTED))
	c.add_child(UI.row("Budget sewa", "%s/bln" % G.rp_short(int(c0["budget"])), UI.MUTED, UI.INK, 20))
	c.add_child(UI.row("Cocok untuk", String(D.TIERS[tier]["name"]), UI.MUTED, UI.INK, 20))
	if bool(c0["revealed"]):
		var names: Array = []
		for k in c0["traits"]:
			var tr: Dictionary = D.TRAITS[String(k)]
			names.append(String(tr["name"]))
		var good: bool = true
		for k in c0["traits"]:
			if not bool(D.TRAITS[String(k)]["good"]):
				good = false
		c.add_child(UI.row("Sifat", ", ".join(names), UI.MUTED, UI.GREEN if good else UI.RED, 20))
	else:
		var hint: String = String(D.TRAITS[String(c0["traits"][0])]["hint"])
		c.add_child(UI.label("Kesan pertama: %s" % hint, 18, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	c.add_child(h)
	var chk: Button = UI.button("Cek Latar\n%s" % G.rp_short(D.BACKGROUND_CHECK_COST), 16, false, Vector2(0, 62))
	chk.disabled = bool(c0["revealed"])
	chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chk.pressed.connect(func() -> void:
		if G.background_check(i):
			refill())
	h.add_child(chk)
	var rej: Button = UI.color_button("Tolak", UI.RED, 20, Vector2(0, 62))
	rej.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rej.pressed.connect(func() -> void:
		G.reject_candidate(i)
		refill())
	h.add_child(rej)
	var ok: Button = UI.button("TERIMA", 22, true, Vector2(0, 62))
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.pressed.connect(func() -> void: _accept(i))
	h.add_child(ok)


func _accept(i: int) -> void:
	var empties: Array = G.empty_units()
	if empties.is_empty():
		return
	var plots_with: Dictionary = {}
	for e in empties:
		plots_with[String(e["plot"])] = true
	if plots_with.size() == 1:
		var e0: Dictionary = empties[0]
		G.accept_candidate(i, String(e0["plot"]), int(e0["unit"]))
		refill()
	else:
		_choosing = i
		refill()


func _fill_choose() -> void:
	set_title("PILIH KAVLING")
	note("Tempatkan %s di kavling mana?" % String((G.candidates[_choosing] as Dictionary)["name"]))
	var counts: Dictionary = {}
	var first: Dictionary = {}
	for e in G.empty_units():
		var pid: String = String(e["plot"])
		counts[pid] = int(counts.get(pid, 0)) + 1
		if not first.has(pid):
			first[pid] = int(e["unit"])
	for pid in counts:
		var tier: int = int((G.plots[pid] as Dictionary)["tier"])
		var b: Button = UI.button("%s  %s  (%d kosong)" % [pid, String(D.TIERS[tier]["name"]), int(counts[pid])], 24, true, Vector2(0, 64))
		var idx: int = _choosing
		b.pressed.connect(func() -> void:
			G.accept_candidate(idx, String(pid), int(first[pid]))
			_choosing = -1
			set_title("CALON PENGHUNI")
			refill())
		content.add_child(b)
	var cancel: Button = UI.button("Batal", 22, false)
	cancel.pressed.connect(func() -> void:
		_choosing = -1
		set_title("CALON PENGHUNI")
		refill())
	content.add_child(cancel)
