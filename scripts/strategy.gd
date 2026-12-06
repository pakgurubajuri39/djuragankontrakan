extends RefCounted
## Strategi naik level: dihitung dari kondisi permainan saat ini dan sumber XP sebenarnya.
## Sumber XP: ambil sewa = max(1, jumlah/10.000); terima penghuni 25; bangun 40 x tingkat; beli lahan 25;
## warung 40/60; fasilitas 30; cabang 100; akhir bulan 60; misi (XP per misi); ngobrol 3-8; peristiwa selesai.

const D = preload("res://scripts/data.gd")
const Kos = preload("res://scripts/kos.gd")


static func unlocks_at(lv: int) -> Array:
	var out: Array = []
	for p in D.PLOTS:
		if int(p["lvl"]) == lv:
			out.append("Lahan %s (%s)" % [String(p["id"]), G.rp_short(int(p["price"]))])
	for f in D.FACILITIES:
		if int(f["lvl"]) == lv:
			out.append("Fasilitas %s" % String(f["name"]))
	for l in D.LOANS:
		if int(l["lvl"]) == lv:
			out.append("Pinjaman bank %s" % String(l["name"]))
	for b in D.BRANCHES:
		if int(b["lvl"]) == lv:
			out.append("Cabang %s" % String(b["name"]))
	for k in G.TIER_LEVEL:
		if int(G.TIER_LEVEL[k]) == lv:
			out.append("Bangunan %s" % String(D.TIERS[int(k)]["name"]))
	if lv == D.BRIDGE_LEVEL:
		out.append("Jembatan & kawasan baru")
	return out


# XP per hari yang realistis dari kondisi sekarang.
static func xp_per_day() -> float:
	var collect: float = float(maxi(1, G.income_per_day() / 10000)) * 1.0
	var talk: float = float(G.occupied_count()) * float(D.TALK_MAX_PER_DAY) * 4.5
	var month: float = 60.0 / float(G.MONTH_DAYS)
	var daily_m: float = 0.0
	for m in G.missions:
		daily_m += float(D.mission_def(String(m["id"])).get("xp", 0)) * 0.6
	return maxf(4.0, collect + talk + month + daily_m)


static func advice() -> Array:
	var out: Array = []
	var need: int = G.lvl_xp_need()
	var left: int = maxi(0, need - G.xp)
	var days: int = int(ceil(float(left) / xp_per_day()))
	out.append({"h": "Target", "t": "Level %d butuh %d XP lagi (%d dari %d). Dengan ritme sekarang (~%d XP/hari) sekitar %d hari permainan." % [G.level + 1, left, G.xp, need, int(xp_per_day()), maxi(days, 1)]})
	# 1. misi siap klaim
	var claim_xp: int = 0
	var claim_n: int = 0
	for list in [G.missions, G.missions_w, G.missions_m]:
		for m in list:
			if G.mission_done(m) and not bool(m["claimed"]):
				claim_n += 1
				claim_xp += int(D.mission_def(String(m["id"])).get("xp", 0))
	if claim_n > 0:
		out.append({"h": "1. Klaim misi sekarang", "t": "%d misi sudah selesai, klaim untuk +%d XP." % [claim_n, claim_xp], "go": "misi"})
	# 2. pendapatan menumpuk
	if int(G.pending) >= 100000:
		out.append({"h": "Ambil sewa", "t": "Ada %s menunggu. Mengambil sewa memberi sekitar %d XP." % [G.rp_short(int(G.pending)), maxi(1, int(G.pending) / 10000)]})
	# 3. unit kosong
	var empt: int = G.empty_units().size()
	if empt > 0:
		var txt: String = "Ada %d unit kosong. Tiap penghuni baru memberi 25 XP dan menambah sewa bulanan." % empt
		if not G.registration_open:
			txt += " Pendaftaran sedang DITUTUP, buka dulu."
		out.append({"h": "Isi unit kosong", "t": txt, "go": "penghuni"})
	# 4. ngobrol
	var can_talk: int = 0
	for tid in G.tenants:
		can_talk += G.talks_left(G.tenants[tid])
	if can_talk > 0:
		out.append({"h": "Ngobrol dengan penghuni", "t": "Masih ada %d kesempatan ngobrol hari ini (3-8 XP tiap obrolan, plus kepuasan & kedekatan)." % can_talk, "go": "ngobrol"})
	# 5. lahan/bangun yang terjangkau
	for p in D.PLOTS:
		var id: String = String(p["id"])
		var st: Dictionary = G.plots[id]
		if not bool(st["owned"]) and G.level >= int(p["lvl"]) and G.money >= int(p["price"]):
			out.append({"h": "Beli lahan %s" % id, "t": "Terjangkau: %s. Beli lahan +25 XP, lalu bangun kontrakan +40 XP per tingkat." % G.rp_short(int(p["price"]))})
			break
	for id2 in G.plots:
		var st2: Dictionary = G.plots[id2]
		if bool(st2["owned"]) and int(st2["tier"]) == 0:
			out.append({"h": "Bangun di lahan %s" % String(id2), "t": "Lahan kosong belum dibangun. Membangun memberi XP dan unit sewa baru.", "go": "aset"})
			break
	# 6. fasilitas
	for f in D.FACILITIES:
		if G.level >= int(f["lvl"]) and not G.has_fac(String(f["id"])) and G.money >= int(f["cost"]):
			out.append({"h": "Pasang %s" % String(f["name"]), "t": "Fasilitas +30 XP dan %s" % String(f["desc"]), "go": "aset"})
			break
	# kios & peluang
	var Biz: GDScript = preload("res://scripts/biz.gd")
	if Biz.built_count() == 0 and G.money >= int(Biz.KIOS_COST[0]):
		out.append({"h": "Bangun kios usaha", "t": "Kios pertama hanya %s. Usaha sendiri atau disewakan memberi pemasukan tambahan setiap hari (dan XP 30-40)." % G.rp_short(int(Biz.KIOS_COST[0])), "go": "kios"})
	for kk in G.kios:
		if String(kk["mode"]) == "own" and float(kk["stock"]) < 25.0:
			out.append({"h": "Stok kios menipis", "t": "Stok di bawah 25%. Stok habis = pendapatan kios berhenti. Belanja stok atau aktifkan belanja otomatis.", "go": "kios"})
			break
	if G.security_lvl == 0 and Kos.plots_built() > 0:
		out.append({"h": "Pertimbangkan satpam", "t": "Tanpa satpam, risiko maling dan jatah preman lebih tinggi. Gaji %s per orang per bulan." % G.rp_short(Kos.SALARY), "go": "satpam"})
	for pid in G.plots:
		if Kos.gap(String(pid)) > 0:
			out.append({"h": "Lengkapi fasilitas %s" % String(pid), "t": "Hunian kelas ini kurang %d fasilitas; penghuni jadi kurang puas." % Kos.gap(String(pid)), "go": "kontrakan"})
			break
	if not G.offers.is_empty():
		out.append({"h": "Ambil peluang usaha", "t": "Ada %d tawaran (catering, syuting, dll) dengan tanggal pasti. Pesan sebelum hari-H dan cek jadwal agar tidak bentrok di tempat yang sama." % G.offers.size(), "go": "peluang"})
	# 7. kondisi bahaya
	if G.overdue > 0:
		out.append({"h": "Lunasi tunggakan", "t": "Tagihan tertunggak %s menurunkan reputasi. Lunasi dulu agar tidak merugi." % G.rp_short(G.overdue), "go": "buku"})
	if G.loan_count("pinjol") > 0:
		out.append({"h": "Waspada pinjol", "t": "Ada pinjol aktif. Bunganya sangat besar; prioritaskan melunasi sebelum mengambil proyek baru.", "go": "buku"})
	if G.avg_satisfaction() < 50.0 and G.occupied_count() > 0:
		out.append({"h": "Naikkan kepuasan", "t": "Rata-rata kepuasan %d%%. Penghuni tidak puas menunggak dan pergi. Ajak ngobrol, hias kamar, tambah fasilitas." % int(G.avg_satisfaction()), "go": "ngobrol"})
	out.append({"h": "Rutin bulanan", "t": "Pastikan saldo cukup untuk tagihan bulanan (%s) di hari ke-30; akhir bulan memberi 60 XP bila lancar." % G.rp_short(G.bills_month())})
	# buka di level berikutnya
	var nx: Array = unlocks_at(G.level + 1)
	out.append({"h": "Terbuka di Level %d" % (G.level + 1), "t": ("Anda akan membuka: " + ", ".join(nx)) if not nx.is_empty() else "Tidak ada fitur baru, tapi gelar dan peringkat naik."})
	return out
