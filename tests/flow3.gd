extends SceneTree
func _shot(name: String) -> void:
	for i in 8:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/q_%s.png" % name)
func _initialize() -> void:
	await process_frame
	var m: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	for i in 10:
		await process_frame
	var g: Node = root.get_node("G")
	g.new_game("Budi", "Kos Mawar")
	m.goto("world")
	for i in 60:
		await process_frame
	var w: Node = m.current
	var Biz: GDScript = load("res://scripts/biz.gd")
	g.money = 900000000
	g.level = 10
	for i in 6:
		print("build ", i, Biz.build_slot(i))
	print("own0 ", Biz.open_own(0, "warmindo"), " own1 ", Biz.open_own(1, "warmindo"), " own2 ", Biz.open_own(2, "minimarket"))
	Biz.gen_tenants(3)
	print("tenant ", Biz.accept_tenant(3, 0), g.kios[3]["biz"])
	Biz.open_own(4, "atm")
	g.warung_level = 1
	print("rate ", Biz.own_rate(), " rent ", Biz.rent_month(), " kel ", Biz.kelontong_mult(), " ipd ", g.income_per_day())
	for d in 40:
		g.day += 1
		g._new_day()
	print("after40 stock0 ", g.kios[0]["stock"], " offers ", g.offers.size(), " money ", g.money)
	for i in 3:
		g.offers.clear()
		Biz.ensure_offers()
		for k in range(g.offers.size()):
			print("job ", g.offers[0]["id"], Biz.choose(0, 0)["text"])
			break
	var d: Dictionary = g.to_dict()
	g.from_dict(JSON.parse_string(JSON.stringify(d)))
	print("reload kios ", g.kios[0]["biz"], g.kios[3]["mode"], g.offers.size())
	await _shot("world")
	for t in [[1, -1], [1, 0], [1, 3], [1, 4], [2, -1], [0, -1]]:
		var p: Control = load("res://scripts/panel_warung.gd").new()
		p.call("setup", t[0], t[1])
		w._open(p, 0)
		await _shot("w_%d_%d" % [t[0], t[1]])
	w._kontrakan(3)
	await _shot("akun")
	w._open(load("res://scripts/panel_aset.gd").new(), 3)
	await _shot("aset")
	quit()
