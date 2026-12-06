extends RefCounted
## Database statis DJuragan Kontrakan: tipe bangunan, kavling, penghuni, drama, fasilitas, keuangan.

const MAX_LEVEL: int = 60

# Paket Diamond (dibeli lewat token). Konversi Diamond ke uang tunai naik seiring level.
const DIAMOND_PACKS: Array = [1, 10, 25, 50, 100, 500]
const DIAMOND_SELL_BASE: int = 2000000     # Rp per Diamond pada Level 1
const DIAMOND_SELL_STEP: float = 0.10      # tambahan 10% per level

# ---------------------------------------------------------------- Bangunan
# time = menit permainan untuk membangun. rent = sewa dasar per unit per bulan.
const TIERS: Dictionary = {
	1: {"name": "Petakan", "units": 4, "cost": 20000000, "time": 60, "rent": 3000000, "bill_unit": 250000, "maint": 400000},
	2: {"name": "Minimalis", "units": 6, "cost": 50000000, "time": 120, "rent": 5500000, "bill_unit": 400000, "maint": 900000},
	3: {"name": "Cluster", "units": 8, "cost": 120000000, "time": 180, "rent": 10000000, "bill_unit": 700000, "maint": 2500000},
}

# ---------------------------------------------------------------- Kavling (meter, x/z)
# zone: A, B, D(danau), C(perempatan), S(seberang jembatan)
const PLOT_SIZE: Vector2 = Vector2(12.0, 10.0)
const PLOTS: Array = [
	{"id": "A1", "zone": "A", "pos": Vector2(-10, -9), "price": 0, "lvl": 1},
	{"id": "A2", "zone": "A", "pos": Vector2(-24, -9), "price": 7000000, "lvl": 1},
	{"id": "A3", "zone": "A", "pos": Vector2(-10, -22), "price": 9000000, "lvl": 2},
	{"id": "A4", "zone": "A", "pos": Vector2(-24, -22), "price": 10000000, "lvl": 3},
	{"id": "B1", "zone": "B", "pos": Vector2(10, -9), "price": 18000000, "lvl": 5},
	{"id": "B2", "zone": "B", "pos": Vector2(24, -9), "price": 24000000, "lvl": 8},
	{"id": "B3", "zone": "B", "pos": Vector2(10, -22), "price": 33000000, "lvl": 12},
	{"id": "B4", "zone": "B", "pos": Vector2(24, -22), "price": 45000000, "lvl": 25},
	{"id": "D1", "zone": "D", "pos": Vector2(-10, 9), "price": 54000000, "lvl": 18},
	{"id": "D2", "zone": "D", "pos": Vector2(-24, 9), "price": 72000000, "lvl": 22},
	{"id": "C1", "zone": "C", "pos": Vector2(24, 9), "price": 90000000, "lvl": 30},
	{"id": "F1", "zone": "C", "pos": Vector2(24, 22), "price": 240000000, "lvl": 45},
	{"id": "E1", "zone": "S", "pos": Vector2(-8, 46), "price": 480000000, "lvl": 50},
	{"id": "E2", "zone": "S", "pos": Vector2(8, 46), "price": 720000000, "lvl": 50},
]
const ZONE_NAMES: Dictionary = {
	"A": "BLOK A - KONTRAKAN UTAMA", "B": "BLOK B", "D": "TEPI DANAU", "C": "PEREMPATAN", "S": "SEBERANG JEMBATAN",
}
const BRIDGE_LEVEL: int = 50

# ---------------------------------------------------------------- Warung
const WARUNG_COST: int = 20000000
const WARUNG_LEVELS: Array = [
	{"name": "Warung Kelontong", "income": 80000, "cost": 0},
	{"name": "Warung Lengkap", "income": 170000, "cost": 30000000},
	{"name": "Minimarket Mini", "income": 360000, "cost": 90000000},
]

# ---------------------------------------------------------------- Fasilitas (global)
const FACILITIES: Array = [
	{"id": "jemuran", "name": "Area Jemuran Bersama", "cost": 10000000, "lvl": 1, "sat": 2, "desc": "Mengurangi konflik jemuran."},
	{"id": "parkir", "name": "Parkiran Motor Rapi", "cost": 15000000, "lvl": 2, "sat": 3, "desc": "Mengurangi konflik parkir."},
	{"id": "taman", "name": "Taman Kecil", "cost": 18000000, "lvl": 4, "sat": 5, "rep": 2, "desc": "Penghuni lebih betah, reputasi naik."},
	{"id": "tandon", "name": "Tandon Air", "cost": 20000000, "lvl": 5, "bill": 0.15, "desc": "Tagihan air turun 15%."},
	{"id": "cctv", "name": "CCTV 24 Jam", "cost": 25000000, "lvl": 7, "sat": 2, "rep": 2, "desc": "Mengurangi kehilangan barang."},
	{"id": "wifi", "name": "WiFi Gratis", "cost": 30000000, "lvl": 10, "sat": 4, "rent": 0.05, "desc": "Sewa naik 5%, kepuasan naik."},
	{"id": "genset", "name": "Panel Surya & Genset", "cost": 60000000, "lvl": 15, "bill": 0.20, "desc": "Tagihan listrik turun 20%."},
	{"id": "satpam", "name": "Pos Satpam", "cost": 80000000, "lvl": 20, "sat": 3, "rep": 4, "desc": "Menekan penghuni nunggak dan maling."},
]

# ---------------------------------------------------------------- Keuangan
const LOANS: Array = [
	{"id": "kecil", "name": "KUR Mikro", "amount": 10000000, "months": 10, "interest": 0.10, "lvl": 1, "kind": "bank"},
	{"id": "sedang", "name": "Kredit Usaha", "amount": 50000000, "months": 12, "interest": 0.15, "lvl": 8, "kind": "bank"},
	{"id": "besar", "name": "Kredit Investasi", "amount": 250000000, "months": 24, "interest": 0.18, "lvl": 20, "kind": "bank"},
]
const MAX_LOANS: int = 3

# Pinjol: cair instan dari level 1, tanpa syarat, tetapi bunga sangat besar dan risikonya berat.
# fee = biaya admin yang langsung dipotong dari dana cair. interest = total bunga selama tenor.
const PINJOL: Array = [
	{"id": "pj_kilat", "name": "Pinjol Kilat", "amount": 5000000, "months": 2, "interest": 0.45, "fee": 0.10, "lvl": 1, "kind": "pinjol"},
	{"id": "pj_cepat", "name": "Dana Cepat Cair", "amount": 20000000, "months": 3, "interest": 0.80, "fee": 0.10, "lvl": 1, "kind": "pinjol"},
	{"id": "pj_sultan", "name": "Pinjol Sultan", "amount": 75000000, "months": 4, "interest": 1.30, "fee": 0.12, "lvl": 1, "kind": "pinjol"},
]
const MAX_PINJOL: int = 2
const PINJOL_PENALTY: float = 0.25      # denda gagal bayar (dari cicilan), menambah cicilan bulan berikutnya
const PINJOL_SEIZE: float = 0.20        # sitaan dari uang tunai bila gagal bayar 2 bulan beruntun

# Aset investasi: harga bergerak setiap hari (drift = tren harian, vol = gejolak harian,
# mood = kepekaan terhadap sentimen pasar, jump = peluang lonjakan/anjlok mendadak, fee = biaya jual).
# Semua terbuka sejak Level 1.
const INVEST: Array = [
	{"id": "deposito", "name": "Deposito", "tag": "Aman", "desc": "Bunga tetap harian (sekitar 1% per bulan). Nyaris tanpa risiko.", "price": 1000000.0, "unit": "unit",
		"drift": 0.00033, "vol": 0.0, "mood": 0.0, "jump": 0.0, "fee": 0.0, "lvl": 1},
	{"id": "reksa", "name": "Reksa Dana", "tag": "Rendah", "desc": "Campuran saham dan obligasi. Naik turun pelan.", "price": 1500.0, "unit": "unit",
		"drift": 0.0003, "vol": 0.006, "mood": 0.5, "jump": 0.0, "fee": 0.002, "lvl": 1},
	{"id": "emas", "name": "Emas", "tag": "Sedang", "desc": "Penjaga nilai. Cenderung naik saat pasar panik.", "price": 1250000.0, "unit": "gram",
		"drift": 0.0002, "vol": 0.009, "mood": -0.3, "jump": 0.0, "fee": 0.005, "lvl": 1},
	{"id": "saham", "name": "Saham DJKP", "tag": "Tinggi", "desc": "Saham perusahaan properti. Peluang untung besar, bisa rugi besar.", "price": 5000.0, "unit": "lembar",
		"drift": 0.0004, "vol": 0.022, "mood": 1.0, "jump": 0.01, "fee": 0.003, "lvl": 1},
	{"id": "btc", "name": "Bitcoin (BTC)", "tag": "Sangat tinggi", "desc": "Kripto terbesar. Bisa melonjak atau anjlok puluhan persen dalam sehari.", "price": 1600000000.0, "unit": "BTC",
		"drift": 0.0008, "vol": 0.045, "mood": 1.4, "jump": 0.04, "fee": 0.01, "lvl": 1},
	{"id": "alt", "name": "Altcoin Meme", "tag": "Judi", "desc": "Koin receh viral. Bisa 5x lipat, bisa nyaris nol dalam seminggu.", "price": 3500.0, "unit": "koin",
		"drift": 0.0, "vol": 0.09, "mood": 1.6, "jump": 0.08, "fee": 0.01, "lvl": 1},
	{"id": "tanah", "name": "Tanah Kavling", "tag": "Stabil", "desc": "Harga per m2. Naik perlahan mengikuti pembangunan. Biaya notaris & pajak saat dijual.", "price": 2000000.0, "unit": "m2",
		"drift": 0.0006, "vol": 0.0025, "mood": 0.1, "jump": 0.0, "fee": 0.03, "lvl": 1},
]
const MARKET_HISTORY_DAYS: int = 60

const BRANCHES: Array = [
	{"id": "jogja", "name": "Jogja", "lvl": 15, "cost": 250000000, "income": 900000, "bill": 200000},
	{"id": "bali", "name": "Bali", "lvl": 15, "cost": 400000000, "income": 1500000, "bill": 350000},
]

# ---------------------------------------------------------------- Penghuni
const FIRST_M: Array = ["Budi", "Agus", "Dedi", "Eko", "Fajar", "Gilang", "Hendra", "Irfan", "Joko", "Kurnia", "Lukman", "Made", "Nanda", "Oki", "Panji", "Rizky", "Slamet", "Tono", "Udin", "Yoga"]
const FIRST_F: Array = ["Ani", "Bunga", "Citra", "Dewi", "Evi", "Fitri", "Gita", "Heni", "Indah", "Juwita", "Kartika", "Lestari", "Maya", "Novi", "Putri", "Rina", "Sari", "Tini", "Wati", "Yuni"]
const LAST: Array = ["Santoso", "Wijaya", "Pratama", "Hidayat", "Nugroho", "Saputra", "Kusuma", "Lubis", "Siregar", "Purnomo", "Setiawan", "Rahayu", "Hakim", "Mulyadi", "Susanto"]

# tier: 1 = petakan, 2 = minimalis, 3 = cluster. look = jenis model manusia.
const JOBS: Array = [
	{"name": "Mahasiswa", "tier": 1, "look": "neng"},
	{"name": "Karyawan Pabrik", "tier": 1, "look": "mang"},
	{"name": "Driver Ojol", "tier": 1, "look": "ojol"},
	{"name": "Satpam", "tier": 1, "look": "mang"},
	{"name": "Pedagang Pasar", "tier": 2, "look": "ibu"},
	{"name": "Guru Honorer", "tier": 2, "look": "ibu"},
	{"name": "Perawat", "tier": 2, "look": "neng"},
	{"name": "Montir", "tier": 2, "look": "mang"},
	{"name": "Pegawai Bank", "tier": 3, "look": "mang"},
	{"name": "Freelancer IT", "tier": 3, "look": "neng"},
	{"name": "PNS", "tier": 3, "look": "rt"},
	{"name": "Dokter Umum", "tier": 3, "look": "ibu"},
]

# good: sifat baik atau buruk. hint: kesan awal yang terlihat saat wawancara.
const TRAITS: Dictionary = {
	"disiplin": {"name": "Disiplin", "good": true, "hint": "Datang tepat waktu, rapi berkas."},
	"rapi": {"name": "Rapi", "good": true, "hint": "Bajunya bersih dan tertata."},
	"ramah": {"name": "Ramah", "good": true, "hint": "Senyum dan menyapa duluan."},
	"tenang": {"name": "Tenang", "good": true, "hint": "Bicaranya pelan dan sopan."},
	"nunggak": {"name": "Suka Menunggak", "good": false, "hint": "Menawar harga cukup alot."},
	"berisik": {"name": "Berisik", "good": false, "hint": "Suaranya keras, bawa banyak teman."},
	"jorok": {"name": "Kurang Bersih", "good": false, "hint": "Penampilannya agak berantakan."},
	"cerewet": {"name": "Cerewet", "good": false, "hint": "Banyak sekali pertanyaan dan permintaan."},
}
const BACKGROUND_CHECK_COST: int = 50000

# ---------------------------------------------------------------- Drama tetangga
# Efek opsi: money, sat (penghuni terkait), sat_all, rep, xp, pay (pecahan sewa dilunasi),
# evict, fix (atap diperbaiki), disc (diskon sewa), chance {p, ok:{...}, fail:{...}}
const EVENTS: Array = [
	{"id": "nunggak", "title": "Sewa Belum Dibayar", "icon": "coin", "urgent": false, "weight": 0, "who": 1,
		"text": "{n} belum membayar sewa bulan ini. Katanya uangnya belum ada.",
		"options": [
			{"label": "Tegur Halus", "chance": {"p": 0.65,
				"ok": {"pay": 1.0, "sat": -2, "rep": 1, "xp": 12, "text": "{n} minta maaf dan langsung melunasi."},
				"fail": {"sat": -4, "xp": 4, "text": "{n} berjanji membayar minggu depan, tapi belum ada uang."}}},
			{"label": "Beri Keringanan", "eff": {"pay": 0.5, "sat": 8, "rep": 2, "xp": 10, "text": "{n} membayar setengah dan berterima kasih."}},
			{"label": "Denda 10%", "eff": {"pay": 1.1, "sat": -12, "rep": -2, "xp": 6, "text": "{n} membayar lunas plus denda, dengan wajah kesal."}},
			{"label": "Usir", "eff": {"evict": true, "rep": -3, "xp": 0, "text": "{n} diminta pindah. Unit kembali kosong."}},
		]},
	{"id": "jemuran", "title": "Konflik Jemuran", "icon": "chat", "urgent": false, "weight": 14, "who": 2, "needs_none": "jemuran",
		"text": "{n} dan {m} ribut soal jemuran yang saling menutupi di halaman.",
		"options": [
			{"label": "Tegur Halus", "eff": {"sat": -2, "rep": 1, "xp": 8, "text": "Keduanya paham dan saling mengalah."}},
			{"label": "Buat Aturan Jemuran (Rp 300rb)", "eff": {"money": -300000, "sat_all": 3, "rep": 1, "xp": 15, "text": "Jadwal jemuran dibuat. Suasana kembali tenang."}},
			{"label": "Abaikan", "eff": {"sat": -8, "rep": -2, "text": "Keributan berlanjut dan kedua penghuni jengkel."}},
		]},
	{"id": "parkir", "title": "Parkir Motor Menghalangi", "icon": "chat", "urgent": false, "weight": 14, "who": 2, "needs_none": "parkir",
		"text": "Motor {n} parkir menghalangi motor {m}. Mereka berdebat di teras.",
		"options": [
			{"label": "Tegur Halus", "eff": {"sat": -2, "rep": 1, "xp": 8, "text": "{n} memindahkan motornya."}},
			{"label": "Atur Garis Parkir (Rp 500rb)", "eff": {"money": -500000, "sat_all": 3, "rep": 2, "xp": 15, "text": "Garis parkir dicat. Semua tertib."}},
			{"label": "Denda Rp 100rb", "eff": {"money": 100000, "sat": -6, "rep": -1, "text": "{n} membayar denda sambil menggerutu."}},
		]},
	{"id": "berisik", "title": "Komplain Berisik", "icon": "chat", "urgent": false, "weight": 12, "who": 1, "trait": "berisik",
		"text": "Tetangga komplain: {n} memutar musik keras sampai tengah malam.",
		"options": [
			{"label": "Tegur Halus", "chance": {"p": 0.7,
				"ok": {"sat": -1, "rep": 1, "xp": 10, "text": "{n} berjanji memelankan suara."},
				"fail": {"sat": -3, "rep": -1, "text": "{n} tersinggung dan tetap berisik."}}},
			{"label": "Denda Rp 150rb", "eff": {"money": 150000, "sat": -8, "rep": 0, "xp": 5, "text": "Denda dibayar, suasana jadi dingin."}},
			{"label": "Pasang Peredam (Rp 1,2jt)", "eff": {"money": -1200000, "sat": 6, "rep": 2, "xp": 20, "text": "Peredam suara terpasang. Semua lega."}},
		]},
	{"id": "bocor", "title": "Atap Bocor!", "icon": "tools", "urgent": true, "weight": 30, "who": 1, "rain": true,
		"text": "Hujan deras! Atap kamar {n} bocor dan air menetes ke kasur.",
		"options": [
			{"label": "Perbaiki Cepat (Rp 2,5jt)", "eff": {"money": -2500000, "sat": 10, "rep": 3, "xp": 25, "fix": true, "text": "Tukang datang cepat. Atap beres, {n} sangat terbantu."}},
			{"label": "Tambal Sendiri (Rp 400rb)", "chance": {"p": 0.5,
				"ok": {"money": -400000, "sat": 4, "rep": 1, "xp": 15, "fix": true, "text": "Tambalan berhasil, bocor berhenti."},
				"fail": {"money": -400000, "sat": -12, "rep": -2, "text": "Tambalan gagal. Air masih menetes."}}},
			{"label": "Tunda", "eff": {"sat": -12, "rep": -3, "text": "{n} kecewa. Kasurnya basah kuyup."}},
		]},
	{"id": "listrik", "title": "Token Listrik Habis", "icon": "bolt", "urgent": false, "weight": 10, "who": 1,
		"text": "Token listrik {n} habis tengah malam. Beliau minta disambungkan sementara.",
		"options": [
			{"label": "Pinjamkan (Rp 100rb)", "eff": {"money": -100000, "sat": 6, "rep": 1, "xp": 8, "text": "{n} sangat berterima kasih."}},
			{"label": "Tolak", "eff": {"sat": -4, "xp": 2, "text": "{n} menggerutu lalu pergi beli token."}},
		]},
	{"id": "maling", "title": "Motor Hilang!", "icon": "chat", "urgent": true, "weight": 8, "who": 1, "block": ["cctv", "satpam"],
		"text": "Motor {n} hilang dari parkiran semalam! Beliau panik dan minta pertanggungjawaban.",
		"options": [
			{"label": "Lapor Polisi", "chance": {"p": 0.4,
				"ok": {"sat": 6, "rep": 2, "xp": 20, "text": "Motor ditemukan polisi. {n} lega."},
				"fail": {"sat": -6, "rep": -1, "text": "Belum ada hasil. {n} kecewa."}}},
			{"label": "Ganti Rugi (Rp 3jt)", "eff": {"money": -3000000, "sat": 12, "rep": 4, "xp": 20, "text": "Kamu mengganti rugi. Reputasimu naik."}},
			{"label": "Abaikan", "eff": {"sat": -15, "rep": -5, "text": "{n} marah besar dan menyebarkan kabar buruk."}},
		]},
	{"id": "pindah", "title": "Mau Pindah", "icon": "chat", "urgent": false, "weight": 9, "who": 1, "sat_below": 55,
		"text": "{n} bilang ingin pindah karena ada kontrakan lain yang lebih murah.",
		"options": [
			{"label": "Beri Diskon 10%", "eff": {"disc": 0.10, "sat": 12, "xp": 10, "text": "{n} setuju bertahan dengan sewa lebih murah."}},
			{"label": "Tawarkan Perbaikan (Rp 1jt)", "chance": {"p": 0.6,
				"ok": {"money": -1000000, "sat": 10, "rep": 1, "xp": 12, "text": "{n} puas dengan perbaikan dan bertahan."},
				"fail": {"money": -1000000, "sat": 0, "evict": true, "rep": -1, "text": "{n} tetap pindah."}}},
			{"label": "Biarkan Pergi", "eff": {"evict": true, "rep": -1, "text": "{n} pindah. Unit kembali kosong."}},
		]},
	{"id": "cat", "title": "Minta Cat Ulang", "icon": "brush", "urgent": false, "weight": 9, "who": 1,
		"text": "{n} minta kamarnya dicat ulang karena dinding mulai kusam.",
		"options": [
			{"label": "Cat Ulang (Rp 800rb)", "eff": {"money": -800000, "sat": 8, "rep": 1, "xp": 12, "text": "Kamar tampak baru. {n} senang."}},
			{"label": "Tidak Sekarang", "eff": {"sat": -6, "text": "{n} agak kecewa."}},
		]},
	{"id": "air", "title": "Air Mati", "icon": "tools", "urgent": false, "weight": 9, "who": 0,
		"text": "Air di kontrakan mati sejak pagi. Beberapa penghuni mengeluh di grup.",
		"options": [
			{"label": "Panggil Tukang (Rp 600rb)", "eff": {"money": -600000, "sat_all": 4, "rep": 1, "xp": 15, "text": "Pompa diperbaiki, air mengalir lagi."}},
			{"label": "Tunggu Saja", "eff": {"sat_all": -6, "rep": -2, "text": "Penghuni kesal harus ke musala untuk mandi."}},
		]},
	{"id": "iuran", "title": "Iuran Pak RT", "icon": "coin", "urgent": false, "weight": 8, "who": 0,
		"text": "Pak RT mampir menagih iuran keamanan dan kebersihan lingkungan sebesar Rp 300.000.",
		"options": [
			{"label": "Bayar (Rp 300rb)", "eff": {"money": -300000, "rep": 2, "xp": 10, "text": "Pak RT tersenyum puas. Namamu harum di kampung."}},
			{"label": "Nego Setengah", "chance": {"p": 0.5,
				"ok": {"money": -150000, "rep": 0, "xp": 8, "text": "Pak RT setuju separuh."},
				"fail": {"money": -300000, "rep": -2, "text": "Pak RT menolak dan agak tersinggung."}}},
		]},
	{"id": "hajatan", "title": "Pinjam Teras untuk Syukuran", "icon": "chat", "urgent": false, "weight": 8, "who": 1, "sat_above": 60,
		"text": "{n} ingin syukuran kecil dan minta izin memakai teras kontrakan.",
		"options": [
			{"label": "Izinkan", "eff": {"sat": 10, "rep": 2, "xp": 10, "tip": true, "text": "Acara meriah dan {n} menitip tip untukmu."}},
			{"label": "Tolak", "eff": {"sat": -5, "text": "{n} agak kecewa."}},
		]},
	# ----- Obrolan & momen penghuni (hubungan sosial) -----
	{"id": "ultah", "title": "Penghuni Ulang Tahun", "icon": "cake", "urgent": false, "weight": 0, "who": 1,
		"text": "Hari ini {n} berulang tahun. Beliau terlihat agak murung karena merayakannya sendirian di kamar.",
		"options": [
			{"label": "Beri Kado + Kue (Rp 200rb)", "eff": {"money": -200000, "sat": 12, "bond": 14, "rep": 2, "xp": 18, "text": "{n} terharu menerima kado dan kue dari juragannya. Hari ulang tahun jadi spesial!"}},
			{"label": "Ucapkan Selamat Saja", "eff": {"sat": 4, "bond": 5, "xp": 6, "text": "{n} tersenyum dan mengucapkan terima kasih."}},
			{"label": "Lewatkan", "eff": {"sat": -4, "bond": -4, "text": "{n} agak kecewa karena tidak ada yang ingat."}},
		]},
	{"id": "selametan", "title": "Undangan Selametan", "icon": "gift", "urgent": false, "weight": 8, "who": 1, "sat_above": 50,
		"text": "{n} mengadakan selametan kecil karena rezekinya lancar dan mengundang Juragan makan bersama di teras.",
		"options": [
			{"label": "Datang + Bawa Bingkisan (Rp 150rb)", "eff": {"money": -150000, "sat": 9, "bond": 10, "rep": 2, "xp": 16, "text": "Acara hangat. {n} berterima kasih dan warga lain ikut memuji Juragan."}},
			{"label": "Datang Saja", "eff": {"sat": 6, "bond": 6, "xp": 10, "text": "Kamu ikut makan nasi kuning. {n} senang."}},
			{"label": "Maaf, Tidak Bisa Hadir", "eff": {"sat": -3, "bond": -2, "text": "{n} maklum, tapi sedikit kecewa."}},
		]},
	{"id": "dapat_kerja", "title": "Dapat Kerja Baru!", "icon": "star", "urgent": false, "weight": 7, "who": 1,
		"text": "{n} baru saja diterima kerja di tempat yang lebih bagus. Gajinya naik dan beliau ingin berbagi kabar gembira.",
		"options": [
			{"label": "Traktir Makan (Rp 250rb)", "eff": {"money": -250000, "sat": 10, "bond": 10, "xp": 16, "newjob": true, "text": "{n} bahagia. Pekerjaan barunya membuat budget sewanya ikut naik."}},
			{"label": "Ucapkan Selamat", "eff": {"sat": 5, "bond": 5, "xp": 8, "newjob": true, "text": "{n} berterima kasih. Budget sewanya naik karena gaji baru."}},
			{"label": "Usul Naikkan Sewa 8%", "chance": {"p": 0.6,
				"ok": {"disc": -0.08, "sat": -2, "xp": 10, "newjob": true, "text": "{n} setuju sewa naik sedikit karena gajinya naik."},
				"fail": {"sat": -9, "bond": -6, "newjob": true, "text": "{n} tersinggung: baru dapat kerja langsung diminta naik sewa."}}},
		]},
	{"id": "wisuda", "title": "Mahasiswa Wisuda", "icon": "star", "urgent": false, "weight": 6, "who": 1, "job": ["Mahasiswa"],
		"text": "{n} akhirnya lulus kuliah dan akan wisuda minggu ini! Beliau mengundang Juragan sebagai 'orang tua kedua' di perantauan.",
		"options": [
			{"label": "Hadir + Beri Buket (Rp 250rb)", "eff": {"money": -250000, "sat": 14, "bond": 14, "rep": 3, "xp": 22, "text": "{n} menangis haru. Kamu dianggap keluarga sendiri."}},
			{"label": "Kirim Ucapan Selamat", "eff": {"sat": 6, "bond": 6, "xp": 8, "text": "{n} senang menerima pesanmu."}},
			{"label": "Tidak Menanggapi", "eff": {"sat": -5, "bond": -5, "text": "{n} merasa tidak diperhatikan."}},
		]},
	{"id": "sakit", "title": "Penghuni Sakit", "icon": "heart", "urgent": false, "weight": 9, "who": 1,
		"text": "{n} demam dua hari dan belum keluar kamar. Tetangga mengabarkan kepadamu.",
		"options": [
			{"label": "Antar ke Puskesmas (Rp 200rb)", "eff": {"money": -200000, "sat": 14, "bond": 12, "rep": 3, "xp": 20, "text": "{n} cepat pulih berkat bantuanmu dan sangat berterima kasih."}},
			{"label": "Kirim Bubur & Obat (Rp 80rb)", "eff": {"money": -80000, "sat": 8, "bond": 7, "rep": 1, "xp": 12, "text": "{n} terharu menerima kiriman bubur hangat."}},
			{"label": "Biarkan Istirahat", "eff": {"sat": -6, "bond": -4, "rep": -1, "text": "{n} sakit sendirian. Beliau agak kecewa."}},
		]},
	{"id": "nikah", "title": "Undangan Pernikahan", "icon": "heart", "urgent": false, "weight": 5, "who": 1, "sat_above": 55,
		"text": "{n} akan menikah! Undangan sederhana diselipkan di bawah pintu kontrakan untuk Juragan.",
		"options": [
			{"label": "Datang + Amplop (Rp 300rb)", "eff": {"money": -300000, "sat": 12, "bond": 12, "rep": 3, "xp": 22, "text": "Pesta meriah. {n} dan keluarga berterima kasih kepada Juragan."}},
			{"label": "Kirim Doa & Salam", "eff": {"sat": 4, "bond": 4, "xp": 8, "text": "{n} menerima doamu dengan senang hati."}},
			{"label": "Tidak Datang", "eff": {"sat": -5, "bond": -4, "rep": -1, "text": "{n} merasa kurang dihargai."}},
		]},
	{"id": "lahiran", "title": "Kabar Kelahiran", "icon": "gift", "urgent": false, "weight": 5, "who": 1, "sat_above": 55,
		"text": "Kabar bahagia! Keluarga {n} baru saja menyambut kelahiran bayi di kontrakan.",
		"options": [
			{"label": "Kirim Hadiah Bayi (Rp 300rb)", "eff": {"money": -300000, "sat": 14, "bond": 14, "rep": 3, "xp": 22, "text": "Hadiahmu membuat {n} sangat bahagia. Mereka berniat tinggal lama."}},
			{"label": "Ucapkan Selamat", "eff": {"sat": 6, "bond": 6, "xp": 10, "text": "{n} senang atas perhatianmu."}},
			{"label": "Abaikan", "eff": {"sat": -4, "bond": -3, "text": "{n} sedikit kecewa."}},
		]},
	{"id": "mudik", "title": "Pamit Mudik", "icon": "chat", "urgent": false, "weight": 7, "who": 1,
		"text": "{n} pamit mudik seminggu ke kampung halaman dan menitipkan kunci kamar.",
		"options": [
			{"label": "Beri Uang Saku (Rp 100rb)", "eff": {"money": -100000, "sat": 8, "bond": 8, "rep": 1, "xp": 12, "text": "{n} terharu dan berjanji membawakan oleh-oleh."}},
			{"label": "Pesan Hati-hati", "eff": {"sat": 3, "bond": 3, "xp": 5, "text": "{n} berangkat dengan tenang."}},
			{"label": "Minta Oleh-oleh Dulu", "eff": {"sat": 2, "bond": 1, "tip": true, "text": "{n} tertawa dan menjanjikan oleh-oleh khas kampung."}},
		]},
	{"id": "kerja_bakti", "title": "Kerja Bakti Kampung", "icon": "tools", "urgent": false, "weight": 7, "who": 0,
		"text": "Pak RT mengajak seluruh warga kerja bakti membersihkan selokan dan memperbaiki jalan gang Minggu ini.",
		"options": [
			{"label": "Ikut Memimpin + Konsumsi (Rp 150rb)", "eff": {"money": -150000, "sat_all": 3, "rep": 4, "xp": 18, "text": "Kampung bersih. Penghuni dan warga memuji Juragan yang turun tangan."}},
			{"label": "Kirim Perwakilan", "eff": {"rep": 1, "xp": 8, "text": "Perwakilanmu hadir. Warga mencatatnya."}},
			{"label": "Absen", "eff": {"rep": -3, "sat_all": -1, "text": "Warga membicarakan Juragan yang tidak muncul."}},
		]},
	{"id": "arisan", "title": "Arisan Warga", "icon": "coin", "urgent": false, "weight": 6, "who": 0,
		"text": "Ibu-ibu mengajak Juragan ikut arisan RT bulan ini. Tuan rumahnya belum ditentukan.",
		"options": [
			{"label": "Jadi Tuan Rumah (Rp 400rb)", "eff": {"money": -400000, "sat_all": 5, "rep": 4, "xp": 20, "text": "Arisan meriah di teras kontrakan. Semua penghuni ikut kebagian."}},
			{"label": "Ikut Iuran (Rp 100rb)", "eff": {"money": -100000, "sat_all": 2, "rep": 1, "xp": 8, "text": "Kamu ikut arisan. Lumayan menambah relasi."}},
			{"label": "Tidak Ikut", "eff": {"text": "Tidak ada yang berubah."}},
		]},
	{"id": "lomba17", "title": "Lomba Panjat Pinang", "icon": "star", "urgent": false, "weight": 4, "who": 0,
		"text": "Panitia lomba 17-an kampung mencari sponsor hadiah. Spanduk kontrakanmu bisa dipasang di lokasi lomba.",
		"options": [
			{"label": "Jadi Sponsor (Rp 500rb)", "eff": {"money": -500000, "sat_all": 4, "rep": 6, "xp": 25, "text": "Spanduk kontrakanmu terpampang. Nama Juragan dikenal seantero kampung."}},
			{"label": "Sumbang Seadanya (Rp 100rb)", "eff": {"money": -100000, "sat_all": 1, "rep": 2, "xp": 10, "text": "Panitia berterima kasih."}},
			{"label": "Tidak Berpartisipasi", "eff": {"text": "Lomba berjalan tanpa dirimu."}},
		]},
	{"id": "tamu", "title": "Tamu Menginap", "icon": "chat", "urgent": false, "weight": 8, "who": 1,
		"text": "{n} meminta izin keluarganya menginap tiga malam di kamar. Biasanya tamu menambah biaya listrik dan air.",
		"options": [
			{"label": "Izinkan Gratis", "eff": {"sat": 7, "bond": 5, "xp": 8, "text": "{n} sangat berterima kasih."}},
			{"label": "Izinkan, Biaya Rp 60rb", "eff": {"money": 60000, "sat": 2, "xp": 8, "text": "Disepakati. Biaya tamu dibayar di muka."}},
			{"label": "Tolak (Aturan Kontrakan)", "eff": {"sat": -6, "bond": -3, "rep": 0, "text": "{n} paham aturan, tapi agak kecewa."}},
		]},
	{"id": "pinjam_uang", "title": "Penghuni Pinjam Uang", "icon": "coin", "urgent": false, "weight": 7, "who": 1,
		"text": "{n} datang malu-malu: uang gajiannya telat cair dan butuh pinjaman Rp 500.000 untuk makan seminggu.",
		"options": [
			{"label": "Pinjamkan (Rp 500rb)", "chance": {"p": 0.7,
				"ok": {"money": 60000, "sat": 12, "bond": 12, "rep": 1, "xp": 16, "text": "{n} mengembalikan pinjaman dan menambah sedikit sebagai ucapan terima kasih."},
				"fail": {"money": -500000, "sat": 4, "bond": 2, "text": "{n} belum bisa mengembalikan uangnya. Kamu merelakannya."}}},
			{"label": "Beri Keringanan Sewa 5%", "eff": {"disc": 0.05, "sat": 8, "bond": 6, "xp": 10, "text": "{n} lega dan berterima kasih."}},
			{"label": "Tolak Halus", "eff": {"sat": -5, "bond": -3, "text": "{n} mengerti tapi tampak sedih."}},
		]},
	{"id": "kucing", "title": "Kucing Kampung Mampir", "icon": "heart", "urgent": false, "weight": 6, "who": 0,
		"text": "Seekor kucing kampung berbulu oren mondar-mandir di teras. Para penghuni berdebat: dipelihara atau diusir.",
		"options": [
			{"label": "Rawat Si Meong (Rp 100rb)", "eff": {"money": -100000, "sat_all": 3, "rep": 2, "xp": 10, "text": "Si Meong jadi maskot kontrakan. Penghuni makin betah."}},
			{"label": "Beri Makan Saja", "eff": {"sat_all": 1, "xp": 4, "text": "Si Meong makan lahap lalu pergi."}},
			{"label": "Usir", "eff": {"sat_all": -3, "rep": -1, "text": "Beberapa penghuni kecewa karena menyukai kucing itu."}},
		]},
	{"id": "curhat", "title": "Penghuni Curhat", "icon": "chat", "urgent": false, "weight": 8, "who": 1,
		"text": "{n} mengetuk pintu rumahmu malam-malam. Beliau ingin curhat soal beratnya hidup dan pekerjaan.",
		"options": [
			{"label": "Dengarkan Sepenuh Hati", "eff": {"sat": 10, "bond": 10, "rep": 1, "xp": 14, "text": "{n} merasa lega setelah bercerita. Hubungan kalian makin dekat."}},
			{"label": "Beri Nasihat + Teh Hangat (Rp 30rb)", "eff": {"money": -30000, "sat": 13, "bond": 12, "xp": 16, "text": "Teh hangat dan nasihatmu membuat {n} tersenyum."}},
			{"label": "Maaf, Lagi Sibuk", "eff": {"sat": -5, "bond": -4, "text": "{n} pamit dengan wajah murung."}},
		]},
	{"id": "naik_gaji", "title": "Gaji Penghuni Naik", "icon": "star", "urgent": false, "weight": 5, "who": 1, "sat_above": 60,
		"text": "{n} bilang gajinya baru naik dan ingin pindah ke kamar yang lebih baik di kontrakanmu bila ada.",
		"options": [
			{"label": "Tawarkan Tambah Fasilitas (Rp 500rb)", "eff": {"money": -500000, "sat": 10, "bond": 8, "disc": -0.06, "rep": 2, "xp": 18, "text": "{n} setuju membayar sewa lebih tinggi karena fasilitasnya ditambah."}},
			{"label": "Ucapkan Selamat", "eff": {"sat": 5, "bond": 5, "xp": 8, "text": "{n} tersenyum senang."}},
		]},
	{"id": "pinjol_teror", "title": "Penagih Pinjol Datang!", "icon": "bolt", "urgent": true, "weight": 0, "who": 0,
		"text": "Penagih pinjol menggedor pagar kontrakan dan mengancam akan menyebarkan data pribadi karena cicilan Juragan menunggak. Para penghuni ketakutan.",
		"options": [
			{"label": "Bayar Denda Damai (Rp 2jt)", "eff": {"money": -2000000, "sat_all": 4, "rep": -1, "xp": 6, "text": "Penagih pergi. Suasana kembali tenang, tetapi kantongmu menipis."}},
			{"label": "Minta Perpanjangan Waktu", "chance": {"p": 0.4,
				"ok": {"sat_all": 2, "xp": 8, "text": "Penagih setuju menunggu beberapa hari."},
				"fail": {"sat_all": -8, "rep": -6, "text": "Penagih membuat keributan. Penghuni dan warga sekitar tidak nyaman."}}},
			{"label": "Lapor Polisi", "chance": {"p": 0.5,
				"ok": {"sat_all": 5, "rep": 2, "xp": 12, "text": "Polisi menertibkan penagih. Warga lega."},
				"fail": {"sat_all": -6, "rep": -4, "text": "Laporan lambat diproses. Penagih kembali esok harinya."}}},
		]},
]

# ---------------------------------------------------------------- Misi
# ev = jenis kemajuan yang dihitung G.progress(). money_t = target berupa rupiah (dihitung dari pemasukan saat misi dibuat).
const MISSIONS: Array = [
	{"id": "collect", "text": "Ambil pendapatan {t} kali", "target": 3, "gem": 2, "money": 0, "xp": 30},
	{"id": "accept", "text": "Terima {t} penghuni baru", "target": 1, "gem": 1, "money": 500000, "xp": 40},
	{"id": "resolve", "text": "Selesaikan {t} masalah penghuni", "target": 2, "gem": 2, "money": 0, "xp": 40},
	{"id": "build", "text": "Bangun atau upgrade {t} kontrakan", "target": 1, "gem": 3, "money": 0, "xp": 60},
	{"id": "tips", "text": "Ambil {t} tip penghuni", "target": 1, "gem": 1, "money": 200000, "xp": 20},
	{"id": "facility", "text": "Beli {t} fasilitas", "target": 1, "gem": 3, "money": 0, "xp": 50},
	{"id": "talk", "text": "Ngobrol dengan penghuni {t} kali", "target": 3, "gem": 1, "money": 100000, "xp": 30},
	{"id": "invest", "text": "Beli aset investasi {t} kali", "target": 1, "gem": 2, "money": 0, "xp": 30},
	{"id": "job", "text": "Selesaikan {t} peluang usaha (catering, syuting, dll)", "target": 1, "gem": 2, "money": 300000, "xp": 40},
	{"id": "restock", "text": "Belanja stok kios {t} kali", "target": 1, "gem": 1, "money": 200000, "xp": 25},
	{"id": "amen", "text": "Pasang {t} fasilitas gedung", "target": 1, "gem": 3, "money": 0, "xp": 50},
	{"id": "book", "text": "Jadwalkan {t} acara peluang usaha", "target": 1, "gem": 2, "money": 200000, "xp": 30},
	{"id": "earn", "text": "Raih pemasukan {t}", "target": 1000000, "money_t": true, "min_t": 1000000, "per_day": 0.8, "gem": 2, "money": 300000, "xp": 40},
]
const MISSIONS_W: Array = [
	{"id": "w_collect", "ev": "collect", "text": "Ambil pendapatan {t} kali", "target": 12, "gem": 6, "money": 2000000, "xp": 150},
	{"id": "w_accept", "ev": "accept", "text": "Terima {t} penghuni baru", "target": 3, "gem": 5, "money": 1500000, "xp": 150},
	{"id": "w_resolve", "ev": "resolve", "text": "Selesaikan {t} masalah penghuni", "target": 6, "gem": 6, "money": 1000000, "xp": 160},
	{"id": "w_build", "ev": "build", "text": "Bangun atau upgrade {t} kontrakan", "target": 1, "gem": 8, "money": 0, "xp": 200},
	{"id": "w_talk", "ev": "talk", "text": "Ngobrol dengan penghuni {t} kali", "target": 10, "gem": 5, "money": 500000, "xp": 120},
	{"id": "w_amen", "ev": "amen", "text": "Pasang {t} fasilitas gedung", "target": 1, "gem": 7, "money": 0, "xp": 160},
	{"id": "w_book", "ev": "book", "text": "Jadwalkan {t} acara peluang usaha", "target": 2, "gem": 5, "money": 800000, "xp": 120},
	{"id": "w_earn", "ev": "earn", "text": "Raih pemasukan {t}", "target": 5000000, "money_t": true, "min_t": 5000000, "per_day": 5.6, "gem": 8, "money": 1000000, "xp": 180},
	{"id": "w_invest", "ev": "invest", "text": "Beli aset investasi {t} kali", "target": 3, "gem": 4, "money": 0, "xp": 100},
	{"id": "w_job", "ev": "job", "text": "Selesaikan {t} peluang usaha", "target": 4, "gem": 6, "money": 1500000, "xp": 150},
	{"id": "w_facility", "ev": "facility", "text": "Beli {t} fasilitas", "target": 1, "gem": 8, "money": 0, "xp": 200},
]
const MISSIONS_M: Array = [
	{"id": "m_collect", "ev": "collect", "text": "Ambil pendapatan {t} kali", "target": 45, "gem": 20, "money": 8000000, "xp": 600},
	{"id": "m_accept", "ev": "accept", "text": "Terima {t} penghuni baru", "target": 8, "gem": 18, "money": 5000000, "xp": 500},
	{"id": "m_resolve", "ev": "resolve", "text": "Selesaikan {t} masalah penghuni", "target": 18, "gem": 20, "money": 5000000, "xp": 600},
	{"id": "m_build", "ev": "build", "text": "Bangun atau upgrade {t} kontrakan", "target": 3, "gem": 25, "money": 0, "xp": 800},
	{"id": "m_talk", "ev": "talk", "text": "Ngobrol dengan penghuni {t} kali", "target": 35, "gem": 15, "money": 3000000, "xp": 400},
	{"id": "m_amen", "ev": "amen", "text": "Pasang {t} fasilitas gedung", "target": 3, "gem": 18, "money": 3000000, "xp": 500},
	{"id": "m_book", "ev": "book", "text": "Jadwalkan {t} acara peluang usaha", "target": 6, "gem": 14, "money": 3000000, "xp": 400},
	{"id": "m_earn", "ev": "earn", "text": "Raih pemasukan {t}", "target": 20000000, "money_t": true, "min_t": 20000000, "per_day": 24.0, "gem": 25, "money": 5000000, "xp": 800},
	{"id": "m_invest", "ev": "invest", "text": "Beli aset investasi {t} kali", "target": 8, "gem": 12, "money": 0, "xp": 300},
	{"id": "m_facility", "ev": "facility", "text": "Beli {t} fasilitas", "target": 2, "gem": 15, "money": 0, "xp": 400},
	{"id": "m_level", "ev": "levelup", "text": "Naik level {t} kali", "target": 1, "gem": 15, "money": 5000000, "xp": 300},
]

# ---------------------------------------------------------------- Obrolan (Ngobrol dengan penghuni)
# cost = biaya tunai. Efek: sat (kepuasan), bond (kedekatan), xp, rep. extra = peluang kejutan.
const TALK_MAX_PER_DAY: int = 2
const TALKS: Array = [
	{"id": "sapa", "label": "Sapa & Tanya Kabar", "desc": "Basa-basi hangat.", "cost": 0, "sat": 2, "bond": 3, "xp": 3},
	{"id": "kerja", "label": "Ngobrol Soal Pekerjaan", "desc": "Mungkin dapat info menarik.", "cost": 0, "sat": 1, "bond": 3, "xp": 4, "extra": "tip"},
	{"id": "ngopi", "label": "Ajak Ngopi / Makan Bareng", "desc": "Traktir ringan.", "cost": 60000, "sat": 6, "bond": 6, "xp": 6},
	{"id": "kado", "label": "Beri Hadiah Kecil", "desc": "Camilan atau oleh-oleh.", "cost": 150000, "sat": 10, "bond": 8, "xp": 8},
	{"id": "curhat", "label": "Dengarkan Curhat", "desc": "Efek besar bila sedang tidak puas.", "cost": 0, "sat": 3, "bond": 5, "xp": 5, "extra": "lowsat"},
	{"id": "keluhan", "label": "Tanya Keluhan & Saran", "desc": "Cari tahu kekurangan kontrakan.", "cost": 0, "sat": 2, "bond": 3, "xp": 4, "extra": "advice"},
	{"id": "bantu", "label": "Tawarkan Bantuan", "desc": "Bantu angkat barang, benerin keran.", "cost": 0, "sat": 5, "bond": 5, "xp": 5, "rep": 0.5},
	{"id": "jalan", "label": "Ajak Jalan Pagi / Futsal", "desc": "Olahraga bareng.", "cost": 0, "sat": 4, "bond": 5, "xp": 5},
	{"id": "kenal", "label": "Kenalan Lebih Dekat", "desc": "Perlu kedekatan 30+ untuk mengungkap sifat aslinya.", "cost": 0, "sat": 1, "bond": 4, "xp": 4, "extra": "reveal"},
]
const TALK_REPLY: Dictionary = {
	"sapa": ["Alhamdulillah sehat, Juragan. Kamarnya nyaman kok.", "Lumayan capek habis kerja, tapi pulang ke sini adem.", "Baik, Juragan! Tadi pagi udaranya enak banget ya.", "Sehat, Juragan. Cuma lagi kepikiran tagihan bulan depan."],
	"kerja": ["Hari ini lembur lagi, Juragan. Tapi ya namanya cari rezeki.", "Kerjaan lagi rame, Juragan. Doain lancar ya.", "Atasan baru saya galak, tapi gajinya lumayan.", "Lagi ada proyek besar di kantor. Mudah-mudahan dapat bonus."],
	"ngopi": ["Wah, makasih traktirannya, Juragan! Jarang-jarang nih.", "Kopinya mantap! Ngobrol sama Juragan memang enak.", "Seru banget ngobrol bareng. Jadi lupa capek.", "Terima kasih ya, Juragan. Baik banget."],
	"kado": ["Ya ampun, repot-repot, Juragan! Makasih banyak ya.", "Wah, saya suka banget! Juragan paling pengertian.", "Terima kasih, Juragan. Jadi makin betah di sini.", "Kejutan manis! Saya jadi tidak enak hati."],
	"curhat": ["Jujur, Juragan, belakangan hidup berat banget... Tapi cerita begini bikin lega.", "Makasih sudah mau dengar. Banyak yang saya pendam sendiri.", "Kadang capek juga ya, Juragan. Untung ada tempat pulang yang tenang.", "Saya cuma butuh didengar. Makasih ya, Juragan."],
	"keluhan": ["Sebenarnya tidak banyak, Juragan. Cuma kadang air agak kecil pagi hari.", "Kalau boleh usul, parkirannya ditata biar lebih rapi.", "Kamar sudah oke. Mungkin tambah colokan di dekat meja kerja.", "Jemuran kadang rebutan, Juragan. Mungkin bisa dibuat jadwal."],
	"bantu": ["Waduh, makasih banyak, Juragan! Pas banget lagi repot.", "Sini saya bantu juga, biar cepat selesai!", "Untung Juragan lewat. Makasih ya!", "Juragan memang turun tangan sendiri. Salut!"],
	"jalan": ["Ayo, Juragan! Udah lama nggak olahraga.", "Seger banget pagi-pagi begini. Jadi semangat kerja.", "Capek tapi seru! Besok lagi ya.", "Sehat bareng Juragan, siapa takut!"],
	"kenal": ["Saya asli dari kampung sebelah, Juragan. Merantau demi masa depan.", "Banyak yang belum Juragan tahu soal saya, hehe.", "Ceritanya panjang, tapi ya begitulah hidup.", "Senang bisa kenal Juragan lebih dekat."],
}
const TALK_JOB: Dictionary = {
	"Mahasiswa": ["Lagi garap skripsi, Juragan. Doain cepat lulus ya.", "Uang jajan mepet, tapi semangat kuliah masih menyala!"],
	"Karyawan Pabrik": ["Shift malam bikin badan pegal, Juragan. Untung ada kasur empuk.", "Target produksi naik terus. Tapi alhamdulillah ada lembur."],
	"Driver Ojol": ["Hari ini orderan sepi, Juragan. Tapi besok pasti ramai.", "Bensin naik lagi... ya sabar aja, namanya juga ojol."],
	"Satpam": ["Jaga malam itu sepi, Juragan. Banyak waktu mikir hidup.", "Seragam baru dari kantor. Gaya dikit lah!"],
	"Pedagang Pasar": ["Pasar lagi ramai, Juragan! Dagangan hari ini habis.", "Harga cabai naik, untung tipis. Tapi tetap jalan."],
	"Guru Honorer": ["Honor belum cair, Juragan. Tapi senang melihat murid pintar.", "Hari ini muridku juara lomba. Bangga sekali!"],
	"Perawat": ["Shift pagi dan malam bergantian, capek tapi bahagia bisa membantu pasien.", "Hari ini ada pasien sembuh. Rasanya lega."],
	"Montir": ["Bengkel rame terus, Juragan. Motor Juragan perlu servis? Gratis deh.", "Tangan hitam oli sudah biasa. Yang penting halal."],
	"Pegawai Bank": ["Target tabungan bulan ini lumayan berat, Juragan.", "Kalau Juragan butuh konsultasi keuangan, saya siap bantu."],
	"Freelancer IT": ["Deadline proyek besok, Juragan. Kopi saya habis!", "Klien baru dari luar negeri. Mudah-mudahan lancar bayarnya."],
	"PNS": ["Hari ini ada apel pagi dan banyak berkas, Juragan.", "Kenaikan pangkat masih lama, sabar aja."],
	"Dokter Umum": ["Praktik hari ini penuh, Juragan. Banyak yang flu.", "Kalau Juragan butuh cek tekanan darah, mampir aja."],
}
const TALK_TRAIT: Dictionary = {
	"ramah": " (tersenyum lebar)", "tenang": " (bicara pelan)", "cerewet": " Oh iya, Juragan, kapan lampu teras diganti?",
	"berisik": " (tertawa keras sampai terdengar ke gang)", "jorok": " (menggaruk kepala)", "nunggak": " Soal sewa, nanti ya Juragan...",
	"disiplin": " Saya selalu catat jadwal bayar kok.", "rapi": " (merapikan baju)",
}
const GREET_LOW: Array = ["Eh, Juragan. Ada apa?", "Hmm... iya, Juragan?", "Saya lagi kurang mood sebenarnya, Juragan."]
const GREET_MID: Array = ["Halo, Juragan! Ada yang bisa dibantu?", "Eh Juragan, mampir nih?", "Selamat siang, Juragan."]
const GREET_HIGH: Array = ["Juragan! Kebetulan banget, ayo ngobrol!", "Wah, Juragan datang! Duduk dulu, Juragan.", "Senang sekali Juragan menyapa!"]

# ---------------------------------------------------------------- Pesaing (Peringkat)
const RIVALS: Array = [
	{"name": "H. Mansur", "base": 120000000, "grow": 9000000},
	{"name": "Bu Ratna Properti", "base": 80000000, "grow": 7000000},
	{"name": "Koh Anton", "base": 200000000, "grow": 12000000},
	{"name": "Pak Darmo", "base": 60000000, "grow": 5000000},
	{"name": "Haji Mulyadi", "base": 300000000, "grow": 16000000},
	{"name": "Mpok Siti", "base": 40000000, "grow": 4200000},
	{"name": "Bang Jali", "base": 90000000, "grow": 6500000},
	{"name": "Engkong Sobari", "base": 150000000, "grow": 8000000},
	{"name": "Tante Lina", "base": 110000000, "grow": 10000000},
]

const GUIDE: Array = [
	{"title": "Selamat Datang, Juragan!", "text": "Kamu pemilik kontrakan kecil di perkampungan kota. Tugasmu: isi unit dengan penghuni yang baik, kumpulkan sewa, lalu kembangkan usahamu menjadi kerajaan properti.\n\nGeser layar untuk menggeser peta. Cubit atau gulir untuk zoom. Ketuk bangunan atau papan DIJUAL untuk berinteraksi."},
	{"title": "Pendapatan", "text": "Unit yang terisi menghasilkan sewa terus-menerus. Tekan tombol kuning AMBIL PENDAPATAN untuk memindahkan uang terkumpul ke saldo tunai. Pendapatan yang menumpuk terlalu lama akan mencapai batas simpan, jadi ambil secara rutin."},
	{"title": "Beli Lahan & Bangun", "text": "Ketuk papan kuning DIJUAL, beli tanah, lalu pilih tipe kontrakan. Pembangunan memakai satu slot Pekerja dan butuh waktu. Kamu bisa mempercepatnya dengan Diamond.\n\nTier 1 Petakan, Tier 2 Minimalis, Tier 3 Cluster. Setiap tier punya lebih banyak unit dan sewa lebih tinggi."},
	{"title": "Calon Penghuni", "text": "Buka Calon Penghuni di navigasi bawah. Tiap calon punya pekerjaan, jumlah keluarga, dan budget. Sifat aslinya tersembunyi. Kamu bisa membayar Cek Latar Belakang untuk melihatnya, atau mengandalkan kesan pertama.\n\nPenghuni suka menunggak atau berisik bisa merepotkan."},
	{"title": "Drama Tetangga", "text": "Secara berkala akan masuk Pesan: penghuni menunggak, jemuran, parkir motor, berisik, atau atap bocor saat hujan. Pilih tindakan yang tepat. Setiap pilihan memengaruhi Reputasi, Kepuasan, dan Keuangan.\n\nPesan yang diabaikan terlalu lama akan dianggap diabaikan."},
	{"title": "Tagihan Bulanan", "text": "Setiap hari ke-30, tagihan listrik, air, perawatan, dan cicilan pinjaman dipotong dari saldo tunai. Pastikan saldo cukup! Fasilitas seperti Tandon Air dan Panel Surya menurunkan tagihan.\n\nDi menu Keuangan kamu bisa mengambil Pinjaman dan menaruh uang di Investasi."},
	{"title": "Ajak Ngobrol", "text": "Di Pesan > tab Ngobrol, pilih penghuni lalu topik: sapa, ngopi, hadiah, curhat, bantuan, dan lainnya. Tiap penghuni maksimal 2 obrolan per hari. Ngobrol menaikkan kepuasan, kedekatan, dan XP. Pada hari ulang tahun penghuni efeknya dobel."},
	{"title": "Pinjol & Bank", "text": "Bank berbunga rendah. Pinjol cair instan tanpa syarat level tapi bunga sangat tinggi, ada biaya admin, dan gagal bayar berarti denda, reputasi anjlok, uang tunai disita, dan teror penagih. Gunakan hanya saat benar-benar terpaksa."},
	{"title": "Investasi Harian", "text": "Deposito, reksa dana, emas, saham, Bitcoin, altcoin, dan tanah, semua terbuka sejak Level 1. Harga naik turun tiap hari. Pantau grafik dan kabar pasar di Keuangan > Investasi. Diversifikasi, jangan taruh semua uang di aset berisiko."},
	{"title": "Catatan & Hutang", "text": "Keuangan > Catatan mencatat semua pemasukan dan pengeluaran. Keuangan > Hutang menampilkan pinjaman, tagihan tertunggak, dan piutang dari penghuni yang menunggak."},
	{"title": "Pendaftaran Penghuni", "text": "Di Calon Penghuni atau Kontrakan > Ringkasan kamu bisa membuka dan menutup pendaftaran. Tutup bila tidak ingin ada calon baru."},
	{"title": "Kios & Usaha", "text": "Di menu Warung > Kios ada 6 kios Pasar Kampung. Bangun kios, lalu kelola sendiri (harga, stok, promo, upgrade) atau sewakan. Kios bersebelahan saling mempengaruhi: usaha sejenis bersaing, makanan jadi sentra kuliner, ATM menambah pengunjung, minimarket merebut pembeli warung kelontong."},
	{"title": "Peluang", "text": "Di Warung > Peluang ada tawaran sampingan: catering, syuting sinetron/iklan, prewedding, hajatan, parkir, dan lain-lain. Tiap pilihan punya modal, peluang berhasil, dan risiko berbeda."},
	{"title": "Misi", "text": "Ada misi harian, mingguan, dan bulanan dengan hadiah Diamond, uang, dan XP. Misi lebih panjang memberi hadiah lebih besar."},
	{"title": "Diamond", "text": "Diamond dibeli di Toko dengan Token Diamond (kode dari luar permainan) dan bisa ditukar menjadi uang. Kurs tukar naik seiring level."},
	{"title": "Level & Peringkat", "text": "Mengambil pendapatan, membangun, dan menyelesaikan masalah memberi XP. Level yang naik membuka lahan baru, fasilitas, pinjaman, investasi, dan cabang Jogja serta Bali.\n\nBandingkan total asetmu dengan juragan lain di Peringkat."},
]

# ---------------------------------------------------------------- Fungsi bantu
static func xp_need(level: int) -> int:
	return 80 + level * 40 + level * level * 3


static func title_for(level: int) -> String:
	if level < 10:
		return "Juragan Pemula"
	if level < 20:
		return "Juragan Petakan"
	if level < 30:
		return "Juragan Sukses"
	if level < 45:
		return "Juragan Properti"
	if level < 60:
		return "Sultan Kontrakan"
	return "Raja Properti"


static func plot_def(id: String) -> Dictionary:
	for p in PLOTS:
		if String(p["id"]) == id:
			return p
	return {}


static func facility_def(id: String) -> Dictionary:
	for f in FACILITIES:
		if String(f["id"]) == id:
			return f
	return {}


static func event_def(id: String) -> Dictionary:
	for e in EVENTS:
		if String(e["id"]) == id:
			return e
	return {}


static func loan_def(id: String) -> Dictionary:
	for l in LOANS:
		if String(l["id"]) == id:
			return l
	for l2 in PINJOL:
		if String(l2["id"]) == id:
			return l2
	return {}


static func invest_def(id: String) -> Dictionary:
	for p in INVEST:
		if String(p["id"]) == id:
			return p
	return {}


static func mission_def(id: String) -> Dictionary:
	for list in [MISSIONS, MISSIONS_W, MISSIONS_M]:
		for m in list:
			if String(m["id"]) == id:
				return m
	return {}


static func mission_ev(id: String) -> String:
	var d: Dictionary = mission_def(id)
	return String(d.get("ev", id))
