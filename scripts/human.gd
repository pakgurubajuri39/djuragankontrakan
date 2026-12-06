extends Node3D



const Mats = preload("res://scripts/mats.gd")

var kind: = "player"
var yaw: = 0.0
var _body: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _elbow_l: Node3D
var _elbow_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _knee_l: Node3D
var _knee_r: Node3D
var _phase: = 0.0
var _walk: = 0.0
var _seed: = 0.0
var _group: Array = []
var _sitting: = false
var _umbrella: = false
var _umb: Node3D = null
var _sarung: Node3D = null
var _peci: Node3D = null


func setup(k: String) -> void :
	kind = k
	_seed = randf() * 10.0
	if kind == "group":
		var offs: = [Vector3(-0.8, 0, 0.2), Vector3(0.0, 0, -0.2), Vector3(0.8, 0, 0.2)]
		var kinds: = ["neng", "ibu", "ojol"]
		for i in 3:
			var h: Node3D = (load("res://scripts/human.gd") as GDScript).new()
			h.setup(kinds[i])
			h.position = offs[i]
			add_child(h)
			_group.append(h)
		return
	_build()


func _m(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi


func _cap(r: float, h: float) -> CapsuleMesh:
	var c: = CapsuleMesh.new()
	c.radius = r
	c.height = maxf(h, r * 2.0 + 0.001)
	c.radial_segments = 10
	c.rings = 4
	return c


func _sph(r: float, seg: int = 12, rings: int = 8, hemi: bool = false) -> SphereMesh:
	var s: = SphereMesh.new()
	s.radius = r
	s.height = r if hemi else r * 2.0
	s.is_hemisphere = hemi
	s.radial_segments = seg
	s.rings = rings
	return s


func _cyl(rt: float, rb: float, h: float, seg: int = 12) -> CylinderMesh:
	var c: = CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	return c


func _box(x: float, y: float, z: float) -> BoxMesh:
	var b: = BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func _build() -> void :

	var skin: = Color("b98562")
	var shirt: = Color("b3282d")
	var shirt2: = Color("1d1d24")
	var pants: = Color("5a5648")
	var shoes: = Color("3a2a1e")
	var hair: = Color("14100d")
	var sleeves_long: = false
	var scale_all: = 1.0
	var long_skirt: = false
	var skirt_mat: Material = null
	var short_skirt: = false
	var skirt_col: = Color("c9302c")
	match kind:
		"rt":
			skin = Color("b07a55")
			shirt = Color("7a4a20")
			shirt2 = Color("7a4a20")
			pants = Color("2a2a32")
			sleeves_long = true
		"ustadz":
			skin = Color("c08a64")
			shirt = Color("f6f6f2")
			shirt2 = Color("f6f6f2")
			long_skirt = true
			skirt_mat = Mats.tex("plaid", 0.5)
			sleeves_long = true
		"mang":
			skin = Color("94684a")
			shirt = Color("c2a66f")
			shirt2 = Color("c2a66f")
			pants = Color("3a3a34")
			sleeves_long = false
		"aki":
			skin = Color("a8744f")
			shirt = Color("e9dfc4")
			shirt2 = Color("e9dfc4")
			hair = Color("ececec")
			long_skirt = true
			skirt_mat = Mats.tex("plaid_brown", 0.5)
			sleeves_long = true
			scale_all = 0.96
		"ibu":
			skin = Color("c99572")
			shirt = Color("2f8f7a")
			shirt2 = Color("2f8f7a")
			sleeves_long = true
			long_skirt = true
			skirt_mat = Mats.solid(Color("2f8f7a"), 0.9)
		"ojol":
			skin = Color("a97853")
			shirt = Color("2fa84f")
			shirt2 = Color("2fa84f")
			pants = Color("26262e")
			sleeves_long = true
		"neng":
			skin = Color("d9a77f")
			shirt = Color("f4f4f4")
			shirt2 = Color("f4f4f4")
			short_skirt = true
			shoes = Color("1c1c20")
			scale_all = 0.82
	var skin_m: = Mats.solid(skin, 0.7)
	var shirt_m: = Mats.solid(shirt, 0.9)
	var shirt2_m: = Mats.solid(shirt2, 0.9)
	var pants_m: = Mats.solid(pants, 0.9)
	var shoes_m: = Mats.solid(shoes, 0.6)
	var hair_m: = Mats.solid(hair, 0.55)

	_body = Node3D.new()
	_body.scale = Vector3.ONE * scale_all
	add_child(_body)

	for side in [-1.0, 1.0]:
		var hip: = Node3D.new()
		hip.position = Vector3(side * 0.095, 0.93, 0)
		_body.add_child(hip)
		var leg_m: Material = pants_m
		if short_skirt:
			leg_m = skin_m
		if long_skirt:
			leg_m = skin_m
		_m(hip, _cap(0.08, 0.46), leg_m, Vector3(0, -0.21, 0))
		var knee: = Node3D.new()
		knee.position = Vector3(0, -0.43, 0)
		hip.add_child(knee)
		_m(knee, _cap(0.062, 0.44), leg_m, Vector3(0, -0.2, 0))
		if short_skirt:
			_m(knee, _cap(0.066, 0.3), Mats.solid(Color("f4f4f4"), 0.9), Vector3(0, -0.28, 0))
		_m(knee, _box(0.1, 0.06, 0.27), shoes_m, Vector3(0, -0.41, 0.05))
		if kind == "player":
			_m(knee, _box(0.11, 0.015, 0.06), Mats.solid(Color("2b1d14"), 0.6), Vector3(0, -0.375, 0.09))
		if side < 0.0:
			_leg_l = hip
			_knee_l = knee
		else:
			_leg_r = hip
			_knee_r = knee

	_m(_body, _box(0.34, 0.16, 0.2), pants_m if not long_skirt else (skirt_mat if skirt_mat != null else pants_m), Vector3(0, 0.97, 0))
	if kind == "player":
		_m(_body, _cyl(0.165, 0.17, 0.26), shirt2_m, Vector3(0, 1.1, 0), Vector3.ZERO, Vector3(1.12, 1, 0.74))
		_m(_body, _cap(0.17, 0.4), shirt_m, Vector3(0, 1.31, 0), Vector3.ZERO, Vector3(1.16, 1, 0.74))
		_m(_body, _cyl(0.178, 0.178, 0.035), Mats.solid(Color("f4f0e6")), Vector3(0, 1.21, 0), Vector3.ZERO, Vector3(1.16, 1, 0.76))
	else:
		var drop: = 0.12 if (kind == "ojol" or kind == "aki") else 0.0
		_m(_body, _cyl(0.165, 0.175, 0.28 + drop), shirt2_m, Vector3(0, 1.1 - drop * 0.5, 0), Vector3.ZERO, Vector3(1.1, 1, 0.76))
		_m(_body, _cap(0.17, 0.42), shirt_m, Vector3(0, 1.31, 0), Vector3.ZERO, Vector3(1.15, 1, 0.74))
	if kind == "ojol":
		_m(_body, _cyl(0.178, 0.178, 0.035), Mats.solid(Color("f4f4f4")), Vector3(0, 1.22, 0), Vector3.ZERO, Vector3(1.15, 1, 0.76))
		_m(_body, _box(0.42, 0.42, 0.34), Mats.solid(Color("1f8f3d"), 0.7), Vector3(0, 1.28, -0.28))
		_m(_body, _box(0.3, 0.12, 0.02), Mats.solid(Color("f4f4f4"), 0.7), Vector3(0, 1.28, -0.455))
	if kind == "neng":
		_m(_body, _box(0.3, 0.36, 0.15), Mats.solid(Color("c0392b"), 0.8), Vector3(0, 1.3, -0.2))
	if long_skirt:
		var skm: Material = skirt_mat if skirt_mat != null else pants_m
		_m(_body, _cyl(0.19, 0.27, 0.86, 14), skm, Vector3(0, 0.55, 0), Vector3.ZERO, Vector3(1.0, 1, 0.86))
		if kind == "aki":
			_m(_body, _cyl(0.2, 0.2, 0.05), Mats.solid(Color("3a2a1e")), Vector3(0, 0.95, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
	if short_skirt:
		_m(_body, _cyl(0.18, 0.28, 0.3, 14), Mats.solid(skirt_col, 0.9), Vector3(0, 0.84, 0), Vector3.ZERO, Vector3(1, 1, 0.9))

	_m(_body, _cyl(0.052, 0.058, 0.14), skin_m, Vector3(0, 1.5, 0))
	_head = Node3D.new()
	_head.position = Vector3(0, 1.62, 0)
	_body.add_child(_head)
	_m(_head, _sph(0.105), skin_m, Vector3.ZERO, Vector3.ZERO, Vector3(0.94, 1.12, 1.0))
	_m(_head, _sph(0.085), skin_m, Vector3(0, -0.055, 0.02), Vector3.ZERO, Vector3(0.95, 0.9, 0.95))
	for side in [-1.0, 1.0]:
		_m(_head, _sph(0.026, 8, 6), skin_m, Vector3(side * 0.098, -0.005, 0.0), Vector3.ZERO, Vector3(0.5, 1.0, 0.9))
		_m(_head, _sph(0.019, 8, 6), Mats.solid(Color("f6f1ea"), 0.4), Vector3(side * 0.04, 0.012, 0.087), Vector3.ZERO, Vector3(1.1, 0.8, 0.5))
		_m(_head, _sph(0.0105, 8, 6), Mats.solid(Color("120c08"), 0.3), Vector3(side * 0.04, 0.012, 0.0925), Vector3.ZERO, Vector3(1, 1, 0.5))
		_m(_head, _box(0.046, 0.009, 0.012), Mats.solid(hair.darkened(0.1) if kind != "aki" else Color("d9d9d9")), Vector3(side * 0.041, 0.04, 0.093), Vector3(0, 0, side * -0.12))
	_m(_head, _sph(0.02, 8, 6), Mats.solid(skin.darkened(0.12), 0.7), Vector3(0, -0.022, 0.1), Vector3.ZERO, Vector3(0.85, 1.0, 1.1))
	_m(_head, _box(0.05, 0.011, 0.012), Mats.solid(Color("7a2f26"), 0.5), Vector3(0, -0.063, 0.101))

	match kind:
		"player":
			_m(_head, _sph(0.112, 12, 6, true), hair_m, Vector3(0, 0.012, -0.012), Vector3(-0.22, 0, 0), Vector3(0.97, 1.1, 1.02))
			_m(_head, _cyl(0.113, 0.113, 0.038, 14), Mats.solid(Color("1f3c88"), 0.8), Vector3(0, 0.067, -0.003), Vector3(-0.15, 0, 0))
			_m(_head, _cyl(0.115, 0.115, 0.008, 14), Mats.solid(Color("e6b422"), 0.5), Vector3(0, 0.067, -0.003), Vector3(-0.15, 0, 0))
			_m(_head, _sph(0.03, 8, 6), Mats.solid(Color("1f3c88"), 0.8), Vector3(0.085, 0.075, -0.045), Vector3.ZERO, Vector3(1.2, 1.0, 0.8))
		"aki":
			_m(_head, _sph(0.108, 12, 6, true), hair_m, Vector3(0, 0.008, -0.02), Vector3(-0.35, 0, 0), Vector3(0.96, 1.05, 1.0))
			_m(_head, _cyl(0.112, 0.112, 0.036, 14), Mats.solid(Color("5a3b1e"), 0.8), Vector3(0, 0.062, -0.003), Vector3(-0.15, 0, 0))
			_m(_head, _sph(0.062, 10, 6), hair_m, Vector3(0, -0.095, 0.045), Vector3.ZERO, Vector3(1.0, 1.1, 0.7))
		"ibu":
			_m(_head, _sph(0.123, 12, 6, true), Mats.solid(Color("e58fa8"), 0.85), Vector3(0, 0.0, -0.018), Vector3(-0.42, 0, 0), Vector3(1, 1.08, 1.04))
			for side in [-1.0, 1.0]:
				_m(_head, _box(0.035, 0.2, 0.17), Mats.solid(Color("e58fa8"), 0.85), Vector3(side * 0.103, -0.04, -0.02))
			_m(_head, _cyl(0.12, 0.2, 0.3, 14), Mats.solid(Color("e58fa8"), 0.85), Vector3(0, -0.3, -0.045), Vector3(0.06, 0, 0))
		"ojol":
			_m(_head, _sph(0.128, 12, 6, true), Mats.solid(Color("27ae60"), 0.35, 0.1), Vector3(0, 0.02, -0.005), Vector3(-0.1, 0, 0), Vector3(1.0, 1.12, 1.06))
			_m(_head, _box(0.19, 0.012, 0.07), Mats.solid(Color("1e8449"), 0.4), Vector3(0, 0.07, 0.115), Vector3(0.25, 0, 0))
			_m(_head, _box(0.012, 0.15, 0.012), Mats.solid(Color("f0f0f0"), 0.9), Vector3(0.085, -0.07, 0.04))
		"rt":
			_m(_head, _sph(0.112, 12, 6, true), hair_m, Vector3(0, 0.012, -0.012), Vector3(-0.22, 0, 0), Vector3(0.97, 1.1, 1.02))
			_m(_head, _cyl(0.1, 0.108, 0.1), Mats.solid(Color("111111"), 0.8), Vector3(0, 0.1, -0.008), Vector3(-0.12, 0, 0))
		"ustadz":
			_m(_head, _cyl(0.098, 0.106, 0.095), Mats.solid(Color("f4f4f4"), 0.85), Vector3(0, 0.1, -0.008), Vector3(-0.12, 0, 0))
			_m(_head, _sph(0.045, 8, 6), Mats.solid(Color("2a2a2a"), 0.9), Vector3(0, -0.09, 0.055), Vector3.ZERO, Vector3(1.0, 1.0, 0.6))
		"mang":
			_m(_head, _sph(0.108, 12, 6, true), hair_m, Vector3(0, 0.01, -0.015), Vector3(-0.3, 0, 0), Vector3(0.96, 1.05, 1.0))
			_m(_head, _cyl(0.02, 0.3, 0.1, 14), Mats.solid(Color("d8b860"), 0.9), Vector3(0, 0.12, 0.0))
		"neng":
			_m(_head, _sph(0.112, 12, 6, true), hair_m, Vector3(0, 0.014, -0.02), Vector3(-0.35, 0, 0), Vector3(0.97, 1.1, 1.04))
			_m(_head, _sph(0.05, 8, 6), hair_m, Vector3(0, 0.07, -0.12), Vector3.ZERO, Vector3(0.9, 1.0, 1.1))
			_m(_head, _cap(0.03, 0.24), hair_m, Vector3(0, -0.07, -0.15))

	for side in [-1.0, 1.0]:
		var sh: = Node3D.new()
		sh.position = Vector3(side * 0.225, 1.42, 0)
		_body.add_child(sh)
		var sleeve_m: Material = shirt_m
		_m(sh, _cap(0.054, 0.33), sleeve_m, Vector3(0, -0.14, 0))
		var el: = Node3D.new()
		el.position = Vector3(0, -0.29, 0)
		sh.add_child(el)
		_m(el, _cap(0.045, 0.29), (shirt_m if sleeves_long else skin_m), Vector3(0, -0.12, 0))
		_m(el, _sph(0.05, 10, 6), skin_m, Vector3(0, -0.27, 0), Vector3.ZERO, Vector3(0.9, 1.15, 0.7))
		if side < 0.0:
			_arm_l = sh
			_elbow_l = el
		else:
			_arm_r = sh
			_elbow_r = el
	if kind == "aki":
		_m(_body, _cyl(0.014, 0.012, 1.05), Mats.solid(Color("6b4423"), 0.8), Vector3(0.34, 0.5, 0.08))


func set_umbrella(on: bool, col: Color = Color("c0392b")) -> void :
	if kind == "group":
		for h in _group:
			(h as Node3D).call("set_umbrella", on, col)
		return
	if on == _umbrella:
		return
	_umbrella = on
	if on and _umb == null and _body != null:
		_umb = Node3D.new()
		_body.add_child(_umb)
		var cone: = CylinderMesh.new()
		cone.top_radius = 0.02
		cone.bottom_radius = 0.64
		cone.height = 0.3
		cone.radial_segments = 14
		cone.rings = 1
		_m(_umb, cone, Mats.solid(col, 0.7), Vector3(0.14, 2.05, 0.14))
		_m(_umb, _cyl(0.014, 0.014, 1.05, 6), Mats.solid(Color("2a2a2a"), 0.5), Vector3(0.22, 1.55, 0.22), Vector3(0.0, 0.0, 0.08))
		_m(_umb, _cyl(0.03, 0.03, 0.02, 6), Mats.solid(Color("2a2a2a"), 0.5), Vector3(0.14, 2.21, 0.14))
	if _umb != null:
		_umb.visible = on


func set_sarung(on: bool) -> void :
	if kind == "group" or _body == null:
		return
	if on and _sarung == null:
		_sarung = Node3D.new()
		_body.add_child(_sarung)
		_m(_sarung, _cyl(0.19, 0.29, 0.88, 16), Mats.tex("plaid", 0.5), Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
		_m(_sarung, _cyl(0.205, 0.205, 0.05, 16), Mats.solid(Color("2a1a10"), 0.6), Vector3(0, 0.93, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.8))
		_peci = Node3D.new()
		_head.add_child(_peci)
		_m(_peci, _cyl(0.1, 0.108, 0.1, 14), Mats.solid(Color("111111"), 0.8), Vector3(0, 0.125, -0.008), Vector3(-0.12, 0, 0))
	if _sarung != null:
		_sarung.visible = on
	if _peci != null:
		_peci.visible = on


func sit(on: bool = true) -> void :
	_sitting = on
	if kind == "group":
		return
	if on:
		_leg_l.rotation.x = -1.5
		_leg_r.rotation.x = -1.5
		_knee_l.rotation.x = 1.5
		_knee_r.rotation.x = 1.5
		_arm_l.rotation.x = -0.9
		_arm_r.rotation.x = -0.9
		_elbow_l.rotation.x = -0.5
		_elbow_r.rotation.x = -0.5


func animate(delta: float, moving: bool) -> void :
	if _sitting:
		var t0: = Time.get_ticks_msec() / 1000.0 + _seed
		_head.rotation.y = sin(t0 * 0.7) * 0.2
		return
	if kind == "group":
		for h in _group:
			(h as Node3D).call("animate", delta, moving)
		return
	var target: = 1.0 if moving else 0.0
	_walk = move_toward(_walk, target, delta * 6.0)
	if _walk > 0.01:
		_phase += delta * 9.5
	var t: = Time.get_ticks_msec() / 1000.0 + _seed
	var s: = sin(_phase)
	var amp: = 0.75 * _walk
	_leg_l.rotation.x = s * amp
	_leg_r.rotation.x = - s * amp
	_knee_l.rotation.x = maxf(0.0, - s) * 0.9 * _walk
	_knee_r.rotation.x = maxf(0.0, s) * 0.9 * _walk
	var idle: = sin(t * 1.6) * 0.03 * (1.0 - _walk)
	_arm_l.rotation.x = - s * 0.65 * _walk + idle
	_arm_r.rotation.x = s * 0.65 * _walk - idle
	_elbow_l.rotation.x = -0.25 - 0.35 * _walk * maxf(0.0, s)
	_elbow_r.rotation.x = -0.25 - 0.35 * _walk * maxf(0.0, - s)
	_arm_l.rotation.z = 0.06
	_arm_r.rotation.z = -0.06
	_body.position.y = absf(cos(_phase)) * 0.035 * _walk + sin(t * 1.6) * 0.004 * (1.0 - _walk)
	_body.rotation.z = sin(_phase) * 0.025 * _walk
	_body.rotation.x = 0.1 * _walk + (0.12 if kind == "aki" else 0.0)
	if _umbrella:
		_arm_r.rotation.x = -1.2
		_elbow_r.rotation.x = -0.35
	_head.rotation.y = sin(t * 0.7) * 0.25 * (1.0 - _walk)


func face(dir: Vector2, delta: float) -> void :
	if dir.length() < 0.01:
		return
	var target: = atan2(dir.x, dir.y)
	yaw = lerp_angle(yaw, target, clampf(delta * 12.0, 0.0, 1.0))
	rotation.y = yaw
