extends "res://scripts/modal.gd"
## Status pekerja: siapa mengerjakan apa.


func _ready() -> void:
	start("PEKERJA", Vector2(660, 960))
	G.changed.connect(_tick)


var _acc: float = 0.0


func _process(d: float) -> void:
	_acc += d
	if _acc > 2.0:
		_acc = 0.0
		refill()


func _tick() -> void:
	pass


func _fill() -> void:
	var ros: Array = G.worker_roster()
	var busy: int = 0
	for w in ros:
		if bool(w["busy"]):
			busy += 1
	var top: VBoxContainer = add_card(Color("e8f6ff"))
	top.add_child(UI.row("Pekerja", "%d  (sibuk %d, siaga %d)" % [ros.size(), busy, ros.size() - busy], UI.MUTED, UI.DEEP, 24))
	top.add_child(UI.label("Jumlah pekerja menentukan berapa bangunan yang bisa dibangun sekaligus.", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for w in ros:
		var c: VBoxContainer = add_card(Color("fff8dc") if bool(w["busy"]) else Color("ffffff"))
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		c.add_child(h)
		h.add_child(UI.icon("worker", 44))
		var v: VBoxContainer = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(UI.label(String(w["name"]), 24, UI.INK))
		v.add_child(UI.label("SIBUK" if bool(w["busy"]) else "SIAGA", 16, UI.ORANGE if bool(w["busy"]) else UI.GREEN))
		h.add_child(v)
		c.add_child(UI.label(String(w["task"]), 18, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		if bool(w["busy"]):
			c.add_child(UI.bar(float(w["ratio"]), UI.SKY, 16))
			c.add_child(UI.label("Selesai %d%%, sisa %s" % [int(float(w["ratio"]) * 100.0), time_str(float(w["left"]))], 16, UI.MUTED))
	var b: Button = UI.button("Tambah Pekerja di Toko", 22, true, Vector2(0, 58))
	b.disabled = G.workers_total >= G.MAX_WORKERS
	b.pressed.connect(func() -> void:
		request.emit("go", "toko_barang")
		close())
	content.add_child(b)
