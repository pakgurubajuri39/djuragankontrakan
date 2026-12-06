extends Node3D
## Sampul 3D layar judul: pulau kontrakan melayang di langit senja.
## Ringan (satu pulau, beberapa model) sehingga aman dipakai di web, Android, dan Windows.
## Kamera mengorbit pelan dan mengikuti gerak mouse (parallax).

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")
const Models = preload("res://scripts/kontrakan_models.gd")
const Polish = preload("res://scripts/polish.gd")

var _cam: Camera3D
var _sun: DirectionalLight3D
var _t: float = 0.0
var _w_ref: float = 84.0            # lebar pandang (meter) di titik fokus
var _aspect: float = 1.78
var _shift: Vector2 = Vector2(0.2, 0.0)   # geser pulau di layar (fraksi lebar / tinggi)
var _par: Vector2 = Vector2.ZERO
var _par_goal: Vector2 = Vector2.ZERO
var _coins: Array = []
var _sparks: Array = []
var _clouds: Array = []
var _island: Node3D
var _center: Vector3 = Vector3(0.0, 5.0, 0.0)
var _win_on: StandardMaterial3D
var _win_off: Material


func setup() -> void:
	Mats.noise_tex()
	_win_on = StandardMaterial3D.new()
	_win_on.albedo_color = Color("ffe8a0")
	_win_on.emission_enabled = true
	_win_on.emission = Color("ffc860")
	_win_on.emission_energy_multiplier = 1.9
	_win_off = Mats.solid(Color(0.32, 0.46, 0.56, 1.0), 0.15, 0.2)
	_build_env()
	_build_island()
	_build_sky_props()
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.fov = 30.0
	_cam.near = 5.0
	_cam.far = 700.0
	add_child(_cam)
	_cam.current = true
	_update_cam()


# Dipanggil layar judul: land = tata letak lanskap (menu di kiri, pulau di kanan).
func set_layout(land: bool, aspect: float) -> void:
	_aspect = aspect
	if land:
		_w_ref = maxf(98.0, 44.0 * aspect)
		_shift = Vector2(0.17, -0.03)
	else:
		_w_ref = 56.0
		_shift = Vector2(0.0, -0.035)
	if _cam != null:
		_update_cam()


func set_parallax(v: Vector2) -> void:
	_par_goal = v


# ------------------------------------------------------------ Lingkungan
func _build_env() -> void:
	_sun = DirectionalLight3D.new()
	_sun.light_color = Color(1.0, 0.8, 0.58)
	_sun.light_energy = 1.45
	_sun.rotation_degrees = Vector3(-30.0, 28.0, 0.0)
	_sun.shadow_enabled = not G.lite
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 260.0
	_sun.shadow_blur = 1.6
	add_child(_sun)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.light_color = Color(0.55, 0.6, 1.0)
	fill.light_energy = 0.35
	fill.rotation_degrees = Vector3(-20.0, -150.0, 0.0)
	add_child(fill)
	var sk: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sk.sky_top_color = Color(0.13, 0.16, 0.46)
	sk.sky_horizon_color = Color(1.0, 0.6, 0.42)
	sk.ground_horizon_color = Color(1.0, 0.6, 0.42)
	sk.ground_bottom_color = Color(0.5, 0.28, 0.4)
	sk.sky_curve = 0.22
	sk.ground_curve = 0.1
	sk.sun_angle_max = 0.0
	var sky: Sky = Sky.new()
	sky.sky_material = sk
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.7, 0.9)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.18
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 0.95
	env.fog_enabled = true
	env.fog_light_color = Color(1.0, 0.66, 0.5)
	env.fog_density = 0.0009
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	add_child(we)


# ------------------------------------------------------------ Pulau
func _build_island() -> void:
	_island = Node3D.new()
	add_child(_island)
	var grass: Material = Mats.tex("grass", 8.0)
	var dirt: Material = Mats.tex("dirt", 6.0, Color(0.85, 0.7, 0.6))
	var stone: Material = Mats.solid(Color("9b9488"), 0.9)
	var k: Kit = Kit.new()
	k.cyl(grass, Vector3(0, -0.5, 0), 25.0, 25.0, 1.0, Color.WHITE, 56)
	k.cyl(stone, Vector3(0, -1.2, 0), 25.4, 25.2, 0.7, Color.WHITE, 56)
	k.cyl(dirt, Vector3(0, -9.6, 0), 25.0, 4.0, 16.4, Color.WHITE, 40)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 77
	for i in 9:
		var a: float = TAU * float(i) / 9.0 + rng.randf() * 0.4
		var r: float = rng.randf_range(6.0, 13.0)
		k.sph(dirt, Vector3(cos(a) * r, rng.randf_range(-19.0, -12.0), sin(a) * r), Vector3.ONE * rng.randf_range(1.4, 2.8), Color.WHITE, 8, 5)
	# jalan depan
	var asphalt: Material = Mats.tex("asphalt", 5.0)
	var white: Material = Mats.solid(Color("f2f2f2"), 0.7)
	k.box(asphalt, Vector3(0, 0.05, 17.5), Vector3(36, 0.1, 5.0))
	for i in range(-8, 9):
		k.box(white, Vector3(float(i) * 2.0, 0.11, 17.5), Vector3(1.0, 0.012, 0.16))
	k.box(Mats.tex("tile", 3.0, Color(0.9, 0.88, 0.84)), Vector3(0, 0.1, 13.6), Vector3(36, 0.16, 2.8))
	# jalur menuju gerbang
	k.box(Mats.tex("tile", 2.0, Color(0.92, 0.9, 0.86)), Vector3(0, 0.1, 7.5), Vector3(3.2, 0.1, 9.0))
	# pohon dan semak mengelilingi pulau
	for i in 34:
		var a: float = TAU * float(i) / 34.0 + rng.randf() * 0.12
		var r: float = rng.randf_range(20.0, 23.6)
		var p: Vector3 = Vector3(cos(a) * r, 0.0, sin(a) * r)
		if p.z > 11.0 and absf(p.x) < 19.0:
			continue
		if i % 5 == 4:
			Polish.bush(k, p, rng.randf_range(1.0, 1.6), Color("ff7aa8") if i % 2 == 0 else Color("ffd23f"))
		else:
			Polish.tree(k, p, rng.randf_range(1.0, 1.5), i % 5)
	for i in 9:
		var a2: float = rng.randf_range(0.0, TAU)
		var r2: float = rng.randf_range(11.0, 18.0)
		var p2: Vector3 = Vector3(cos(a2) * r2, 0.0, sin(a2) * r2 - 4.0)
		if p2.z > -8.0 and absf(p2.x) < 20.0:
			continue
		Polish.bush(k, p2, rng.randf_range(0.9, 1.4), Color("ffd23f"))
	# mobil dan lampu jalan
	var glows: Array = []
	Models._car(k, Vector3(-9.0, 0.1, 17.8), 0.0, Color("e8553d"))
	Models._car(k, Vector3(12.0, 0.1, 17.2), PI, Color("f4f6f8"))
	for lx in [-14.0, -5.0, 5.0, 14.0]:
		Polish.lamp(k, Vector3(lx, 0.1, 12.6), glows)
	Polish.bench(k, Vector3(-3.0, 0.1, 11.4), PI)
	Polish.bench(k, Vector3(3.0, 0.1, 11.4), PI)
	# papan "DISEWAKAN"
	Polish.sign_board(k, Vector3(-9.5, 0.1, 9.5), 4.2, 2.0, Color("ffd23f"), 0.25)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = k.build()
	_island.add_child(mi)
	var board: Label3D = Label3D.new()
	board.text = "KAMAR KOSONG\nDISEWAKAN"
	board.font_size = 46
	board.pixel_size = 0.012
	board.modulate = Color("3b2410")
	board.outline_size = 0
	board.shaded = false
	board.double_sided = false
	board.position = Vector3(-9.5, 2.0, 9.62)
	board.rotation.y = 0.25
	_island.add_child(board)
	# bangunan
	_place(Models.cluster([true, true, true, true, true, true, true, true], _win_on, _win_off, 0, []), Vector3(0, 0, -3.0), 0.0, 1.3)
	_place(Models.minimalis([true, true, false, true, true, true], _win_on, _win_off, 1), Vector3(-16.0, 0, 0.5), 0.6, 1.0)
	_place(Models.petakan([true, true, true, false, true, true], _win_on, _win_off, 2), Vector3(16.0, 0, 0.5), -0.6, 1.0)
	_place(Models.warung(2), Vector3(9.0, 0, 12.0), -0.15, 0.85)
	_place(Models.tetangga(1), Vector3(-12.5, 0, -14.0), 0.35, 0.95)
	_place(Models.tetangga(3), Vector3(12.5, 0, -14.0), -0.35, 0.95)
	# cahaya lampu
	for i in [0, 3]:
		var l: OmniLight3D = OmniLight3D.new()
		l.light_color = Color(1.0, 0.82, 0.55)
		l.light_energy = 1.6
		l.omni_range = 9.0
		l.position = (glows[i] as Vector3) + Vector3(0, 0.3, 0)
		_island.add_child(l)
	var gl: OmniLight3D = OmniLight3D.new()
	gl.light_color = Color(1.0, 0.75, 0.5)
	gl.light_energy = 1.2
	gl.omni_range = 16.0
	gl.position = Vector3(0, 4.0, 8.0)
	_island.add_child(gl)


func _place(mesh: ArrayMesh, pos: Vector3, yaw: float, s: float) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = yaw
	mi.scale = Vector3.ONE * s
	_island.add_child(mi)


# ------------------------------------------------------------ Langit: matahari, awan, koin, kerlip
func _build_sky_props() -> void:
	var sun_mat: StandardMaterial3D = StandardMaterial3D.new()
	sun_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sun_mat.albedo_color = Color(1.0, 0.62, 0.3)
	sun_mat.emission_enabled = true
	sun_mat.emission = Color(1.0, 0.45, 0.15)
	sun_mat.emission_energy_multiplier = 4.0
	sun_mat.disable_fog = true
	var disc: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 26.0
	sm.height = 52.0
	sm.radial_segments = 24
	sm.rings = 12
	disc.mesh = sm
	disc.material_override = sun_mat
	disc.position = Vector3(-55.0, 34.0, -300.0)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(disc)
	# awan
	var cm: StandardMaterial3D = StandardMaterial3D.new()
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cm.albedo_color = Color(1.0, 0.74, 0.64)
	cm.emission_enabled = true
	cm.emission = Color(1.0, 0.5, 0.38)
	cm.emission_energy_multiplier = 0.55
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for i in 12:
		var c: Node3D = Node3D.new()
		var ang: float = PI + 0.55 + (TAU - PI - 1.1) * float(i) / 11.0
		var rad: float = rng.randf_range(70.0, 105.0)
		var hy: float = rng.randf_range(2.0, 34.0) if i % 3 != 0 else rng.randf_range(-14.0, -4.0)
		c.position = Vector3(cos(ang) * rad, hy, sin(ang) * rad - 20.0)
		for j in 4:
			var m: MeshInstance3D = MeshInstance3D.new()
			var s: SphereMesh = SphereMesh.new()
			s.radius = 1.0
			s.height = 2.0
			s.radial_segments = 10
			s.rings = 6
			m.mesh = s
			m.material_override = cm
			m.scale = Vector3(rng.randf_range(6.0, 10.0), rng.randf_range(2.2, 3.4), rng.randf_range(3.0, 4.5))
			m.position = Vector3(float(j - 1) * 6.5 + rng.randf_range(-1.0, 1.0), rng.randf_range(-0.5, 1.2), rng.randf_range(-1.0, 1.0))
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			c.add_child(m)
		c.set_meta("ang", ang)
		c.set_meta("rad", rad)
		c.set_meta("y", hy)
		c.set_meta("spd", rng.randf_range(0.004, 0.011))
		add_child(c)
		_clouds.append(c)
	# koin emas melayang
	var gold: StandardMaterial3D = StandardMaterial3D.new()
	gold.albedo_color = Color("ffc93a")
	gold.metallic = 0.85
	gold.roughness = 0.28
	gold.emission_enabled = true
	gold.emission = Color("ff9f1a")
	gold.emission_energy_multiplier = 0.55
	var spots: Array = [Vector3(-23, 15, 11), Vector3(24, 18, 6), Vector3(-9, 22, 14), Vector3(13, 24, 12), Vector3(0, 20, 20), Vector3(-28, 24, -4), Vector3(28, 28, -8)]
	for i in spots.size():
		var piv: Node3D = Node3D.new()
		piv.position = spots[i]
		var cyl: MeshInstance3D = MeshInstance3D.new()
		var cm2: CylinderMesh = CylinderMesh.new()
		cm2.top_radius = 1.5
		cm2.bottom_radius = 1.5
		cm2.height = 0.3
		cm2.radial_segments = 28
		cm2.rings = 1
		cyl.mesh = cm2
		cyl.material_override = gold
		cyl.rotation_degrees = Vector3(90, 0, 0)
		cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piv.add_child(cyl)
		for side in [-1.0, 1.0]:
			var lb: Label3D = Label3D.new()
			lb.text = "Rp"
			lb.font_size = 96
			lb.pixel_size = 0.0175
			lb.modulate = Color("8a5300")
			lb.outline_size = 0
			lb.shaded = false
			lb.position = Vector3(0, 0, 0.17 * side)
			lb.rotation.y = 0.0 if side > 0.0 else PI
			piv.add_child(lb)
		piv.set_meta("base", spots[i])
		piv.set_meta("ph", float(i) * 1.7)
		add_child(piv)
		_coins.append(piv)
	# kerlip cahaya
	var gm: StandardMaterial3D = Mats.glow(Color("ffd877"), 2.6)
	var count: int = 16 if G.lite else 30
	var sph: SphereMesh = SphereMesh.new()
	sph.radius = 0.16
	sph.height = 0.32
	sph.radial_segments = 6
	sph.rings = 3
	for i in count:
		var m2: MeshInstance3D = MeshInstance3D.new()
		m2.mesh = sph
		m2.material_override = gm
		m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var a: float = rng.randf_range(0.0, TAU)
		var r: float = rng.randf_range(3.0, 30.0)
		m2.position = Vector3(cos(a) * r, rng.randf_range(0.0, 28.0), sin(a) * r)
		m2.set_meta("sp", rng.randf_range(0.8, 1.9))
		m2.set_meta("ph", rng.randf_range(0.0, TAU))
		m2.set_meta("bx", m2.position.x)
		m2.set_meta("bz", m2.position.z)
		add_child(m2)
		_sparks.append(m2)


# ------------------------------------------------------------ Animasi
func _process(delta: float) -> void:
	_t += delta
	_par = _par.lerp(_par_goal, clampf(delta * 2.5, 0.0, 1.0))
	for c in _coins:
		var n: Node3D = c as Node3D
		var ph: float = float(n.get_meta("ph"))
		var b: Vector3 = n.get_meta("base")
		n.position = b + Vector3(0.0, sin(_t * 1.1 + ph) * 0.9, 0.0)
		n.rotation.y = _t * 1.4 + ph
	for s in _sparks:
		var m: Node3D = s as Node3D
		var sp: float = float(m.get_meta("sp"))
		var ph2: float = float(m.get_meta("ph"))
		m.position.y += sp * delta
		m.position.x = float(m.get_meta("bx")) + sin(_t * 0.8 + ph2) * 1.2
		m.position.z = float(m.get_meta("bz")) + cos(_t * 0.7 + ph2) * 1.2
		var tw: float = 0.6 + 0.6 * sin(_t * 3.0 + ph2)
		m.scale = Vector3.ONE * tw
		if m.position.y > 30.0:
			m.position.y = 0.0
	for cl in _clouds:
		var c3: Node3D = cl as Node3D
		var a: float = float(c3.get_meta("ang")) + sin(_t * float(c3.get_meta("spd")) * 8.0) * 0.12
		var r: float = float(c3.get_meta("rad"))
		c3.position = Vector3(cos(a) * r, float(c3.get_meta("y")), sin(a) * r - 20.0)
		c3.rotation.y = -a + PI * 0.5
	if _island != null:
		_island.position.y = sin(_t * 0.9) * 0.45
	_update_cam()


func _update_cam() -> void:
	if _cam == null:
		return
	var az: float = deg_to_rad(sin(_t * 0.2) * 18.0 + _par.x * 9.0)
	var el: float = deg_to_rad(21.0 - _par.y * 3.0)
	var hf: float = deg_to_rad(_cam.fov * 0.5)
	var dist: float = _w_ref / (2.0 * tan(hf))
	var width: float = _w_ref
	var height: float = width / maxf(_aspect, 0.2)
	var dirv: Vector3 = Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))
	_cam.position = _center + dirv * dist
	_cam.look_at(_center, Vector3.UP)
	var bs: Basis = _cam.transform.basis
	var off: Vector3 = - bs.x * (_shift.x * width) - bs.y * (_shift.y * height)
	_cam.position += off
	if _sun != null:
		_sun.rotation_degrees = Vector3(-30.0, 28.0 + sin(_t * 0.2) * 18.0 * 0.5, 0.0)
