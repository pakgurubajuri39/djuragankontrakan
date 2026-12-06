extends SceneTree
# Uji ekonomi + drama headless: godot --headless --path . -s tests/sim.gd

func _initialize() -> void:
	var g: Node = root.get_node("G")
	g.in_game = true
	g.new_game("Tester")
	var t: float = 0.0
	var next_log: float = 900.0
	var resolved: int = 0
	var evs: Dictionary = {}
	while t < 6.0 * 3600.0:
		g.tick(0.5)
		t += 0.5
		if int(t * 2) % 16 == 0:
			if g.pending > 1.0:
				g.collect_income()
			var em: Array = g.empty_units()
			while not em.is_empty() and not g.candidates.is_empty():
				var e: Dictionary = em.pop_front()
				g.accept_candidate(0, e["plot"], e["unit"])
			for p in g.D.PLOTS:
				var id: String = p["id"]
				var pl: Dictionary = g.plots[id]
				if not pl["owned"] and not g.plot_locked(id) and g.money > int(p["price"]) + 25000000:
					g.buy_plot(id)
				elif pl["owned"] and pl["build_left"] <= 0.0 and pl["tier"] < 3:
					var nt: int = int(pl["tier"]) + 1
					if g.build_block_reason(id, nt) == "":
						g.start_build(id, nt)
			for m in g.open_messages():
				var ev: Dictionary = g.D.event_def(m["ev"])
				var r: Dictionary = g.resolve_message(m["id"], randi() % (ev["options"] as Array).size())
				if not r.is_empty():
					resolved += 1
					evs[m["ev"]] = int(evs.get(m["ev"], 0)) + 1
			if g.tips > 0:
				g.claim_tip()
			for i in g.missions.size():
				g.claim_mission(i)
			for f in g.D.FACILITIES:
				if g.level >= int(f["lvl"]) and g.money > int(f["cost"]) * 3:
					g.buy_facility(f["id"])
			if g.warung_level == 0 and g.money > 60000000:
				g.buy_warung()
			elif g.warung_level > 0 and g.warung_level < 3 and g.money > 200000000:
				g.upgrade_warung()
			if g.money > 30000000 and g.loans.is_empty() and g.level >= 1 and randf() < 0.01:
				g.take_loan("kecil")
			if g.level >= 3 and g.money > 120000000 and randf() < 0.01:
				g.invest_buy("deposito", 20000000)
			if g.money > 500000000 and randf() < 0.01:
				g.buy_branch("jogja")
		if t >= next_log:
			next_log += 900.0
			print("t=%dmin day=%d lvl=%d money=%s inc/day=%s assets=%s ten=%d/%d sat=%d rep=%d rank=%d" % [int(t / 60), g.day, g.level, g.rp_short(g.money), g.rp_short(g.income_per_day()), g.rp_short(g.total_assets()), g.tenants.size(), g.total_units(), int(g.avg_satisfaction()), int(g.reputation), g.my_rank()])
	print("events resolved=", resolved, " ", evs)
	var back: Variant = JSON.parse_string(JSON.stringify(g.to_dict()))
	g.from_dict(back)
	print("reload ok level=", g.level, " money=", g.money, " tenants=", g.tenants.size(), " plots owned=", g.owned_count())
	quit()
