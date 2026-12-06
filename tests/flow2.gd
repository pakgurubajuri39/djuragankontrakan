extends SceneTree
var prefix: String = "/tmp/p"

func _shot(name: String) -> void:
	for i in 8:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("%s_%s.png" % [prefix, name])
	print("shot ", name)

func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		prefix = args[0]
	await process_frame
	var m: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	for i in 10:
		await process_frame
	var g: Node = root.get_node("G")
	g.touch_mode = true
	m.call("goto", "title")
	await _shot("title")
	g.new_game("Budi", "Kos Mawar")
	m.goto("world")
	for i in 60:
		await process_frame
	var w: Node = m.current
	g.money = 800000000
	g.level = 5
	for k in 4:
		g.day += 1
		g._new_day()
	g.add_message("ultah", [g.tenants.keys()[0]])
	for t in ["_kontrakan:0", "_kontrakan:1", "_kontrakan:2", "_kontrakan:3", "_tips:0", "_tips:1", "_keuangan:1", "_keuangan:2", "_keuangan:3", "_keuangan:4"]:
		var p: PackedStringArray = t.split(":")
		w.call(p[0], int(p[1]))
		await _shot(t.replace(":", "_"))
	w._on_action("workers")
	await _shot("pekerja")
	w._on_action("misi")
	await _shot("misi")
	w._on_request("ngobrol", String(g.tenants.keys()[0]))
	await _shot("ngobrol")
	var res: Dictionary = g.talk_to(String(g.tenants.keys()[0]), "ngopi")
	print("talk ", res)
	w._go("ngobrol")
	await _shot("pesan_ngobrol")
	w._on_action("toko")
	await _shot("toko")
	# token
	var T: GDScript = load("res://scripts/tokens.gd")
	var before: int = g.diamonds
	var serial: String = "ABCD"
	var chk: String = ("%s|%d|%s" % [T.SALT, 10, serial]).sha256_text().substr(0, 4).to_upper()
	var code: String = "DJK-010-%s-%s" % [serial, chk]
	print("redeem1 ", T.redeem(code, 10), " dia ", before, "->", g.diamonds)
	print("redeem2 ", T.redeem(code, 10))
	print("bad ", T.redeem("DJK-010-ABCD-0000", 10))
	print("sell ", g.sell_diamonds(2), " ", g.money)
	print("invest ", g.invest_buy("btc", 10000000), g.invest_value())
	print("pinjol ", g.take_loan("pj_kilat"), g.loans.size())
	g.set_registration(false)
	print("reg ", g.registration_open, g.candidates.size())
	w._open(load("res://scripts/panel_penghuni.gd").new(), 1)
	await _shot("penghuni_closed")
	g.set_registration(true)
	m.call("goto", "title")
	for i in 20:
		await process_frame
	var tt: Node = m.current
	tt.call("_ask_name")
	await _shot("namemodal")
	quit()
