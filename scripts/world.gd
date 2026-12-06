extends Control
## Pengendali permainan: dunia 3D, HUD, panel, drama, interior, simpan otomatis.

const Scene3D = preload("res://scripts/scene3d.gd")
const Hud = preload("res://scripts/hud.gd")
const Interior = preload("res://scripts/interior3d.gd")
const PanelLahan = preload("res://scripts/panel_lahan.gd")
const PanelPenghuni = preload("res://scripts/panel_penghuni.gd")
const PanelKeuangan = preload("res://scripts/panel_keuangan.gd")
const PanelAset = preload("res://scripts/panel_aset.gd")
const PanelPeringkat = preload("res://scripts/panel_peringkat.gd")
const PanelMisi = preload("res://scripts/panel_misi.gd")
const PanelToko = preload("res://scripts/panel_toko.gd")
const PanelWarung = preload("res://scripts/panel_warung.gd")
const PanelMenu = preload("res://scripts/panel_menu.gd")
const PanelSettings = preload("res://scripts/panel_settings.gd")
const PanelSlots = preload("res://scripts/panel_slots.gd")
const PanelGuide = preload("res://scripts/panel_guide.gd")
const PanelUnit = preload("res://scripts/panel_unit.gd")
const PanelKontrakan = preload("res://scripts/panel_kontrakan.gd")
const PanelPekerja = preload("res://scripts/panel_pekerja.gd")
const PanelTips = preload("res://scripts/panel_tips.gd")
const PanelNgobrol = preload("res://scripts/panel_ngobrol.gd")
const PanelHias = preload("res://scripts/panel_hias.gd")
const ChatUI = preload("res://scripts/chat_ui.gd")
const DialogUI = preload("res://scripts/dialog_ui.gd")
const UI = preload("res://scripts/ui_kit.gd")

var scene: Node3D
var hud: Control
var overlay: Control
var _interior: Node3D = null
var _hias: Control = null
var _dialog_open: bool = false
var _save_t: float = 0.0


func setup(_data: Dictionary) -> void:
	pass


func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # agar sentuhan (geser/cubit) sampai ke kamera 3D
	_fit()
	get_viewport().size_changed.connect(_fit)
	G.in_game = true
	G.paused = false
	scene = Scene3D.new()
	add_child(scene)
	scene.setup()
	hud = Hud.new()
	add_child(hud)
	hud.action.connect(_on_action)
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	scene.plot_tapped.connect(_on_plot)
	scene.warung_tapped.connect(func() -> void:
		scene.select_warung()
		_open(PanelWarung.new(), 0))
	scene.kios_tapped.connect(func(i: int) -> void:
		var pw: Control = PanelWarung.new()
		pw.call("setup", 1, i)
		_open(pw, 0))
	scene.gate_tapped.connect(func() -> void: G.toast.emit("Jembatan terkunci. Butuh Level %d." % scene.D.BRIDGE_LEVEL))
	scene.empty_tapped.connect(func() -> void: scene.select_plot(""))
	G.popup_message.connect(_on_popup)
	G.game_event.connect(_on_game_event)
	G.web_ready()
	if G.tutorial_pending:
		G.tutorial_pending = false
		_open(PanelGuide.new(), 0)
	elif not G.tutorial_done:
		G.tutorial_done = true


func _process(delta: float) -> void:
	G.tick(delta)
	G.update_ambience(delta, _interior != null, true)
	_save_t += delta
	if _save_t > 90.0:
		_save_t = 0.0
		auto_save()


func auto_save() -> void:
	if G.in_game:
		G.save_slot(0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		auto_save()


func _on_game_event(ev: String) -> void:
	if ev == "NEW_DAY":
		auto_save()
	elif ev == "COLLECT":
		pass


# ------------------------------------------------------------ Panel
func _live_panels() -> Array:
	var out: Array = []
	for c in overlay.get_children():
		if not c.is_queued_for_deletion():
			out.append(c)
	return out


func close_panels() -> void:
	for c in _live_panels():
		c.queue_free()
	_nav_sync.call_deferred()


func _open(p: Control, nav: int) -> Control:
	close_panels()
	p.set_meta("nav", nav)
	overlay.add_child(p)
	if p.has_signal("request"):
		p.connect("request", _on_request)
	if p.has_signal("closed"):
		p.connect("closed", _nav_sync.call_deferred)
	hud.set_active(nav)
	return p


func _nav_sync() -> void:
	var live: Array = _live_panels()
	if live.is_empty():
		hud.set_active(0)
	else:
		hud.set_active(int((live[live.size() - 1] as Node).get_meta("nav", 0)))
	_dialog_open = false
	for c in live:
		if c.get_script() == DialogUI:
			_dialog_open = true
	G.paused = _dialog_open or _interior != null


func on_back() -> void:
	if _interior != null:
		_end_hias()
		return
	var live: Array = _live_panels()
	if not live.is_empty():
		(live[live.size() - 1] as Control).call("close")
	else:
		_open(PanelMenu.new(), 0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		on_back()
	elif event.is_action_pressed("collect") and _interior == null and _live_panels().is_empty():
		_collect()


func _on_action(act: String) -> void:
	match act:
		"collect":
			_collect()
		"tips":
			_tips(0)
		"workers":
			_open(PanelPekerja.new(), 0)
		"bonus", "gems", "toko":
			_open(PanelToko.new(), 0)
		"misi":
			_open(PanelMisi.new(), 0)
		"juragan":
			_kontrakan(5)
		"menu":
			_open(PanelMenu.new(), 0)
		"cabang":
			var pa: Control = PanelAset.new()
			pa.call("setup", 2)
			_open(pa, 3)
		"hias":
			_open(PanelUnit.new(), 0)
		"pesan", "bell":
			_open(ChatUI.new(), 0)
		"warung":
			_open(PanelWarung.new(), 0)
		"pinjaman":
			_keuangan(1)
		"investasi":
			_keuangan(2)
		"nav_kontrakan":
			scene.select_plot("")
			scene.reset_cam()
			_kontrakan(0)
		"nav_penghuni":
			_open(PanelPenghuni.new(), 1)
		"nav_peringkat":
			_open(PanelPeringkat.new(), 2)
		"nav_aset":
			var pb: Control = PanelAset.new()
			pb.call("setup", 0)
			_open(pb, 3)
		"nav_keuangan":
			_keuangan(0)


func _kontrakan(tab: int) -> void:
	var p: Control = PanelKontrakan.new()
	p.call("setup", tab)
	_open(p, 0)


func _tips(tab: int) -> void:
	var p: Control = PanelTips.new()
	p.call("setup", tab)
	_open(p, 0)


func _ngobrol(tid: String) -> void:
	var p: Control = PanelNgobrol.new()
	p.call("setup", tid)
	_open(p, 0)


func _go(name: String) -> void:
	match name:
		"peluang":
			var pw: Control = PanelWarung.new()
			pw.call("setup", 2, -1)
			_open(pw, 0)
		"satpam":
			_kontrakan(4)
		"kontrakan":
			_kontrakan(0)
		"kios":
			var pk: Control = PanelWarung.new()
			pk.call("setup", 1, -1)
			_open(pk, 0)
		"misi":
			_open(PanelMisi.new(), 0)
		"penghuni":
			_open(PanelPenghuni.new(), 1)
		"ngobrol":
			var c: Control = ChatUI.new()
			c.call("setup", 1)
			_open(c, 0)
		"aset":
			var pa: Control = PanelAset.new()
			pa.call("setup", 0)
			_open(pa, 3)
		"buku":
			_keuangan(4)
		"tips":
			_tips(0)
		"toko_barang":
			var t: Control = PanelToko.new()
			t.call("setup", 2)
			_open(t, 0)


func _keuangan(tab: int) -> void:
	var p: Control = PanelKeuangan.new()
	p.call("setup", tab)
	_open(p, 4)


func _on_request(kind: String, arg: String) -> void:
	match kind:
		"penghuni":
			_open(PanelPenghuni.new(), 1)
		"lahan":
			_open_plot(arg)
		"hias":
			_start_hias(arg)
		"pesan":
			_open(ChatUI.new(), 0)
		"ngobrol":
			_ngobrol(arg)
		"go":
			_go(arg)
		"dialog":
			_open_dialog(int(arg))
		"keuangan":
			_keuangan(int(arg))
		"aset":
			var pa: Control = PanelAset.new()
			pa.call("setup", int(arg))
			_open(pa, 3)
		"guide":
			_open(PanelGuide.new(), 0)
		"settings":
			_open(PanelSettings.new(), 0)
		"save":
			var ps: Control = PanelSlots.new()
			ps.call("setup", true)
			_open(ps, 0)
		"load_menu":
			var pl: Control = PanelSlots.new()
			pl.call("setup", false)
			_open(pl, 0)
		"load":
			if G.load_slot(int(arg)):
				G.main.goto("world")
		"title":
			auto_save()
			G.main.goto("title")


func _open_plot(id: String) -> void:
	var p: Control = PanelLahan.new()
	p.call("setup", id)
	_open(p, 0)


func _on_plot(id: String) -> void:
	scene.select_plot(id)
	scene.focus_plot(id)
	_open_plot(id)


func _open_dialog(mid: int) -> void:
	var d: Control = DialogUI.new()
	d.call("setup", mid)
	_open(d, 0)
	_dialog_open = true
	G.paused = true


func _on_popup(m: Dictionary) -> void:
	if _dialog_open or _interior != null:
		return
	_open_dialog(int(m["id"]))


# ------------------------------------------------------------ Pendapatan
func _collect() -> void:
	var amt: int = G.collect_income()
	if amt > 0:
		_float_text("+%s" % G.rp(amt))


func _float_text(text: String) -> void:
	var l: Label = UI.outlined(text, 40, Color("ffd23f"), Color("5a3a05"), 10)
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.position = Vector2(size.x * 0.5 - 140.0, size.y * 0.5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 160.0, 1.1)
	tw.tween_property(l, "modulate:a", 0.0, 1.1)
	tw.chain().tween_callback(l.queue_free)


# ------------------------------------------------------------ Hias kontrakan
func _start_hias(arg: String) -> void:
	var parts: PackedStringArray = arg.split(":")
	if parts.size() < 2 or _interior != null:
		return
	close_panels()
	scene.suspend(true)
	hud.visible = false
	_interior = Interior.new()
	_interior.call("setup", parts[0], int(parts[1]))
	add_child(_interior)
	_hias = PanelHias.new()
	_hias.call("setup", _interior)
	add_child(_hias)
	_hias.connect("done", _end_hias)
	G.paused = true


func _end_hias() -> void:
	if _interior == null:
		return
	_interior.call("commit")
	_interior.queue_free()
	_interior = null
	if _hias != null:
		_hias.queue_free()
		_hias = null
	scene.suspend(false)
	hud.visible = true
	G.paused = false
	G.mark()
