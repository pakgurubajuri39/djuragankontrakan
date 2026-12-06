extends SceneTree
func _initialize() -> void:
	await process_frame
	var m: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	for i in 10:
		await process_frame
	var g: Node = root.get_node("G")
	g.new_game("Budi", "Kos")
	m.goto("world")
	for i in 30:
		await process_frame
	var Biz: GDScript = load("res://scripts/biz.gd")
	var Kos: GDScript = load("res://scripts/kos.gd")
	g.money = 900000000
	g.level = 30
	for id in ["A2", "A3"]:
		g.plots[id]["owned"] = true
		g.plots[id]["tier"] = 2
		g.plots[id]["units"] = ["", "", "", "", "", ""]
	g.plots["A1"]["tier"] = 3
	g.plots["A1"]["owned"] = true
	print("tiers ok iuran=", Kos.iuran_month(), " zones=", Kos.zones(), " bills=", g.bills_breakdown())
	# fasilitas
	print("expect A1=", Kos.expect("A1"), " gap=", Kos.gap("A1"), " sat=", Kos.amen_sat("A1"))
	print("buy wifi A1=", Kos.buy("A1", "wifi"), " ac(tier2)=", Kos.buy("A1", "ac"), " lift=", Kos.buy("A1", "lift"), " wifi on tier0 plot?", Kos.block_reason("A2", Kos.amen_def("lift")))
	# booking bentrok
	g.offers = [{"id": "syuting_sinetron", "start": g.day + 4}, {"id": "syuting_iklan", "start": g.day + 4}, {"id": "prewed", "start": g.day + 9}]
	var r1: Dictionary = Biz.book(0, 1)
	print("book1=", r1)
	print("conflict iklan=", Biz.conflict("syuting_iklan", 0, g.day + 4), " prewed=", Biz.conflict("prewed", 0, g.day + 9))
	print("book iklan=", Biz.book(0, 0))
	# jalankan hari
	var tmoney: int = g.money
	for i in 12:
		g.day += 1
		g._new_day()
	print("log=", g.job_log.size(), " bookings=", g.bookings.size(), " offers=", g.offers.size())
	# akhir bulan
	for i in 2:
		g._month_end()
	print("security_lvl=", g.security_lvl, " guards=", Kos.guard_count(), " kos_log=", g.kos_log.size(), " preman=", Kos.preman_active(), " demand=", Kos.preman_demand())
	print("nego=", Kos.nego(), " lapor=", Kos.report_police())
	# misi
	g.missions = [{"id": "collect", "prog": 3, "claimed": false, "target": 3}]
	print("claim=", g.claim_mission(0, "d"), " list=", g.missions.size(), " claimable=", g.missions_claimable())
	# simpan/muat
	var d: Dictionary = JSON.parse_string(JSON.stringify(g.to_dict()))
	g.from_dict(d)
	print("reload amen=", g.amen, " sec=", g.security_lvl, " bookings=", g.bookings.size())
	# UI panels
	for k in 6:
		var p: Control = load("res://scripts/panel_kontrakan.gd").new()
		p.call("setup", k)
		m.current.add_child(p)
		for i in 3:
			await process_frame
		if k == 4 or k == 3:
			root.get_viewport().get_texture().get_image().save_png("/tmp/kos_%d.png" % k)
		p.queue_free()
	var pw: Control = load("res://scripts/panel_warung.gd").new()
	pw.call("setup", 2, -1)
	m.current.add_child(pw)
	for i in 3:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/pel.png")
	var pl: Control = load("res://scripts/panel_lahan.gd").new()
	pl.call("setup", "A1")
	m.current.add_child(pl)
	for i in 3:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/lahan.png")
	var pm: Control = load("res://scripts/panel_misi.gd").new()
	m.current.add_child(pm)
	for i in 3:
		await process_frame
	print("UI OK")
	quit()
