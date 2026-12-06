extends RefCounted
## Usaha: deretan 6 kios di "Pasar Kampung" (milik sendiri atau disewakan) + papan Peluang (pekerjaan sampingan).
## State disimpan di G.kios, G.offers, G.jobs_done.

const D = preload("res://scripts/data.gd")

const N_KIOS: int = 6
const KIOS_COST: Array = [8000000, 10000000, 14000000, 20000000, 30000000, 45000000]
const KIOS_LVL: Array = [1, 2, 3, 4, 6, 8]
const LV_MULT: Array = [1.0, 1.7, 2.6]
const PRICE_NAMES: Array = ["Murah", "Normal", "Mahal"]
const PRICE_REV: Array = [0.8, 1.0, 1.3]
const PRICE_DEM: Array = [1.3, 1.0, 0.65]
const ORDER: Array = ["nasgor", "warmindo", "baso", "counter_hp", "laundry", "atm", "minimarket"]

# base = pendapatan/hari (stok penuh, harga normal, Lv1); cogs = porsi biaya stok; burn = stok habis per hari;
# setup = modal buka usaha sendiri; rent = sewa per bulan bila disewakan; lvl = level pemain minimal usaha sendiri.
const TYPES: Dictionary = {
	"nasgor": {"name": "Nasi Goreng", "cat": "food", "base": 280000, "cogs": 0.45, "burn": 0.17, "setup": 9000000, "rent": 2500000, "lvl": 1, "rent_lvl": 1, "color": Color("e8a33d"), "stock": "bahan masakan"},
	"warmindo": {"name": "Warmindo", "cat": "food", "base": 300000, "cogs": 0.5, "burn": 0.16, "setup": 14000000, "rent": 2700000, "lvl": 1, "rent_lvl": 1, "color": Color("e8553d"), "stock": "mi, telur, kopi"},
	"baso": {"name": "Tukang Baso", "cat": "food", "base": 360000, "cogs": 0.48, "burn": 0.18, "setup": 12000000, "rent": 3200000, "lvl": 1, "rent_lvl": 2, "color": Color("c0392b"), "stock": "bakso & kuah"},
	"counter_hp": {"name": "Counter HP", "cat": "tech", "base": 250000, "cogs": 0.6, "burn": 0.10, "setup": 16000000, "rent": 2200000, "lvl": 2, "rent_lvl": 1, "color": Color("2980b9"), "stock": "pulsa & aksesoris"},
	"laundry": {"name": "Laundry", "cat": "service", "base": 270000, "cogs": 0.22, "burn": 0.12, "setup": 20000000, "rent": 2400000, "lvl": 3, "rent_lvl": 2, "color": Color("48c9e8"), "stock": "deterjen & parfum"},
	"atm": {"name": "Mesin ATM", "cat": "fin", "base": 200000, "cogs": 0.05, "burn": 0.06, "setup": 25000000, "rent": 3000000, "lvl": 4, "rent_lvl": 3, "color": Color("1d5f9e"), "stock": "isi kas mesin"},
	"minimarket": {"name": "Minimarket", "cat": "retail", "base": 700000, "cogs": 0.7, "burn": 0.15, "setup": 60000000, "rent": 6500000, "lvl": 6, "rent_lvl": 4, "color": Color("e53935"), "stock": "barang dagangan"},
}

# ------------------------------------------------------------ Peluang (pekerjaan sampingan)
# choices: label, cost, gmin, gmax (hasil bila sukses), p (peluang sukses), loss (rugi tambahan bila gagal), sat (semua penghuni), rep, xp
const POOL: Array = [
	{"id": "catering_arisan", "title": "Pesanan Catering Arisan", "icon": "shop", "needs": [], "days": 3,
		"desc": "Ibu-ibu arisan RT memesan 50 porsi nasi kotak untuk besok pagi.",
		"choices": [
			{"label": "Masak sendiri", "cost": 1200000, "gmin": 2600000, "gmax": 3300000, "p": 0.84, "loss": 400000, "rep": -2.0, "xp": 20, "ok": "Pesanan selesai tepat waktu. Pelanggan puas!", "bad": "Nasi telat dan sebagian basi. Pelanggan kecewa.", "food_bonus": 0.1},
			{"label": "Pesan dari katering mitra", "cost": 2000000, "gmin": 2900000, "gmax": 3100000, "p": 0.98, "loss": 0, "rep": 0.0, "xp": 15, "ok": "Mitra katering mengirim tepat waktu. Untung tipis tapi aman.", "bad": "Mitra terlambat, kamu harus ganti rugi."},
			{"label": "Nego harga naik 20%", "cost": 1200000, "gmin": 3300000, "gmax": 4200000, "p": 0.55, "loss": 0, "rep": 0.0, "xp": 25, "ok": "Mereka setuju harga baru. Cuan!", "bad": "Mereka batal dan pesan ke tempat lain. Modal belanja terbuang."}]},
	{"id": "catering_kantor", "title": "Catering Kantor Mingguan", "icon": "shop", "needs": [], "days": 3,
		"desc": "Sebuah kantor kecil mencari katering makan siang untuk satu minggu.",
		"choices": [
			{"label": "Paket hemat", "cost": 900000, "gmin": 1700000, "gmax": 2000000, "p": 0.95, "loss": 200000, "rep": 0.5, "xp": 15, "ok": "Paket hemat berjalan lancar.", "bad": "Menu monoton, pelanggan mengeluh."},
			{"label": "Paket premium", "cost": 2500000, "gmin": 5200000, "gmax": 6500000, "p": 0.75, "loss": 800000, "rep": 1.0, "xp": 35, "ok": "Menu premium disukai. Kontrak diperpanjang!", "bad": "Standar premium tidak terpenuhi. Kamu harus mengganti sebagian.", "food_bonus": 0.1}]},
	{"id": "syuting_sinetron", "title": "Lokasi Syuting Sinetron", "icon": "star", "needs": ["built", "tenants2"], "days": 3,
		"desc": "Rumah produksi mencari kontrakan sederhana untuk sinetron 'Cinta di Kontrakan'.",
		"choices": [
			{"label": "Sewa halaman saja (1 hari)", "cost": 0, "gmin": 6000000, "gmax": 8000000, "p": 0.95, "loss": 500000, "sat": -3.0, "rep": 1.0, "xp": 30, "ok": "Syuting lancar. Tetangga ramai menonton.", "bad": "Syuting molor dan tanaman rusak."},
			{"label": "Sewa sampai interior (3 hari)", "cost": 0, "gmin": 18000000, "gmax": 24000000, "p": 0.85, "loss": 4000000, "sat": -10.0, "rep": 2.0, "xp": 60, "ok": "Tiga hari syuting selesai. Honor besar!", "bad": "Kru merusak beberapa fasilitas. Kamu menanggung perbaikan."},
			{"label": "Jadikan penghuni figuran", "cost": 0, "gmin": 4000000, "gmax": 4000000, "p": 1.0, "loss": 0, "sat": 4.0, "rep": 1.5, "xp": 40, "bond": 5.0, "ok": "Penghuni senang jadi figuran. Suasana makin akrab.", "bad": ""}]},
	{"id": "syuting_iklan", "title": "Syuting Iklan Produk", "icon": "star", "needs": ["built"], "days": 2,
		"desc": "Agensi iklan ingin memakai teras kontrakanmu untuk iklan minuman.",
		"choices": [
			{"label": "Terima tarif standar", "cost": 0, "gmin": 5000000, "gmax": 7000000, "p": 1.0, "loss": 0, "sat": -2.0, "rep": 0.5, "xp": 25, "ok": "Iklan selesai diambil. Honor cair.", "bad": ""},
			{"label": "Nego tarif naik", "cost": 0, "gmin": 9000000, "gmax": 11000000, "p": 0.5, "loss": 0, "sat": -2.0, "rep": 0.5, "xp": 35, "ok": "Agensi setuju tarif lebih tinggi!", "bad": "Agensi pindah ke lokasi lain. Tidak ada honor."}]},
	{"id": "prewed", "title": "Foto Prewedding di Halaman", "icon": "star", "needs": ["built"], "days": 3,
		"desc": "Pasangan muda ingin foto prewedding bergaya kampung di kontrakanmu.",
		"choices": [
			{"label": "Sewa biasa", "cost": 0, "gmin": 1200000, "gmax": 1800000, "p": 1.0, "loss": 0, "rep": 1.0, "xp": 15, "ok": "Foto selesai. Pasangan senang.", "bad": ""},
			{"label": "Tambah dekor bunga", "cost": 600000, "gmin": 2400000, "gmax": 3000000, "p": 0.8, "loss": 0, "rep": 1.5, "xp": 25, "ok": "Dekor bunga viral di media sosial!", "bad": "Hujan dadakan merusak dekor. Mereka minta potongan."}]},
	{"id": "hajatan", "title": "Sewa Halaman untuk Hajatan", "icon": "people", "needs": ["built"], "days": 3,
		"desc": "Warga sekitar ingin menyewa halaman untuk hajatan khitanan.",
		"choices": [
			{"label": "Izinkan sampai jam 10 malam", "cost": 0, "gmin": 3000000, "gmax": 4500000, "p": 0.9, "loss": 600000, "sat": -4.0, "rep": 1.0, "xp": 25, "ok": "Hajatan meriah, tamu pulang puas.", "bad": "Musik terlalu keras, ada keluhan warga."},
			{"label": "Sewa lengkap tenda & kursi", "cost": 1000000, "gmin": 5000000, "gmax": 6000000, "p": 0.85, "loss": 800000, "sat": -4.0, "rep": 1.5, "xp": 35, "ok": "Paket lengkap diterima baik. Untung lumayan!", "bad": "Sebagian kursi hilang. Kamu mengganti."}]},
	{"id": "bazar", "title": "Bazar Kampung", "icon": "store", "needs": ["kios"], "days": 3,
		"desc": "Karang taruna mengadakan bazar dan menawarkan lapak di Pasar Kampung.",
		"choices": [
			{"label": "Ikut buka lapak", "cost": 500000, "gmin": 2500000, "gmax": 4000000, "p": 0.85, "loss": 0, "rep": 1.0, "xp": 25, "ok": "Lapakmu ramai pembeli.", "bad": "Bazar sepi, hanya balik modal sebagian."},
			{"label": "Jadi sponsor", "cost": 1500000, "gmin": 1500000, "gmax": 1500000, "p": 1.0, "loss": 0, "rep": 4.0, "xp": 30, "sat_all": 3.0, "ok": "Reputasimu naik dan warga makin senang.", "bad": ""}]},
	{"id": "kos_harian", "title": "Sewa Unit Kosong Harian", "icon": "home", "needs": ["empty_unit"], "days": 3,
		"desc": "Wisatawan mencari penginapan murah untuk beberapa malam di unit kosongmu.",
		"choices": [
			{"label": "Sewakan 3 hari", "cost": 200000, "gmin": 2400000, "gmax": 3600000, "p": 0.92, "loss": 500000, "rep": 0.5, "xp": 20, "ok": "Tamu puas dan memberi ulasan bagus.", "bad": "Tamu merusak perabot kecil."},
			{"label": "Sewakan 7 hari", "cost": 400000, "gmin": 6000000, "gmax": 8400000, "p": 0.8, "loss": 1500000, "sat": -2.0, "rep": 0.5, "xp": 35, "ok": "Seminggu penuh terisi. Pendapatan bagus!", "bad": "Ada komplain kebisingan dan kerusakan."}]},
	{"id": "parkir", "title": "Parkir Acara Konser", "icon": "pin", "needs": ["built"], "days": 2,
		"desc": "Ada konser di dekat sini. Panitia butuh lahan parkir motor.",
		"choices": [
			{"label": "Buka parkir Rp 5rb/motor", "cost": 0, "gmin": 1500000, "gmax": 2500000, "p": 0.9, "loss": 400000, "sat": -2.0, "xp": 20, "ok": "Parkiran penuh sepanjang malam.", "bad": "Beberapa motor lecet. Kamu mengganti."},
			{"label": "Serahkan ke karang taruna", "cost": 0, "gmin": 700000, "gmax": 700000, "p": 1.0, "loss": 0, "rep": 2.0, "xp": 20, "ok": "Kamu dapat bagi hasil dan dipuji warga.", "bad": ""}]},
	{"id": "laundry_hotel", "title": "Laundry Massal Hotel", "icon": "shop", "needs": ["laundry"], "days": 3,
		"desc": "Sebuah hotel melati butuh laundry seprai dalam jumlah besar.",
		"choices": [
			{"label": "Terima semua", "cost": 400000, "gmin": 3000000, "gmax": 4000000, "p": 0.85, "loss": 600000, "rep": 1.0, "xp": 30, "ok": "Seprai selesai tepat waktu.", "bad": "Ada yang luntur. Kamu mengganti."},
			{"label": "Terima setengah", "cost": 200000, "gmin": 1500000, "gmax": 2000000, "p": 0.97, "loss": 100000, "rep": 0.5, "xp": 15, "ok": "Aman dan stabil.", "bad": "Ada kesalahan kecil."}]},
	{"id": "billboard", "title": "Sewa Dinding untuk Billboard", "icon": "chart", "needs": ["built"], "days": 4,
		"desc": "Perusahaan minuman ingin memasang reklame di dinding samping kontrakan.",
		"choices": [
			{"label": "Setuju (6 bulan)", "cost": 0, "gmin": 6000000, "gmax": 6000000, "p": 1.0, "loss": 0, "sat": -2.0, "rep": -1.0, "xp": 20, "ok": "Reklame terpasang. Kontrakan sedikit kurang estetik.", "bad": ""},
			{"label": "Tolak halus", "cost": 0, "gmin": 0, "gmax": 0, "p": 1.0, "loss": 0, "rep": 1.0, "xp": 5, "ok": "Kamu menjaga keasrian kontrakan.", "bad": ""}]},
	{"id": "les_aula", "title": "Bimbel Sore di Teras", "icon": "quest", "needs": ["tenants2", "lvl:3"], "days": 4,
		"desc": "Mahasiswa penghuni ingin membuka bimbel sore di teras kontrakan.",
		"choices": [
			{"label": "Fasilitasi gratis", "cost": 300000, "gmin": 0, "gmax": 0, "p": 1.0, "loss": 0, "sat": 6.0, "rep": 1.5, "xp": 35, "bond": 4.0, "ok": "Penghuni makin betah dan reputasi naik.", "bad": ""},
			{"label": "Bagi hasil 30%", "cost": 0, "gmin": 1500000, "gmax": 2500000, "p": 0.9, "loss": 0, "sat": 1.0, "rep": 0.5, "xp": 25, "ok": "Bimbel ramai. Kamu dapat bagi hasil.", "bad": "Bimbel sepi, tidak ada bagi hasil."}]},
]


static func new_state() -> Array:
	var out: Array = []
	for i in N_KIOS:
		out.append(blank())
	return out


static func blank() -> Dictionary:
	return {"built": false, "biz": "", "mode": "", "lvl": 1, "stock": 100.0, "price": 1, "promo": 0, "auto": false,
		"tenant": "", "rent": 0, "rent_mult": 1.0, "since": 0, "bad_days": 0, "offers": []}


static func kios_pos(i: int) -> Vector2:
	return Vector2(6.8 + float(i) * 2.2, 15.7)


static func ensure() -> void:
	while G.kios.size() < N_KIOS:
		G.kios.append(blank())


static func lvmul() -> float:
	return minf(3.0, 1.0 + 0.06 * float(G.level - 1))


# ------------------------------------------------------------ Kondisi pasar
static func type_of(i: int) -> String:
	return String((G.kios[i] as Dictionary)["biz"])


static func neighbor_types(i: int) -> Array:
	var out: Array = []
	if i == 0 and G.warung_level > 0:
		out.append("kelontong")
	if i > 0 and type_of(i - 1) != "":
		out.append(type_of(i - 1))
	if i < N_KIOS - 1 and type_of(i + 1) != "":
		out.append(type_of(i + 1))
	return out


static func cat_of(t: String) -> String:
	if t == "kelontong":
		return "retail"
	return String((TYPES[t] as Dictionary)["cat"])


# Pengaruh tetangga b terhadap usaha a. Mengembalikan [pengali, catatan].
static func pair(a: String, b: String) -> Array:
	if a == b:
		return [0.75 if a == "atm" else 0.8, "Saingan sejenis (%s)" % tname(b)]
	if cat_of(a) == "food" and cat_of(b) == "food":
		return [1.08, "Sentra kuliner dengan %s" % tname(b)]
	if b == "atm":
		return [1.07, "ATM di sebelah menambah pengunjung"]
	if a == "atm" and b == "minimarket":
		return [1.06, "Dekat minimarket ramai"]
	if b == "minimarket":
		if cat_of(a) == "food" or a == "counter_hp":
			return [0.93, "Minimarket di sebelah merebut pembeli"]
		if a == "kelontong":
			return [0.88, "Minimarket di sebelah merebut pembeli"]
	if b == "kelontong" and cat_of(a) == "food":
		return [1.04, "Dekat warung kelontong"]
	if b == "counter_hp" and a == "atm":
		return [1.03, "Dekat counter HP"]
	return [1.0, ""]


static func tname(t: String) -> String:
	if t == "kelontong":
		return "Warung Kelontong"
	return String((TYPES[t] as Dictionary)["name"])


static func neighbor_mult(i: int) -> Dictionary:
	var t: String = type_of(i)
	var m: float = 1.0
	var notes: Array = []
	if t == "":
		return {"m": 1.0, "notes": notes}
	for nb in neighbor_types(i):
		var r: Array = pair(t, String(nb))
		m *= float(r[0])
		if String(r[1]) != "":
			var pct: int = int(round((float(r[0]) - 1.0) * 100.0))
			notes.append("%s: %s%d%%" % [String(r[1]), "+" if pct >= 0 else "", pct])
	return {"m": clampf(m, 0.5, 1.5), "notes": notes}


static func traffic() -> float:
	return clampf(0.72 + 0.016 * float(G.occupied_count()), 0.72, 1.4)


static func weather_mult(t: String) -> float:
	if not G.is_raining():
		return 1.0
	var c: String = cat_of(t)
	if c == "food":
		return 1.15
	if t == "laundry":
		return 0.75
	if t == "minimarket":
		return 1.05
	return 0.95


# Pengaruh seluruh usaha kios terhadap Warung Kelontong.
static func kelontong_mult() -> float:
	var m: float = 1.0
	for i in N_KIOS:
		var t: String = type_of(i)
		if t == "minimarket":
			m *= 0.88 if i == 0 else 0.94
		elif t == "atm" and i == 0:
			m *= 1.04
		elif t != "" and i == 0 and cat_of(t) == "food":
			m *= 1.04
	return clampf(m, 0.7, 1.15)


static func kelontong_notes() -> Array:
	var out: Array = []
	for i in N_KIOS:
		var t: String = type_of(i)
		if t == "minimarket":
			out.append("Minimarket di Kios %d: -%d%%" % [i + 1, 12 if i == 0 else 6])
	return out


# ------------------------------------------------------------ Pendapatan
static func demand(i: int) -> float:
	var k: Dictionary = G.kios[i]
	var t: String = String(k["biz"])
	var pr: int = int(k["price"])
	var d: float = float(PRICE_DEM[pr])
	if pr == 2:
		d *= 0.75 + G.reputation / 200.0
	d *= traffic() * weather_mult(t) * float(neighbor_mult(i)["m"])
	if int(k["promo"]) > 0:
		d *= 1.35
	return d


static func rev_day(i: int) -> int:
	var k: Dictionary = G.kios[i]
	if String(k["mode"]) != "own" or String(k["biz"]) == "":
		return 0
	var t: Dictionary = TYPES[String(k["biz"])]
	var pr: int = int(k["price"])
	return int(float(t["base"]) * float(LV_MULT[int(k["lvl"]) - 1]) * float(PRICE_REV[pr]) * demand(i))


static func burn_day(i: int) -> float:
	var k: Dictionary = G.kios[i]
	var t: Dictionary = TYPES[String(k["biz"])]
	return float(t["burn"]) * 100.0 * demand(i)


static func stock_full_cost(i: int) -> int:
	var k: Dictionary = G.kios[i]
	var t: Dictionary = TYPES[String(k["biz"])]
	return int(float(t["base"]) * float(LV_MULT[int(k["lvl"]) - 1]) * (1.0 / float(t["burn"])) * float(t["cogs"]))


static func restock_cost(i: int) -> int:
	var k: Dictionary = G.kios[i]
	return int(float(stock_full_cost(i)) * (100.0 - float(k["stock"])) / 100.0)


# Pendapatan per hari dari usaha milik sendiri (hanya bila stok ada).
static func own_rate() -> int:
	var s: int = 0
	for i in N_KIOS:
		var k: Dictionary = G.kios[i]
		if String(k["mode"]) == "own" and float(k["stock"]) > 0.0:
			s += rev_day(i)
	return s


static func rent_value(i: int) -> int:
	var k: Dictionary = G.kios[i]
	if String(k["mode"]) != "rent":
		return 0
	var f: float = clampf(float(neighbor_mult(i)["m"]) * traffic() / 0.9, 0.6, 1.3)
	return int(float(k["rent"]) * float(k["rent_mult"]) * f)


static func rent_month() -> int:
	var s: int = 0
	for i in N_KIOS:
		s += rent_value(i)
	return s


static func asset_value() -> int:
	var v: int = 0
	for i in N_KIOS:
		var k: Dictionary = G.kios[i]
		if bool(k["built"]):
			v += int(KIOS_COST[i])
		if String(k["mode"]) == "own":
			var st: int = int((TYPES[String(k["biz"])] as Dictionary)["setup"])
			v += st
			for l in range(1, int(k["lvl"])):
				v += int(float(st) * (1.5 if l == 1 else 2.5))
	return v


static func upgrade_cost(i: int) -> int:
	var k: Dictionary = G.kios[i]
	var st: int = int((TYPES[String(k["biz"])] as Dictionary)["setup"])
	return int(float(st) * (1.5 if int(k["lvl"]) == 1 else 2.5))


static func built_count() -> int:
	var n: int = 0
	for k in G.kios:
		if bool(k["built"]):
			n += 1
	return n


static func has_type(t: String) -> bool:
	for k in G.kios:
		if String(k["biz"]) == t:
			return true
	return false


# ------------------------------------------------------------ Aksi pemain
static func slot_block(i: int) -> String:
	var k: Dictionary = G.kios[i]
	if bool(k["built"]):
		return "Sudah dibangun"
	if G.level < int(KIOS_LVL[i]):
		return "Butuh Level %d" % int(KIOS_LVL[i])
	if G.money < int(KIOS_COST[i]):
		return "Uang kurang"
	return ""


static func build_slot(i: int) -> bool:
	if slot_block(i) != "":
		return false
	if not G.spend(int(KIOS_COST[i]), "Bangun Kios %d" % (i + 1)):
		return false
	var k: Dictionary = G.kios[i]
	k["built"] = true
	G.add_xp(30)
	G.sfx("good")
	G.toast.emit("Kios %d selesai dibangun!" % (i + 1))
	G.mark()
	return true


static func open_own(i: int, biz: String) -> bool:
	var k: Dictionary = G.kios[i]
	if not bool(k["built"]) or String(k["biz"]) != "":
		return false
	var t: Dictionary = TYPES[biz]
	if G.level < int(t["lvl"]) or not G.spend(int(t["setup"]), "Modal %s" % String(t["name"])):
		return false
	k["biz"] = biz
	k["mode"] = "own"
	k["lvl"] = 1
	k["stock"] = 100.0
	k["price"] = 1
	k["promo"] = 0
	G.add_xp(40)
	G.sfx("good")
	G.toast.emit("%s dibuka di Kios %d" % [String(t["name"]), i + 1])
	G.mark()
	return true


static func restock(i: int) -> bool:
	var k: Dictionary = G.kios[i]
	var c: int = restock_cost(i)
	if c <= 0:
		return false
	if not G.spend(c, "Belanja stok %s" % tname(String(k["biz"]))):
		return false
	k["stock"] = 100.0
	G.progress("restock")
	G.sfx("coin")
	G.mark()
	return true


static func set_price(i: int, p: int) -> void:
	(G.kios[i] as Dictionary)["price"] = clampi(p, 0, 2)
	G.mark()


static func promo(i: int) -> bool:
	var k: Dictionary = G.kios[i]
	if int(k["promo"]) > 0:
		return false
	if not G.spend(500000 * int(k["lvl"]), "Promo %s" % tname(String(k["biz"]))):
		return false
	k["promo"] = 3
	G.sfx("good")
	G.mark()
	return true


static func upgrade(i: int) -> bool:
	var k: Dictionary = G.kios[i]
	if int(k["lvl"]) >= 3 or String(k["mode"]) != "own":
		return false
	if not G.spend(upgrade_cost(i), "Upgrade %s" % tname(String(k["biz"]))):
		return false
	k["lvl"] = int(k["lvl"]) + 1
	G.add_xp(50)
	G.sfx("good")
	G.toast.emit("%s naik ke Lv %d" % [tname(String(k["biz"])), int(k["lvl"])])
	G.mark()
	return true


static func toggle_auto(i: int) -> void:
	var k: Dictionary = G.kios[i]
	k["auto"] = not bool(k["auto"])
	G.mark()


# Tutup usaha: uang kembali 50% modal.
static func close_biz(i: int) -> void:
	var k: Dictionary = G.kios[i]
	if String(k["biz"]) == "":
		return
	if String(k["mode"]) == "own":
		var back: int = int(float((TYPES[String(k["biz"])] as Dictionary)["setup"]) * 0.5)
		G.add_money(back, true, "Jual usaha %s" % tname(String(k["biz"])))
	var keep_built: bool = bool(k["built"])
	G.kios[i] = blank()
	(G.kios[i] as Dictionary)["built"] = keep_built
	G.mark()


# ------------------------------------------------------------ Penyewa
static func gen_tenants(i: int) -> void:
	var k: Dictionary = G.kios[i]
	var names: Array = ["Pak Agus", "Bu Sari", "Mas Doni", "Mbak Rina", "Pak Haji Salim", "Bu Yuni", "Kang Asep", "Teh Lilis", "Bang Roni", "Mbak Dewi", "Pak Wayan", "Bu Tini"]
	var opts: Array = []
	var pool: Array = []
	for t in ORDER:
		if G.level >= int((TYPES[t] as Dictionary)["rent_lvl"]):
			pool.append(t)
	pool.shuffle()
	for j in mini(3, pool.size()):
		var t2: String = String(pool[j])
		var base: float = float((TYPES[t2] as Dictionary)["rent"])
		opts.append({"biz": t2, "tenant": String(names[randi() % names.size()]), "rent": int(base * randf_range(0.85, 1.2) * (1.0 + 0.03 * float(G.level - 1)))})
	k["offers"] = opts
	G.mark()


static func accept_tenant(i: int, j: int) -> bool:
	var k: Dictionary = G.kios[i]
	var opts: Array = k["offers"]
	if j >= opts.size() or not bool(k["built"]) or String(k["biz"]) != "":
		return false
	var o: Dictionary = opts[j]
	k["biz"] = String(o["biz"])
	k["mode"] = "rent"
	k["tenant"] = String(o["tenant"])
	k["rent"] = int(o["rent"])
	k["rent_mult"] = 1.0
	k["since"] = G.day
	k["bad_days"] = 0
	k["offers"] = []
	G.add_xp(30)
	G.sfx("good")
	G.toast.emit("%s menyewa Kios %d (%s)" % [String(o["tenant"]), i + 1, tname(String(o["biz"]))])
	G.mark()
	return true


static func adjust_rent(i: int, up: bool) -> void:
	var k: Dictionary = G.kios[i]
	k["rent_mult"] = clampf(float(k["rent_mult"]) + (0.1 if up else -0.1), 0.7, 1.5)
	G.mark()


# Kondisi pasar untuk penyewa: [label, warna kode]
static func market_label(i: int) -> String:
	var f: float = float(neighbor_mult(i)["m"]) * traffic() / 0.9
	if f >= 1.15:
		return "Ramai"
	if f >= 0.95:
		return "Normal"
	if f >= 0.75:
		return "Sepi"
	return "Sangat sepi"


# ------------------------------------------------------------ Harian
static func day_tick() -> void:
	ensure()
	for i in N_KIOS:
		var k: Dictionary = G.kios[i]
		if String(k["biz"]) == "":
			continue
		if String(k["mode"]) == "own":
			if int(k["promo"]) > 0:
				k["promo"] = int(k["promo"]) - 1
			if float(k["stock"]) > 0.0:
				k["stock"] = maxf(0.0, float(k["stock"]) - burn_day(i))
			if bool(k["auto"]) and float(k["stock"]) < 30.0:
				var c: int = int(float(restock_cost(i)) * 1.1)
				if G.money >= c and c > 0:
					G.spend(c, "Belanja stok (otomatis) %s" % tname(String(k["biz"])))
					k["stock"] = 100.0
			if float(k["stock"]) <= 0.0 and G.day % 3 == 0:
				G.toast.emit("Stok %s di Kios %d HABIS!" % [tname(String(k["biz"])), i + 1])
		else:
			var f: float = float(neighbor_mult(i)["m"]) * traffic() / 0.9
			if f < 0.8 or float(k["rent_mult"]) > 1.25:
				k["bad_days"] = int(k["bad_days"]) + 1
			else:
				k["bad_days"] = maxi(0, int(k["bad_days"]) - 1)
			if int(k["bad_days"]) >= 12 and randf() < 0.35:
				G.toast.emit("%s menutup usaha dan keluar dari Kios %d (sepi/sewa terlalu mahal)" % [String(k["tenant"]), i + 1])
				var keep: bool = bool(k["built"])
				G.kios[i] = blank()
				(G.kios[i] as Dictionary)["built"] = keep
				G.add_rep(-1.0)
	run_bookings()
	_roll_offers()


# ------------------------------------------------------------ Peluang
static func pool_def(id: String) -> Dictionary:
	for p in POOL:
		if String(p["id"]) == id:
			return p
	return {}


static func eligible(p: Dictionary) -> bool:
	for n in (p["needs"] as Array):
		var s: String = String(n)
		if s == "built":
			var ok: bool = false
			for id in G.plots:
				if int((G.plots[id] as Dictionary)["tier"]) > 0:
					ok = true
			if not ok:
				return false
		elif s == "tenants2":
			if G.occupied_count() < 2:
				return false
		elif s == "empty_unit":
			if G.empty_units().is_empty():
				return false
		elif s == "kios":
			if built_count() <= 0:
				return false
		elif s == "laundry":
			var has: bool = false
			for i in N_KIOS:
				if type_of(i) == "laundry" and String((G.kios[i] as Dictionary)["mode"]) == "own":
					has = true
			if not has:
				return false
		elif s.begins_with("lvl:"):
			if G.level < int(s.substr(4)):
				return false
	return true


# Venue (tempat) yang dipakai tiap peluang, dan durasi default (hari). Peluang pada venue yang sama tidak boleh bentrok.
const META: Dictionary = {
	"catering_arisan": {"venues": ["dapur"], "dur": 1},
	"catering_kantor": {"venues": ["dapur"], "dur": 3},
	"syuting_sinetron": {"venues": ["halaman"], "dur": 1, "choice_dur": [1, 3, 1], "choice_venues": [["halaman"], ["halaman", "unit"], ["halaman"]]},
	"syuting_iklan": {"venues": ["halaman"], "dur": 1},
	"prewed": {"venues": ["halaman"], "dur": 1},
	"hajatan": {"venues": ["halaman"], "dur": 1},
	"bazar": {"venues": ["pasar"], "dur": 2},
	"kos_harian": {"venues": ["unit"], "dur": 3, "choice_dur": [3, 7]},
	"parkir": {"venues": ["halaman"], "dur": 1},
	"laundry_hotel": {"venues": ["laundry"], "dur": 2},
	"billboard": {"venues": ["dinding"], "dur": 1},
	"les_aula": {"venues": ["teras"], "dur": 4},
}
const VENUE_NAMES: Dictionary = {"halaman": "Halaman", "dapur": "Dapur", "unit": "Unit kosong", "pasar": "Pasar Kampung", "laundry": "Laundry", "dinding": "Dinding", "teras": "Teras"}


static func date_text(d: int) -> String:
	return "Bln %d Hr %d" % [(d - 1) / G.MONTH_DAYS + 1, (d - 1) % G.MONTH_DAYS + 1]


static func choice_dur(id: String, ci: int) -> int:
	var m: Dictionary = META.get(id, {})
	var cd: Array = m.get("choice_dur", [])
	if ci < cd.size():
		return int(cd[ci])
	return int(m.get("dur", 1))


static func choice_venues(id: String, ci: int) -> Array:
	var m: Dictionary = META.get(id, {})
	var cv: Array = m.get("choice_venues", [])
	if ci < cv.size():
		return cv[ci]
	return m.get("venues", [])


# Cari bentrokan jadwal. Mengembalikan teks bentrok atau "".
static func conflict(id: String, ci: int, start: int) -> String:
	var dur: int = choice_dur(id, ci)
	var vs: Array = choice_venues(id, ci)
	for b in G.bookings:
		var bs: int = int(b["start"])
		var be: int = bs + int(b["dur"]) - 1
		if start > be or start + dur - 1 < bs:
			continue
		for v in (b["venues"] as Array):
			if vs.has(v):
				return "Bentrok: %s (%s)" % [String(b["title"]), date_text(bs) if int(b["dur"]) <= 1 else "%s-%d" % [date_text(bs), (be - 1) % G.MONTH_DAYS + 1]]
	return ""


static func _roll_offers() -> void:
	# tawaran yang tanggalnya sudah lewat tanpa dipesan hangus
	var keep: Array = []
	for o in G.offers:
		if o.has("start") and int(o["start"]) > G.day:
			keep.append(o)
	G.offers = keep
	if G.offers.size() >= 3:
		return
	if G.day - G.last_offer_day < 2 or randf() > 0.55:
		return
	var cands: Array = []
	for p in POOL:
		if not eligible(p):
			continue
		var id: String = String(p["id"])
		var dup: bool = false
		for o in G.offers:
			if String(o["id"]) == id:
				dup = true
		for b in G.bookings:
			if String(b["id"]) == id:
				dup = true
		if G.day - int(G.offer_cd.get(id, -99)) < 8:
			dup = true
		if not dup:
			cands.append(p)
	if cands.is_empty():
		return
	var pick: Dictionary = cands[randi() % cands.size()]
	var start: int = G.day + randi_range(3, 8)
	G.offers.append({"id": String(pick["id"]), "start": start})
	G.offer_cd[String(pick["id"])] = G.day
	G.last_offer_day = G.day
	G.toast.emit("Peluang baru: %s (%s)" % [String(pick["title"]), date_text(start)])
	G.mark()


static func ensure_offers() -> void:
	if G.offers.is_empty() and G.bookings.is_empty() and G.last_offer_day < 0:
		for p in POOL:
			if eligible(p):
				G.offers.append({"id": String(p["id"]), "start": G.day + 3})
				G.offer_cd[String(p["id"])] = G.day
				G.last_offer_day = G.day
				break


static func choice_cost(ch: Dictionary) -> int:
	return int(float(ch["cost"]) * lvmul())


static func choice_range(ch: Dictionary) -> Array:
	return [int(float(ch["gmin"]) * lvmul()), int(float(ch["gmax"]) * lvmul())]


static func choice_p(def: Dictionary, ch: Dictionary) -> float:
	var p: float = float(ch["p"])
	if ch.has("food_bonus"):
		if G.warung_level > 0 or has_type("warmindo") or has_type("nasgor") or has_type("baso"):
			p += float(ch["food_bonus"])
	if p < 1.0:
		p += (G.reputation - 50.0) / 500.0
	return clampf(p, 0.05, 1.0)


static func _lose(n: int, what: String) -> int:
	var real: int = mini(n, G.money)
	if real <= 0:
		return 0
	G.money -= real
	G.stats["expense"] = int(G.stats["expense"]) + real
	G.stats["m_expense"] = int(G.stats["m_expense"]) + real
	G.log_tx("out", what, real)
	return real


static func book(idx: int, ci: int) -> Dictionary:
	if idx < 0 or idx >= G.offers.size():
		return {"ok": false, "text": "Tawaran sudah tidak ada."}
	var o: Dictionary = G.offers[idx]
	var def: Dictionary = pool_def(String(o["id"]))
	var ch: Dictionary = (def["choices"] as Array)[ci]
	var cf: String = conflict(String(o["id"]), ci, int(o["start"]))
	if cf != "":
		return {"ok": false, "text": cf}
	var cost: int = choice_cost(ch)
	if cost > 0 and not G.spend(cost, "Peluang: %s (modal)" % String(def["title"])):
		return {"ok": false, "text": "Uang tidak cukup."}
	G.bookings.append({"id": String(o["id"]), "ci": ci, "start": int(o["start"]), "dur": choice_dur(String(o["id"]), ci),
		"venues": choice_venues(String(o["id"]), ci).duplicate(), "cost": cost, "title": String(def["title"]), "label": String(ch["label"])})
	G.offers.remove_at(idx)
	G.progress("book")
	G.sfx("good")
	G.mark()
	return {"ok": true, "text": "Dijadwalkan: %s pada %s." % [String(def["title"]), date_text(int(o["start"]))]}


static func cancel_booking(i: int) -> void:
	if i < 0 or i >= G.bookings.size():
		return
	var b: Dictionary = G.bookings[i]
	if int(b["start"]) <= G.day:
		return
	var back: int = int(int(b["cost"]) / 2)
	if back > 0:
		G.add_money(back, true, "Pembatalan peluang (50%)")
	G.add_rep(-0.5)
	G.bookings.remove_at(i)
	G.mark()


static func active_booking() -> Dictionary:
	for b in G.bookings:
		if G.day >= int(b["start"]) and G.day <= int(b["start"]) + int(b["dur"]) - 1:
			return b
	return {}


# Dipanggil tiap hari baru: mulai & selesaikan acara terjadwal.
static func run_bookings() -> void:
	var rest: Array = []
	for b in G.bookings:
		var end_day: int = int(b["start"]) + int(b["dur"]) - 1
		if G.day == int(b["start"]) and int(b["dur"]) > 1:
			G.toast.emit("%s dimulai (selesai %s)" % [String(b["title"]), date_text(end_day)])
		if G.day >= end_day:
			var r: Dictionary = _execute(b)
			G.job_log.push_front({"d": G.day, "t": String(b["title"]), "ok": bool(r["ok"]), "text": String(r["text"])})
			while G.job_log.size() > 8:
				G.job_log.pop_back()
			G.toast.emit("%s selesai. %s" % [String(b["title"]), String(r["text"])])
		else:
			rest.append(b)
	G.bookings = rest


static func _execute(b: Dictionary) -> Dictionary:
	var def: Dictionary = pool_def(String(b["id"]))
	var ch: Dictionary = (def["choices"] as Array)[int(b["ci"])]
	var label: String = "Peluang: %s" % String(def["title"])
	var ok: bool = randf() < choice_p(def, ch)
	var text: String = ""
	var rg: Array = choice_range(ch)
	if ok:
		var gain: int = rg[0] if rg[0] == rg[1] else randi_range(rg[0], rg[1])
		if gain > 0:
			G.add_money(gain, true, label)
		text = "%s  (+%s)" % [String(ch["ok"]), G.rp_short(gain)]
		if ch.has("sat"):
			_sat_all(float(ch["sat"]))
		if ch.has("sat_all"):
			_sat_all(float(ch["sat_all"]))
		if ch.has("bond"):
			for tid in G.tenants:
				var tn: Dictionary = G.tenants[tid]
				tn["bond"] = clampf(float(tn.get("bond", 0.0)) + float(ch["bond"]), 0.0, 100.0)
		if ch.has("rep"):
			G.add_rep(float(ch["rep"]))
		G.add_xp(int(ch.get("xp", 10)))
		G.sfx("good")
	else:
		var loss: int = int(float(ch["loss"]) * lvmul())
		var real: int = _lose(loss, label + " (rugi)")
		text = "%s  (rugi %s)" % [String(ch["bad"]), G.rp_short(real)]
		if ch.has("sat"):
			_sat_all(float(ch["sat"]) * 0.5)
		G.add_rep(-1.0 if float(ch.get("rep", 0.0)) >= 0.0 else float(ch["rep"]) * 0.5)
		G.add_xp(5)
		G.sfx("bad")
	G.jobs_done += 1
	G.progress("job")
	G.mark()
	return {"ok": ok, "text": text}


static func _sat_all(v: float) -> void:
	for tid in G.tenants:
		var t: Dictionary = G.tenants[tid]
		t["sat"] = clampf(float(t["sat"]) + v, 0.0, 100.0)


static func decline(idx: int) -> void:
	if idx >= 0 and idx < G.offers.size():
		G.offers.remove_at(idx)
		G.mark()
