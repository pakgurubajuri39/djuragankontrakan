extends RefCounted
## Pustaka properti 3D prosedural (pohon, semak, motor, jemuran, lampu, pot) berbasis meshkit.

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")

const GREENS: Array = [Color("2f7f33"), Color("3f9a42"), Color("57b04e"), Color("2a6e30")]


static func tree(k: Kit, p: Vector3, s: float = 1.0, v: int = 0) -> void:
	var leaf: Material = Mats.leaf()
	var trunk: Material = Mats.solid(Color("6b4a2c"), 0.9)
	if v % 4 == 3:
		# pohon kelapa
		for i in 5:
			var t: float = float(i) / 5.0
			k.cyl(trunk, p + Vector3(t * 0.5 * s, (0.5 + t * 5.0) * s, 0), 0.16 * s, 0.2 * s, 1.1 * s, Color.WHITE, 6)
		var top: Vector3 = p + Vector3(0.5 * s, 5.7 * s, 0)
		for a in 7:
			var ang: float = TAU * float(a) / 7.0
			var rot: Basis = Basis(Vector3.UP, -ang) * Basis(Vector3.BACK, 0.5)
			k.sph(leaf, top + Vector3(cos(ang), -0.1, sin(ang)) * 1.3 * s, Vector3(1.6, 0.08, 0.32) * s, GREENS[a % 4], 6, 3, rot)
		k.sph(Mats.solid(Color("8a5a2f"), 0.8), top + Vector3(0, -0.3 * s, 0.2), Vector3(0.22, 0.22, 0.22) * s, Color.WHITE, 6, 4)
		return
	var h: float = (2.0 + float(v % 3) * 0.5) * s
	k.cyl(trunk, p + Vector3(0, h * 0.5, 0), 0.14 * s, 0.22 * s, h, Color.WHITE, 6)
	var cc: Color = GREENS[v % 4]
	k.sph(leaf, p + Vector3(0, h + 0.7 * s, 0), Vector3(1.5, 1.2, 1.5) * s, cc, 9, 6)
	k.sph(leaf, p + Vector3(0.7 * s, h + 0.3 * s, 0.3 * s), Vector3(1.0, 0.85, 1.0) * s, GREENS[(v + 1) % 4], 8, 5)
	k.sph(leaf, p + Vector3(-0.6 * s, h + 0.4 * s, -0.4 * s), Vector3(0.95, 0.8, 0.95) * s, GREENS[(v + 2) % 4], 8, 5)


static func bush(k: Kit, p: Vector3, s: float = 1.0, flower: Color = Color(0, 0, 0, 0)) -> void:
	var leaf: Material = Mats.leaf()
	k.sph(leaf, p + Vector3(0, 0.32 * s, 0), Vector3(0.55, 0.38, 0.55) * s, GREENS[1], 8, 5)
	k.sph(leaf, p + Vector3(0.3 * s, 0.26 * s, 0.1 * s), Vector3(0.4, 0.3, 0.4) * s, GREENS[2], 8, 5)
	if flower.a > 0.0:
		for i in 4:
			var a: float = TAU * float(i) / 4.0
			k.sph(Mats.solid(flower, 0.6), p + Vector3(cos(a) * 0.35 * s, 0.5 * s, sin(a) * 0.35 * s), Vector3(0.09, 0.09, 0.09) * s, Color.WHITE, 6, 4)


static func planter(k: Kit, p: Vector3) -> void:
	k.cyl(Mats.solid(Color("a0522d"), 0.8), p + Vector3(0, 0.2, 0), 0.24, 0.17, 0.4, Color.WHITE, 8)
	k.sph(Mats.leaf(), p + Vector3(0, 0.58, 0), Vector3(0.32, 0.28, 0.32), GREENS[1], 8, 5)
	k.sph(Mats.solid(Color("ff7aa8"), 0.7), p + Vector3(0.1, 0.78, 0.05), Vector3(0.07, 0.07, 0.07), Color.WHITE, 6, 4)


static func motor(k: Kit, p: Vector3, yaw: float, col: Color) -> void:
	var b: Basis = Basis(Vector3.UP, yaw)
	var black: Material = Mats.solid(Color("151515"), 0.8)
	var body: Material = Mats.solid(col, 0.4, 0.3)
	for sx in [-0.4, 0.4]:
		k.cyl(black, p + b * Vector3(sx, 0.2, 0), 0.2, 0.2, 0.08, Color.WHITE, 10, b * Basis(Vector3.RIGHT, PI / 2.0))
	k.box(body, p + b * Vector3(0.1, 0.38, 0), Vector3(0.7, 0.14, 0.14), Color.WHITE, b)
	k.box(body, p + b * Vector3(0.22, 0.5, 0), Vector3(0.36, 0.22, 0.24), Color.WHITE, b)
	k.box(black, p + b * Vector3(-0.15, 0.55, 0), Vector3(0.45, 0.08, 0.2), Color.WHITE, b)
	k.box(black, p + b * Vector3(0.38, 0.7, 0), Vector3(0.05, 0.05, 0.46), Color.WHITE, b)


static func clothesline(k: Kit, p: Vector3, length: float, yaw: float, seed_i: int) -> void:
	var b: Basis = Basis(Vector3.UP, yaw)
	var pole: Material = Mats.solid(Color("7b7f86"), 0.5, 0.5)
	for sx in [-1.0, 1.0]:
		k.cyl(pole, p + b * Vector3(sx * length * 0.5, 0.9, 0), 0.03, 0.03, 1.8, Color.WHITE, 5)
	k.box(Mats.solid(Color("cfd3d8"), 0.5), p + b * Vector3(0, 1.75, 0), Vector3(length, 0.02, 0.02), Color.WHITE, b)
	var cols: Array = [Color("ff6f91"), Color("4fb6e8"), Color("ffd23f"), Color("ffffff"), Color("9be564"), Color("ff9a2e")]
	var n: int = int(length / 0.55)
	for i in n:
		var x: float = -length * 0.5 + 0.3 + float(i) * 0.55
		k.box(Mats.solid(cols[(i + seed_i) % cols.size()], 0.9), p + b * Vector3(x, 1.45, 0), Vector3(0.38, 0.5 + float((i + seed_i) % 3) * 0.1, 0.03), Color.WHITE, b)


static func lamp(k: Kit, p: Vector3, glow_list: Array) -> void:
	k.cyl(Mats.solid(Color("3a3f48"), 0.5, 0.5), p + Vector3(0, 2.0, 0), 0.06, 0.09, 4.0, Color.WHITE, 6)
	k.box(Mats.solid(Color("3a3f48"), 0.5, 0.5), p + Vector3(0.3, 4.0, 0), Vector3(0.7, 0.06, 0.1))
	k.sph(Mats.glow(Color("fff1b8"), 2.0), p + Vector3(0.55, 3.92, 0), Vector3(0.14, 0.08, 0.14), Color.WHITE, 8, 4)
	glow_list.append(p + Vector3(0.55, 3.8, 0))


static func bench(k: Kit, p: Vector3, yaw: float) -> void:
	var b: Basis = Basis(Vector3.UP, yaw)
	var wood: Material = Mats.tex("wood", 1.2)
	k.box(wood, p + b * Vector3(0, 0.45, 0), Vector3(1.4, 0.08, 0.4), Color.WHITE, b)
	k.box(wood, p + b * Vector3(0, 0.8, -0.2), Vector3(1.4, 0.4, 0.06), Color.WHITE, b)
	for sx in [-0.6, 0.6]:
		k.box(Mats.solid(Color("3a3f48"), 0.6), p + b * Vector3(sx, 0.22, 0), Vector3(0.08, 0.44, 0.36), Color.WHITE, b)


static func padlock(k: Kit, p: Vector3) -> void:
	var gold: Material = Mats.solid(Color("ffc233"), 0.35, 0.5)
	var steel: Material = Mats.solid(Color("9aa4ad"), 0.3, 0.8)
	k.box(gold, p + Vector3(0, 0.55, 0), Vector3(0.9, 0.7, 0.3))
	k.box(steel, p + Vector3(-0.28, 1.15, 0), Vector3(0.12, 0.5, 0.12))
	k.box(steel, p + Vector3(0.28, 1.15, 0), Vector3(0.12, 0.5, 0.12))
	k.box(steel, p + Vector3(0, 1.42, 0), Vector3(0.68, 0.12, 0.12))
	k.box(Mats.solid(Color("5a3a00"), 0.6), p + Vector3(0, 0.55, 0.16), Vector3(0.12, 0.28, 0.04))


static func sign_board(k: Kit, p: Vector3, w: float, h: float, col: Color, yaw: float) -> void:
	var b: Basis = Basis(Vector3.UP, yaw)
	k.box(Mats.solid(Color("5a3a22"), 0.8), p + b * Vector3(-w * 0.35, 0.8, 0), Vector3(0.1, 1.6, 0.1), Color.WHITE, b)
	k.box(Mats.solid(Color("5a3a22"), 0.8), p + b * Vector3(w * 0.35, 0.8, 0), Vector3(0.1, 1.6, 0.1), Color.WHITE, b)
	k.box(Mats.solid(Color("3b2410"), 0.8), p + b * Vector3(0, 1.6 + h * 0.5, 0), Vector3(w + 0.12, h + 0.12, 0.1), Color.WHITE, b)
	k.box(Mats.solid(col, 0.6), p + b * Vector3(0, 1.6 + h * 0.5, 0.06), Vector3(w, h, 0.05), Color.WHITE, b)
