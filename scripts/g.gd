extends Node
## Status global DJuragan Kontrakan: waktu, ekonomi, bangunan, penghuni, drama, simpan/muat, audio.

const D = preload("res://scripts/data.gd")
const Biz = preload("res://scripts/biz.gd")
const Kos = preload("res://scripts/kos.gd")

signal toast(text: String)
signal game_event(event_name: String)
signal changed
signal message_added(msg: Dictionary)
signal popup_message(msg: Dictionary)
signal level_up(new_level: int)
signal plots_changed

const GAME_TITLE: String = "DJURAGAN KONTRAKAN"
const TAGLINE: String = "Bangun Kerajaan Kontrakanmu"
const VERSION: String = "1.4"
const SAVE_DIR: String = "user://djk_saves/"
const SETTINGS_PATH: String = "user://djk_settings.json"
const SLOT_COUNT: int = 6

const MIN_PER_SEC: float = 2.0   # 1 detik nyata = 2 menit waktu game (1 hari game = 12 menit nyata)
const START_MIN: float = 480.0
const DAY_MIN: float = 1440.0
const MONTH_DAYS: int = 30
const MONTHS: Array = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
const TIER_LEVEL: Dictionary = {1: 1, 2: 3, 3: 12}
const BONUS_MIN: float = 1440.0
const BONUS_GEM: int = 5
const WORKER_GEM: int = 20
const MAX_WORKERS: int = 6
const MAX_MESSAGES: int = 40
const LEDGER_MAX: int = 400
const WORKER_NAMES: Array = ["Mang Ujang", "Kang Dedi", "Mas Joko", "Pak Slamet", "Bang Rudi", "Mang Asep"]

# ---------------------------------------------------------------- State
var main: Node = null
var in_game: bool = false
var tutorial_pending: bool = false
var tutorial_done: bool = false
var touch_mode: bool = false
var paused: bool = false

var player_name: String = "Juragan"
var level: int = 1
var xp: int = 0
var day: int = 1
var minutes: float = START_MIN
var money: int = 40000000
var diamonds: int = 10
var reputation: float = 50.0
var pending: float = 0.0
var overdue: int = 0
var workers_total: int = 2
var tips: int = 0
var tips_max: int = 1
var bonus_left: float = 0.0
var warung_level: int = 0
var kios: Array = []
var offers: Array = []
var jobs_done: int = 0
var bookings: Array = []
var last_offer_day: int = -1
var offer_cd: Dictionary = {}
var job_log: Array = []
var amen: Dictionary = {}
var security_lvl: int = 0
var security_manual: bool = false
var preman_policy: String = "bayar"
var preman_heat: int = 0
var preman_free_until: int = 0
var preman_nego_until: int = 0
var preman_nego_last: int = -999
var preman_report_last: int = -999
var preman_revenge: bool = false
var kos_log: Array = []
var branches: Array = []
var facilities: Array = []
var loans: Array = []
var invests: Dictionary = {}            # lama (hanya untuk migrasi save)
var kontrakan_name: String = "Kontrakan Berkah"
var registration_open: bool = true
var ledger: Array = []                  # catatan keuangan, terbaru di depan
var market: Dictionary = {}             # id -> {price, hist[]}
var holdings: Dictionary = {}           # id -> {units, cost}
var market_mood: float = 0.0
var market_news: Array = []
var missions_w: Array = []
var missions_m: Array = []
var week_idx: int = -1
var month_idx: int = -1
var plots: Dictionary = {}
var tenants: Dictionary = {}
var next_tenant_id: int = 1
var candidates: Array = []
var messages: Array = []
var next_msg_id: int = 1
var missions: Array = []
var mission_day: int = -1
var gift_day: int = -1
var start_month: int = 11
var weather: Dictionary = {"kind": "cerah", "start": 0, "end": 0, "storm": false}
var stats: Dictionary = {}
var history: Array = []
var _event_timer: float = 600.0
var _cand_timer: float = 0.0
var _emit_t: float = 0.0
var _dirty: bool = false

# ---------------------------------------------------------------- Pengaturan & audio
var music_vol: float = 0.7
var sfx_vol: float = 0.8
var quality: int = 2
var battery_save: bool = false
var fullscreen: bool = false
var amb_vol: float = 0.8
var adzan_on: bool = false


var _music: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sounds: Dictionary = {}
var _music_thread: Thread
var _amb_thread: Thread
var _rain_p: AudioStreamPlayer
var _cricket_p: AudioStreamPlayer
var _adzan_p: AudioStreamPlayer
var _amb_pool: Array[AudioStreamPlayer] = []
var _rain_v: float = 0.0
var _cricket_v: float = 0.0
var _bird_t: float = 5.0
var _rooster_day: int = -1
var adzan_loaded: bool = false


func _ready() -> void:
	detect_lite()
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	_setup_input()
	load_settings()
	apply_settings()
	_setup_audio()
	reset_state()
	Input.joy_connection_changed.connect(_on_joy)
	touch_mode = _detect_touch()
	get_tree().set_auto_accept_quit(false)


func is_mobile_os() -> bool:
	return OS.has_feature("android") or OS.has_feature("ios")


func _detect_touch() -> bool:
	if is_mobile_os():
		return true
	if OS.has_feature("web"):
		var r: Variant = JavaScriptBridge.eval("(('ontouchstart' in window) || (navigator.maxTouchPoints > 0)) ? 1 : 0", true)
		return int(r) == 1
	return false


# Keluar dari permainan. Di web, tab tidak bisa ditutup oleh game: tampilkan layar penutup + tombol "Main Lagi".
func quit_game() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("(function(){var d=document.createElement('div');d.style.cssText='position:fixed;left:0;top:0;right:0;bottom:0;background:#14202b;color:#fff;display:flex;flex-direction:column;align-items:center;justify-content:center;font-family:sans-serif;z-index:99999;text-align:center;padding:24px';var t=document.createElement('div');t.style.cssText='font-size:30px;margin-bottom:10px';t.textContent='Terima kasih sudah bermain, Juragan!';var p=document.createElement('div');p.style.cssText='font-size:18px;margin-bottom:24px';p.textContent='Progres sudah tersimpan otomatis.';var b=document.createElement('button');b.textContent='Main Lagi';b.style.cssText='font-size:22px;padding:14px 34px;border-radius:14px;border:0;background:#ffc443;color:#3b2410';b.onclick=function(){location.reload();};d.appendChild(t);d.appendChild(p);d.appendChild(b);document.body.appendChild(d);})()", true)
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var cur: Node = main.current if main != null else null
		if cur != null and cur.has_method("on_back"):
			cur.call("on_back")
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if in_game and main != null and main.current != null and main.current.has_method("auto_save"):
			main.current.call("auto_save")
		get_tree().quit()


func _on_joy(device: int, connected: bool) -> void:
	toast.emit("Controller %s" % ("terhubung" if connected else "terputus"))


func vibrate(weak: float = 0.5, strong: float = 0.8, dur: float = 0.4) -> void:
	for d in Input.get_connected_joypads():
		Input.start_joy_vibration(d, weak, strong, dur)
	if is_mobile_os():
		Input.vibrate_handheld(int(dur * 250.0))


func _exit_tree() -> void:
	if _music_thread != null and _music_thread.is_started():
		_music_thread.wait_to_finish()
	if _amb_thread != null and _amb_thread.is_started():
		_amb_thread.wait_to_finish()


func _key(code: Key) -> InputEventKey:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = code
	return e


func _jbtn(b: JoyButton) -> InputEventJoypadButton:
	var e: InputEventJoypadButton = InputEventJoypadButton.new()
	e.button_index = b
	return e


func _jaxis(a: JoyAxis, v: float) -> InputEventJoypadMotion:
	var e: InputEventJoypadMotion = InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = v
	return e


func _act(action: String, events: Array, deadzone: float = 0.3) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, deadzone)
	for e in events:
		InputMap.action_add_event(action, e)


func _ensure(action: String, e: InputEvent) -> void:
	if InputMap.has_action(action):
		InputMap.action_add_event(action, e)


func _setup_input() -> void:
	_act("pause", [_key(KEY_ESCAPE), _jbtn(JOY_BUTTON_START)])
	_act("collect", [_key(KEY_E), _key(KEY_SPACE), _jbtn(JOY_BUTTON_A)])
	_act("cam_left", [_key(KEY_A), _key(KEY_LEFT)])
	_act("cam_right", [_key(KEY_D), _key(KEY_RIGHT)])
	_act("cam_up", [_key(KEY_W), _key(KEY_UP)])
	_act("cam_down", [_key(KEY_S), _key(KEY_DOWN)])
	_act("cam_in", [_key(KEY_EQUAL), _key(KEY_PAGEUP), _key(KEY_KP_ADD)])
	_act("cam_out", [_key(KEY_MINUS), _key(KEY_PAGEDOWN), _key(KEY_KP_SUBTRACT)])
	_act("cam_reset", [_key(KEY_V)])
	_act("tab_prev", [_key(KEY_BRACKETLEFT), _jbtn(JOY_BUTTON_LEFT_SHOULDER)])
	_act("tab_next", [_key(KEY_BRACKETRIGHT), _jbtn(JOY_BUTTON_RIGHT_SHOULDER)])
	_ensure("ui_accept", _jbtn(JOY_BUTTON_A))
	_ensure("ui_cancel", _jbtn(JOY_BUTTON_B))
	_ensure("ui_up", _jbtn(JOY_BUTTON_DPAD_UP))
	_ensure("ui_down", _jbtn(JOY_BUTTON_DPAD_DOWN))
	_ensure("ui_left", _jbtn(JOY_BUTTON_DPAD_LEFT))
	_ensure("ui_right", _jbtn(JOY_BUTTON_DPAD_RIGHT))


# ---------------------------------------------------------------- Format
func clock_str(m: float = -1.0) -> String:
	var mm: int = int(minutes if m < 0.0 else m)
	return "%02d.%02d" % [(mm / 60) % 24, mm % 60]


func rp(n: int) -> String:
	var s: String = str(absi(n))
	var out: String = ""
	var cnt: int = 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		cnt += 1
		if cnt % 3 == 0 and i > 0:
			out = "." + out
	return ("-" if n < 0 else "") + "Rp " + out


func rp_short(n: int) -> String:
	var a: float = absf(float(n))
	var sign: String = "-" if n < 0 else ""
	if a >= 1000000000000.0:
		return "%sRp %s T" % [sign, _dec(a / 1000000000000.0)]
	if a >= 1000000000.0:
		return "%sRp %s M" % [sign, _dec(a / 1000000000.0)]
	if a >= 1000000.0:
		return "%sRp %s jt" % [sign, _dec(a / 1000000.0)]
	if a >= 1000.0:
		return "%sRp %s rb" % [sign, _dec(a / 1000.0)]
	return "%sRp %d" % [sign, int(a)]


func _dec(v: float) -> String:
	var s: String = ("%.1f" % v) if v < 100.0 else ("%d" % int(v))
	if s.ends_with(".0"):
		s = s.substr(0, s.length() - 2)
	return s.replace(".", ",")


func month_num() -> int:
	return (day - 1) / MONTH_DAYS + 1


func day_of_month() -> int:
	return ((day - 1) % MONTH_DAYS) + 1


func date_str() -> String:
	return "Bulan %d, Hari %d" % [month_num(), day_of_month()]


func month() -> int:
	return ((start_month - 1 + (day - 1) / MONTH_DAYS) % 12) + 1


func season_name() -> String:
	var m: int = month()
	if m == 11 or m == 12 or m <= 3:
		return "Musim Hujan"
	if m >= 6 and m <= 9:
		return "Musim Kemarau"
	return "Pancaroba"


func title_str() -> String:
	return D.title_for(level)


# ---------------------------------------------------------------- Reset
func reset_state() -> void:
	player_name = "Juragan"
	level = 1
	xp = 0
	day = 1
	minutes = START_MIN
	money = 40000000
	diamonds = 10
	reputation = 50.0
	pending = 0.0
	overdue = 0
	workers_total = 2
	tips = 0
	tips_max = 1
	bonus_left = 0.0
	warung_level = 0
	branches = []
	facilities = []
	loans = []
	invests = {}
	kontrakan_name = "Kontrakan Berkah"
	registration_open = true
	kios = Biz.new_state()
	offers = []
	bookings = []
	last_offer_day = -1
	offer_cd = {}
	job_log = []
	amen = {}
	security_lvl = 0
	security_manual = false
	preman_policy = "bayar"
	preman_heat = 0
	preman_free_until = 0
	preman_nego_until = 0
	preman_nego_last = -999
	preman_report_last = -999
	preman_revenge = false
	kos_log = []
	jobs_done = 0
	ledger = []
	holdings = {}
	market_news = []
	market_mood = 0.0
	missions_w = []
	missions_m = []
	week_idx = -1
	month_idx = -1
	plots = {}
	tenants = {}
	next_tenant_id = 1
	candidates = []
	messages = []
	next_msg_id = 1
	missions = []
	mission_day = -1
	gift_day = -1
	start_month = 11
	stats = {"income": 0, "expense": 0, "m_income": 0, "m_expense": 0, "collected": 0}
	history = []
	_event_timer = 700.0
	_cand_timer = 0.0
	paused = false
	for p in D.PLOTS:
		plots[String(p["id"])] = {"owned": false, "tier": 0, "build_to": 0, "build_left": 0.0, "units": []}
	roll_weather()
	market_init()


# Keadaan contoh untuk latar layar judul (tidak disimpan).
func demo_state() -> void:
	reset_state()
	level = 60
	var demo: Array = [["A1", 1], ["A2", 2], ["A3", 3], ["B1", 2], ["B2", 1], ["D1", 2]]
	for d in demo:
		var p: Dictionary = plots[String(d[0])]
		p["owned"] = true
		p["tier"] = int(d[1])
		var us: Array = []
		for i in int(D.TIERS[int(d[1])]["units"]):
			us.append("x" if i % 3 != 2 else "")
		p["units"] = us
	warung_level = 2
	minutes = 1020.0


# Awal permainan baru: A1 dimiliki dan sudah berdiri Petakan dengan 2 penghuni.
func new_game(pname: String = "", kname: String = "") -> void:
	reset_state()
	if pname.strip_edges() != "":
		player_name = pname.strip_edges().substr(0, 14)
	if kname.strip_edges() != "":
		kontrakan_name = kname.strip_edges().substr(0, 22)
	var a1: Dictionary = plots["A1"]
	a1["owned"] = true
	a1["tier"] = 1
	a1["units"] = ["", "", "", ""]
	for i in 2:
		var c: Dictionary = make_candidate(1)
		c["revealed"] = true
		_move_in(c, "A1", i)
	gen_candidates()
	roll_all_missions()
	tutorial_pending = true
	_dirty = true


func lvl_xp_need() -> int:
	return D.xp_need(level)


# ---------------------------------------------------------------- Cuaca
func roll_weather() -> void:
	var m: int = month()
	var p_rain: float = 0.07
	var p_storm: float = 0.1
	if m == 12 or m == 1 or m == 2:
		p_rain = 0.72
		p_storm = 0.55
	elif m == 11 or m == 3:
		p_rain = 0.55
		p_storm = 0.5
	elif m == 4 or m == 5 or m == 10:
		p_rain = 0.3
		p_storm = 0.3
	var r: float = randf()
	if r < p_rain:
		var start: int = 0
		var q: float = randf()
		if q < 0.65:
			start = randi_range(780, 1000)
		elif q < 0.85:
			start = randi_range(330, 600)
		else:
			start = randi_range(1050, 1180)
		var dur: int = randi_range(70, 220)
		weather = {"kind": "petir" if randf() < p_storm else "hujan", "start": start, "end": mini(start + dur, 1250), "storm": false}
	elif r < p_rain + 0.22:
		weather = {"kind": "mendung", "start": 0, "end": 1300, "storm": false}
	else:
		weather = {"kind": "cerah", "start": 0, "end": 0, "storm": false}


func is_raining() -> bool:
	var k: String = String(weather["kind"])
	return (k == "hujan" or k == "petir") and minutes >= float(weather["start"]) and minutes <= float(weather["end"])


func is_storm_now() -> bool:
	return is_raining() and String(weather["kind"]) == "petir"


func cloud_target() -> float:
	var k: String = String(weather["kind"])
	if k == "mendung":
		return 1.0
	if (k == "hujan" or k == "petir") and minutes >= float(weather["start"]) - 60.0 and minutes <= float(weather["end"]) + 30.0:
		return 1.0
	return 0.0


func weather_label() -> String:
	if is_storm_now():
		return "Hujan petir"
	if is_raining():
		return "Hujan"
	if cloud_target() > 0.5:
		return "Mendung"
	return "Cerah"


# ---------------------------------------------------------------- Penanda perubahan
func mark() -> void:
	_dirty = true


func _flush(delta: float) -> void:
	_emit_t += delta
	if _dirty and _emit_t >= 0.12:
		_dirty = false
		_emit_t = 0.0
		changed.emit()


# ---------------------------------------------------------------- Penghitungan ekonomi
func has_fac(id: String) -> bool:
	return facilities.has(id)


func fac_sat() -> int:
	var s: int = 0
	for id in facilities:
		var f: Dictionary = D.facility_def(String(id))
		s += int(f.get("sat", 0))
	return s


func fac_rent_mult() -> float:
	var m: float = 1.0
	for id in facilities:
		var f: Dictionary = D.facility_def(String(id))
		m += float(f.get("rent", 0.0))
	return m


func fac_bill_cut() -> float:
	var c: float = 0.0
	for id in facilities:
		var f: Dictionary = D.facility_def(String(id))
		c += float(f.get("bill", 0.0))
	return clampf(c, 0.0, 0.6)


func tenant_rent(t: Dictionary) -> int:
	var pl: Dictionary = plots.get(String(t["plot"]), {})
	var tier: int = int(pl.get("tier", 1))
	var base: float = float(D.TIERS[clampi(tier, 1, 3)]["rent"]) * fac_rent_mult()
	var pay: float = minf(base * (1.0 + decor_rent(String(t["plot"]), int(t["unit"])) + Kos.amen_rent(String(t["plot"]))), float(t["budget"]))
	return int(pay * (1.0 - float(t.get("disc", 0.0))))


# ---------------------------------------------------------------- Dekorasi unit
func unit_decor(plot_id: String, unit: int) -> Dictionary:
	var p: Dictionary = plots[plot_id]
	var dd: Dictionary = p.get("decor", {})
	var key: String = str(unit)
	if not dd.has(key):
		return {"wall": 0, "floor": 0, "items": []}
	return dd[key]


func set_unit_decor(plot_id: String, unit: int, d: Dictionary) -> void:
	var p: Dictionary = plots[plot_id]
	if not p.has("decor"):
		p["decor"] = {}
	(p["decor"] as Dictionary)[str(unit)] = d
	mark()


func decor_count(plot_id: String, unit: int) -> int:
	return (unit_decor(plot_id, unit)["items"] as Array).size()


func decor_sat(plot_id: String, unit: int) -> int:
	return mini(10, int(decor_count(plot_id, unit) * 1.2))


func decor_rent(plot_id: String, unit: int) -> float:
	return minf(0.10, float(decor_count(plot_id, unit)) * 0.012)


func rep_mult() -> float:
	return 0.9 + reputation / 500.0


func occupied_count() -> int:
	return tenants.size()


func total_units() -> int:
	var n: int = 0
	for id in plots:
		var p: Dictionary = plots[id]
		if int(p["tier"]) > 0:
			n += int(D.TIERS[int(p["tier"])]["units"])
	return n


func rent_per_month() -> int:
	var s: int = 0
	for tid in tenants:
		var t: Dictionary = tenants[tid]
		if int(t.get("arrears", 0)) <= 0:
			s += tenant_rent(t)
	return s


func warung_income_day() -> int:
	if warung_level <= 0:
		return 0
	return int(float(D.WARUNG_LEVELS[warung_level - 1]["income"]) * Biz.kelontong_mult())


func branch_income_month() -> int:
	var s: int = 0
	for id in branches:
		for b in D.BRANCHES:
			if String(b["id"]) == String(id):
				s += int(b["income"])
	return s


func income_per_day() -> int:
	var rent: float = float(rent_per_month()) / float(MONTH_DAYS)
	var br: float = float(branch_income_month()) / float(MONTH_DAYS)
	var total: float = (rent + br + float(warung_income_day()) + float(Biz.own_rate()) + float(Biz.rent_month()) / float(MONTH_DAYS)) * rep_mult()
	if bonus_left > 0.0:
		total *= 2.0
	return int(total)


func pending_cap() -> int:
	return maxi(3000000, income_per_day() * 4)


func bills_breakdown() -> Dictionary:
	var cut: float = 1.0 - fac_bill_cut()
	var maint: float = 0.0
	var util: float = 0.0
	for id in plots:
		var p: Dictionary = plots[id]
		var tier: int = int(p["tier"])
		if tier <= 0:
			continue
		var td: Dictionary = D.TIERS[tier]
		var occ: int = 0
		for u in p["units"]:
			if String(u) != "":
				occ += 1
		maint += float(td["maint"])
		util += float(td["bill_unit"]) * float(occ) * cut
	var bank: int = 0
	var pj: int = 0
	for l in loans:
		if String(l.get("kind", "bank")) == "pinjol":
			pj += loan_due(l)
		else:
			bank += loan_due(l)
	var br: float = 0.0
	for id in branches:
		for b in D.BRANCHES:
			if String(b["id"]) == String(id):
				br += float(b["bill"])
	return {"maint": int(maint), "util": int(util), "bank": bank, "pinjol": pj, "branch": int(br), "satpam": Kos.guard_cost(), "iuran": Kos.iuran_month(), "fasil": Kos.upkeep_month()}


func bills_month() -> int:
	var b: Dictionary = bills_breakdown()
	return int(b["maint"]) + int(b["util"]) + int(b["bank"]) + int(b["pinjol"]) + int(b["branch"]) + int(b["satpam"]) + int(b["iuran"]) + int(b["fasil"])


func building_value() -> int:
	var v: int = 0
	for id in plots:
		var p: Dictionary = plots[id]
		if bool(p["owned"]):
			v += int(D.plot_def(String(id)).get("price", 0))
			for t in range(1, int(p["tier"]) + 1):
				v += int(D.TIERS[t]["cost"])
	return v


func invest_value() -> int:
	var v: float = 0.0
	for id in holdings:
		v += hold_value(String(id))
	return int(v)


func total_assets() -> int:
	var v: int = money + int(pending) + building_value() + invest_value() + Biz.asset_value() + Kos.asset_value()
	if warung_level > 0:
		v += D.WARUNG_COST
		for i in range(1, warung_level):
			v += int(D.WARUNG_LEVELS[i]["cost"])
	for id in branches:
		for b in D.BRANCHES:
			if String(b["id"]) == String(id):
				v += int(b["cost"])
	return v


func avg_satisfaction() -> float:
	if tenants.is_empty():
		return 0.0
	var s: float = 0.0
	for tid in tenants:
		s += float((tenants[tid] as Dictionary)["sat"])
	return s / float(tenants.size())


func owned_count() -> int:
	var n: int = 0
	for id in plots:
		if bool((plots[id] as Dictionary)["owned"]):
			n += 1
	return n


const IDLE_TASKS: Array = ["Menyapu halaman & gang", "Memeriksa atap dan talang air", "Mengecat ulang pagar", "Membersihkan selokan", "Merapikan taman kecil",
	"Mengecek meteran listrik & air", "Menyiapkan material bangunan", "Mengganti lampu teras", "Menambal dinding yang retak", "Mengecek pompa air"]


# Daftar pekerja dan apa yang sedang dikerjakan.
func worker_roster() -> Array:
	var builds: Array = []
	for p in D.PLOTS:
		var id: String = String(p["id"])
		if float((plots[id] as Dictionary)["build_left"]) > 0.0:
			builds.append(id)
	var out: Array = []
	var hour: int = int(minutes / 60.0)
	for i in workers_total:
		var w: Dictionary = {"name": String(WORKER_NAMES[i % WORKER_NAMES.size()]), "busy": false, "task": "", "ratio": 0.0, "left": 0.0, "plot": ""}
		if i < builds.size():
			var id2: String = String(builds[i])
			var st: Dictionary = plots[id2]
			var to: int = int(st["build_to"])
			var total: float = float(D.TIERS[to]["time"])
			var left: float = float(st["build_left"])
			var ratio: float = clampf(1.0 - left / total, 0.0, 1.0)
			var phase: String = "menggali pondasi"
			if ratio >= 0.66:
				phase = "finishing & mengecat"
			elif ratio >= 0.33:
				phase = "memasang dinding & rangka atap"
			var verb: String = "Membangun" if int(st["tier"]) == 0 else "Meningkatkan jadi"
			w["busy"] = true
			w["task"] = "%s %s di lahan %s (%s)" % [verb, String(D.TIERS[to]["name"]), id2, phase]
			w["ratio"] = ratio
			w["left"] = left
			w["plot"] = id2
		else:
			var task: String = ""
			if hour < 5 or hour >= 21:
				task = "Beristirahat di pos"
			elif hour >= 12 and hour < 13:
				task = "Istirahat makan siang"
			elif is_raining():
				task = "Berteduh sambil mengecek talang air"
			else:
				task = String(IDLE_TASKS[(day * 7 + hour * 3 + i * 5) % IDLE_TASKS.size()])
			w["task"] = task
		out.append(w)
	return out


func busy_workers() -> int:
	var n: int = 0
	for id in plots:
		if float((plots[id] as Dictionary)["build_left"]) > 0.0:
			n += 1
	return n


func empty_units() -> Array:
	var out: Array = []
	for id in plots:
		var p: Dictionary = plots[id]
		if int(p["tier"]) <= 0:
			continue
		var us: Array = p["units"]
		for i in us.size():
			if String(us[i]) == "":
				out.append({"plot": String(id), "unit": i})
	return out


# ---------------------------------------------------------------- Uang & XP
func add_money(n: int, income: bool = false, cat: String = "") -> void:
	money += n
	if income and n > 0:
		stats["income"] = int(stats["income"]) + n
		stats["m_income"] = int(stats["m_income"]) + n
		progress("earn", n)
	if n > 0:
		log_tx("in", cat if cat != "" else ("Pendapatan" if income else "Lainnya"), n)
	mark()


func spend(n: int, what: String = "") -> bool:
	if n > money:
		toast.emit("Saldo tunai tidak cukup (butuh %s)" % rp(n))
		sfx("bad")
		return false
	money -= n
	stats["expense"] = int(stats["expense"]) + n
	stats["m_expense"] = int(stats["m_expense"]) + n
	log_tx("out", what if what != "" else "Pengeluaran", n)
	mark()
	return true


# Catatan keuangan pemain (terbaru di depan).
func log_tx(kind: String, cat: String, amount: int, note: String = "") -> void:
	if amount <= 0:
		return
	ledger.push_front({"d": day, "h": int(minutes / 60.0), "k": kind, "c": cat, "a": amount, "n": note})
	while ledger.size() > LEDGER_MAX:
		ledger.pop_back()


func add_xp(n: int) -> void:
	if n <= 0 or level >= D.MAX_LEVEL:
		return
	xp += n
	while level < D.MAX_LEVEL and xp >= D.xp_need(level):
		xp -= D.xp_need(level)
		level += 1
		diamonds += 2
		sfx("levelup")
		level_up.emit(level)
		progress("levelup")
		toast.emit("LEVEL %d! +2 Diamond" % level)
	mark()


func add_rep(d: float) -> void:
	reputation = clampf(reputation + d, 0.0, 100.0)
	mark()


# ---------------------------------------------------------------- Pendapatan
func collect_income() -> int:
	var amount: int = int(pending)
	if amount <= 0:
		toast.emit("Belum ada pendapatan terkumpul")
		return 0
	pending -= float(amount)
	var paid: int = 0
	if overdue > 0:
		paid = mini(overdue, amount)
		overdue -= paid
		stats["expense"] = int(stats["expense"]) + paid
		log_tx("out", "Tunggakan tagihan", paid)
		toast.emit("Tunggakan tagihan dibayar %s" % rp(paid))
	add_money(amount - paid, true, "Sewa & pendapatan")
	stats["collected"] = int(stats["collected"]) + 1
	add_xp(maxi(1, amount / 10000))
	progress("collect")
	sfx("coin")
	game_event.emit("COLLECT")
	return amount


func claim_tip() -> bool:
	if tips <= 0:
		return false
	tips -= 1
	var amt: int = 50000 * level + 100000
	add_money(amt, true, "Tip penghuni")
	add_xp(5)
	progress("tips")
	toast.emit("Tip penghuni %s" % rp(amt))
	sfx("coin")
	return true


func activate_bonus() -> bool:
	if diamonds < BONUS_GEM:
		toast.emit("Diamond tidak cukup")
		sfx("bad")
		return false
	diamonds -= BONUS_GEM
	bonus_left += BONUS_MIN
	toast.emit("Bonus 2x pendapatan aktif 1 hari!")
	sfx("good")
	mark()
	return true


func buy_worker() -> bool:
	if workers_total >= MAX_WORKERS:
		toast.emit("Pekerja sudah maksimal")
		return false
	if diamonds < WORKER_GEM:
		toast.emit("Diamond tidak cukup")
		sfx("bad")
		return false
	diamonds -= WORKER_GEM
	workers_total += 1
	toast.emit("Pekerja bertambah menjadi %d" % workers_total)
	sfx("good")
	mark()
	return true


func claim_gift() -> bool:
	if gift_day == day:
		toast.emit("Hadiah hari ini sudah diambil")
		return false
	gift_day = day
	diamonds += 1
	add_money(500000, true, "Hadiah harian")
	toast.emit("Hadiah harian: 1 Diamond + Rp 500.000")
	sfx("good")
	return true


# ---------------------------------------------------------------- Misi (harian, mingguan, bulanan)
func _mission_target(d: Dictionary, days: int) -> int:
	if bool(d.get("money_t", false)):
		var t: int = int(float(income_per_day()) * float(days) * 0.8 / 100000.0) * 100000
		return maxi(int(d["min_t"]), t)
	return int(d["target"])


func _pick_missions(pool_src: Array, n: int, days: int) -> Array:
	var pool: Array = []
	var has_own: bool = false
	for kk in kios:
		if String((kk as Dictionary).get("mode", "")) == "own":
			has_own = true
	for src in pool_src:
		if String(src["id"]) == "restock" and not has_own:
			continue
		pool.append(src)
	pool.shuffle()
	var out: Array = []
	for i in mini(n, pool.size()):
		var d: Dictionary = pool[i]
		out.append({"id": String(d["id"]), "prog": 0, "claimed": false, "target": _mission_target(d, days)})
	return out


func roll_missions() -> void:
	mission_day = day
	missions = _pick_missions(D.MISSIONS, 3, 1)
	mark()


func roll_weekly() -> void:
	week_idx = (day - 1) / 7
	missions_w = _pick_missions(D.MISSIONS_W, 3, 7)
	mark()


func roll_monthly() -> void:
	month_idx = (day - 1) / MONTH_DAYS
	missions_m = _pick_missions(D.MISSIONS_M, 3, MONTH_DAYS)
	mark()


func roll_all_missions() -> void:
	roll_missions()
	roll_weekly()
	roll_monthly()


# scope: "d" harian, "w" mingguan, "m" bulanan
func mission_list(scope: String) -> Array:
	if scope == "w":
		return missions_w
	if scope == "m":
		return missions_m
	return missions


func mission_target(m: Dictionary) -> int:
	return int(m.get("target", int(D.mission_def(String(m["id"])).get("target", 1))))


# Dipanggil oleh aksi permainan; kemajuan dihitung untuk semua misi dengan jenis yang sama.
func progress(id: String, n: int = 1) -> void:
	for list in [missions, missions_w, missions_m]:
		for m in list:
			if D.mission_ev(String(m["id"])) == id:
				m["prog"] = mini(int(m["prog"]) + n, mission_target(m))
	mark()


func mission_done(m: Dictionary) -> bool:
	return int(m["prog"]) >= mission_target(m)


func missions_claimable() -> int:
	var n: int = 0
	for list in [missions, missions_w, missions_m]:
		for m in list:
			if mission_done(m) and not bool(m["claimed"]):
				n += 1
	return n


func claim_mission(i: int, scope: String = "d") -> bool:
	var list: Array = mission_list(scope)
	if i < 0 or i >= list.size():
		return false
	var m: Dictionary = list[i]
	if not mission_done(m) or bool(m["claimed"]):
		return false
	var d: Dictionary = D.mission_def(String(m["id"]))
	m["claimed"] = true
	diamonds += int(d["gem"])
	if int(d["money"]) > 0:
		add_money(int(d["money"]), false, "Hadiah misi")
	add_xp(int(d["xp"]))
	sfx("good")
	toast.emit("Misi selesai! +%d Diamond" % int(d["gem"]))
	_next_mission(scope)
	mark()
	return true


# Semua misi periode ini sudah diklaim -> muncul misi lanjutan (maks 2 per periode).
func _next_mission(scope: String) -> void:
	var list: Array = mission_list(scope)
	var bonus: int = 0
	for m in list:
		if not bool((m as Dictionary).get("claimed", false)):
			return
		if bool((m as Dictionary).get("bonus", false)):
			bonus += 1
	if bonus >= 2:
		return
	var src: Array = D.MISSIONS if scope == "d" else (D.MISSIONS_W if scope == "w" else D.MISSIONS_M)
	var days: int = 1 if scope == "d" else (7 if scope == "w" else 30)
	var used: Array = []
	for m in list:
		used.append(String((m as Dictionary)["id"]))
	var rest: Array = []
	for d in src:
		if not used.has(String(d["id"])):
			rest.append(d)
	if rest.is_empty():
		return
	var pick: Array = _pick_missions(rest, 1, days)
	if pick.is_empty():
		return
	(pick[0] as Dictionary)["bonus"] = true
	list.append(pick[0])
	toast.emit("Misi baru tersedia: %s" % ("harian" if scope == "d" else ("mingguan" if scope == "w" else "bulanan")))


# ---------------------------------------------------------------- Lahan & bangunan
func plot_locked(id: String) -> bool:
	return level < int(D.plot_def(id).get("lvl", 1))


func buy_plot(id: String) -> bool:
	var def: Dictionary = D.plot_def(id)
	var p: Dictionary = plots[id]
	if bool(p["owned"]):
		return false
	if plot_locked(id):
		toast.emit("Butuh Level %d" % int(def["lvl"]))
		sfx("bad")
		return false
	if not spend(int(def["price"]), "Beli lahan %s" % id):
		return false
	p["owned"] = true
	add_xp(25)
	sfx("good")
	toast.emit("Lahan %s dibeli dan masuk portofolio propertimu!" % id)
	plots_changed.emit()
	mark()
	return true


func build_block_reason(id: String, tier: int) -> String:
	var p: Dictionary = plots[id]
	if not bool(p["owned"]):
		return "Lahan belum dibeli"
	if float(p["build_left"]) > 0.0:
		return "Sedang dibangun"
	if tier != int(p["tier"]) + 1 or tier > 3:
		return "Tier tidak valid"
	if level < int(TIER_LEVEL[tier]):
		return "Butuh Level %d" % int(TIER_LEVEL[tier])
	if busy_workers() >= workers_total:
		return "Semua pekerja sedang sibuk"
	if money < int(D.TIERS[tier]["cost"]):
		return "Saldo kurang"
	return ""


func start_build(id: String, tier: int) -> bool:
	var why: String = build_block_reason(id, tier)
	if why != "":
		toast.emit(why)
		sfx("bad")
		return false
	if not spend(int(D.TIERS[tier]["cost"]), "Bangun %s di %s" % [String(D.TIERS[tier]["name"]), id]):
		return false
	var p: Dictionary = plots[id]
	p["build_to"] = tier
	p["build_left"] = float(D.TIERS[tier]["time"])
	progress("build")
	sfx("good")
	game_event.emit("BUILD_START")
	plots_changed.emit()
	mark()
	return true


func rush_cost(id: String) -> int:
	var left: float = float((plots[id] as Dictionary)["build_left"])
	return maxi(1, int(ceil(left / 30.0)))


func rush_build(id: String) -> bool:
	var p: Dictionary = plots[id]
	if float(p["build_left"]) <= 0.0:
		return false
	var c: int = rush_cost(id)
	if diamonds < c:
		toast.emit("Diamond tidak cukup (butuh %d)" % c)
		sfx("bad")
		return false
	diamonds -= c
	_finish_build(id)
	return true


func _finish_build(id: String) -> void:
	var p: Dictionary = plots[id]
	var tier: int = int(p["build_to"])
	var units: Array = p["units"]
	var want: int = int(D.TIERS[tier]["units"])
	while units.size() < want:
		units.append("")
	p["units"] = units
	p["tier"] = tier
	p["build_to"] = 0
	p["build_left"] = 0.0
	add_xp(40 * tier)
	add_rep(2.0)
	sfx("levelup")
	toast.emit("Kontrakan %s selesai: %s!" % [id, String(D.TIERS[tier]["name"])])
	game_event.emit("BUILD_DONE")
	plots_changed.emit()
	gen_candidates()
	mark()


# ---------------------------------------------------------------- Warung / fasilitas / cabang
func buy_warung() -> bool:
	if warung_level > 0:
		return false
	if not spend(D.WARUNG_COST, "Beli warung"):
		return false
	warung_level = 1
	add_xp(40)
	sfx("good")
	toast.emit("Warung dibuka!")
	plots_changed.emit()
	return true


func upgrade_warung() -> bool:
	if warung_level <= 0 or warung_level >= D.WARUNG_LEVELS.size():
		return false
	if not spend(int(D.WARUNG_LEVELS[warung_level]["cost"]), "Upgrade warung"):
		return false
	warung_level += 1
	add_xp(60)
	sfx("good")
	toast.emit("Warung ditingkatkan: %s" % String(D.WARUNG_LEVELS[warung_level - 1]["name"]))
	plots_changed.emit()
	return true


func buy_facility(id: String) -> bool:
	var f: Dictionary = D.facility_def(id)
	if f.is_empty() or has_fac(id):
		return false
	if level < int(f["lvl"]):
		toast.emit("Butuh Level %d" % int(f["lvl"]))
		sfx("bad")
		return false
	if not spend(int(f["cost"]), "Fasilitas: %s" % String(f["name"])):
		return false
	facilities.append(id)
	add_rep(float(f.get("rep", 0)))
	add_xp(30)
	progress("facility")
	for tid in tenants:
		var t: Dictionary = tenants[tid]
		t["sat"] = clampf(float(t["sat"]) + 3.0, 0.0, 100.0)
	sfx("good")
	toast.emit("%s terpasang!" % String(f["name"]))
	plots_changed.emit()
	return true


func buy_branch(id: String) -> bool:
	for b in D.BRANCHES:
		if String(b["id"]) != id:
			continue
		if branches.has(id):
			return false
		if level < int(b["lvl"]):
			toast.emit("Butuh Level %d" % int(b["lvl"]))
			sfx("bad")
			return false
		if not spend(int(b["cost"]), "Buka cabang %s" % String(b["name"])):
			return false
		branches.append(id)
		add_xp(100)
		sfx("levelup")
		toast.emit("Cabang %s dibuka!" % String(b["name"]))
		return true
	return false


# ---------------------------------------------------------------- Pinjaman
func loan_kind(l: Dictionary) -> String:
	return String(l.get("kind", "bank"))


func loan_due(l: Dictionary) -> int:
	return int(l["pay"]) + int(l.get("penalty", 0))


func loan_remaining(l: Dictionary) -> int:
	return int(l["left"]) * int(l["pay"]) + int(l.get("penalty", 0))


func loan_count(kind: String) -> int:
	var n: int = 0
	for l in loans:
		if loan_kind(l) == kind:
			n += 1
	return n


func take_loan(id: String) -> bool:
	var d: Dictionary = D.loan_def(id)
	if d.is_empty():
		return false
	var kind: String = String(d.get("kind", "bank"))
	var pinjol: bool = kind == "pinjol"
	if level < int(d["lvl"]):
		toast.emit("Butuh Level %d" % int(d["lvl"]))
		sfx("bad")
		return false
	if pinjol:
		if loan_count("pinjol") >= D.MAX_PINJOL:
			toast.emit("Maksimal %d pinjol aktif" % D.MAX_PINJOL)
			sfx("bad")
			return false
	elif loan_count("bank") >= D.MAX_LOANS:
		toast.emit("Maksimal %d pinjaman bank aktif" % D.MAX_LOANS)
		sfx("bad")
		return false
	for l in loans:
		if String(l["id"]) == id:
			toast.emit("Pinjaman ini masih aktif")
			sfx("bad")
			return false
	var months: int = int(d["months"])
	var pay: int = int(float(d["amount"]) * (1.0 + float(d["interest"])) / float(months))
	var fee: int = int(float(d["amount"]) * float(d.get("fee", 0.0)))
	var received: int = int(d["amount"]) - fee
	loans.append({"id": id, "left": months, "pay": pay, "kind": kind, "miss": 0, "penalty": 0})
	add_money(received, false, "Pinjaman %s" % String(d["name"]))
	sfx("coin")
	if pinjol:
		toast.emit("Pinjol cair %s (setelah potongan admin %s). Awas bunga besar!" % [rp(received), rp(fee)])
	else:
		toast.emit("Pinjaman %s cair" % rp(received))
	return true


func repay_loan(i: int) -> bool:
	if i < 0 or i >= loans.size():
		return false
	var l: Dictionary = loans[i]
	var amt: int = loan_remaining(l)
	var nm: String = String(D.loan_def(String(l["id"])).get("name", "Pinjaman"))
	if not spend(amt, "Lunasi %s" % nm):
		return false
	loans.remove_at(i)
	sfx("good")
	toast.emit("Pinjaman lunas")
	return true


# Cicilan pinjol saat akhir bulan: gagal bayar -> denda, teror penagih, sitaan.
func _pinjol_month() -> void:
	for i in range(loans.size() - 1, -1, -1):
		var l: Dictionary = loans[i]
		if loan_kind(l) != "pinjol":
			continue
		var nm: String = String(D.loan_def(String(l["id"])).get("name", "Pinjol"))
		var due: int = loan_due(l)
		if money >= due:
			money -= due
			stats["expense"] = int(stats["expense"]) + due
			stats["m_expense"] = int(stats["m_expense"]) + due
			log_tx("out", "Cicilan %s" % nm, due, "Pinjol")
			l["left"] = int(l["left"]) - 1
			l["miss"] = 0
			l["penalty"] = 0
			if int(l["left"]) <= 0:
				loans.remove_at(i)
				toast.emit("%s lunas. Fiuh!" % nm)
		else:
			l["miss"] = int(l["miss"]) + 1
			l["penalty"] = int(l.get("penalty", 0)) + int(float(l["pay"]) * D.PINJOL_PENALTY)
			add_rep(-5.0)
			for tid in tenants:
				var t: Dictionary = tenants[tid]
				t["sat"] = clampf(float(t["sat"]) - 6.0, 0.0, 100.0)
			toast.emit("GAGAL BAYAR %s! Denda ditambahkan." % nm)
			sfx("bad")
			if int(l["miss"]) >= 2:
				var seize: int = int(float(money) * D.PINJOL_SEIZE)
				money -= seize
				add_rep(-5.0)
				log_tx("out", "Sitaan penagih pinjol", seize, nm)
				toast.emit("Penagih menyita %s dari uang tunaimu!" % rp(seize))
			add_message("pinjol_teror", [])


# ---------------------------------------------------------------- Pasar investasi (harga bergerak tiap hari)
func market_init() -> void:
	market = {}
	for d in D.INVEST:
		market[String(d["id"])] = {"price": float(d["price"]), "hist": [float(d["price"])]}
	market_mood = 0.0
	for i in 45:
		_market_step(false)


func _jump_size(id: String) -> float:
	match id:
		"alt":
			return randf_range(0.15, 0.4)
		"btc":
			return randf_range(0.07, 0.18)
		_:
			return randf_range(0.05, 0.1)


func _market_step(news: bool) -> void:
	market_mood = clampf(market_mood * 0.93 + randfn(0.0, 0.2), -1.0, 1.0)
	for d in D.INVEST:
		var id: String = String(d["id"])
		if not market.has(id):
			market[id] = {"price": float(d["price"]), "hist": [float(d["price"])]}
		var m: Dictionary = market[id]
		var price: float = float(m["price"])
		var r: float = float(d["drift"]) + float(d["vol"]) * (randfn(0.0, 1.0) + 0.5 * float(d["mood"]) * market_mood)
		var jumped: bool = false
		if float(d["jump"]) > 0.0 and randf() < float(d["jump"]):
			var up: bool = randf() < 0.5 + 0.15 * market_mood
			var mag: float = _jump_size(id)
			r += mag if up else -mag
			jumped = true
		r = clampf(r, -0.55, 1.5)
		price = maxf(float(d["price"]) * 0.02, price * (1.0 + r))
		m["price"] = price
		var hist: Array = m["hist"]
		hist.append(price)
		while hist.size() > D.MARKET_HISTORY_DAYS:
			hist.pop_front()
		if news and float(d["vol"]) > 0.004 and (jumped or absf(r) >= float(d["vol"]) * 2.3):
			_add_news(String(d["name"]), id, r)


func _add_news(nm: String, id: String, r: float) -> void:
	var up: bool = r > 0.0
	var pct: float = absf(r) * 100.0
	var why_up: Array = ["setelah kabar investor besar masuk", "didorong sentimen positif pasar", "usai laporan keuangan menggembirakan", "karena permintaan melonjak"]
	var why_dn: Array = ["setelah aksi jual besar-besaran", "dipicu kabar buruk dari luar negeri", "karena investor panik", "akibat regulasi yang diperketat"]
	var txt: String = "%s %s %.1f%% hari ini %s." % [nm, "melonjak" if up else "anjlok", pct, String((why_up if up else why_dn).pick_random())]
	market_news.push_front({"d": day, "id": id, "text": txt, "up": up})
	while market_news.size() > 15:
		market_news.pop_back()


func asset_price(id: String) -> float:
	return float((market.get(id, {}) as Dictionary).get("price", 0.0))


func asset_hist(id: String) -> Array:
	return (market.get(id, {}) as Dictionary).get("hist", [])


func asset_change(id: String, days: int = 1) -> float:
	var h: Array = asset_hist(id)
	if h.size() < 2:
		return 0.0
	var idx: int = maxi(0, h.size() - 1 - days)
	var base: float = float(h[idx])
	return float(h[h.size() - 1]) / base - 1.0 if base > 0.0 else 0.0


func hold_units(id: String) -> float:
	return float((holdings.get(id, {}) as Dictionary).get("units", 0.0))


func hold_cost(id: String) -> float:
	return float((holdings.get(id, {}) as Dictionary).get("cost", 0.0))


func hold_value(id: String) -> float:
	return hold_units(id) * asset_price(id)


func invest_buy(id: String, amount: int) -> bool:
	var d: Dictionary = D.invest_def(id)
	if d.is_empty() or amount <= 0:
		return false
	if amount > money:
		toast.emit("Saldo tunai tidak cukup")
		sfx("bad")
		return false
	var price: float = asset_price(id)
	if price <= 0.0:
		return false
	money -= amount
	log_tx("out", "Beli aset: %s" % String(d["name"]), amount)
	var h: Dictionary = holdings.get(id, {"units": 0.0, "cost": 0.0})
	h["units"] = float(h["units"]) + float(amount) / price
	h["cost"] = float(h["cost"]) + float(amount)
	holdings[id] = h
	progress("invest")
	sfx("coin")
	mark()
	return true


# frac 1.0 = jual semua. Mengembalikan hasil bersih (setelah biaya jual).
func invest_sell(id: String, frac: float = 1.0) -> int:
	var d: Dictionary = D.invest_def(id)
	var h: Dictionary = holdings.get(id, {})
	if d.is_empty() or h.is_empty() or float(h["units"]) <= 0.0:
		return 0
	frac = clampf(frac, 0.0, 1.0)
	var units: float = float(h["units"]) * frac
	var gross: float = units * asset_price(id)
	var net: int = int(gross * (1.0 - float(d["fee"])))
	var cost_part: float = float(h["cost"]) * frac
	var pnl: int = net - int(cost_part)
	if frac >= 0.999:
		holdings.erase(id)
	else:
		h["units"] = float(h["units"]) - units
		h["cost"] = float(h["cost"]) - cost_part
	add_money(net, false, "Jual aset: %s" % String(d["name"]))
	sfx("coin")
	toast.emit("%s terjual %s (%s %s)" % [String(d["name"]), rp(net), "untung" if pnl >= 0 else "rugi", rp(absi(pnl))])
	return net


func market_tick() -> void:
	_market_step(true)


# ---------------------------------------------------------------- Diamond: konversi uang
func diamond_sell_rate() -> int:
	return int(float(D.DIAMOND_SELL_BASE) * (1.0 + D.DIAMOND_SELL_STEP * float(level - 1)))


func diamond_buy_rate() -> int:
	return 5000000 * level


func sell_diamonds(n: int) -> bool:
	if n <= 0 or n > diamonds:
		toast.emit("Diamond tidak cukup")
		sfx("bad")
		return false
	diamonds -= n
	var gain: int = n * diamond_sell_rate()
	add_money(gain, false, "Tukar %d Diamond" % n)
	sfx("coin")
	toast.emit("%d Diamond ditukar menjadi %s" % [n, rp(gain)])
	return true


func buy_diamonds_cash(n: int) -> bool:
	var cost: int = n * diamond_buy_rate()
	if not spend(cost, "Beli %d Diamond dengan uang" % n):
		return false
	diamonds += n
	sfx("good")
	toast.emit("+%d Diamond" % n)
	return true


# ---------------------------------------------------------------- Penghuni
func make_candidate(tier: int) -> Dictionary:
	var female: bool = randf() < 0.5
	var first: String = String((D.FIRST_F if female else D.FIRST_M).pick_random())
	var nm: String = "%s %s" % [first, String(D.LAST.pick_random())]
	var pool: Array = []
	for j in D.JOBS:
		if absi(int(j["tier"]) - tier) <= (0 if randf() < 0.75 else 1):
			pool.append(j)
	if pool.is_empty():
		pool = D.JOBS.duplicate()
	var job: Dictionary = pool.pick_random()
	var base: float = float(D.TIERS[tier]["rent"])
	var budget: int = int(base * randf_range(0.72, 1.4) / 50000.0) * 50000
	var keys: Array = D.TRAITS.keys()
	var traits: Array = []
	var nt: int = 1 if randf() < 0.6 else 2
	var bad_bias: float = clampf(0.5 - (reputation - 50.0) / 200.0, 0.2, 0.7)
	while traits.size() < nt:
		var want_bad: bool = randf() < bad_bias * 0.7
		var cand: String = String(keys.pick_random())
		if bool(D.TRAITS[cand]["good"]) == want_bad:
			continue
		if not traits.has(cand):
			traits.append(cand)
	var look: String = String(job["look"])
	if look == "ibu" and not female:
		look = "mang"
	if look == "mang" and female:
		look = "ibu"
	if look == "neng" and not female:
		look = "mang"
	var fam: int = 1
	if tier >= 2:
		fam = randi_range(1, 4)
	elif randf() < 0.4:
		fam = randi_range(2, 3)
	var id: String = "t%d" % next_tenant_id
	next_tenant_id += 1
	return {"id": id, "name": nm, "female": female, "job": String(job["name"]), "look": look, "fam": fam,
		"budget": budget, "traits": traits, "tier": tier, "revealed": false, "sat": 60.0, "arrears": 0, "disc": 0.0,
		"bond": 0.0, "bday": randi_range(1, 360), "talk_day": -1, "talk_n": 0, "paid_n": 0, "late_n": 0}


func set_registration(open: bool) -> void:
	registration_open = open
	if open:
		gen_candidates()
		toast.emit("Pendaftaran penghuni DIBUKA")
	else:
		toast.emit("Pendaftaran penghuni DITUTUP")
	sfx("click")
	mark()


func gen_candidates() -> void:
	if not registration_open:
		return
	var empties: Array = empty_units()
	if empties.is_empty():
		candidates = []
		mark()
		return
	var want: int = mini(5, 3 + level / 20)
	var tiers: Array = []
	for e in empties:
		tiers.append(int((plots[String(e["plot"])] as Dictionary)["tier"]))
	while candidates.size() < want:
		candidates.append(make_candidate(int(tiers.pick_random())))
	mark()


func candidate_badge() -> int:
	if not registration_open or empty_units().is_empty():
		return 0
	return candidates.size()


func background_check(idx: int) -> bool:
	if idx < 0 or idx >= candidates.size():
		return false
	var c: Dictionary = candidates[idx]
	if bool(c["revealed"]):
		return false
	if not spend(D.BACKGROUND_CHECK_COST, "Cek latar belakang"):
		return false
	c["revealed"] = true
	sfx("good")
	mark()
	return true


func _move_in(c: Dictionary, plot_id: String, unit: int) -> void:
	c["plot"] = plot_id
	c["unit"] = unit
	c["since"] = day
	tenants[String(c["id"])] = c
	var us: Array = (plots[plot_id] as Dictionary)["units"]
	us[unit] = String(c["id"])


func accept_candidate(idx: int, plot_id: String, unit: int) -> bool:
	if not registration_open:
		toast.emit("Pendaftaran sedang ditutup")
		return false
	if idx < 0 or idx >= candidates.size():
		return false
	var p: Dictionary = plots[plot_id]
	var us: Array = p["units"]
	if unit < 0 or unit >= us.size() or String(us[unit]) != "":
		return false
	var c: Dictionary = candidates[idx]
	candidates.remove_at(idx)
	_move_in(c, plot_id, unit)
	add_xp(25)
	progress("accept")
	sfx("good")
	toast.emit("%s resmi menjadi penghuni!" % String(c["name"]))
	game_event.emit("TENANT_IN")
	gen_candidates()
	plots_changed.emit()
	mark()
	return true


func reject_candidate(idx: int) -> void:
	if idx < 0 or idx >= candidates.size():
		return
	candidates.remove_at(idx)
	gen_candidates()


func evict_tenant(tid: String) -> void:
	if not tenants.has(tid):
		return
	var t: Dictionary = tenants[tid]
	var p: Dictionary = plots[String(t["plot"])]
	var us: Array = p["units"]
	var u: int = int(t["unit"])
	if u >= 0 and u < us.size():
		us[u] = ""
	tenants.erase(tid)
	for m in messages:
		if String(m["state"]) == "open" and (m["who"] as Array).has(tid):
			m["state"] = "done"
			m["result"] = "Penghuni sudah tidak tinggal di sini."
	plots_changed.emit()
	gen_candidates()
	mark()


func tenant_traits_text(t: Dictionary) -> String:
	var names: Array = []
	for k in t["traits"]:
		names.append(String(D.TRAITS[String(k)]["name"]))
	return ", ".join(names)


func tenant_has(t: Dictionary, trait_id: String) -> bool:
	return (t["traits"] as Array).has(trait_id)


# ---------------------------------------------------------------- Ngobrol dengan penghuni
func is_birthday(t: Dictionary) -> bool:
	return ((day - 1) % 360) + 1 == int(t.get("bday", -1))


func bday_text(t: Dictionary) -> String:
	var dd: int = int(t.get("bday", 1)) - 1
	return "%d %s" % [(dd % 30) + 1, String(MONTHS[(dd / 30) % 12])]


func talks_left(t: Dictionary) -> int:
	if int(t.get("talk_day", -1)) != day:
		return D.TALK_MAX_PER_DAY
	return maxi(0, D.TALK_MAX_PER_DAY - int(t.get("talk_n", 0)))


func bond_label(b: float) -> String:
	if b >= 75.0:
		return "Sahabat"
	if b >= 50.0:
		return "Akrab"
	if b >= 30.0:
		return "Kenal Baik"
	if b >= 10.0:
		return "Kenalan"
	return "Asing"


func talk_greeting(t: Dictionary) -> String:
	var s: float = float(t["sat"])
	var pool: Array = D.GREET_HIGH if (s >= 70.0 or float(t.get("bond", 0.0)) >= 50.0) else (D.GREET_LOW if s < 45.0 else D.GREET_MID)
	if is_birthday(t):
		return "Hari ini ulang tahun saya, Juragan! Hehe, kok malah jadi curhat."
	return String(pool.pick_random())


func _advice_for(t: Dictionary) -> String:
	var wants: Array = [["wifi", "WiFi gratis"], ["jemuran", "area jemuran bersama"], ["parkir", "parkiran motor yang rapi"], ["taman", "taman kecil"], ["cctv", "CCTV"], ["tandon", "tandon air"]]
	for w in wants:
		if not has_fac(String(w[0])):
			return "Kalau ada %s, saya pasti lebih betah, Juragan." % String(w[1])
	if decor_count(String(t["plot"]), int(t["unit"])) == 0:
		return "Kamar saya masih polos, Juragan. Mungkin bisa dihias biar lebih nyaman."
	return "Sejauh ini sudah nyaman kok, Juragan. Terima kasih."


# Mengembalikan {"ok", "reply", "fx", "extra"}.
func talk_to(tid: String, topic_id: String) -> Dictionary:
	if not tenants.has(tid):
		return {"ok": false}
	var t: Dictionary = tenants[tid]
	if talks_left(t) <= 0:
		toast.emit("%s sudah capek ngobrol hari ini. Coba besok." % String(t["name"]))
		sfx("bad")
		return {"ok": false}
	var topic: Dictionary = {}
	for tp in D.TALKS:
		if String(tp["id"]) == topic_id:
			topic = tp
	if topic.is_empty():
		return {"ok": false}
	var cost: int = int(topic["cost"])
	if cost > 0 and not spend(cost, "Ngobrol: %s" % String(topic["label"])):
		return {"ok": false}
	if int(t.get("talk_day", -1)) != day:
		t["talk_day"] = day
		t["talk_n"] = 0
	t["talk_n"] = int(t["talk_n"]) + 1
	var sat_gain: float = float(topic["sat"])
	var bond_gain: float = float(topic["bond"])
	var extra: String = ""
	var kind: String = String(topic.get("extra", ""))
	if kind == "lowsat" and float(t["sat"]) < 55.0:
		sat_gain += 6.0
		bond_gain += 3.0
		extra = "Beban pikirannya terasa lebih ringan."
	elif kind == "tip" and randf() < 0.25:
		add_money(100000, true, "Tip obrolan")
		extra = "%s memberi tip Rp 100.000 karena senang diajak ngobrol." % String(t["name"])
	elif kind == "advice":
		extra = _advice_for(t)
	elif kind == "reveal":
		if float(t["bond"]) + bond_gain >= 30.0 and not bool(t["revealed"]):
			t["revealed"] = true
			extra = "Sifat asli %s sekarang kamu ketahui: %s." % [String(t["name"]), tenant_traits_text(t)]
		elif not bool(t["revealed"]):
			extra = "Belum cukup dekat untuk benar-benar mengenalnya (butuh kedekatan 30)."
	if is_birthday(t) and (topic_id == "kado" or topic_id == "ngopi"):
		sat_gain *= 2.0
		bond_gain *= 2.0
		extra = "Pas banget di hari ulang tahunnya! Efeknya dobel."
	if tenant_has(t, "ramah"):
		bond_gain += 1.0
	if tenant_has(t, "cerewet"):
		sat_gain -= 1.0
	t["sat"] = clampf(float(t["sat"]) + sat_gain, 0.0, 100.0)
	t["bond"] = clampf(float(t["bond"]) + bond_gain, 0.0, 100.0)
	add_xp(int(topic["xp"]))
	if topic.has("rep"):
		add_rep(float(topic["rep"]))
	progress("talk")
	sfx("good")
	# balasan
	var reply: String = String((D.TALK_REPLY[topic_id] as Array).pick_random())
	if topic_id == "kerja" and D.TALK_JOB.has(String(t["job"])) and randf() < 0.75:
		reply = String((D.TALK_JOB[String(t["job"])] as Array).pick_random())
	if float(t["sat"]) < 40.0 and (topic_id == "sapa" or topic_id == "curhat"):
		reply += " Jujur, belakangan saya kurang betah, Juragan."
	if randf() < 0.5 and (t["traits"] as Array).size() > 0:
		reply += String(D.TALK_TRAIT.get(String((t["traits"] as Array)[0]), ""))
	var fx: String = "Kepuasan +%d  Kedekatan +%d  XP +%d" % [int(sat_gain), int(bond_gain), int(topic["xp"])]
	mark()
	return {"ok": true, "reply": reply, "fx": fx, "extra": extra}


# ---------------------------------------------------------------- Drama
func _tname(tid: String) -> String:
	if tenants.has(tid):
		return String((tenants[tid] as Dictionary)["name"])
	return "Penghuni"


func _fmt(text: String, who: Array) -> String:
	var s: String = text
	if who.size() > 0:
		s = s.replace("{n}", _tname(String(who[0])))
	if who.size() > 1:
		s = s.replace("{m}", _tname(String(who[1])))
	return s


func open_messages() -> Array:
	var out: Array = []
	for m in messages:
		if String(m["state"]) == "open":
			out.append(m)
	return out


func unread_count() -> int:
	var n: int = 0
	for m in messages:
		if String(m["state"]) == "open" and not bool(m["read"]):
			n += 1
	return n


func add_message(ev_id: String, who: Array) -> Dictionary:
	var ev: Dictionary = D.event_def(ev_id)
	var plot_id: String = ""
	if who.size() > 0 and tenants.has(String(who[0])):
		plot_id = String((tenants[String(who[0])] as Dictionary)["plot"])
	var m: Dictionary = {"id": next_msg_id, "ev": ev_id, "who": who, "plot": plot_id, "day": day,
		"text": _fmt(String(ev["text"]), who), "state": "open", "result": "", "urgent": bool(ev["urgent"]), "read": false}
	next_msg_id += 1
	messages.push_front(m)
	while messages.size() > MAX_MESSAGES:
		messages.pop_back()
	message_added.emit(m)
	if bool(ev["urgent"]):
		popup_message.emit(m)
	sfx("tick")
	mark()
	return m


func _pick_event() -> Dictionary:
	var ts: Array = tenants.keys()
	if ts.is_empty():
		return {}
	var weights: Array = []
	var total: float = 0.0
	for ev in D.EVENTS:
		var w: float = float(ev["weight"])
		if w <= 0.0:
			weights.append(0.0)
			continue
		if bool(ev.get("rain", false)) and not is_raining():
			weights.append(0.0)
			continue
		if int(ev["who"]) == 2 and ts.size() < 2:
			weights.append(0.0)
			continue
		if ev.has("needs_none") and has_fac(String(ev["needs_none"])):
			w *= 0.25
		if ev.has("block"):
			for b in ev["block"]:
				if has_fac(String(b)):
					w *= 0.4
		if ev.has("sat_below"):
			var ok1: bool = false
			for tid in ts:
				if float((tenants[tid] as Dictionary)["sat"]) < float(ev["sat_below"]):
					ok1 = true
			if not ok1:
				w = 0.0
		if ev.has("sat_above"):
			var ok2: bool = false
			for tid in ts:
				if float((tenants[tid] as Dictionary)["sat"]) > float(ev["sat_above"]):
					ok2 = true
			if not ok2:
				w = 0.0
		if ev.has("job"):
			var okj: bool = false
			for tid in ts:
				if (ev["job"] as Array).has(String((tenants[tid] as Dictionary)["job"])):
					okj = true
			if not okj:
				w = 0.0
		for m in messages:
			if String(m["state"]) == "open" and String(m["ev"]) == String(ev["id"]):
				w = 0.0
		weights.append(w)
		total += w
	if total <= 0.0:
		return {}
	var r: float = randf() * total
	for i in D.EVENTS.size():
		r -= float(weights[i])
		if r <= 0.0 and float(weights[i]) > 0.0:
			return D.EVENTS[i]
	return {}


func _pick_who(ev: Dictionary) -> Array:
	var ts: Array = tenants.keys()
	var need: int = int(ev["who"])
	if need == 0:
		return [String(ts.pick_random())] if randf() < 0.0 else []
	var pool: Array = []
	if ev.has("trait"):
		for tid in ts:
			if tenant_has(tenants[tid], String(ev["trait"])):
				pool.append(tid)
	if ev.has("sat_below"):
		pool = []
		for tid in ts:
			if float((tenants[tid] as Dictionary)["sat"]) < float(ev["sat_below"]):
				pool.append(tid)
	if ev.has("sat_above"):
		pool = []
		for tid in ts:
			if float((tenants[tid] as Dictionary)["sat"]) > float(ev["sat_above"]):
				pool.append(tid)
	if ev.has("job"):
		pool = []
		for tid in ts:
			if (ev["job"] as Array).has(String((tenants[tid] as Dictionary)["job"])):
				pool.append(tid)
	if pool.is_empty():
		pool = ts.duplicate()
	pool.shuffle()
	if need == 1:
		return [String(pool[0])]
	# dua penghuni: cari pasangan di kavling yang sama jika ada
	var a: String = String(pool[0])
	var pa: String = String((tenants[a] as Dictionary)["plot"])
	for tid in ts:
		if String(tid) != a and String((tenants[tid] as Dictionary)["plot"]) == pa:
			return [a, String(tid)]
	for tid in ts:
		if String(tid) != a:
			return [a, String(tid)]
	return [a]


func roll_event(force_id: String = "") -> Dictionary:
	var ev: Dictionary = D.event_def(force_id) if force_id != "" else _pick_event()
	if ev.is_empty():
		return {}
	if open_messages().size() >= 6:
		return {}
	var who: Array = _pick_who(ev)
	if int(ev["who"]) > 0 and who.is_empty():
		return {}
	return add_message(String(ev["id"]), who)


func _apply_eff(eff: Dictionary, m: Dictionary) -> String:
	var who: Array = m["who"]
	var t0: Dictionary = {}
	if who.size() > 0 and tenants.has(String(who[0])):
		t0 = tenants[String(who[0])]
	var ev_title: String = String(D.event_def(String(m["ev"])).get("title", "Kejadian"))
	if eff.has("money"):
		var mv: int = int(eff["money"])
		if mv < 0:
			var real: int = mini(-mv, money)
			money = maxi(0, money + mv)
			stats["expense"] = int(stats["expense"]) + real
			stats["m_expense"] = int(stats["m_expense"]) + real
			log_tx("out", "Kejadian: %s" % ev_title, real)
		else:
			add_money(mv, true, "Kejadian: %s" % ev_title)
	if eff.has("sat"):
		for wid in who:
			if tenants.has(String(wid)):
				var tt: Dictionary = tenants[String(wid)]
				tt["sat"] = clampf(float(tt["sat"]) + float(eff["sat"]), 0.0, 100.0)
	if eff.has("bond"):
		for wid2 in who:
			if tenants.has(String(wid2)):
				var tb: Dictionary = tenants[String(wid2)]
				tb["bond"] = clampf(float(tb.get("bond", 0.0)) + float(eff["bond"]), 0.0, 100.0)
	if eff.has("sat_all"):
		for tid in tenants:
			var ta: Dictionary = tenants[tid]
			ta["sat"] = clampf(float(ta["sat"]) + float(eff["sat_all"]), 0.0, 100.0)
	if eff.has("rep"):
		add_rep(float(eff["rep"]))
	if eff.has("xp"):
		add_xp(int(eff["xp"]))
	if eff.has("gem"):
		diamonds += int(eff["gem"])
	if eff.has("pay") and not t0.is_empty():
		var owed: int = int(t0.get("arrears", 0))
		if owed > 0:
			add_money(int(float(owed) * float(eff["pay"])), true, "Sewa tertunggak")
			t0["arrears"] = 0
	if eff.has("disc") and not t0.is_empty():
		t0["disc"] = clampf(float(t0.get("disc", 0.0)) + float(eff["disc"]) if float(eff["disc"]) < 0.0 else float(eff["disc"]), -0.3, 0.5)
	if eff.has("tip"):
		add_money(300000, true, "Tip penghuni")
	if bool(eff.get("newjob", false)) and not t0.is_empty():
		var picks: Array = []
		for j in D.JOBS:
			if String(j["name"]) != String(t0["job"]) and int(j["tier"]) >= int(t0["tier"]):
				picks.append(j)
		if not picks.is_empty():
			var nj: Dictionary = picks.pick_random()
			t0["job"] = String(nj["name"])
		t0["budget"] = int(float(t0["budget"]) * 1.15 / 50000.0) * 50000
	var text: String = String(eff.get("text", ""))
	text = _fmt(text, who)
	if bool(eff.get("evict", false)) and who.size() > 0:
		evict_tenant(String(who[0]))
	return text


func option_cost(m: Dictionary, idx: int) -> int:
	var ev: Dictionary = D.event_def(String(m["ev"]))
	var opt: Dictionary = (ev["options"] as Array)[idx]
	var eff: Dictionary = opt.get("eff", {})
	if opt.has("chance"):
		eff = (opt["chance"] as Dictionary)["ok"]
	var mv: int = int(eff.get("money", 0))
	return -mv if mv < 0 else 0


func resolve_message(mid: int, idx: int) -> Dictionary:
	for m in messages:
		if int(m["id"]) != mid or String(m["state"]) != "open":
			continue
		var ev: Dictionary = D.event_def(String(m["ev"]))
		var opts: Array = ev["options"]
		if idx < 0 or idx >= opts.size():
			return {}
		var cost: int = option_cost(m, idx)
		if cost > money:
			toast.emit("Saldo tunai tidak cukup")
			sfx("bad")
			return {"ok": false}
		var opt: Dictionary = opts[idx]
		var eff: Dictionary
		var good: bool = true
		if opt.has("chance"):
			var ch: Dictionary = opt["chance"]
			good = randf() < float(ch["p"])
			eff = ch["ok"] if good else ch["fail"]
		else:
			eff = opt["eff"]
		var res: String = _apply_eff(eff, m)
		m["state"] = "done"
		m["result"] = res
		m["read"] = true
		progress("resolve")
		sfx("good" if good else "bad")
		mark()
		return {"ok": true, "good": good, "text": res}
	return {}


func _expire_messages() -> void:
	for m in messages:
		if String(m["state"]) != "open":
			continue
		var limit: int = 1 if bool(m["urgent"]) else 2
		if day - int(m["day"]) >= limit:
			m["state"] = "ignored"
			m["result"] = "Pesan diabaikan terlalu lama."
			if String(m["ev"]) != "nunggak":
				for wid in (m["who"] as Array):
					if tenants.has(String(wid)):
						var t: Dictionary = tenants[String(wid)]
						t["sat"] = clampf(float(t["sat"]) - 8.0, 0.0, 100.0)
				add_rep(-2.0)
			mark()


# ---------------------------------------------------------------- Waktu
func tick(delta: float) -> void:
	if paused or not in_game:
		return
	var gm: float = delta * MIN_PER_SEC
	while gm > 0.0:
		var step: float = minf(gm, 20.0)
		_step(step)
		gm -= step
	_flush(delta)


func _step(m: float) -> void:
	minutes += m
	var rate: float = float(income_per_day()) / DAY_MIN
	pending = minf(pending + rate * m, float(pending_cap()))
	if bonus_left > 0.0:
		bonus_left = maxf(0.0, bonus_left - m)
	var finished: Array = []
	for id in plots:
		var p: Dictionary = plots[id]
		if float(p["build_left"]) > 0.0:
			p["build_left"] = float(p["build_left"]) - m
			if float(p["build_left"]) <= 0.0:
				finished.append(id)
	for id in finished:
		_finish_build(String(id))
	_event_timer -= m
	if _event_timer <= 0.0:
		_event_timer = randf_range(520.0, 1100.0)
		if randf() < 0.85:
			roll_event()
	if minutes >= DAY_MIN:
		minutes -= DAY_MIN
		day += 1
		_new_day()
	_dirty = true


func _new_day() -> void:
	roll_weather()
	Biz.day_tick()
	market_tick()
	_expire_messages()
	if mission_day != day:
		roll_missions()
	if (day - 1) / 7 != week_idx:
		roll_weekly()
	if (day - 1) / MONTH_DAYS != month_idx:
		roll_monthly()
	for tid in tenants.keys():
		if not tenants.has(tid):
			continue
		var t: Dictionary = tenants[tid]
		var base: float = 58.0 + float(fac_sat())
		if tenant_has(t, "ramah"):
			base += 6.0
		if tenant_has(t, "cerewet"):
			base -= 8.0
		if tenant_has(t, "jorok"):
			base -= 3.0
		if day - int(t.get("since", day)) >= 7:
			t["revealed"] = true
		base += float(decor_sat(String(t["plot"]), int(t["unit"])))
		base += Kos.amen_sat(String(t["plot"]))
		base += float(t.get("bond", 0.0)) / 30.0
		t["bond"] = maxf(0.0, float(t.get("bond", 0.0)) - 0.2)
		var s: float = float(t["sat"])
		s += clampf(base - s, -1.5, 1.5)
		t["sat"] = clampf(s, 0.0, 100.0)
		if s < 20.0 and randf() < 0.3:
			var nm: String = String(t["name"])
			evict_tenant(String(tid))
			toast.emit("%s pindah karena tidak betah" % nm)
			add_rep(-1.0)
	if tips < tips_max:
		for tid in tenants:
			var tp: Dictionary = tenants[tid]
			if float(tp["sat"]) > 70.0 and randf() < 0.35 + float(tp.get("bond", 0.0)) / 300.0:
				tips += 1
				break
	if day % 2 == 0 and not candidates.is_empty() and randf() < 0.6:
		candidates.remove_at(randi() % candidates.size())
	gen_candidates()
	for tid in tenants.keys():
		if is_birthday(tenants[tid]):
			var dup: bool = false
			for om in open_messages():
				if String(om["ev"]) == "ultah" and (om["who"] as Array).has(String(tid)):
					dup = true
			if not dup:
				add_message("ultah", [String(tid)])
	if day_of_month() == 1 and day > 1:
		_month_end()
	game_event.emit("NEW_DAY")
	mark()


func _month_end() -> void:
	# tagihan (tanpa pinjol: pinjol diproses terpisah karena risikonya berbeda)
	var br: Dictionary = bills_breakdown()
	var bill: int = int(br["maint"]) + int(br["util"]) + int(br["bank"]) + int(br["branch"]) + int(br["satpam"]) + int(br["iuran"]) + int(br["fasil"])
	var paid: int = mini(bill, money)
	money -= paid
	stats["expense"] = int(stats["expense"]) + paid
	stats["m_expense"] = int(stats["m_expense"]) + paid
	log_tx("out", "Tagihan bulanan", paid, "Perawatan, listrik & air, cicilan, satpam, iuran RT, fasilitas")
	if paid < bill:
		overdue += bill - paid
		add_rep(-3.0)
		toast.emit("Saldo kurang! Tagihan %s tertunggak" % rp(bill - paid))
		sfx("bad")
	else:
		toast.emit("Tagihan bulanan %s dibayar" % rp(bill))
	# cicilan bank
	for i in range(loans.size() - 1, -1, -1):
		var l: Dictionary = loans[i]
		if loan_kind(l) == "pinjol":
			continue
		l["left"] = int(l["left"]) - 1
		if int(l["left"]) <= 0:
			loans.remove_at(i)
			toast.emit("Pinjaman lunas")
	_pinjol_month()
	# penghuni menunggak
	for tid in tenants.keys():
		var t: Dictionary = tenants[tid]
		var p_late: float = 0.55 if tenant_has(t, "nunggak") else 0.05
		if has_fac("satpam"):
			p_late *= 0.5
		p_late *= 1.0 - 0.3 * Kos.score()
		if tenant_has(t, "disiplin"):
			p_late *= 0.3
		if float(t.get("bond", 0.0)) >= 40.0:
			p_late *= 0.6
		if int(t.get("arrears", 0)) <= 0 and randf() < p_late:
			t["arrears"] = tenant_rent(t)
			t["late_n"] = int(t.get("late_n", 0)) + 1
			add_message("nunggak", [String(tid)])
		elif int(t.get("arrears", 0)) <= 0:
			t["paid_n"] = int(t.get("paid_n", 0)) + 1
	Kos.month_end()
	history.append({"month": month_num() - 1, "income": int(stats["m_income"]), "expense": int(stats["m_expense"])})
	while history.size() > 12:
		history.pop_front()
	stats["m_income"] = 0
	stats["m_expense"] = 0
	add_xp(60)
	game_event.emit("MONTH_END")


# ---------------------------------------------------------------- Peringkat
func rivals_board() -> Array:
	var out: Array = []
	var mon: float = float(day) / float(MONTH_DAYS)
	for r in D.RIVALS:
		var wob: float = 1.0 + 0.04 * sin(mon * 1.7 + float(String(r["name"]).length()))
		out.append({"name": String(r["name"]), "assets": int((float(r["base"]) + float(r["grow"]) * mon * (1.0 + mon * 0.015)) * wob), "me": false})
	out.append({"name": player_name, "assets": total_assets(), "me": true})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["assets"]) > int(b["assets"]))
	return out


func my_rank() -> int:
	var b: Array = rivals_board()
	for i in b.size():
		if bool((b[i] as Dictionary)["me"]):
			return i + 1
	return b.size()


# ---------------------------------------------------------------- Simpan / muat
func to_dict() -> Dictionary:
	return {"v": 2, "name": player_name, "kname": kontrakan_name, "reg": registration_open, "level": level, "xp": xp, "day": day, "minutes": minutes, "money": money,
		"diamonds": diamonds, "rep": reputation, "pending": pending, "overdue": overdue, "workers": workers_total,
		"tips": tips, "tips_max": tips_max, "bonus": bonus_left, "warung": warung_level, "branches": branches,
		"facilities": facilities, "loans": loans, "market": market, "holdings": holdings, "mood": market_mood, "news": market_news,
		"kios": kios, "offers": offers, "jobs": jobs_done, "bookings": bookings, "last_offer": last_offer_day, "offer_cd": offer_cd, "job_log": job_log, "amen": amen, "sec_lvl": security_lvl, "sec_man": security_manual, "pm_pol": preman_policy, "pm_heat": preman_heat, "pm_free": preman_free_until, "pm_nu": preman_nego_until, "pm_nl": preman_nego_last, "pm_rl": preman_report_last, "pm_rev": preman_revenge, "kos_log": kos_log, "ledger": ledger, "missions_w": missions_w, "missions_m": missions_m, "week_idx": week_idx, "month_idx": month_idx,
		"plots": plots, "tenants": tenants,
		"next_tid": next_tenant_id, "cands": candidates, "msgs": messages, "next_mid": next_msg_id,
		"missions": missions, "mission_day": mission_day, "gift_day": gift_day, "smonth": start_month,
		"weather": weather, "stats": stats, "history": history, "tutorial_done": tutorial_done,
		"stamp": Time.get_unix_time_from_system()}


func _clean_tenant(t: Dictionary) -> Dictionary:
	t["fam"] = int(t["fam"])
	t["budget"] = int(t["budget"])
	t["tier"] = int(t["tier"])
	t["sat"] = float(t["sat"])
	t["arrears"] = int(t.get("arrears", 0))
	t["disc"] = float(t.get("disc", 0.0))
	t["unit"] = int(t.get("unit", 0))
	t["since"] = int(t.get("since", 1))
	t["revealed"] = bool(t.get("revealed", false))
	t["bond"] = float(t.get("bond", 0.0))
	t["bday"] = int(t.get("bday", randi_range(1, 360)))
	t["talk_day"] = int(t.get("talk_day", -1))
	t["talk_n"] = int(t.get("talk_n", 0))
	t["paid_n"] = int(t.get("paid_n", 0))
	t["late_n"] = int(t.get("late_n", 0))
	return t


func _load_missions(src: Array) -> Array:
	var out: Array = []
	for m in src:
		if D.mission_def(String(m["id"])).is_empty():
			continue
		out.append({"id": String(m["id"]), "prog": int(m["prog"]), "claimed": bool(m["claimed"]),
			"target": int(m.get("target", int(D.mission_def(String(m["id"])).get("target", 1))))})
	return out


func from_dict(d: Dictionary) -> void:
	reset_state()
	player_name = String(d.get("name", "Juragan"))
	kontrakan_name = String(d.get("kname", "Kontrakan Berkah"))
	registration_open = bool(d.get("reg", true))
	if d.has("kios"):
		kios = (d["kios"] as Array).duplicate(true)
	Biz.ensure()
	offers = []
	for oo in (d.get("offers", []) as Array):
		if (oo as Dictionary).has("start"):
			offers.append({"id": String(oo["id"]), "start": int(oo["start"])})
	bookings = (d.get("bookings", []) as Array).duplicate(true)
	last_offer_day = int(d.get("last_offer", -1))
	offer_cd = (d.get("offer_cd", {}) as Dictionary).duplicate(true)
	job_log = (d.get("job_log", []) as Array).duplicate(true)
	amen = {}
	for k in (d.get("amen", {}) as Dictionary):
		amen[String(k)] = (d["amen"][k] as Array).duplicate()
	security_lvl = clampi(int(d.get("sec_lvl", 0)), 0, 2)
	security_manual = bool(d.get("sec_man", false))
	preman_policy = String(d.get("pm_pol", "bayar"))
	preman_heat = int(d.get("pm_heat", 0))
	preman_free_until = int(d.get("pm_free", 0))
	preman_nego_until = int(d.get("pm_nu", 0))
	preman_nego_last = int(d.get("pm_nl", -999))
	preman_report_last = int(d.get("pm_rl", -999))
	preman_revenge = bool(d.get("pm_rev", false))
	kos_log = (d.get("kos_log", []) as Array).duplicate(true)
	jobs_done = int(d.get("jobs", 0))
	level = clampi(int(d.get("level", 1)), 1, D.MAX_LEVEL)
	xp = int(d.get("xp", 0))
	day = maxi(1, int(d.get("day", 1)))
	minutes = float(d.get("minutes", START_MIN))
	money = int(d.get("money", 0))
	diamonds = int(d.get("diamonds", 0))
	reputation = clampf(float(d.get("rep", 50.0)), 0.0, 100.0)
	pending = float(d.get("pending", 0.0))
	overdue = int(d.get("overdue", 0))
	workers_total = clampi(int(d.get("workers", 2)), 1, MAX_WORKERS)
	tips = int(d.get("tips", 0))
	tips_max = int(d.get("tips_max", 1))
	bonus_left = float(d.get("bonus", 0.0))
	warung_level = int(d.get("warung", 0))
	branches = (d.get("branches", []) as Array).duplicate()
	facilities = (d.get("facilities", []) as Array).duplicate()
	loans = []
	for l in d.get("loans", []):
		loans.append({"id": String(l["id"]), "left": int(l["left"]), "pay": int(l["pay"]), "kind": String(l.get("kind", "bank")),
			"miss": int(l.get("miss", 0)), "penalty": int(l.get("penalty", 0))})
	# pasar & kepemilikan aset (save lama: nilai rupiah dikonversi menjadi unit pada harga hari ini)
	var mk: Dictionary = d.get("market", {})
	if not mk.is_empty():
		market = {}
		for k in mk:
			var hist: Array = []
			for hv in (mk[k] as Dictionary).get("hist", []):
				hist.append(float(hv))
			var pr: float = float((mk[k] as Dictionary).get("price", 0.0))
			if hist.is_empty():
				hist = [pr]
			market[String(k)] = {"price": pr, "hist": hist}
		for ad in D.INVEST:
			if not market.has(String(ad["id"])):
				market[String(ad["id"])] = {"price": float(ad["price"]), "hist": [float(ad["price"])]}
	market_mood = float(d.get("mood", 0.0))
	holdings = {}
	var hd: Dictionary = d.get("holdings", {})
	for k in hd:
		holdings[String(k)] = {"units": float((hd[k] as Dictionary)["units"]), "cost": float((hd[k] as Dictionary)["cost"])}
	var old_inv: Dictionary = d.get("invests", {})
	if hd.is_empty() and not old_inv.is_empty():
		for k in old_inv:
			var val: float = float(old_inv[k])
			var pz: float = asset_price(String(k))
			if val > 0.0 and pz > 0.0:
				holdings[String(k)] = {"units": val / pz, "cost": val}
	market_news = []
	for nw in d.get("news", []):
		market_news.append({"d": int(nw["d"]), "id": String(nw["id"]), "text": String(nw["text"]), "up": bool(nw["up"])})
	ledger = []
	for e in d.get("ledger", []):
		ledger.append({"d": int(e["d"]), "h": int(e["h"]), "k": String(e["k"]), "c": String(e["c"]), "a": int(e["a"]), "n": String(e.get("n", ""))})
	invests = {}
	var pl: Dictionary = d.get("plots", {})
	for k in pl:
		var src: Dictionary = pl[k]
		var us: Array = []
		for u in src.get("units", []):
			us.append(String(u))
		var dec: Dictionary = {}
		var sd: Dictionary = src.get("decor", {})
		for dk in sd:
			var one: Dictionary = sd[dk]
			var items: Array = []
			for it in one.get("items", []):
				items.append({"id": String(it["id"]), "x": int(it["x"]), "z": int(it["z"]), "rot": int(it["rot"])})
			dec[String(dk)] = {"wall": int(one.get("wall", 0)), "floor": int(one.get("floor", 0)), "items": items}
		plots[String(k)] = {"owned": bool(src.get("owned", false)), "tier": int(src.get("tier", 0)),
			"build_to": int(src.get("build_to", 0)), "build_left": float(src.get("build_left", 0.0)), "units": us, "decor": dec}
	tenants = {}
	var tn: Dictionary = d.get("tenants", {})
	for k in tn:
		tenants[String(k)] = _clean_tenant(tn[k])
	next_tenant_id = int(d.get("next_tid", 1))
	candidates = []
	for c in d.get("cands", []):
		candidates.append(_clean_tenant(c))
	messages = []
	for m in d.get("msgs", []):
		m["id"] = int(m["id"])
		m["day"] = int(m["day"])
		messages.append(m)
	next_msg_id = int(d.get("next_mid", 1))
	missions = _load_missions(d.get("missions", []))
	missions_w = _load_missions(d.get("missions_w", []))
	missions_m = _load_missions(d.get("missions_m", []))
	week_idx = int(d.get("week_idx", (maxi(1, int(d.get("day", 1))) - 1) / 7))
	month_idx = int(d.get("month_idx", (maxi(1, int(d.get("day", 1))) - 1) / MONTH_DAYS))
	mission_day = int(d.get("mission_day", -1))
	gift_day = int(d.get("gift_day", -1))
	start_month = int(d.get("smonth", 11))
	var w: Dictionary = d.get("weather", {})
	if not w.is_empty():
		weather = {"kind": String(w["kind"]), "start": int(w["start"]), "end": int(w["end"]), "storm": false}
	var st: Dictionary = d.get("stats", {})
	for k in stats.keys():
		stats[k] = int(st.get(k, 0))
	history = []
	for h in d.get("history", []):
		history.append({"month": int(h["month"]), "income": int(h["income"]), "expense": int(h["expense"])})
	tutorial_done = bool(d.get("tutorial_done", false))
	if missions.is_empty():
		roll_missions()
	if missions_w.is_empty():
		roll_weekly()
	if missions_m.is_empty():
		roll_monthly()
	gen_candidates()
	_dirty = true


func _slot_path(i: int) -> String:
	return SAVE_DIR + "slot_%d.json" % i


func save_slot(i: int) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var f: FileAccess = FileAccess.open(_slot_path(i), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict()))
	f.close()
	return true


func load_slot(i: int) -> bool:
	var d: Dictionary = _read_slot(i)
	if d.is_empty():
		return false
	from_dict(d)
	return true


func _read_slot(i: int) -> Dictionary:
	if not FileAccess.file_exists(_slot_path(i)):
		return {}
	var f: FileAccess = FileAccess.open(_slot_path(i), FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}


func slot_info(i: int) -> Dictionary:
	var d: Dictionary = _read_slot(i)
	if d.is_empty():
		return {}
	return {"level": int(d.get("level", 1)), "day": int(d.get("day", 1)), "money": int(d.get("money", 0)),
		"minutes": float(d.get("minutes", 480.0)), "stamp": float(d.get("stamp", 0.0)), "name": String(d.get("name", "Juragan"))}


func delete_slot(i: int) -> void:
	if FileAccess.file_exists(_slot_path(i)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_slot_path(i)))


func latest_slot() -> int:
	var best: int = -1
	var best_t: float = -1.0
	for i in range(0, SLOT_COUNT + 1):
		var inf: Dictionary = slot_info(i)
		if not inf.is_empty() and float(inf["stamp"]) > best_t:
			best_t = float(inf["stamp"])
			best = i
	return best


func slot_label(i: int) -> String:
	var inf: Dictionary = slot_info(i)
	var nm: String = "Otomatis" if i == 0 else "Slot %d" % i
	if inf.is_empty():
		return "%s  -  Kosong" % nm
	var mo: int = (int(inf["day"]) - 1) / MONTH_DAYS + 1
	return "%s  -  %s  -  Level %d  -  Bulan %d  -  %s" % [nm, String(inf["name"]), inf["level"], mo, rp_short(int(inf["money"]))]


func load_settings() -> void :
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f: = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	music_vol = clampf(float(d.get("music", music_vol)), 0.0, 1.0)
	sfx_vol = clampf(float(d.get("sfx", sfx_vol)), 0.0, 1.0)
	quality = clampi(int(d.get("quality", quality)), 0, 2)
	battery_save = bool(d.get("battery", battery_save))
	fullscreen = bool(d.get("fullscreen", fullscreen))
	amb_vol = clampf(float(d.get("amb", amb_vol)), 0.0, 1.0)
	adzan_on = bool(d.get("adzan", adzan_on))


func save_settings() -> void :
	var f: = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"music": music_vol, "sfx": sfx_vol, "quality": quality, 
		"battery": battery_save, "fullscreen": fullscreen, "amb": amb_vol, "adzan": adzan_on}))
	f.close()


func apply_settings() -> void :
	var fps: = 30
	if not battery_save:
		fps = [30, 45, 60][quality]
	if lite:
		fps = mini(fps, 30)
	Engine.max_fps = fps
	if DisplayServer.get_name() != "headless" and OS.has_feature("pc"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	if _music != null:
		_music.volume_db = linear_to_db(maxf(music_vol * 0.55, 0.0001))



func _wav(samples: PackedFloat32Array, rate: int, loop: bool = false) -> AudioStreamWAV:
	var data: = PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


func _notes(freqs: Array, note_len: float, vol: float = 0.5, bell: bool = true) -> PackedFloat32Array:
	var rate: = 22050
	var total: = int(note_len * float(freqs.size()) * float(rate)) + int(0.15 * rate)
	var out: = PackedFloat32Array()
	out.resize(total)
	for n in freqs.size():
		var f: float = freqs[n]
		var start: = int(float(n) * note_len * float(rate))
		var len_s: = int(note_len * float(rate)) + int(0.12 * rate)
		for k in len_s:
			var t: = float(k) / float(rate)
			var env: = exp( - t * (7.0 if bell else 4.0)) * minf(1.0, t * 400.0)
			var s: = sin(TAU * f * t) + (0.35 * sin(TAU * f * 2.01 * t) if bell else 0.0)
			if start + k < total:
				out[start + k] += s * env * vol
	return out


func _noise(dur: float, vol: float, decay: float) -> PackedFloat32Array:
	var rate: = 22050
	var n: = int(dur * float(rate))
	var out: = PackedFloat32Array()
	out.resize(n)
	var lp: = 0.0
	for i in n:
		var t: = float(i) / float(rate)
		lp = lp * 0.6 + (randf() * 2.0 - 1.0) * 0.4
		out[i] = lp * exp( - t * decay) * vol
	return out


func _setup_audio() -> void :
	_music = AudioStreamPlayer.new()
	_music.bus = "Master"
	add_child(_music)
	for i in 8:
		var p: = AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)
	_sounds["click"] = _wav(_notes([880.0], 0.07, 0.4, false), 22050)
	_sounds["tick"] = _wav(_notes([1320.0], 0.035, 0.18, false), 22050)
	_sounds["coin"] = _wav(_notes([988.0, 1319.0], 0.09, 0.45), 22050)
	_sounds["good"] = _wav(_notes([523.0, 659.0, 784.0], 0.09, 0.45), 22050)
	_sounds["bad"] = _wav(_notes([220.0, 165.0], 0.14, 0.45, false), 22050)
	_sounds["levelup"] = _wav(_notes([523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0], 0.12, 0.5), 22050)
	_sounds["bite"] = _wav(_notes([1200.0, 1200.0], 0.08, 0.5, false), 22050)
	_sounds["pick"] = _wav(_notes([1500.0], 0.05, 0.35), 22050)
	_sounds["splash"] = _wav(_noise(0.3, 0.7, 9.0), 22050)
	_sounds["rustle"] = _wav(_noise(0.18, 0.5, 14.0), 22050)
	_sounds["open"] = _wav(_notes([440.0, 660.0], 0.06, 0.3), 22050)
	var use_threads: bool = not OS.has_feature("web")
	if use_threads:
		_music_thread = Thread.new()
		_music_thread.start(_make_music)
	_rain_p = AudioStreamPlayer.new()
	add_child(_rain_p)
	_cricket_p = AudioStreamPlayer.new()
	add_child(_cricket_p)
	_adzan_p = AudioStreamPlayer.new()
	add_child(_adzan_p)
	for i in 3:
		var ap: = AudioStreamPlayer.new()
		add_child(ap)
		_amb_pool.append(ap)
	if use_threads:
		_amb_thread = Thread.new()
		_amb_thread.start(_make_ambient)
	else:
		# Web tanpa thread (GitHub Pages): buat suara satu per satu tiap frame agar loading tidak membeku
		_gen_audio_async.call_deferred()


func _gen_audio_async() -> void :
	await get_tree().create_timer(8.0).timeout
	_music_ready(_build_music())
	var rate: = 22050
	var jobs: Array = [
		["cricket", func() -> AudioStreamWAV: return _wav(_synth_cricket(), rate, true)], 
		["rain", func() -> AudioStreamWAV: return _wav(_synth_rain(), rate, true)], 
		["bird0", func() -> AudioStreamWAV: return _wav(_synth_bird(0), rate)], 
		["bird1", func() -> AudioStreamWAV: return _wav(_synth_bird(1), rate)], 
		["bird2", func() -> AudioStreamWAV: return _wav(_synth_bird(2), rate)], 
		["bedug", func() -> AudioStreamWAV: return _wav(_synth_bedug(), rate)], 
		["rooster", func() -> AudioStreamWAV: return _wav(_synth_rooster(), rate)], 
		["thunder", func() -> AudioStreamWAV: return _wav(_synth_thunder(), rate)], 
	]
	for j in jobs:
		await get_tree().create_timer(0.35).timeout
		_sounds[j[0]] = (j[1] as Callable).call()
		if j[0] == "rain":
			_rain_p.stream = _sounds["rain"]
		elif j[0] == "cricket":
			_cricket_p.stream = _sounds["cricket"]


func _make_music() -> void :
	call_deferred("_music_ready", _build_music())


func _build_music() -> AudioStreamWAV:

	var rate: = 11025
	var scale: = [261.63, 293.66, 349.23, 392.0, 466.16, 523.25]
	var seq: = [0, 2, 3, 2, 4, 3, 2, 0, 1, 2, 3, 5, 4, 3, 2, 1, 
		0, 2, 4, 3, 2, 3, 1, 0, 2, 3, 4, 5, 4, 3, 2, 0]
	var note_len: = 0.42
	var total: = int(note_len * float(seq.size()) * float(rate))
	var buf: = PackedFloat32Array()
	buf.resize(total)
	var tail: = int(1.0 * float(rate))
	for n in seq.size():
		var f: float = float(scale[seq[n]])
		var start: = int(float(n) * note_len * float(rate))
		for k in (int(note_len * float(rate)) + tail):
			var t: = float(k) / float(rate)
			var env: = exp( - t * 3.2) * minf(1.0, t * 200.0)
			var s: = sin(TAU * f * t) * 0.7 + sin(TAU * f * 2.0 * t) * 0.18 + sin(TAU * f * 3.01 * t) * 0.07
			buf[(start + k) % total] += s * env * 0.32
		if n % 4 == 0:
			for k in int(0.5 * float(rate)):
				var t2: = float(k) / float(rate)
				buf[(start + k) % total] += sin(TAU * (f * 0.25) * t2) * exp( - t2 * 6.0) * 0.22
	return _wav(buf, rate, true)


func _music_ready(stream: AudioStreamWAV) -> void :
	_music.stream = stream
	_music.volume_db = linear_to_db(maxf(music_vol * 0.55, 0.0001))
	_music.play()


# Suara hewan ternak dibuat sekali saat pertama dipakai (murah, tanpa thread).
# Mode ringan: otomatis di web pada GPU lemah / HP (bisa dipaksa dengan ?lite atau ?full di alamat web).
var lite: = false


func detect_lite() -> void :
	if OS.has_environment("DJK_LITE"):
		lite = OS.get_environment("DJK_LITE") == "1"
	elif OS.has_feature("web"):
		if web_flag("full"):
			lite = false
		elif web_flag("lite"):
			lite = true
		else:
			lite = bool(JavaScriptBridge.eval("!!window.DJK_LITE", true))
	else:
		lite = OS.has_feature("mobile")
	_apply_lite_scale()


# Mode ringan di layar besar / HP: render di 720x1280 lalu diperbesar (jauh lebih sedikit piksel untuk GPU).
func _apply_lite_scale() -> void :
	if not lite or DisplayServer.get_name() == "headless":
		return
	var h: = DisplayServer.window_get_size().y
	if OS.has_feature("mobile") or h > 780:
		var win: = get_window()
		win.content_scale_size = Vector2i(720, 1280)
		win.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT


func web_stage(msg: String) -> void :
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.djkStage&&window.djkStage(%s)" % JSON.stringify(msg), true)


func web_ready() -> void :
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.djkReady&&window.djkReady()", true)


func web_flag(name: String) -> bool:
	if not OS.has_feature("web"):
		return false
	return bool(JavaScriptBridge.eval("new URLSearchParams(location.search).has('%s')" % name, true))


func animal_sound(kind: String, vol: float = 1.0) -> void :
	if not _sounds.has(kind):
		_sounds[kind] = _wav(_synth_animal(kind), 22050)
	amb_sfx(kind, vol)


func _synth_animal(kind: String) -> PackedFloat32Array:
	var rate: = 22050
	var dur: = 1.0
	match kind:
		"moo": dur = 1.3
		"mbek": dur = 0.8
		"mbee": dur = 1.0
		"kluk": dur = 0.7
	var n: = int(dur * float(rate))
	var out: = PackedFloat32Array()
	out.resize(n)
	var ph: = 0.0
	for i in n:
		var t: = float(i) / float(rate)
		var u: = t / dur
		var f: = 100.0
		var amp: = 0.0
		var s: = 0.0
		match kind:
			"moo":
				f = 118.0 - 40.0 * u + 4.0 * sin(t * 30.0)
				amp = minf(1.0, t * 8.0) * (1.0 - smoothstep(0.7, 1.0, u))
				ph += TAU * f / float(rate)
				s = (sin(ph) + 0.6 * sin(ph * 2.0) + 0.45 * sin(ph * 3.0) + 0.2 * sin(ph * 5.0)) * 0.42
			"mbek", "mbee":
				var base: = 420.0 if kind == "mbek" else 330.0
				f = base * (1.0 - 0.12 * u) + 18.0 * sin(t * 40.0)
				var trem: = 0.65 + 0.35 * sin(t * (62.0 if kind == "mbek" else 48.0))
				amp = minf(1.0, t * 25.0) * (1.0 - smoothstep(0.75, 1.0, u)) * trem
				ph += TAU * f / float(rate)
				s = (sin(ph) + 0.7 * sin(ph * 2.0) + 0.5 * sin(ph * 3.0) + 0.3 * sin(ph * 4.0)) * 0.34
			"kluk":
				var pulse: = fmod(t, 0.2)
				amp = (1.0 - pulse / 0.2) * (1.0 if t < 0.6 else 0.0) * minf(1.0, pulse * 120.0)
				f = 780.0 + 220.0 * (1.0 - pulse / 0.2)
				ph += TAU * f / float(rate)
				s = (sin(ph) + 0.4 * sin(ph * 2.0)) * 0.4
		out[i] = s * amp * 0.5
	return out


func sfx(sound_name: String, vol: float = 1.0) -> void :
	if sfx_vol <= 0.001 or not _sounds.has(sound_name):
		return
	for p in _sfx_pool:
		if not p.playing:
			p.stream = _sounds[sound_name]
			p.volume_db = linear_to_db(maxf(sfx_vol * vol, 0.0001))
			p.play()
			return



func _formant(freq: float) -> float:
	return exp( - pow((freq - 1300.0) / 900.0, 2.0)) + 0.5 * exp( - pow((freq - 2600.0) / 900.0, 2.0)) + 0.08


func _synth_rooster() -> PackedFloat32Array:
	var rate: = 22050

	var segs: = [[0.12, 600.0, 730.0, 0.8, 0.0], [0.05, 0.0, 0.0, 0.0, 0.0], [0.1, 650.0, 820.0, 0.85, 0.0], [0.04, 0.0, 0.0, 0.0, 0.0], 
		[0.17, 760.0, 930.0, 0.9, 0.0], [0.32, 960.0, 1180.0, 1.0, 14.0], [0.5, 1180.0, 690.0, 0.95, 22.0]]
	var out: = PackedFloat32Array()
	var phase: = 0.0
	var t_all: = 0.0
	for sg in segs:
		var n: = int(float(sg[0]) * float(rate))
		for i in n:
			var u: = float(i) / float(maxi(n - 1, 1))
			var f: = lerpf(float(sg[1]), float(sg[2]), u)
			if float(sg[3]) <= 0.0:
				out.append(0.0)
				continue
			f += sin(t_all * TAU * 7.0) * float(sg[4])
			phase += TAU * f / float(rate)
			var v: = 0.0
			for h in range(1, 9):
				v += sin(phase * float(h)) / float(h) * _formant(f * float(h))
			v += (randf() * 2.0 - 1.0) * 0.07
			var env: = minf(1.0, u * 18.0) * minf(1.0, (1.0 - u) * 10.0)
			out.append(v * env * float(sg[3]) * 0.33)
			t_all += 1.0 / float(rate)
	return out


func _synth_bird(variant: int) -> PackedFloat32Array:
	var rate: = 22050
	var out: = PackedFloat32Array()
	var notes: Array = []
	match variant:
		0:
			for i in 4:
				notes.append([0.07, 3200.0, 4300.0, 0.09])
		1:
			for i in 10:
				notes.append([0.04, 3900.0, 3500.0, 0.025])
		_:
			notes = [[0.13, 2500.0, 3100.0, 0.12], [0.16, 3500.0, 2900.0, 0.0]]
	for nt in notes:
		var n: = int(float(nt[0]) * float(rate))
		var ph: = 0.0
		for i in n:
			var u: = float(i) / float(n)
			var f: = lerpf(float(nt[1]), float(nt[2]), u)
			ph += TAU * f / float(rate)
			out.append((sin(ph) + 0.3 * sin(ph * 2.0)) * sin(u * PI) * 0.35)
		for i in int(float(nt[3]) * float(rate)):
			out.append(0.0)
	return out


func _synth_cricket() -> PackedFloat32Array:
	var rate: = 22050
	var n: = rate * 2
	var out: = PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t: = float(i) / float(rate)
		var g1: = 1.0 if fposmod(t * 4.0, 1.0) < 0.55 else 0.0
		var p1: = pow(maxf(0.0, sin(TAU * 40.0 * t)), 2.0)
		var g2: = 1.0 if fposmod(t * 3.0 + 0.3, 1.0) < 0.5 else 0.0
		var p2: = pow(maxf(0.0, sin(TAU * 36.0 * t)), 2.0)
		out[i] = (sin(TAU * 4800.0 * t) * g1 * p1 + 0.8 * sin(TAU * 5400.0 * t) * g2 * p2) * 0.22
	return out


func _synth_rain() -> PackedFloat32Array:
	var rate: = 22050
	var n: = rate * 3
	var fade: = rate / 5
	var raw: = PackedFloat32Array()
	raw.resize(n + fade)
	var lp1: = 0.0
	var lp2: = 0.0
	for i in n + fade:
		var w: = randf() * 2.0 - 1.0
		lp1 = lp1 * 0.55 + w * 0.45
		lp2 = lp2 * 0.96 + w * 0.04
		raw[i] = (lp1 - lp2 * 0.8) * 0.55
	var out: = PackedFloat32Array()
	out.resize(n)
	for i in n:
		out[i] = raw[i]
		if i < fade:
			var k: = float(i) / float(fade)
			out[i] = raw[n + i] * (1.0 - k) + raw[i] * k
	return out


func _synth_thunder() -> PackedFloat32Array:
	var rate: = 22050
	var n: = rate * 6
	var out: = PackedFloat32Array()
	out.resize(n)
	var bursts: Array = []
	for i in 6:
		bursts.append([randf_range(0.1, 2.8), randf_range(0.5, 1.2), randf_range(0.5, 1.0)])
	var l1: = 0.0
	var l2: = 0.0
	for i in n:
		var t: = float(i) / float(rate)
		var w: = randf() * 2.0 - 1.0
		l1 = l1 * 0.93 + w * 0.07
		l2 = l2 * 0.93 + l1 * 0.07
		var env: = 0.0
		for b in bursts:
			if t >= float(b[0]):
				env += exp( - (t - float(b[0])) / float(b[1])) * float(b[2])
		var crack: = w * exp( - t * 18.0) * 0.8
		out[i] = (l2 * 14.0 * minf(env, 1.5) + crack) * 0.6 * minf(1.0, (6.0 - t) * 2.0)
	return out


func _synth_bedug() -> PackedFloat32Array:
	var rate: = 22050
	var n: = int(1.8 * float(rate))
	var out: = PackedFloat32Array()
	out.resize(n)
	for hit in [0.0, 0.6, 1.2]:
		for i in int(0.55 * float(rate)):
			var t: = float(i) / float(rate)
			var idx: = int(hit * float(rate)) + i
			if idx < n:
				out[idx] += (sin(TAU * (50.0 + 70.0 * exp( - t * 7.0)) * t) * exp( - t * 5.0) + (randf() * 2.0 - 1.0) * exp( - t * 40.0) * 0.25) * 0.8
	return out


func _make_ambient() -> void :
	var rate: = 22050
	var res: = {
		"rooster": _wav(_synth_rooster(), rate), 
		"bird0": _wav(_synth_bird(0), rate), "bird1": _wav(_synth_bird(1), rate), "bird2": _wav(_synth_bird(2), rate), 
		"cricket": _wav(_synth_cricket(), rate, true), 
		"rain": _wav(_synth_rain(), rate, true), 
		"thunder": _wav(_synth_thunder(), rate), 
		"bedug": _wav(_synth_bedug(), rate), 
	}
	call_deferred("_ambient_ready", res)


func _ambient_ready(res: Dictionary) -> void :
	for k in res.keys():
		_sounds[k] = res[k]
	_rain_p.stream = res["rain"]
	_cricket_p.stream = res["cricket"]


func amb_sfx(sound_name: String, vol: float = 1.0) -> void :
	if amb_vol <= 0.001 or not _sounds.has(sound_name):
		return
	for p in _amb_pool:
		if not p.playing:
			p.stream = _sounds[sound_name]
			p.volume_db = linear_to_db(maxf(amb_vol * vol, 0.0001))
			p.play()
			return


func play_thunder(delay: float) -> void :
	await get_tree().create_timer(delay).timeout
	amb_sfx("thunder", 1.0)
	vibrate(0.3, 0.6, 0.4)


func _set_loop(p: AudioStreamPlayer, target: float) -> void :
	var v: float = maxf(target, 0.0)
	if v < 0.003:
		if p.playing:
			p.stop()
		return
	p.volume_db = linear_to_db(maxf(v, 0.0001))
	if not p.playing and p.stream != null:
		p.play()


func update_ambience(delta: float, indoor: bool, in_game_now: bool) -> void :
	var mute: = 0.4 if indoor else 1.0
	var rain_t: = 0.0
	var cricket_t: = 0.0
	if in_game_now:
		if is_raining():
			rain_t = amb_vol * 0.75 * (0.45 if indoor else 1.0)
		var night: = minutes >= 1095.0 or minutes < 300.0
		if night and not is_raining():
			cricket_t = amb_vol * 0.35 * mute
	_rain_v = move_toward(_rain_v, rain_t, delta * 0.6)
	_cricket_v = move_toward(_cricket_v, cricket_t, delta * 0.4)
	_set_loop(_rain_p, _rain_v)
	_set_loop(_cricket_p, _cricket_v)
	if _music != null:
		var duck: = 0.12 if (_adzan_p != null and _adzan_p.playing) else 1.0
		_music.volume_db = linear_to_db(maxf(music_vol * 0.55 * duck, 0.0001))
	if not in_game_now:
		return

	if minutes >= 285.0 and minutes < 340.0 and _rooster_day != day:
		_rooster_day = day
		amb_sfx("rooster", 0.9 * mute)
		get_tree().create_timer(6.5).timeout.connect( func() -> void : amb_sfx("rooster", 0.8 * mute))

	_bird_t -= delta
	if _bird_t <= 0.0:
		var dawn: = minutes >= 300.0 and minutes < 480.0
		_bird_t = randf_range(3.0, 7.0) if dawn else randf_range(8.0, 18.0)
		if minutes >= 300.0 and minutes < 1080.0 and not is_raining():
			amb_sfx("bird%d" % (randi() % 3), 0.6 * mute)


func _load_stream(path: String) -> AudioStream:
	if path.begins_with("res://"):
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
		return null
	if not FileAccess.file_exists(path):
		return null
	var bytes: = FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return null
	var ext: = path.get_extension().to_lower()
	if ext == "mp3":
		var m: = AudioStreamMP3.new()
		m.data = bytes
		return m
	if ext == "ogg":
		return AudioStreamOggVorbis.load_from_buffer(bytes)
	return null


func adzan_search_dirs() -> Array:
	var dirs: Array = ["res://audio/", "user://adzan/"]
	var exe: = OS.get_executable_path().get_base_dir()
	dirs.append(exe + "/audio/")
	dirs.append(exe + "/adzan/")
	return dirs




func play_adzan(prayer: String) -> bool:
	if not adzan_on:
		return false
	var names: Array = []
	if prayer == "Subuh":
		names.append("adzan_subuh")
	names.append("adzan")
	for d in adzan_search_dirs():
		for nm in names:
			for ext in ["mp3", "ogg"]:
				var st: = _load_stream(String(d) + String(nm) + "." + ext)
				if st != null:
					_adzan_p.stream = st
					_adzan_p.volume_db = linear_to_db(maxf(maxf(sfx_vol, 0.6), 0.0001))
					_adzan_p.play()
					adzan_loaded = true
					return true
	adzan_loaded = false
	amb_sfx("bedug", 1.0)
	return false


func stop_adzan() -> void :
	if _adzan_p != null and _adzan_p.playing:
		_adzan_p.stop()


func missions_claimable_scope(scope: String) -> int:
	var n: int = 0
	for m in mission_list(scope):
		if mission_done(m) and not bool(m["claimed"]):
			n += 1
	return n


func missions_open_scope(scope: String) -> int:
	var n: int = 0
	for m in mission_list(scope):
		if not bool(m["claimed"]):
			n += 1
	return n
