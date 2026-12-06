extends Node3D
## Dunia 3D isometrik DJuragan Kontrakan: kamera ortografik, kontrol sentuh, peta, kavling, siang-malam.

signal plot_tapped(id: String)
signal warung_tapped
signal gate_tapped
signal kios_tapped(idx: int)
signal empty_tapped

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")
const Polish = preload("res://scripts/polish.gd")
const Models = preload("res://scripts/kontrakan_models.gd")
const Human = preload("res://scripts/human.gd")
const RainFX = preload("res://scripts/rain_fx.gd")
const Traffic = preload("res://scripts/traffic.gd")
const Life = preload("res://scripts/village_life.gd")
const D = preload("res://scripts/data.gd")
const Biz = preload("res://scripts/biz.gd")
const KiosModels = preload("res://scripts/kios_models.gd")

const PITCH: float = 38.0
const YAW: float = 45.0
const SIZE_MIN: float = 16.0
const SIZE_MAX: float = 64.0
const BOUNDS: Rect2 = Rect2(-40.0, -36.0, 80.0, 100.0)
const WARUNG_POS: Vector2 = Vector2(10.0, 9.0)
const WARUNG_SIZE: Vector2 = Vector2(12.0, 8.0)
const GATE_Z: float = 29.0
const LAKE_C: Vector2 = Vector2(-21.0, 24.0)
const LAKE_R: Vector2 = Vector2(13.0, 7.0)
const RIVER_Z0: float = 33.0
const RIVER_Z1: float = 39.0

var title_mode: bool = false
var cam_target: Vector3 = Vector3(-6.0, 0.0, -6.0)
var cam_size: float = 42.0

var _cam: Camera3D
var _sun: DirectionalLight3D
var _sky: ProceduralSkyMaterial
var _env: Environment
var _we: WorldEnvironment
var _win_on: StandardMaterial3D
var _win_off: Material
var _lamps: Array = []
var _lamp_pos: Array = []
var _plots: Dictionary = {}
var _warung_node: MeshInstance3D = null
var _warung_label: Label3D = null
var _warung_sig: String = ""
var _kios_nodes: Array = []
var _kios_labels: Array = []
var _kios_sig: Array = []
var _kios_t: float = 0.0
var _gate: Node3D = null
var _gate_bar: Node3D = null
var _gate_label: Label3D = null
var _sel: Node3D = null
var _sel_id: String = ""
var _rain: Node3D
var _traffic: Node3D
var _life: Node3D
var _rain_k: float = 0.0
var _cloud_k: float = 0.0
var _flash: float = 0.0
var _flash_t: float = 6.0
var _t: float = 0.0
var _scan_t: float = 0.0
var _label_t: float = 0.0
var _gate_open: bool = false
var _alert_plots: Dictionary = {}

# kontrol kamera
var _goal_target: Vector3 = Vector3.ZERO
var _goal_size: float = 34.0
var _touches: Dictionary = {}
var _tap_ok: Dictionary = {}
var _tap_t: Dictionary = {}
var _last_pinch: float = 0.0
var _mouse_down: bool = false
var _mouse_moved: float = 0.0
var _mouse_start: Vector2 = Vector2.ZERO
var _vel: Vector3 = Vector3.ZERO
var _dragging: bool = false
var _tween: Tween = null


func _ready() -> void:
	pass


func setup() -> void:
	_build_env()
	Mats.noise_tex()
	_win_on = StandardMaterial3D.new()
	_win_on.albedo_color = Color("ffe8a0")
	_win_on.emission_enabled = true
	_win_on.emission = Color("ffd070")
	_win_on.emission_energy_multiplier = 0.4
	_win_off = Mats.solid(Color(0.32, 0.46, 0.56, 1.0), 0.15, 0.2)
	_build_world()
	_build_plots()
	_build_warung()
	_build_kios()
	_build_gate()
	_build_selector()
	_traffic = Traffic.new()
	add_child(_traffic)
	_traffic.call("setup", self)
	_life = Life.new()
	add_child(_life)
	_life.call("setup", self)
	_rain = RainFX.new()
	add_child(_rain)
	_goal_target = cam_target
	_goal_size = cam_size
	_apply_cam()
	set_time(G.minutes if not title_mode else 960.0)
	G.plots_changed.connect(_on_plots_changed)


func cam() -> Camera3D:
	return _cam


func make_current() -> void:
	_cam.current = true


# Menjeda dunia luar saat interior dibuka.
func suspend(on: bool) -> void:
	visible = not on
	process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	_we.environment = null if on else _env
	if not on:
		_cam.current = true


# ------------------------------------------------------------ Lingkungan
func _build_env() -> void:
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = not G.lite
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 150.0
	_sun.shadow_blur = 1.4
	_sun.light_angular_distance = 0.4
	add_child(_sun)
	_sky = ProceduralSkyMaterial.new()
	_sky.sun_angle_max = 25.0
	var sky: Sky = Sky.new()
	sky.sky_material = _sky
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.08
	_env.adjustment_enabled = true
	_env.adjustment_contrast = 1.07
	_env.adjustment_saturation = 1.12
	_env.glow_enabled = true
	_env.glow_intensity = 0.5
	_env.glow_bloom = 0.03
	_env.glow_hdr_threshold = 1.05
	_env.fog_enabled = true
	_env.fog_density = 0.0
	_env.fog_sky_affect = 0.4
	_we = WorldEnvironment.new()
	_we.environment = _env
	add_child(_we)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.size = cam_size
	_cam.near = 1.0
	_cam.far = 400.0
	add_child(_cam)
	_cam.current = true


func set_time(minutes: float) -> void:
	var h: float = minutes / 60.0
	var t: float = clampf((h - 5.6) / 12.8, 0.0, 1.0)
	var elev: float = sin(t * PI) * 50.0 + 3.0
	var day: float = clampf((elev - 3.0) / 14.0, 0.0, 1.0) if (h > 5.6 and h < 18.4) else 0.0
	var az: float = lerpf(-70.0, 70.0, t)
	var sun_col: Color = Color(1.0, 0.58, 0.32).lerp(Color(1.0, 0.92, 0.78), clampf(elev / 36.0, 0.0, 1.0))
	var moon_col: Color = Color(0.5, 0.62, 1.0)
	if day > 0.0:
		_sun.rotation_degrees = Vector3(-elev, az + 140.0, 0)
	else:
		_sun.rotation_degrees = Vector3(-42.0, 200.0, 0)
	_sun.light_color = moon_col.lerp(sun_col, day)
	var e_day: float = lerpf(0.55, 1.2, clampf(elev / 36.0, 0.0, 1.0))
	_sun.light_energy = lerpf(0.32, e_day, day)
	var dusk: float = 1.0 - clampf(elev / 30.0, 0.0, 1.0)
	var top_day: Color = Color(0.28, 0.55, 0.92)
	var hor_day: Color = Color(0.82, 0.9, 0.97).lerp(Color(1.0, 0.7, 0.45), dusk * day)
	var top_night: Color = Color(0.03, 0.05, 0.14)
	var hor_night: Color = Color(0.09, 0.11, 0.24)
	_sky.sky_top_color = top_night.lerp(top_day, day)
	_sky.sky_horizon_color = hor_night.lerp(hor_day, day)
	_sky.ground_horizon_color = _sky.sky_horizon_color
	_sky.ground_bottom_color = Color(0.1, 0.15, 0.1).lerp(Color(0.3, 0.45, 0.25), day)
	_env.ambient_light_color = Color(0.3, 0.36, 0.62).lerp(Color(0.72, 0.82, 0.95).lerp(Color(1.0, 0.85, 0.7), dusk * 0.6), day)
	_env.ambient_light_energy = lerpf(0.78, 0.62, day)
	var dark: float = clampf(_rain_k * 0.5 + _cloud_k * 0.22, 0.0, 0.65)
	var gray: Color = Color(0.42, 0.45, 0.5)
	_sky.sky_top_color = _sky.sky_top_color.lerp(gray * (0.3 + 0.7 * day), dark)
	_sky.sky_horizon_color = _sky.sky_horizon_color.lerp(gray * (0.35 + 0.65 * day), dark).lerp(Color.WHITE, _flash * 0.7)
	_sky.ground_horizon_color = _sky.sky_horizon_color
	_sun.light_energy = _sun.light_energy * (1.0 - dark) + _flash * 1.6
	_env.ambient_light_energy = _env.ambient_light_energy * (1.0 - dark * 0.35) + _flash * 2.0
	_env.fog_density = lerpf(0.0, 0.0022, _rain_k)
	_env.fog_light_color = _sky.sky_horizon_color
	var night: float = maxf(1.0 - day, dark * 0.7)
	for l in _lamps:
		var lamp: OmniLight3D = l as OmniLight3D
		lamp.light_energy = night * 2.6
		lamp.visible = night > 0.04
	_win_on.emission_energy_multiplier = 0.25 + night * 2.4


# ------------------------------------------------------------ Dunia statis
func _add_kit(k: Kit, shadow: bool = true) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = k.build()
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _label(text: String, pos: Vector3, size_px: int = 64, col: Color = Color("fff3c9"), pixel: float = 0.012, outline: Color = Color("173a5e")) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = text
	l.font_size = size_px
	l.pixel_size = pixel
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.modulate = col
	l.outline_modulate = outline
	l.outline_size = 14
	l.position = pos
	l.double_sided = true
	l.shaded = false
	add_child(l)
	return l


func _in_plot(x: float, z: float, margin: float) -> bool:
	for p in D.PLOTS:
		var c: Vector2 = p["pos"]
		if absf(x - c.x) < D.PLOT_SIZE.x * 0.5 + margin and absf(z - c.y) < D.PLOT_SIZE.y * 0.5 + margin:
			return true
	if absf(x - WARUNG_POS.x) < WARUNG_SIZE.x * 0.5 + margin and absf(z - WARUNG_POS.y) < WARUNG_SIZE.y * 0.5 + margin:
		return true
	if x > 4.5 and x < 19.5 and z > 13.2 and z < 18.2:
		return true
	return false


func _free_spot(x: float, z: float) -> bool:
	if absf(x) < 5.2 or absf(z) < 5.2:
		return false
	if _in_plot(x, z, 1.4):
		return false
	var dx: float = (x - LAKE_C.x) / (LAKE_R.x + 2.0)
	var dz: float = (z - LAKE_C.y) / (LAKE_R.y + 2.0)
	if dx * dx + dz * dz < 1.0:
		return false
	if z > RIVER_Z0 - 2.0 and z < RIVER_Z1 + 2.0:
		return false
	if absf(x) < 5.0 and z > 20.0:
		return false
	# gang paving
	if absf(z + 15.5) < 2.2 or absf(z - 15.0) < 2.2 or absf(absf(x) - 17.0) < 1.6:
		return false
	return true


func _build_world() -> void:
	var grass: Material = Mats.tex("grass", 7.0)
	var asphalt: Material = Mats.tex("asphalt", 5.0)
	var tile: Material = Mats.tex("tile", 4.0)
	var k: Kit = Kit.new()
	k.box(grass, Vector3(0, -0.1, 20), Vector3(360, 0.2, 300))
	# jalan raya E-W dan N-S
	k.box(asphalt, Vector3(0, 0.04, 0), Vector3(150, 0.08, 6))
	k.box(asphalt, Vector3(0, 0.045, 5), Vector3(6, 0.09, 150))
	# trotoar
	var walk: Material = Mats.tex("tile", 2.0, Color(0.92, 0.9, 0.85))
	for s in [-1.0, 1.0]:
		for part in [[-38.0, 32.0], [38.0, 32.0]]:
			pass
		for sx in [-1.0, 1.0]:
			k.box(walk, Vector3(sx * 36.0, 0.1, s * 3.6), Vector3(64, 0.16, 1.2))
		k.box(walk, Vector3(s * 3.6, 0.11, -37.0), Vector3(1.2, 0.18, 66))
		k.box(walk, Vector3(s * 3.6, 0.11, 39.0), Vector3(1.2, 0.18, 60))
	# marka jalan
	var white: Material = Mats.solid(Color("f2f2f2"), 0.7)
	for i in range(-34, 35):
		var x: float = float(i) * 2.0
		if absf(x) > 6.5:
			k.box(white, Vector3(x, 0.09, 0), Vector3(1.0, 0.012, 0.14))
	for i in range(-30, 40):
		var z: float = float(i) * 2.0
		if absf(z) > 6.5 and not (z > RIVER_Z0 - 2.0 and z < RIVER_Z1 + 2.0):
			k.box(white, Vector3(0, 0.1, z), Vector3(0.14, 0.012, 1.0))
	# zebra cross
	for a in [-1.0, 1.0]:
		for i in 7:
			var o: float = -2.4 + float(i) * 0.8
			k.box(white, Vector3(a * 5.0, 0.095, o), Vector3(1.6, 0.012, 0.42))
			k.box(white, Vector3(o, 0.105, a * 5.0), Vector3(0.42, 0.012, 1.6))
	# gang paving
	var gang: Material = Mats.tex("tile", 3.0, Color(0.88, 0.84, 0.78))
	for sx in [-1.0, 1.0]:
		k.box(gang, Vector3(sx * 17.0, 0.07, -15.5), Vector3(28, 0.1, 3.0))
		k.box(gang, Vector3(sx * 17.0, 0.07, -15.5), Vector3(2.0, 0.1, 25))
	k.box(gang, Vector3(-17.0, 0.07, 15.0), Vector3(28, 0.1, 2.0))
	k.box(gang, Vector3(-17.0, 0.07, 9.0), Vector3(2.0, 0.1, 14))
	k.box(gang, Vector3(17.0, 0.07, 15.0), Vector3(28, 0.1, 2.0))
	k.box(gang, Vector3(0, 0.07, 52.5), Vector3(32, 0.1, 2.0))
	# sungai + tepian
	var mud: Material = Mats.tex("mud", 3.0)
	k.box(mud, Vector3(0, 0.12, RIVER_Z0 - 0.5), Vector3(170, 0.28, 1.2))
	k.box(mud, Vector3(0, 0.12, RIVER_Z1 + 0.5), Vector3(170, 0.28, 1.2))
	k.box(Mats.solid(Color("2a6f97"), 0.2), Vector3(0, -0.02, (RIVER_Z0 + RIVER_Z1) * 0.5), Vector3(170, 0.02, RIVER_Z1 - RIVER_Z0))
	_add_kit(k, false)
	var wm: MeshInstance3D = MeshInstance3D.new()
	var wp: BoxMesh = BoxMesh.new()
	wp.size = Vector3(170, 0.04, RIVER_Z1 - RIVER_Z0 - 0.4)
	wm.mesh = wp
	wm.material_override = Mats.water()
	wm.position = Vector3(0, 0.07, (RIVER_Z0 + RIVER_Z1) * 0.5)
	wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wm)
	_build_bridge()
	_build_lake()
	_build_decor()
	_build_labels()


func _build_bridge() -> void:
	var k: Kit = Kit.new()
	var wood: Material = Mats.tex("wood", 1.5)
	var stone: Material = Mats.tex("plaster", 2.0, Color(0.85, 0.82, 0.75))
	k.box(Mats.tex("asphalt", 5.0), Vector3(0, 0.2, (RIVER_Z0 + RIVER_Z1) * 0.5), Vector3(6.4, 0.3, RIVER_Z1 - RIVER_Z0 + 1.6))
	for s in [-1.0, 1.0]:
		k.box(stone, Vector3(s * 3.3, 0.85, (RIVER_Z0 + RIVER_Z1) * 0.5), Vector3(0.3, 1.0, RIVER_Z1 - RIVER_Z0 + 1.6))
		for i in 5:
			k.box(stone, Vector3(s * 3.3, 1.45, RIVER_Z0 - 0.6 + float(i) * 1.8), Vector3(0.4, 0.3, 0.4))
		k.box(wood, Vector3(s * 2.0, -0.3, (RIVER_Z0 + RIVER_Z1) * 0.5), Vector3(0.6, 1.0, RIVER_Z1 - RIVER_Z0))
	_add_kit(k)


func _build_lake() -> void:
	var mud_ring: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 0.12
	cm.radial_segments = 40
	cm.rings = 1
	mud_ring.mesh = cm
	mud_ring.material_override = Mats.tex("mud", 3.0, Color(1.1, 0.95, 0.8))
	mud_ring.scale = Vector3(LAKE_R.x + 1.4, 1.0, LAKE_R.y + 1.4)
	mud_ring.position = Vector3(LAKE_C.x, 0.06, LAKE_C.y)
	mud_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mud_ring)
	var w: MeshInstance3D = MeshInstance3D.new()
	w.mesh = cm
	w.material_override = Mats.water()
	w.scale = Vector3(LAKE_R.x, 1.0, LAKE_R.y)
	w.position = Vector3(LAKE_C.x, 0.1, LAKE_C.y)
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(w)
	var k: Kit = Kit.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 77
	for i in 9:
		var a: float = rng.randf() * TAU
		var r: float = rng.randf_range(0.2, 0.8)
		var p: Vector3 = Vector3(LAKE_C.x + cos(a) * LAKE_R.x * r, 0.13, LAKE_C.y + sin(a) * LAKE_R.y * r)
		k.cyl(Mats.solid(Color("3f9d4a"), 0.8), p, 0.5, 0.5, 0.02, Color.WHITE, 10)
		if i % 3 == 0:
			k.sph(Mats.solid(Color("ff9ec0"), 0.6), p + Vector3(0.05, 0.08, 0), Vector3(0.14, 0.1, 0.14), Color.WHITE, 8, 5)
	for i in 14:
		var a2: float = PI * 0.15 + rng.randf() * PI * 0.9
		var rp: Vector3 = Vector3(LAKE_C.x + cos(a2) * (LAKE_R.x + 0.6), 0.1, LAKE_C.y - sin(a2) * (LAKE_R.y + 0.6))
		k.cyl(Mats.solid(Color("5b9a3a"), 0.9), rp + Vector3(0, 0.7, 0), 0.04, 0.04, 1.4, Color.WHITE, 5)
		k.cyl(Mats.solid(Color("7a4a2a"), 0.8), rp + Vector3(0.05, 1.45, 0), 0.07, 0.07, 0.3, Color.WHITE, 6)
	# dermaga kayu
	var wood: Material = Mats.tex("wood", 1.4)
	k.box(wood, Vector3(LAKE_C.x + 2.0, 0.3, LAKE_C.y - LAKE_R.y - 0.6), Vector3(2.0, 0.12, 5.5))
	for i in 4:
		k.cyl(Mats.solid(Color("5a3a22"), 0.9), Vector3(LAKE_C.x + 1.1 + float(i % 2) * 1.8, 0.1, LAKE_C.y - LAKE_R.y + 1.0 - float(i / 2) * 3.0), 0.09, 0.09, 0.8, Color.WHITE, 6)
	Polish.bench(k, Vector3(LAKE_C.x - 5.0, 0.1, LAKE_C.y - LAKE_R.y - 1.2), PI)
	_add_kit(k)


func _build_decor() -> void:
	var k: Kit = Kit.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2024
	var placed: int = 0
	var tries: int = 0
	while placed < 90 and tries < 900:
		tries += 1
		var x: float = rng.randf_range(-62.0, 62.0)
		var z: float = rng.randf_range(-58.0, 78.0)
		if not _free_spot(x, z):
			continue
		if _neighbor_zone(x, z):
			continue
		var v: int = rng.randi() % 8
		if v < 5:
			Polish.tree(k, Vector3(x, 0.0, z), rng.randf_range(0.9, 1.4), v)
		elif v < 7:
			Polish.bush(k, Vector3(x, 0.0, z), rng.randf_range(0.9, 1.6), Color("ff7aa8") if v == 5 else Color("ffd23f"))
		else:
			Polish.tree(k, Vector3(x, 0.0, z), 1.1, 3)
		placed += 1
	# pohon peneduh di trotoar
	for i in range(-30, 31, 10):
		if absi(i) > 5:
			Polish.tree(k, Vector3(float(i), 0.1, -4.9), 0.8, absi(i) % 3)
			Polish.tree(k, Vector3(float(i), 0.1, 4.9), 0.8, (absi(i) + 1) % 3)
	# lampu jalan
	for i in range(-36, 37, 12):
		if absi(i) > 5:
			Polish.lamp(k, Vector3(float(i), 0.1, 4.1), _lamp_pos)
			Polish.lamp(k, Vector3(float(i), 0.1, -4.1), _lamp_pos)
	for i in range(-36, 37, 12):
		if absi(i) > 5 and i < 28:
			Polish.lamp(k, Vector3(4.1, 0.1, float(i) * 1.0), _lamp_pos)
			Polish.lamp(k, Vector3(-4.1, 0.1, float(i) * 1.0), _lamp_pos)
	# cakrawala kota di kejauhan
	var sky_k: Kit = Kit.new()
	var cols: Array = [Color("9fb6c9"), Color("b4c3cf"), Color("8aa3b8"), Color("c7d0d8")]
	for i in 22:
		var a: float = TAU * float(i) / 22.0
		var r: float = 118.0 + float(i % 3) * 10.0
		var h: float = 14.0 + float((i * 7) % 11) * 4.0
		sky_k.box(Mats.solid(cols[i % 4], 0.9), Vector3(cos(a) * r, h * 0.5, 20.0 + sin(a) * r), Vector3(14.0, h, 14.0))
	_add_kit(sky_k, false)
	var mi: MeshInstance3D = _add_kit(k)
	mi.name = "Decor"
	# rumah tetangga
	var hk: Kit = Kit.new()
	var spots: Array = [[Vector2(-42, -9), PI / 2.0], [Vector2(-42, -22), PI / 2.0], [Vector2(42, -9), -PI / 2.0], [Vector2(42, -22), -PI / 2.0],
		[Vector2(-42, 9), PI / 2.0], [Vector2(42, 9), -PI / 2.0], [Vector2(10, 22), PI], [Vector2(42, 22), -PI / 2.0]]
	for i in spots.size():
		var node: MeshInstance3D = MeshInstance3D.new()
		node.mesh = Models.tetangga(i)
		var c: Vector2 = spots[i][0]
		node.position = Vector3(c.x, 0.0, c.y)
		node.rotation.y = float(spots[i][1])
		add_child(node)
	hk = null


func _neighbor_zone(x: float, z: float) -> bool:
	return absf(absf(x) - 42.0) < 7.5 and absf(z) < 28.0


func _build_labels() -> void:
	var items: Array = [
		["BLOK A - KONTRAKAN UTAMA", Vector3(-17, 1.4, -15.5)], ["BLOK B", Vector3(17, 1.4, -15.5)],
		["TEPI DANAU", Vector3(-17, 1.4, 15.0)], ["PEREMPATAN", Vector3(0, 1.4, 12.0)],
		["SEBERANG JEMBATAN", Vector3(0, 1.4, 52.5)],
	]
	for it in items:
		if title_mode:
			break
		var l: Label3D = _label(String(it[0]), it[1], 72, Color("fff3c9"), 0.016, Color("1d5f9e"))
		l.outline_size = 18
		l.no_depth_test = true
		l.render_priority = 3
	# lampu menyala di malam hari: hanya sebagian dipasang OmniLight (hemat GPU)
	var n_light: int = 6 if G.lite else 12
	var step: int = maxi(1, _lamp_pos.size() / n_light)
	for i in range(0, _lamp_pos.size(), step):
		var o: OmniLight3D = OmniLight3D.new()
		o.position = _lamp_pos[i]
		o.omni_range = 11.0
		o.light_color = Color("ffe1a0")
		o.light_energy = 0.0
		o.shadow_enabled = false
		o.visible = false
		add_child(o)
		_lamps.append(o)


# ------------------------------------------------------------ Kavling
func _plot_yaw(c: Vector2) -> float:
	return 0.0 if c.y < 0.0 else PI


func _build_plots() -> void:
	for p in D.PLOTS:
		var id: String = String(p["id"])
		var c: Vector2 = p["pos"]
		var root: Node3D = Node3D.new()
		root.position = Vector3(c.x, 0.0, c.y)
		add_child(root)
		var body: MeshInstance3D = MeshInstance3D.new()
		body.rotation.y = _plot_yaw(c)
		root.add_child(body)
		var lab: Label3D = Label3D.new()
		lab.font_size = 64
		lab.pixel_size = 0.014
		lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lab.outline_size = 16
		lab.outline_modulate = Color("173a5e")
		lab.double_sided = true
		lab.shaded = false
		lab.no_depth_test = true
		lab.render_priority = 2
		root.add_child(lab)
		var alert: Label3D = Label3D.new()
		alert.text = "!"
		alert.font_size = 120
		alert.pixel_size = 0.016
		alert.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		alert.modulate = Color("ff5a4e")
		alert.outline_size = 24
		alert.outline_modulate = Color.WHITE
		alert.no_depth_test = true
		alert.render_priority = 4
		alert.shaded = false
		alert.visible = false
		root.add_child(alert)
		var workers: Node3D = Node3D.new()
		root.add_child(workers)
		_plots[id] = {"root": root, "body": body, "label": lab, "alert": alert, "sig": "", "workers": workers, "yaw": _plot_yaw(c)}
	_scan_plots(true)


func _plot_sig(id: String) -> String:
	var p: Dictionary = G.plots[id]
	var occ: String = ""
	for u in p["units"]:
		occ += "1" if String(u) != "" else "0"
	var st: String = "O" if bool(p["owned"]) else ("L" if G.plot_locked(id) else "S")
	return "%s|%d|%d|%s|%d" % [st, int(p["tier"]), int(p["build_to"]), occ, int(float(p["build_left"]) > 0.0)]


func _on_plots_changed() -> void:
	_scan_plots(false)
	_refresh_warung()


func _scan_plots(force: bool) -> void:
	for id in _plots:
		var info: Dictionary = _plots[id]
		var sig: String = _plot_sig(String(id))
		if sig == String(info["sig"]) and not force:
			continue
		info["sig"] = sig
		_rebuild_plot(String(id))
	_gate_update()


func _occ_array(id: String) -> Array:
	var out: Array = []
	for u in (G.plots[id] as Dictionary)["units"]:
		out.append(String(u) != "")
	return out


func _rebuild_plot(id: String) -> void:
	var info: Dictionary = _plots[id]
	var p: Dictionary = G.plots[id]
	var body: MeshInstance3D = info["body"]
	var lab: Label3D = info["label"]
	var workers: Node3D = info["workers"]
	for ch in workers.get_children():
		ch.queue_free()
	var variant: int = id.hash() % 4
	var tier: int = int(p["tier"])
	lab.visible = not title_mode
	if not bool(p["owned"]):
		var locked: bool = G.plot_locked(id)
		body.mesh = Models.lot("locked" if locked else "sale")
		var def: Dictionary = D.plot_def(id)
		if locked:
			lab.text = "TERKUNCI\nLv %d" % int(def["lvl"])
			lab.modulate = Color("ffd0cc")
			lab.position = Vector3(0, 3.6, 0)
		else:
			lab.text = "DIJUAL\n%s" % G.rp_short(int(def["price"]))
			lab.modulate = Color("3b2410")
			lab.outline_size = 8
			lab.outline_modulate = Color("fff3c9")
			lab.position = Vector3(0, 3.4, 0)
			lab.position += Basis(Vector3.UP, float(info["yaw"])) * Vector3(0, 0, 2.5)
			lab.font_size = 56
		if locked:
			lab.outline_size = 16
			lab.outline_modulate = Color("5a1a14")
		lab.position.y = 2.6 if not locked else 3.0
		return
	lab.outline_size = 16
	lab.outline_modulate = Color("173a5e")
	lab.font_size = 56
	if float(p["build_left"]) > 0.0:
		body.mesh = Models.construction(_progress(id), int(p["build_to"]))
		for i in 2:
			var h: Human = Human.new()
			h.setup("mang")
			h.position = Vector3(-3.0 + float(i) * 5.0, 0.3, 3.0)
			h.rotation.y = PI * float(i)
			workers.add_child(h)
		lab.position = Vector3(0, 5.5, 0)
		lab.modulate = Color("ffd23f")
		return
	if tier <= 0:
		body.mesh = Models.lot("owned")
		lab.text = "LAHAN %s\nKetuk untuk bangun" % id
		lab.modulate = Color("c8ffd0")
		lab.position = Vector3(0, 3.0, 0) + Basis(Vector3.UP, float(info["yaw"])) * Vector3(0, 0, 2.5)
		lab.font_size = 48
		return
	var occ: Array = _occ_array(id)
	var glows: Array = []
	match tier:
		1:
			body.mesh = Models.petakan(occ, _win_on, _win_off, variant)
		2:
			body.mesh = Models.minimalis(occ, _win_on, _win_off, variant)
		_:
			body.mesh = Models.cluster(occ, _win_on, _win_off, variant, glows)
	lab.modulate = Color.WHITE
	lab.position = Vector3(0, 4.6 if tier == 1 else 8.4, 0)
	_update_plot_label(id)


func _progress(id: String) -> float:
	var p: Dictionary = G.plots[id]
	var total: float = float(D.TIERS[int(p["build_to"])]["time"])
	return 1.0 - float(p["build_left"]) / total


func _update_plot_label(id: String) -> void:
	var info: Dictionary = _plots[id]
	var p: Dictionary = G.plots[id]
	var lab: Label3D = info["label"]
	var tier: int = int(p["tier"])
	if float(p["build_left"]) > 0.0:
		var left: int = int(float(p["build_left"]))
		lab.text = "%s DIBANGUN %d%%\n%dj %dm lagi" % [id, int(_progress(id) * 100.0), left / 60, left % 60]
		return
	if tier > 0:
		var occ: int = 0
		var us: Array = p["units"]
		for u in us:
			if String(u) != "":
				occ += 1
		lab.text = "%s  %s  %d/%d" % [id, String(D.TIERS[tier]["name"]), occ, us.size()]


func _update_alerts() -> void:
	_alert_plots = {}
	for m in G.open_messages():
		var pid: String = String(m["plot"])
		if pid != "":
			_alert_plots[pid] = true
	for id in _plots:
		var info: Dictionary = _plots[id]
		var a: Label3D = info["alert"]
		var show: bool = _alert_plots.has(String(id)) and int((G.plots[id] as Dictionary)["tier"]) > 0
		a.visible = show
		if show:
			var tier: int = int((G.plots[id] as Dictionary)["tier"])
			a.position = Vector3(0, (6.2 if tier == 1 else 10.2) + sin(_t * 5.0) * 0.25, 0)


# ------------------------------------------------------------ Warung
func _build_warung() -> void:
	_warung_node = MeshInstance3D.new()
	_warung_node.position = Vector3(WARUNG_POS.x, 0.0, WARUNG_POS.y)
	_warung_node.rotation.y = PI
	add_child(_warung_node)
	_warung_label = _label("", Vector3(WARUNG_POS.x, 5.6, WARUNG_POS.y), 56, Color.WHITE, 0.014)
	_warung_label.no_depth_test = true
	_warung_label.render_priority = 2
	_refresh_warung()


func _refresh_warung() -> void:
	var sig: String = str(G.warung_level)
	if sig == _warung_sig:
		return
	_warung_sig = sig
	_warung_node.mesh = Models.warung(G.warung_level)
	if G.warung_level <= 0:
		_warung_label.text = "WARUNG KOSONG\nKetuk untuk buka"
		_warung_label.modulate = Color("fff3c9")
	else:
		_warung_label.text = String(D.WARUNG_LEVELS[G.warung_level - 1]["name"])
		_warung_label.modulate = Color.WHITE


# ------------------------------------------------------------ Kios Pasar Kampung
func _build_kios() -> void:
	Biz.ensure()
	for i in Biz.N_KIOS:
		var n: MeshInstance3D = MeshInstance3D.new()
		var pos: Vector2 = Biz.kios_pos(i)
		n.position = Vector3(pos.x, 0.0, pos.y)
		add_child(n)
		n.visible = not title_mode
		_kios_nodes.append(n)
		var l: Label3D = _label("", Vector3(pos.x, 3.4, pos.y), 40, Color.WHITE, 0.012)
		l.no_depth_test = true
		l.render_priority = 2
		l.visible = not title_mode
		_kios_labels.append(l)
		_kios_sig.append("")
	_refresh_kios()


func _refresh_kios() -> void:
	Biz.ensure()
	for i in Biz.N_KIOS:
		var k: Dictionary = G.kios[i]
		var sig: String = "%s|%s|%s|%s" % [str(k["built"]), String(k["biz"]), String(k["mode"]), str(float(k["stock"]) > 0.0)]
		if sig == String(_kios_sig[i]):
			continue
		_kios_sig[i] = sig
		(_kios_nodes[i] as MeshInstance3D).mesh = KiosModels.kios(String(k["biz"]), bool(k["built"]), String(k["mode"]) == "rent")
		var l: Label3D = _kios_labels[i]
		if not bool(k["built"]):
			l.text = "PASAR KAMPUNG\nKios dijual" if i == 2 else ""
			l.modulate = Color("fff3c9")
		elif String(k["biz"]) == "":
			l.text = "KIOS %d\nKOSONG" % (i + 1)
			l.modulate = Color("e8f4fb")
		else:
			l.text = Biz.tname(String(k["biz"])) + ("\nHABIS" if (String(k["mode"]) == "own" and float(k["stock"]) <= 0.0) else ("\n(sewa)" if String(k["mode"]) == "rent" else ""))
			l.modulate = Color("ffe9a8") if String(k["mode"]) == "own" and float(k["stock"]) > 0.0 else (Color("ffb3a8") if String(k["mode"]) == "own" else Color.WHITE)


# ------------------------------------------------------------ Gerbang jembatan
func _build_gate() -> void:
	_gate = Node3D.new()
	_gate.position = Vector3(0, 0, GATE_Z)
	add_child(_gate)
	var k: Kit = Kit.new()
	var red: Material = Mats.solid(Color("d9534f"), 0.6)
	var white: Material = Mats.solid(Color("f4f4f4"), 0.6)
	for s in [-1.0, 1.0]:
		k.box(Mats.solid(Color("4a4f58"), 0.6, 0.4), Vector3(s * 3.6, 0.8, 0), Vector3(0.5, 1.6, 0.5))
	_add_to(_gate, k)
	_gate_bar = Node3D.new()
	_gate_bar.position = Vector3(-3.4, 1.4, 0)
	_gate.add_child(_gate_bar)
	var kb: Kit = Kit.new()
	for i in 7:
		kb.box(red if i % 2 == 0 else white, Vector3(0.5 + float(i) * 1.0, 0, 0), Vector3(1.0, 0.24, 0.24))
	_add_to(_gate_bar, kb)
	var kp: Kit = Kit.new()
	Polish.padlock(kp, Vector3(0, 1.9, 0.5))
	Polish.sign_board(kp, Vector3(-5.2, 0.0, 0.5), 2.0, 1.2, Color("d9534f"), 0.0)
	_add_to(_gate, kp)
	_gate_label = _label("JEMBATAN\nLv %d" % D.BRIDGE_LEVEL, Vector3(0, 4.3, GATE_Z), 64, Color("ffd0cc"), 0.016, Color("5a1a14"))
	_gate_label.no_depth_test = true
	_gate_label.render_priority = 3
	_gate_update()


func _add_to(parent: Node3D, k: Kit) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = k.build()
	parent.add_child(mi)


func _gate_update() -> void:
	if _gate == null:
		return
	var open: bool = G.level >= D.BRIDGE_LEVEL
	_gate.visible = not open
	_gate_label.visible = not open
	if _traffic != null:
		_traffic.set("south_limit", 62.0 if open else GATE_Z - 3.0)


# ------------------------------------------------------------ Penanda pilihan
func _build_selector() -> void:
	_sel = Node3D.new()
	var k: Kit = Kit.new()
	var m: Material = Mats.glow(Color("ffd23f"), 1.4)
	var w: float = D.PLOT_SIZE.x + 0.6
	var d: float = D.PLOT_SIZE.y + 0.6
	k.box(m, Vector3(0, 0.2, d * 0.5), Vector3(w, 0.1, 0.25))
	k.box(m, Vector3(0, 0.2, -d * 0.5), Vector3(w, 0.1, 0.25))
	k.box(m, Vector3(w * 0.5, 0.2, 0), Vector3(0.25, 0.1, d))
	k.box(m, Vector3(-w * 0.5, 0.2, 0), Vector3(0.25, 0.1, d))
	_add_to(_sel, k)
	_sel.visible = false
	add_child(_sel)


func select_plot(id: String) -> void:
	_sel_id = id
	if id == "":
		_sel.visible = false
		return
	var c: Vector2 = D.plot_def(id)["pos"]
	_sel.position = Vector3(c.x, 0.0, c.y)
	_sel.visible = true


func select_warung() -> void:
	_sel_id = "W"
	_sel.position = Vector3(WARUNG_POS.x, 0.0, WARUNG_POS.y)
	_sel.visible = true


# ------------------------------------------------------------ Kamera
func _cam_dirs() -> Dictionary:
	var yaw: float = deg_to_rad(YAW)
	return {"right": Vector3(cos(yaw), 0.0, -sin(yaw)), "fwd": Vector3(-sin(yaw), 0.0, -cos(yaw))}


func _apply_cam() -> void:
	var yaw: float = deg_to_rad(YAW)
	var pitch: float = deg_to_rad(PITCH)
	var d: float = 120.0
	var off: Vector3 = Vector3(d * cos(pitch) * sin(yaw), d * sin(pitch), d * cos(pitch) * cos(yaw))
	_cam.look_at_from_position(cam_target + off, cam_target, Vector3.UP)
	_fit_cam_aspect()


func _clamp_cam() -> void:
	cam_target.x = clampf(cam_target.x, BOUNDS.position.x, BOUNDS.position.x + BOUNDS.size.x)
	cam_target.z = clampf(cam_target.z, BOUNDS.position.y, BOUNDS.position.y + BOUNDS.size.y)
	cam_size = clampf(cam_size, SIZE_MIN, SIZE_MAX)
	if G.level < D.BRIDGE_LEVEL:
		cam_target.z = minf(cam_target.z, 30.0)


func _vp_width() -> float:
	return maxf(1.0, get_viewport().get_visible_rect().size.x)


# Portrait: lebar pandang tetap. Landscape: tinggi pandang tetap (setara portrait 720x1280)
# sehingga ukuran bangunan di layar sama dan area yang terlihat melebar.
const PORTRAIT_RATIO: float = 1280.0 / 720.0


func _is_landscape() -> bool:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	return vs.x > vs.y


func _fit_cam_aspect() -> void:
	if _is_landscape():
		_cam.keep_aspect = Camera3D.KEEP_HEIGHT
		_cam.size = cam_size * PORTRAIT_RATIO
	else:
		_cam.keep_aspect = Camera3D.KEEP_WIDTH
		_cam.size = cam_size


func _units_per_px() -> float:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x > vs.y:
		return cam_size * PORTRAIT_RATIO / maxf(1.0, vs.y)
	return cam_size / maxf(1.0, vs.x)


func _pan_px(rel: Vector2) -> void:
	var upp: float = _units_per_px()
	var dirs: Dictionary = _cam_dirs()
	var move: Vector3 = (dirs["right"] as Vector3) * (-rel.x * upp) + (dirs["fwd"] as Vector3) * (rel.y * upp / sin(deg_to_rad(PITCH)))
	cam_target += move
	_goal_target = cam_target
	var dt: float = maxf(get_process_delta_time(), 0.008)
	_vel = _vel.lerp(move / dt, 0.5)
	_clamp_cam()
	_goal_target = cam_target


func _zoom_by(factor: float) -> void:
	cam_size = clampf(cam_size * factor, SIZE_MIN, SIZE_MAX)
	_goal_size = cam_size


func focus(pos: Vector3, size: float = -1.0) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var tgt: Vector3 = pos
	tgt.x = clampf(tgt.x, BOUNDS.position.x, BOUNDS.position.x + BOUNDS.size.x)
	tgt.z = clampf(tgt.z, BOUNDS.position.y, BOUNDS.position.y + BOUNDS.size.y)
	_tween.tween_property(self, "cam_target", tgt, 0.5)
	if size > 0.0:
		_tween.tween_property(self, "cam_size", clampf(size, SIZE_MIN, SIZE_MAX), 0.5)
	_vel = Vector3.ZERO


func focus_plot(id: String, size: float = 26.0) -> void:
	var c: Vector2 = D.plot_def(id)["pos"]
	# geser target ke arah kamera agar bangunan tampil di bagian atas layar (di atas panel)
	var back: Vector2 = Vector2(1.0, 1.0).normalized() * size * 0.28
	focus(Vector3(c.x + back.x, 0.0, c.y + back.y), size)


func reset_cam() -> void:
	focus(Vector3(-6.0, 0.0, -6.0), 42.0)


func _unhandled_input(event: InputEvent) -> void:
	if title_mode or not visible:
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			_touches[st.index] = st.position
			_tap_ok[st.index] = true
			_tap_t[st.index] = Time.get_ticks_msec()
			_vel = Vector3.ZERO
			_tween_kill()
			if _touches.size() >= 2:
				for k in _tap_ok.keys():
					_tap_ok[k] = false
				_last_pinch = 0.0
		else:
			var was_tap: bool = bool(_tap_ok.get(st.index, false)) and _touches.size() == 1 and (Time.get_ticks_msec() - int(_tap_t.get(st.index, 0))) < 450
			_touches.erase(st.index)
			_tap_ok.erase(st.index)
			_last_pinch = 0.0
			if was_tap:
				_pick(st.position)
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if not _touches.has(sd.index):
			return
		var start_dist: float = (sd.position - (_touches[sd.index] as Vector2)).length()
		_touches[sd.index] = sd.position
		if start_dist > 0.0 and _touches.size() == 1:
			_tap_ok[sd.index] = _tap_ok.get(sd.index, true) and sd.position.distance_to(sd.position - sd.relative) < 100.0
		if _touches.size() == 1:
			if sd.relative.length() > 2.5:
				_tap_ok[sd.index] = false
			_pan_px(sd.relative)
		elif _touches.size() >= 2:
			var keys: Array = _touches.keys()
			var a: Vector2 = _touches[keys[0]]
			var b: Vector2 = _touches[keys[1]]
			var dist: float = a.distance_to(b)
			if _last_pinch > 0.0 and dist > 1.0:
				_zoom_by(_last_pinch / dist)
			_last_pinch = dist
			_pan_px(sd.relative * 0.5)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_by(0.92)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_by(1.08)
		elif mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_MIDDLE:
			if mb.pressed:
				_mouse_down = true
				_mouse_moved = 0.0
				_mouse_start = mb.position
				_vel = Vector3.ZERO
				_tween_kill()
			else:
				if _mouse_down and _mouse_moved < 8.0 and mb.button_index == MOUSE_BUTTON_LEFT:
					_pick(mb.position)
				_mouse_down = false
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if mm.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if _mouse_down:
			_mouse_moved += mm.relative.length()
			if _mouse_moved >= 8.0:
				_pan_px(mm.relative)
	elif event is InputEventMagnifyGesture:
		_zoom_by(1.0 / maxf(0.2, (event as InputEventMagnifyGesture).factor))


func _tween_kill() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()


func _ground_hit(screen: Vector2, y: float) -> Vector3:
	var o: Vector3 = _cam.project_ray_origin(screen)
	var n: Vector3 = _cam.project_ray_normal(screen)
	if absf(n.y) < 0.001:
		return Vector3.INF
	var t: float = (y - o.y) / n.y
	return o + n * t


func _pick(screen: Vector2) -> void:
	var hit: Vector3 = _ground_hit(screen, 1.6)
	if hit == Vector3.INF:
		return
	for p in D.PLOTS:
		var c: Vector2 = p["pos"]
		if absf(hit.x - c.x) <= D.PLOT_SIZE.x * 0.5 + 0.3 and absf(hit.z - c.y) <= D.PLOT_SIZE.y * 0.5 + 0.3:
			plot_tapped.emit(String(p["id"]))
			return
	for ki in Biz.N_KIOS:
		var kp: Vector2 = Biz.kios_pos(ki)
		if absf(hit.x - kp.x) <= 1.2 and absf(hit.z - kp.y) <= 1.6:
			kios_tapped.emit(ki)
			return
	if absf(hit.x - WARUNG_POS.x) <= WARUNG_SIZE.x * 0.5 and absf(hit.z - WARUNG_POS.y) <= WARUNG_SIZE.y * 0.5:
		warung_tapped.emit()
		return
	if G.level < D.BRIDGE_LEVEL and absf(hit.x) < 5.0 and absf(hit.z - GATE_Z) < 4.0:
		gate_tapped.emit()
		return
	empty_tapped.emit()


# ------------------------------------------------------------ Per frame
func _process(delta: float) -> void:
	_t += delta
	_kios_t += delta
	if _kios_t > 0.6 and not title_mode:
		_kios_t = 0.0
		_refresh_kios()
	if title_mode:
		cam_target = Vector3(-6.0 + sin(_t * 0.07) * 14.0, 0.0, -8.0 + cos(_t * 0.05) * 8.0)
		cam_size = 40.0 + sin(_t * 0.09) * 4.0
	else:
		var kx: float = Input.get_axis("cam_left", "cam_right")
		var kz: float = Input.get_axis("cam_up", "cam_down")
		if kx != 0.0 or kz != 0.0:
			var dirs: Dictionary = _cam_dirs()
			cam_target += ((dirs["right"] as Vector3) * kx + (dirs["fwd"] as Vector3) * (-kz)) * cam_size * 0.7 * delta
			_tween_kill()
		if Input.is_action_pressed("cam_in"):
			cam_size *= 1.0 - delta * 1.2
		if Input.is_action_pressed("cam_out"):
			cam_size *= 1.0 + delta * 1.2
		if Input.is_action_just_pressed("cam_reset"):
			reset_cam()
		if _touches.is_empty() and not _mouse_down and _vel.length() > 0.05:
			cam_target += _vel * delta
			_vel *= pow(0.02, delta)
		elif _touches.is_empty() and not _mouse_down:
			_vel = Vector3.ZERO
		_clamp_cam()
	_apply_cam()
	# cuaca & waktu
	var raining: bool = G.is_raining() and not title_mode
	_rain_k = move_toward(_rain_k, 1.0 if raining else 0.0, delta * 0.4)
	_cloud_k = move_toward(_cloud_k, G.cloud_target() if not title_mode else 0.0, delta * 0.2)
	if G.is_storm_now() and not title_mode:
		_flash_t -= delta
		if _flash_t <= 0.0:
			_flash = 1.0
			_flash_t = randf_range(4.0, 11.0)
	_flash = maxf(0.0, _flash - delta * 3.0)
	_label_t -= delta
	if _label_t <= 0.0:
		_label_t = 0.25
		set_time(G.minutes if not title_mode else 960.0)
	(_rain as Node3D).call("update", cam_target, _rain_k > 0.3)
	_scan_t -= delta
	if _scan_t <= 0.0 and not title_mode:
		_scan_t = 0.5
		_scan_plots(false)
		for id in _plots:
			if float((G.plots[id] as Dictionary)["build_left"]) > 0.0 or int((G.plots[id] as Dictionary)["tier"]) > 0:
				_update_plot_label(String(id))
			if float((G.plots[id] as Dictionary)["build_left"]) > 0.0:
				_construction_refresh(String(id))
		_update_alerts()
	if _sel != null and _sel.visible:
		_sel.scale = Vector3.ONE * (1.0 + sin(_t * 5.0) * 0.015)
	if _gate_bar != null and _gate.visible:
		var tgt: float = 0.0
		_gate_bar.rotation.z = lerpf(_gate_bar.rotation.z, tgt, delta * 4.0)


var _cons_t: Dictionary = {}


func _construction_refresh(id: String) -> void:
	var p: float = snappedf(_progress(id), 0.1)
	if _cons_t.get(id, -1.0) == p:
		return
	_cons_t[id] = p
	var info: Dictionary = _plots[id]
	(info["body"] as MeshInstance3D).mesh = Models.construction(p, int((G.plots[id] as Dictionary)["build_to"]))


func get_plot_node(id: String) -> Node3D:
	return (_plots[id] as Dictionary)["root"]


func world_to_screen(p: Vector3) -> Vector2:
	return _cam.unproject_position(p)
