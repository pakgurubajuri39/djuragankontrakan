extends RefCounted
## Gedung: fasilitas per kavling (menurut tier), keamanan (satpam otomatis), iuran RT, dan jatah preman.

const D = preload("res://scripts/data.gd")
const Biz = preload("res://scripts/biz.gd")

# ------------------------------------------------------------ Fasilitas gedung
# tier = tier minimal. cost/upkeep dasar untuk bangunan 4 unit; dikali faktor tier dan jumlah unit.
const AMEN: Array = [
	{"id": "ledeng", "name": "Sumur Bor & Pompa Air", "icon": "tools", "cost": 6000000, "up": 60000, "tier": 1, "sat": 2, "rent": 0.02, "desc": "Air lancar, tagihan stabil."},
	{"id": "wifi", "name": "WiFi Kos", "icon": "bolt", "cost": 4000000, "up": 150000, "tier": 1, "sat": 3, "rent": 0.04, "desc": "Penghuni muda sangat menyukainya."},
	{"id": "carport", "name": "Carport Motor", "icon": "building", "cost": 5000000, "up": 30000, "tier": 1, "sat": 2, "rent": 0.02, "desc": "Parkir rapi dan aman."},
	{"id": "dapur", "name": "Dapur Bersama", "icon": "shop", "cost": 8000000, "up": 80000, "tier": 1, "sat": 2, "rent": 0.03, "desc": "Masak bersama, hemat biaya hidup."},
	{"id": "mushola", "name": "Mushola Kecil", "icon": "home", "cost": 7000000, "up": 40000, "tier": 1, "sat": 2, "rent": 0.01, "rep": 1, "desc": "Tempat ibadah, menambah reputasi."},
	{"id": "km_dalam", "name": "Kamar Mandi Dalam", "icon": "home", "cost": 15000000, "up": 100000, "tier": 2, "sat": 4, "rent": 0.08, "desc": "Standar kos modern."},
	{"id": "ac", "name": "AC Tiap Unit", "icon": "bolt", "cost": 30000000, "up": 400000, "tier": 2, "sat": 5, "rent": 0.10, "desc": "Sewa naik, listrik juga naik."},
	{"id": "air_panas", "name": "Water Heater", "icon": "bolt", "cost": 18000000, "up": 200000, "tier": 2, "sat": 3, "rent": 0.05, "desc": "Mandi air hangat."},
	{"id": "cctv", "name": "CCTV", "icon": "lock", "cost": 12000000, "up": 120000, "tier": 2, "sat": 2, "rent": 0.03, "sec": 0.05, "desc": "Menambah skor keamanan."},
	{"id": "laundry_room", "name": "Ruang Laundry", "icon": "tools", "cost": 14000000, "up": 100000, "tier": 2, "sat": 3, "rent": 0.04, "desc": "Mesin cuci koin untuk penghuni."},
	{"id": "genset", "name": "Genset Cadangan", "icon": "bolt", "cost": 28000000, "up": 300000, "tier": 2, "sat": 2, "rent": 0.03, "desc": "Aman saat listrik padam."},
	{"id": "gym", "name": "Gym Mini", "icon": "trophy", "cost": 35000000, "up": 250000, "tier": 3, "sat": 4, "rent": 0.06, "desc": "Fasilitas khas hunian elit."},
	{"id": "smartlock", "name": "Smart Lock & Akses Kartu", "icon": "lock", "cost": 40000000, "up": 150000, "tier": 3, "sat": 3, "rent": 0.06, "sec": 0.05, "desc": "Keamanan modern."},
	{"id": "rooftop", "name": "Rooftop Cafe", "icon": "store", "cost": 80000000, "up": 600000, "tier": 3, "sat": 5, "rent": 0.09, "rep": 1, "desc": "Tempat nongkrong bergengsi."},
	{"id": "resepsionis", "name": "Resepsionis 24 Jam", "icon": "worker", "cost": 25000000, "up": 4000000, "tier": 3, "sat": 5, "rent": 0.10, "desc": "Gaji staf besar, tapi kelas premium."},
	{"id": "lift", "name": "Lift", "icon": "building", "cost": 150000000, "up": 1500000, "tier": 3, "sat": 5, "rent": 0.10, "desc": "Simbol hunian elit."},
	{"id": "kolam", "name": "Kolam Renang", "icon": "coin", "cost": 120000000, "up": 1200000, "tier": 3, "sat": 6, "rent": 0.12, "rep": 2, "desc": "Fasilitas paling mewah."},
]
const TIER_MULT: Array = [1.0, 1.6, 2.6]
const EXPECT: Array = [0, 3, 6]   # jumlah fasilitas minimal yang diharapkan penghuni menurut tier

const SALARY: int = 800000
const SEC_NAMES: Array = ["Tanpa satpam", "Satpam siang (1 per wilayah)", "Satpam 24 jam (2 per wilayah)"]
const GUARDS: Array = ["Pak Joko", "Pak Udin", "Pak Slamet", "Pak Darto", "Pak Bambang", "Pak Hendra", "Pak Maman", "Pak Rahmat", "Pak Yanto", "Pak Gatot", "Pak Soleh", "Pak Dimas", "Pak Wahyu", "Pak Imam", "Pak Tarno", "Pak Eko"]
const ZONES: Dictionary = {"P": "Pasar Kampung"}


static func amen_def(id: String) -> Dictionary:
	for a in AMEN:
		if String(a["id"]) == id:
			return a
	return {}


static func tier_of(pid: String) -> int:
	return clampi(int((G.plots[pid] as Dictionary).get("tier", 0)), 0, 3)


static func units_of(pid: String) -> int:
	return maxi(1, ((G.plots[pid] as Dictionary).get("units", []) as Array).size())


static func installed(pid: String) -> Array:
	return G.amen.get(pid, [])


static func has(pid: String, id: String) -> bool:
	return installed(pid).has(id)


static func cost_of(pid: String, a: Dictionary) -> int:
	var t: int = maxi(1, tier_of(pid))
	return int(float(a["cost"]) * float(TIER_MULT[t - 1]) * float(units_of(pid)) / 4.0)


static func upkeep_of(pid: String, a: Dictionary) -> int:
	var t: int = maxi(1, tier_of(pid))
	return int(float(a["up"]) * float(TIER_MULT[t - 1]) * float(units_of(pid)) / 4.0)


static func expect(pid: String) -> int:
	var t: int = tier_of(pid)
	if t <= 0:
		return 0
	return int(EXPECT[t - 1])


static func gap(pid: String) -> int:
	return maxi(0, expect(pid) - installed(pid).size())


static func amen_sat(pid: String) -> float:
	var s: float = 0.0
	for id in installed(pid):
		s += float(amen_def(String(id)).get("sat", 0))
	return minf(s, 14.0) - float(gap(pid)) * 2.5


static func amen_rent(pid: String) -> float:
	var r: float = 0.0
	for id in installed(pid):
		r += float(amen_def(String(id)).get("rent", 0.0))
	return minf(r, 0.5) - float(gap(pid)) * 0.02


static func upkeep_plot(pid: String) -> int:
	var s: int = 0
	for id in installed(pid):
		s += upkeep_of(pid, amen_def(String(id)))
	return s


static func upkeep_month() -> int:
	var s: int = 0
	for pid in G.amen:
		if not G.plots.has(pid):
			continue
		for id in G.amen[pid]:
			s += upkeep_of(String(pid), amen_def(String(id)))
	return s


static func block_reason(pid: String, a: Dictionary) -> String:
	if installed(pid).has(String(a["id"])):
		return "Terpasang"
	if tier_of(pid) < int(a["tier"]):
		return "Butuh tier %s" % String(D.TIERS[int(a["tier"])]["name"])
	if G.money < cost_of(pid, a):
		return "Uang kurang"
	return ""


static func buy(pid: String, id: String) -> bool:
	var a: Dictionary = amen_def(id)
	if a.is_empty() or block_reason(pid, a) != "":
		return false
	if not G.spend(cost_of(pid, a), "Fasilitas %s (%s)" % [String(a["name"]), pid]):
		return false
	if not G.amen.has(pid):
		G.amen[pid] = []
	(G.amen[pid] as Array).append(id)
	if a.has("rep"):
		G.add_rep(float(a["rep"]))
	G.add_xp(25)
	G.progress("amen")
	G.sfx("good")
	G.toast.emit("%s dipasang di %s" % [String(a["name"]), pid])
	G.plots_changed.emit()
	G.mark()
	return true


static func sell(pid: String, id: String) -> void:
	if not has(pid, id):
		return
	var a: Dictionary = amen_def(id)
	(G.amen[pid] as Array).erase(id)
	G.add_money(int(cost_of(pid, a) * 0.3), true, "Bongkar %s" % String(a["name"]))
	G.mark()


static func asset_value() -> int:
	var v: int = 0
	for pid in G.amen:
		if not G.plots.has(pid):
			continue
		for id in G.amen[pid]:
			v += cost_of(String(pid), amen_def(String(id)))
	return v


# ------------------------------------------------------------ Keamanan
static func zones() -> Array:
	var out: Array = []
	for pid in G.plots:
		var p: Dictionary = G.plots[pid]
		if int(p["tier"]) > 0:
			var z: String = String(D.plot_def(String(pid)).get("zone", "A"))
			if not out.has(z):
				out.append(z)
	if Biz.built_count() > 0:
		out.append("P")
	out.sort()
	return out


static func zone_name(z: String) -> String:
	if ZONES.has(z):
		return String(ZONES[z])
	return String(D.ZONE_NAMES.get(z, z))


static func guards_per_zone() -> int:
	return clampi(G.security_lvl, 0, 2)


static func guard_count() -> int:
	return zones().size() * guards_per_zone()


static func guard_cost() -> int:
	return guard_count() * SALARY


static func score() -> float:
	var s: float = [0.0, 0.55, 0.9][clampi(G.security_lvl, 0, 2)]
	var cams: float = 0.0
	for pid in G.amen:
		if G.plots.has(pid):
			for id in G.amen[pid]:
				cams += float(amen_def(String(id)).get("sec", 0.0))
	if G.has_fac("satpam") and G.security_lvl == 0:
		s = 0.3
	return clampf(s + minf(cams, 0.15), 0.0, 1.0)


static func roster() -> Array:
	var out: Array = []
	var hour: int = int(float(G.minutes) / 60.0) % 24
	var tasks: Array = ["Jaga di pos", "Ronda keliling", "Cek gerbang", "Menyapu halaman", "Memeriksa lampu & CCTV"]
	var zs: Array = zones()
	var n: int = 0
	for z in zs:
		for j in guards_per_zone():
			var name: String = String(GUARDS[(n * 3 + j) % GUARDS.size()])
			var night_shift: bool = (j == 1)
			var on_duty: bool = (hour >= 18 or hour < 6) if night_shift else (hour >= 6 and hour < 18)
			var task: String = String(tasks[(int(float(G.minutes) / 45.0) + n) % tasks.size()]) if on_duty else "Istirahat / pergantian shift"
			out.append({"name": name, "zone": zone_name(String(z)), "shift": "Malam" if night_shift else "Siang", "on": on_duty, "task": task})
			n += 1
	return out


# ------------------------------------------------------------ Iuran RT
static func plots_built() -> int:
	var n: int = 0
	for pid in G.plots:
		if int((G.plots[pid] as Dictionary)["tier"]) > 0:
			n += 1
	return n


# Iuran rutin bulanan (ikut dipotong bersama tagihan).
static func iuran_list() -> Array:
	var pb: int = plots_built()
	if pb <= 0:
		return []
	return [
		{"name": "Iuran kebersihan & sampah", "amt": 40000 * pb, "note": "Petugas sampah RT tiap pagi"},
		{"name": "Iuran keamanan RT (ronda malam)", "amt": 60000 * pb, "note": "Dibayar ke koordinator ronda kampung"},
		{"name": "Kas RT & posyandu", "amt": 75000, "note": "Kegiatan warga, kerja bakti, posyandu"},
	]


static func iuran_month() -> int:
	var s: int = 0
	for it in iuran_list():
		s += int(it["amt"])
	return s


static func month_of_year(closing: bool) -> int:
	var m: int = G.month_num() - (2 if closing else 1)
	return (m % 12 + 12) % 12 + 1


static func seasonal(moy: int) -> Dictionary:
	var pb: int = plots_built()
	if pb <= 0:
		return {}
	match moy:
		4:
			return {"name": "Sumbangan THR & Lebaran warga", "amt": 300000 + 40000 * pb}
		8:
			return {"name": "Iuran 17-an (lomba & tumpeng)", "amt": 250000 + 30000 * pb}
		12:
			return {"name": "Iuran malam tahun baru kampung", "amt": 150000 + 20000 * pb}
	return {}


# ------------------------------------------------------------ Jatah preman
static func preman_active() -> bool:
	return (plots_built() >= 2 or G.level >= 3) and G.day >= G.preman_free_until


static func preman_demand() -> int:
	var base: float = 120000.0 * float(plots_built())
	for k in G.kios:
		if bool((k as Dictionary)["built"]):
			base += 100000.0
	if G.warung_level > 0:
		base += 80000.0
	base *= 1.0 + 0.15 * float(mini(G.preman_heat, 6))
	base *= 1.0 - 0.4 * score()
	if G.day <= G.preman_nego_until:
		base *= 0.7
	return int(round(base / 10000.0)) * 10000


static func set_policy(p: String) -> void:
	G.preman_policy = p
	G.mark()


static func nego() -> String:
	if G.day - G.preman_nego_last < 120:
		return "Nego baru bisa lagi %d hari lagi." % (120 - (G.day - G.preman_nego_last))
	if not G.spend(300000, "Uang rokok nego preman"):
		return "Uang tidak cukup."
	G.preman_nego_last = G.day
	if randf() < 0.7:
		G.preman_nego_until = G.day + 90
		return "Nego berhasil! Jatah turun 30%% selama 3 bulan."
	G.preman_heat += 1
	return "Nego gagal. Mereka tersinggung dan jatah naik."


static func report_police() -> String:
	if G.day - G.preman_report_last < 90:
		return "Laporan terakhir belum lama. Tunggu %d hari." % (90 - (G.day - G.preman_report_last))
	G.preman_report_last = G.day
	if randf() < 0.55:
		G.preman_free_until = G.day + 60
		G.preman_heat = 0
		G.add_rep(2.0)
		G.add_xp(40)
		return "Polisi menangkap pemungut liar. Aman 2 bulan, warga berterima kasih."
	G.preman_heat += 2
	G.preman_revenge = true
	return "Laporan tidak ditindaklanjuti. Mereka marah, bulan depan ada balasan."


# ------------------------------------------------------------ Akhir bulan
static func _log(text: String) -> void:
	G.kos_log.push_front({"d": G.day, "t": text})
	while G.kos_log.size() > 12:
		G.kos_log.pop_back()


static func _lose(n: int, what: String) -> int:
	var real: int = mini(n, G.money)
	if real <= 0:
		return 0
	G.money -= real
	G.stats["expense"] = int(G.stats["expense"]) + real
	G.stats["m_expense"] = int(G.stats["m_expense"]) + real
	G.log_tx("out", what, real)
	return real


static func month_end() -> void:
	var lv: float = Biz.lvmul()
	# satpam otomatis: wilayah bertambah -> pemilik otomatis menyewa satpam
	if not G.security_manual and G.security_lvl == 0 and plots_built() >= 2:
		G.security_lvl = 1
		_log("Satpam otomatis direkrut (%d orang), gaji dipotong tiap bulan" % guard_count())
		G.toast.emit("Satpam otomatis direkrut untuk %d wilayah" % zones().size())
	# iuran musiman
	var se: Dictionary = seasonal(month_of_year(true))
	if not se.is_empty():
		var real: int = _lose(int(se["amt"]), "Iuran: %s" % String(se["name"]))
		_log("%s dibayar %s" % [String(se["name"]), G.rp_short(real)])
		G.toast.emit("%s: %s" % [String(se["name"]), G.rp_short(real)])
	# preman
	if preman_active():
		var dm: int = preman_demand()
		var hit: bool = false
		if G.preman_revenge:
			hit = true
			G.preman_revenge = false
		elif G.preman_policy == "bayar":
			var real2: int = _lose(dm, "Jatah preman (uang keamanan)")
			_log("Jatah preman dibayar %s" % G.rp_short(real2))
			G.preman_heat = maxi(0, G.preman_heat - 1)
			if real2 < dm:
				hit = true
		else:
			if randf() < 0.65 * (1.0 - 0.6 * score()):
				hit = true
		if hit:
			G.preman_heat += 1
			var kind: int = randi() % 3
			if kind == 2 and Biz.built_count() == 0 and G.warung_level == 0:
				kind = 0
			if kind == 0:
				var l: int = _lose(int(randf_range(1000000.0, 3000000.0) * lv), "Perusakan oleh preman")
				_log("Preman merusak kaca & pagar. Rugi %s" % G.rp_short(l))
				G.toast.emit("Preman merusak pagar & kaca! Rugi %s" % G.rp_short(l))
			elif kind == 1:
				_sat_all(-6.0)
				G.add_rep(-2.0)
				_log("Penghuni diteror preman, kepuasan turun")
				G.toast.emit("Penghuni diteror preman! Kepuasan turun")
			else:
				var l2: int = _lose(int(randf_range(800000.0, 2000000.0) * lv), "Kios/warung dikuras preman")
				_log("Kios/warung dikuras. Rugi %s" % G.rp_short(l2))
				G.toast.emit("Kios/warung dikuras preman! Rugi %s" % G.rp_short(l2))
			G.sfx("bad")
	# pencurian
	if plots_built() > 0:
		var sc: float = score()
		if randf() < 0.45 * (1.0 - sc):
			var l3: int = _lose(int(randf_range(600000.0, 2500000.0) * lv), "Kehilangan (maling)")
			_sat_all(-3.0)
			_log("Ada maling menyatroni kontrakan. Rugi %s" % G.rp_short(l3))
			G.toast.emit("Maling beraksi! Rugi %s. Pertimbangkan satpam." % G.rp_short(l3))
			G.sfx("bad")
		elif sc >= 0.5 and randf() < 0.25:
			G.add_rep(0.5)
			G.add_xp(10)
			_log("Satpam menggagalkan percobaan pencurian")
			G.toast.emit("Satpam menggagalkan percobaan pencurian!")


static func _sat_all(v: float) -> void:
	for tid in G.tenants:
		var t: Dictionary = G.tenants[tid]
		t["sat"] = clampf(float(t["sat"]) + v, 0.0, 100.0)
