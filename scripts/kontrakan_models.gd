extends RefCounted
## Model 3D prosedural kontrakan, kavling, warung, dan rumah tetangga (gaya sama dengan pustaka meshkit/mats).
## Koordinat lokal: pusat kavling di (0,0,0); depan bangunan menghadap +Z; lebar X=12, kedalaman Z=10.

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")
const Polish = preload("res://scripts/polish.gd")

const PW: float = 12.0
const PD: float = 10.0

const WALLS: Array = [Color("f3e6c4"), Color("f7d9c4"), Color("d9ecf5"), Color("e6efd0")]


# ------------------------------------------------------------ bagian umum
static func _ground(k: Kit, paved: bool) -> void:
	k.box(Mats.tex("grass", 6.0), Vector3(0, 0.03, 0), Vector3(PW, 0.06, PD))
	if paved:
		k.box(Mats.tex("tile", 3.0, Color(0.92, 0.9, 0.86)), Vector3(0, 0.09, 0.6), Vector3(PW - 0.6, 0.06, PD - 1.4))


static func _fence(k: Kit, col: Color, gate: bool = true, bars: bool = false) -> void:
	var wall: Material = Mats.tex("plaster", 2.0, col)
	var cap: Material = Mats.solid(col.darkened(0.25), 0.8)
	var z0: float = PD * 0.5 - 0.25
	var x0: float = PW * 0.5 - 0.2
	for s in [-1.0, 1.0]:
		k.box(wall, Vector3(s * x0, 0.55, -0.1), Vector3(0.2, 1.0, PD - 0.2))
		k.box(cap, Vector3(s * x0, 1.08, -0.1), Vector3(0.28, 0.1, PD - 0.1))
	k.box(wall, Vector3(0, 0.55, -z0 + 0.1), Vector3(PW - 0.2, 1.0, 0.2))
	# depan: dua segmen dengan celah gerbang
	for s in [-1.0, 1.0]:
		var cx: float = s * (x0 * 0.5 + 0.5)
		var wd: float = x0 - 1.0
		if bars:
			k.box(wall, Vector3(cx, 0.4, z0), Vector3(wd, 0.7, 0.2))
			var n: int = int(wd / 0.35)
			for i in n:
				k.box(Mats.solid(Color("23272e"), 0.5, 0.5), Vector3(cx - wd * 0.5 + 0.2 + float(i) * 0.35, 1.05, z0), Vector3(0.05, 0.7, 0.05))
			k.box(Mats.solid(Color("23272e"), 0.5, 0.5), Vector3(cx, 1.4, z0), Vector3(wd, 0.06, 0.06))
		else:
			k.box(wall, Vector3(cx, 0.55, z0), Vector3(wd, 1.0, 0.2))
			k.box(cap, Vector3(cx, 1.08, z0), Vector3(wd, 0.1, 0.28))
	for s in [-1.0, 1.0]:
		k.box(wall, Vector3(s * 1.0, 0.8, z0), Vector3(0.3, 1.6, 0.3))
		k.box(cap, Vector3(s * 1.0, 1.62, z0), Vector3(0.4, 0.1, 0.4))
	if gate:
		k.box(Mats.solid(Color("3d4651"), 0.5, 0.5), Vector3(0, 0.9, z0), Vector3(1.7, 0.08, 0.06))
		k.box(Mats.solid(Color("3d4651"), 0.5, 0.5), Vector3(0, 0.5, z0), Vector3(1.7, 0.08, 0.06))


static func _door(k: Kit, p: Vector3, col: Color = Color("85572d")) -> void:
	k.box(Mats.solid(Color("4a3220"), 0.8), p + Vector3(0, 1.05, 0.0), Vector3(1.05, 2.15, 0.12))
	k.box(Mats.solid(col, 0.7), p + Vector3(0, 1.05, 0.07), Vector3(0.88, 2.0, 0.05))
	k.sph(Mats.solid(Color("e0b020"), 0.3, 0.8), p + Vector3(0.32, 1.0, 0.12), Vector3(0.05, 0.05, 0.05), Color.WHITE, 6, 4)


static func _window(k: Kit, p: Vector3, w: float, h: float, glass: Material, frame: Color = Color("f6f6f2")) -> void:
	k.box(Mats.solid(frame, 0.7), p + Vector3(0, 0, 0.0), Vector3(w + 0.16, h + 0.16, 0.1))
	k.box(glass, p + Vector3(0, 0, 0.04), Vector3(w, h, 0.06))
	k.box(Mats.solid(frame, 0.7), p + Vector3(0, 0, 0.08), Vector3(0.05, h, 0.04))


static func _occ(occ: Array, i: int) -> bool:
	return i < occ.size() and bool(occ[i])


static func _ac(k: Kit, p: Vector3) -> void:
	k.box(Mats.solid(Color("f0f0ee"), 0.6), p, Vector3(0.7, 0.28, 0.25))
	k.box(Mats.solid(Color("9aa4ad"), 0.6), p + Vector3(0, -0.06, 0.13), Vector3(0.6, 0.06, 0.02))


# ------------------------------------------------------------ Tier 1: Petakan
static func petakan(occ: Array, on: Material, off: Material, variant: int = 0) -> ArrayMesh:
	var k: Kit = Kit.new()
	var wc: Color = WALLS[variant % WALLS.size()]
	var wall: Material = Mats.tex("plaster", 3.0, wc)
	var roof: Material = Mats.tex("roof_tile", 2.0, Color(1.0, 0.82, 0.74))
	_ground(k, true)
	k.box(Mats.solid(Color("d8d2c6"), 0.9), Vector3(0, 0.2, -1.0), Vector3(11.2, 0.25, 5.6))
	k.box(wall, Vector3(0, 1.7, -1.4), Vector3(11.0, 3.0, 4.6))
	k.box(Mats.solid(wc.darkened(0.18), 0.8), Vector3(0, 0.45, 0.93), Vector3(11.04, 0.5, 0.06))
	# teras
	k.box(Mats.tex("tile", 2.0, Color(0.85, 0.82, 0.78)), Vector3(0, 0.26, 1.7), Vector3(11.0, 0.14, 1.4))
	k.box(Mats.solid(Color("c0553f"), 0.7), Vector3(0, 2.78, 1.75), Vector3(11.2, 0.12, 1.6), Color.WHITE, Basis(Vector3.RIGHT, 0.06))
	for i in 5:
		k.cyl(Mats.solid(Color("f2ece0"), 0.7), Vector3(-5.2 + float(i) * 2.6, 1.55, 2.35), 0.07, 0.07, 2.5, Color.WHITE, 6)
	var base: Vector3 = Vector3(0, 3.05, -1.2)
	k.gable(roof, wall, base, 5.4, 11.0, 1.25, 0.45, 0.12, Color(1.0, 0.8, 0.72))
	for u in 4:
		var xc: float = -4.125 + float(u) * 2.75
		_door(k, Vector3(xc - 0.55, 0.3, 0.95))
		_window(k, Vector3(xc + 0.7, 1.7, 0.95), 0.95, 0.9, on if _occ(occ, u) else off)
		if _occ(occ, u):
			k.box(Mats.solid(Color("3a7bd5"), 0.8), Vector3(xc + 0.7, 0.5, 1.9), Vector3(0.5, 0.45, 0.5))
	Polish.clothesline(k, Vector3(2.0, 0.1, 3.7), 3.6, 0.0, variant)
	Polish.motor(k, Vector3(-3.6, 0.1, 3.7), PI / 2.0, Color("c0392b"))
	Polish.planter(k, Vector3(-5.0, 0.1, 2.3))
	Polish.planter(k, Vector3(5.0, 0.1, 2.3))
	_fence(k, wc.darkened(0.05))
	return k.build()


# ------------------------------------------------------------ Tier 2: Minimalis
static func minimalis(occ: Array, on: Material, off: Material, variant: int = 0) -> ArrayMesh:
	var k: Kit = Kit.new()
	var cols: Array = [Color("62c4b5"), Color("ffb347"), Color("8fb5f0"), Color("f08fb0")]
	var wc: Color = cols[variant % cols.size()]
	var wall: Material = Mats.tex("plaster", 3.0, wc)
	var cream: Material = Mats.tex("plaster", 3.0, Color("fbf6ea"))
	_ground(k, true)
	k.box(Mats.solid(Color("d8d2c6"), 0.9), Vector3(0, 0.2, -1.0), Vector3(10.4, 0.25, 5.6))
	k.box(wall, Vector3(0, 1.75, -1.4), Vector3(10.0, 3.1, 4.6))
	k.box(cream, Vector3(0, 4.85, -1.4), Vector3(10.0, 3.1, 4.6))
	k.box(Mats.solid(Color("33404d"), 0.7), Vector3(0, 3.35, -1.4), Vector3(10.2, 0.2, 4.8))
	# parapet atap datar + tandon air
	k.box(Mats.solid(wc.darkened(0.15), 0.8), Vector3(0, 6.6, -1.4), Vector3(10.3, 0.3, 4.9))
	k.cyl(Mats.solid(Color("3a7bd5"), 0.5), Vector3(3.0, 7.3, -2.2), 0.7, 0.7, 1.3, Color.WHITE, 12)
	k.box(Mats.solid(Color("7b7f86"), 0.5, 0.5), Vector3(3.0, 6.9, -2.2), Vector3(1.2, 0.2, 1.2))
	# balkon lantai 2
	k.box(Mats.solid(Color("e8e2d4"), 0.8), Vector3(0, 3.35, 1.7), Vector3(10.0, 0.18, 1.5))
	for i in 25:
		k.box(Mats.solid(Color("23272e"), 0.5, 0.5), Vector3(-4.8 + float(i) * 0.4, 3.95, 2.4), Vector3(0.04, 1.0, 0.04))
	k.box(Mats.solid(Color("23272e"), 0.5, 0.5), Vector3(0, 4.45, 2.4), Vector3(10.0, 0.07, 0.07))
	# kanopi lantai 1
	k.box(Mats.solid(wc.darkened(0.2), 0.7), Vector3(0, 2.9, 1.2), Vector3(10.2, 0.1, 0.5))
	k.box(Mats.tex("tile", 2.0, Color(0.85, 0.82, 0.78)), Vector3(0, 0.26, 1.5), Vector3(10.0, 0.14, 1.0))
	for u in 6:
		var floor_i: int = u / 3
		var col_i: int = u % 3
		var xc: float = -3.33 + float(col_i) * 3.33
		var y0: float = 0.3 + float(floor_i) * 3.1
		_door(k, Vector3(xc - 0.7, y0, 0.95), Color("a0522d") if floor_i == 0 else Color("33404d"))
		_window(k, Vector3(xc + 0.8, y0 + 1.5, 0.95), 1.0, 1.0, on if _occ(occ, u) else off)
		if _occ(occ, u) and floor_i == 1:
			_ac(k, Vector3(xc + 0.8, y0 + 2.5, 1.1))
	# tangga luar sisi kanan
	for i in 9:
		k.box(Mats.solid(Color("c9c2b4"), 0.8), Vector3(5.45, 0.2 + float(i) * 0.36, 1.9 - float(i) * 0.22), Vector3(0.9, 0.12, 0.3))
	# parkir motor rapi
	for i in 3:
		Polish.motor(k, Vector3(-3.0 + float(i) * 2.4, 0.12, 3.75), 0.0, [Color("c0392b"), Color("2980b9"), Color("1e1e24")][i])
		k.box(Mats.solid(Color("ffffff"), 0.7), Vector3(-3.0 + float(i) * 2.4 - 1.1, 0.13, 3.75), Vector3(0.05, 0.02, 1.5))
	Polish.planter(k, Vector3(-5.0, 0.1, 2.3))
	Polish.bush(k, Vector3(5.2, 0.1, 3.6), 1.1, Color("ff7aa8"))
	_fence(k, wc.darkened(0.1))
	return k.build()


# ------------------------------------------------------------ Tier 3: Cluster / Townhouse
static func cluster(occ: Array, on: Material, off: Material, variant: int = 0, glows: Array = []) -> ArrayMesh:
	var k: Kit = Kit.new()
	var white: Material = Mats.tex("plaster", 3.0, Color("f4f2ee"))
	var gray: Material = Mats.tex("plaster", 3.0, Color("56626e"))
	var wood: Material = Mats.tex("wood", 1.4, Color(1.0, 0.85, 0.7))
	_ground(k, true)
	k.box(Mats.tex("tile", 3.0, Color(0.78, 0.8, 0.82)), Vector3(0, 0.12, 2.5), Vector3(PW - 0.6, 0.08, 4.6))
	for bi in 2:
		var cx: float = -2.95 if bi == 0 else 2.95
		k.box(white, Vector3(cx, 1.75, -1.4), Vector3(4.9, 3.1, 4.6))
		k.box(gray, Vector3(cx, 4.85, -1.4), Vector3(4.9, 3.1, 4.6))
		k.box(Mats.solid(Color("2f3640"), 0.7), Vector3(cx, 3.35, -1.4), Vector3(5.1, 0.18, 4.8))
		k.box(Mats.solid(Color("2f3640"), 0.7), Vector3(cx, 6.5, -1.4), Vector3(5.2, 0.22, 4.9))
		# panel kayu fasad
		k.box(wood, Vector3(cx + (1.6 if bi == 0 else -1.6), 1.75, 0.92), Vector3(1.0, 3.1, 0.08))
		k.box(wood, Vector3(cx + (1.6 if bi == 0 else -1.6), 4.85, 0.92), Vector3(1.0, 3.1, 0.08))
		# balkon kaca
		k.box(Mats.solid(Color("e8e2d4"), 0.8), Vector3(cx, 3.35, 1.4), Vector3(4.9, 0.16, 1.0))
		k.box(Mats.solid(Color(0.5, 0.75, 0.9, 0.35), 0.1), Vector3(cx, 3.95, 1.88), Vector3(4.8, 1.0, 0.04))
		for j in 2:
			for fl in 2:
				var ui: int = bi * 4 + fl * 2 + j
				var xc: float = cx - 1.2 + float(j) * 2.4
				var y0: float = 0.3 + float(fl) * 3.1
				_door(k, Vector3(xc - 0.55, y0, 0.95), Color("2f3640"))
				_window(k, Vector3(xc + 0.55, y0 + 1.5, 0.95), 0.9, 1.1, on if _occ(occ, ui) else off, Color("2f3640"))
	# panel surya
	for i in 4:
		k.box(Mats.solid(Color("1c3a6b"), 0.25, 0.6), Vector3(2.0 + float(i) * 1.0, 6.85, -1.4), Vector3(0.9, 0.05, 1.6), Color.WHITE, Basis(Vector3.BACK, 0.0) * Basis(Vector3.RIGHT, -0.35))
	# jalur tengah + tangga
	k.box(Mats.tex("tile", 2.0, Color(0.9, 0.88, 0.84)), Vector3(0, 0.14, -0.5), Vector3(1.0, 0.08, 4.0))
	# mobil di carport
	_car(k, Vector3(0.0, 0.1, 3.4), PI / 2.0, Color("e8eef2"))
	# taman & lampu taman
	Polish.tree(k, Vector3(-5.1, 0.1, 3.5), 0.8, 1)
	Polish.tree(k, Vector3(5.1, 0.1, 3.5), 0.8, 2)
	for sx in [-3.2, 3.2]:
		Polish.bush(k, Vector3(sx, 0.1, 3.9), 1.0, Color("ffd23f"))
		k.cyl(Mats.solid(Color("3a3f48"), 0.5, 0.5), Vector3(sx * 0.55, 0.45, 2.0), 0.04, 0.04, 0.8, Color.WHITE, 5)
		k.sph(Mats.glow(Color("fff1b8"), 1.6), Vector3(sx * 0.55, 0.9, 2.0), Vector3(0.1, 0.1, 0.1), Color.WHITE, 6, 4)
		glows.append(Vector3(sx * 0.55, 1.0, 2.0))
	_fence(k, Color("c8c4bc"), true, true)
	return k.build()


static func _car(k: Kit, p: Vector3, yaw: float, col: Color) -> void:
	var b: Basis = Basis(Vector3.UP, yaw)
	var body: Material = Mats.solid(col, 0.4, 0.3)
	var black: Material = Mats.solid(Color("151515"), 0.8)
	for sx in [-1.2, 1.2]:
		for sz in [-0.8, 0.8]:
			k.cyl(black, p + b * Vector3(sx, 0.3, sz), 0.3, 0.3, 0.22, Color.WHITE, 10, b * Basis(Vector3.RIGHT, PI / 2.0))
	k.box(body, p + b * Vector3(0, 0.65, 0), Vector3(3.8, 0.6, 1.6), Color.WHITE, b)
	k.box(Mats.solid(Color(0.15, 0.2, 0.25, 1.0), 0.1), p + b * Vector3(-0.2, 1.15, 0), Vector3(2.0, 0.55, 1.45), Color.WHITE, b)
	k.box(body, p + b * Vector3(-0.2, 1.46, 0), Vector3(2.1, 0.08, 1.5), Color.WHITE, b)


# ------------------------------------------------------------ Lahan
static func lot(state: String, variant: int = 0) -> ArrayMesh:
	# state: "sale" | "owned" | "locked"
	var k: Kit = Kit.new()
	var dirt: Material = Mats.tex("dirt", 3.0)
	k.box(dirt, Vector3(0, 0.03, 0), Vector3(PW, 0.06, PD))
	for i in 6:
		k.sph(Mats.solid(Color("8a8f86"), 1.0), Vector3(-4.5 + float(i) * 1.9, 0.1, -3.0 + float(i % 3) * 2.8), Vector3(0.3, 0.14, 0.26), Color.WHITE, 6, 3)
	var post: Material = Mats.solid(Color("8a5a2f"), 0.8)
	var rope: Color = Color("ffb000") if state == "sale" else (Color("7b7f86") if state == "locked" else Color("3fbf63"))
	for xi in 7:
		var x: float = -PW * 0.5 + 0.2 + float(xi) * (PW - 0.4) / 6.0
		for zz in [-PD * 0.5 + 0.2, PD * 0.5 - 0.2]:
			k.cyl(post, Vector3(x, 0.5, zz), 0.06, 0.06, 1.0, Color.WHITE, 5)
	for zz in [-PD * 0.5 + 0.2, PD * 0.5 - 0.2]:
		k.box(Mats.solid(rope, 0.6), Vector3(0, 0.85, zz), Vector3(PW - 0.4, 0.05, 0.05))
	for xx in [-PW * 0.5 + 0.2, PW * 0.5 - 0.2]:
		k.box(Mats.solid(rope, 0.6), Vector3(xx, 0.85, 0), Vector3(0.05, 0.05, PD - 0.4))
	if state == "locked":
		Polish.padlock(k, Vector3(0, 0.1, 1.5))
	elif state == "sale":
		Polish.sign_board(k, Vector3(0, 0.1, 2.2), 3.4, 1.7, Color("ffd23f"), 0.0)
	else:
		Polish.sign_board(k, Vector3(0, 0.1, 2.2), 3.4, 1.3, Color("3fbf63"), 0.0)
	if state != "locked":
		Polish.bush(k, Vector3(-4.8, 0.1, -3.5), 1.2)
		Polish.bush(k, Vector3(4.8, 0.1, -3.5), 1.0, Color("ffd23f"))
	return k.build()


# ------------------------------------------------------------ Lokasi pembangunan
static func construction(progress: float, tier: int) -> ArrayMesh:
	var k: Kit = Kit.new()
	var pr: float = clampf(progress, 0.0, 1.0)
	var full_h: float = 3.0 if tier == 1 else 6.4
	_ground(k, false)
	k.box(Mats.solid(Color("9a9890"), 0.9), Vector3(0, 0.2, -1.2), Vector3(10.6, 0.3, 5.4))
	var h: float = maxf(0.2, full_h * pr)
	k.box(Mats.tex("plaster", 3.0, Color("d8c9a6")), Vector3(0, 0.3 + h * 0.5, -1.4), Vector3(10.0, h, 4.4))
	# perancah
	var pole: Material = Mats.solid(Color("c9a255"), 0.7)
	var steel: Material = Mats.solid(Color("8a9099"), 0.5, 0.7)
	var top: float = full_h + 0.8
	for xi in 6:
		var x: float = -5.0 + float(xi) * 2.0
		for zz in [1.4, 0.9]:
			k.cyl(steel, Vector3(x, top * 0.5, zz), 0.045, 0.045, top, Color.WHITE, 5)
	for lv in range(1, int(top / 1.2) + 1):
		k.box(pole, Vector3(0, float(lv) * 1.2, 1.15), Vector3(10.2, 0.06, 0.55))
	for i in 8:
		var x2: float = -4.5 + float(i) * 1.3
		k.box(steel, Vector3(x2, top * 0.5, 1.15), Vector3(0.04, top * 1.1, 0.04), Color.WHITE, Basis(Vector3.BACK, 0.7 if i % 2 == 0 else -0.7))
	# jaring hijau
	k.box(Mats.solid(Color(0.2, 0.6, 0.3, 0.45), 0.9), Vector3(0, top * 0.5, 1.68), Vector3(10.2, top, 0.03))
	# tumpukan material
	k.box(Mats.solid(Color("b5651d"), 0.9), Vector3(-4.2, 0.35, 3.6), Vector3(1.4, 0.5, 0.9))
	k.box(Mats.solid(Color("9a9a9a"), 0.9), Vector3(-2.6, 0.3, 3.9), Vector3(0.9, 0.4, 0.7))
	k.cyl(Mats.solid(Color("e8a317"), 0.6), Vector3(3.8, 0.4, 3.7), 0.4, 0.4, 0.8, Color.WHITE, 10)
	k.box(Mats.solid(Color("ffb000"), 0.6), Vector3(0, 0.9, 4.6), Vector3(3.0, 0.5, 0.06))
	k.box(Mats.solid(Color("23272e"), 0.6), Vector3(0, 0.9, 4.64), Vector3(2.8, 0.1, 0.02))
	_fence(k, Color("c9bd9a"), true)
	return k.build()


# ------------------------------------------------------------ Warung (level 0 = kios kosong)
static func warung(level: int) -> ArrayMesh:
	var k: Kit = Kit.new()
	var w: float = 6.0 + float(level) * 1.0
	var wall: Material = Mats.tex("plaster", 3.0, Color("fff0d0") if level < 3 else Color("e8f4fb"))
	k.box(Mats.tex("tile", 3.0, Color(0.9, 0.88, 0.82)), Vector3(0, 0.05, 0), Vector3(w + 3.0, 0.1, 7.0))
	k.box(wall, Vector3(0, 1.5, -1.0), Vector3(w, 3.0, 3.6))
	k.box(Mats.solid(Color("5b6470"), 0.7), Vector3(0, 3.1, -1.0), Vector3(w + 0.4, 0.2, 3.9))
	if level <= 0:
		k.box(Mats.solid(Color("8a8f86"), 0.9), Vector3(0, 1.3, 0.85), Vector3(w - 0.4, 2.4, 0.1))
		Polish.sign_board(k, Vector3(0, 0.1, 2.4), 3.0, 1.1, Color("ffd23f"), 0.0)
		return k.build()
	# etalase / rolling door terbuka
	k.box(Mats.solid(Color("2b2f36"), 0.8), Vector3(0, 1.3, 0.82), Vector3(w - 1.2, 2.2, 0.1))
	var items: Array = [Color("e8553d"), Color("ffd23f"), Color("4fb6e8"), Color("3fbf63"), Color("ff7aa8")]
	var rows: int = 2 + level
	for r in rows:
		k.box(Mats.solid(Color("6b4a2c"), 0.8), Vector3(0, 0.5 + float(r) * 0.55, 0.95), Vector3(w - 1.4, 0.05, 0.3))
		for i in 8:
			k.box(Mats.solid(items[(i + r) % items.size()], 0.7), Vector3(-w * 0.5 + 1.1 + float(i) * ((w - 2.0) / 8.0), 0.65 + float(r) * 0.55, 0.98), Vector3(0.3, 0.3, 0.18))
	# kanopi bergaris
	var n: int = int(w / 0.6)
	for i in n:
		var col: Color = Color("e8553d") if i % 2 == 0 else Color("fff8e8")
		k.box(Mats.solid(col, 0.8), Vector3(-w * 0.5 + 0.3 + float(i) * 0.6, 2.7, 1.9), Vector3(0.6, 0.08, 2.0), Color.WHITE, Basis(Vector3.RIGHT, 0.22))
	k.box(Mats.solid(Color("1d5f9e"), 0.7), Vector3(0, 3.55, 0.7), Vector3(w * 0.6, 0.7, 0.12))
	# bangku dan meja
	k.box(Mats.tex("wood", 1.2), Vector3(-w * 0.5 + 1.0, 0.6, 2.7), Vector3(1.2, 0.08, 0.6))
	k.box(Mats.tex("wood", 1.2), Vector3(-w * 0.5 + 1.0, 0.3, 2.7), Vector3(0.1, 0.6, 0.5))
	k.cyl(Mats.solid(Color("1d5f9e"), 0.6), Vector3(w * 0.5 - 0.9, 0.5, 2.6), 0.4, 0.4, 0.15, Color.WHITE, 10)
	k.cyl(Mats.solid(Color("ffffff"), 0.6), Vector3(w * 0.5 - 0.9, 0.9, 2.6), 0.06, 0.06, 0.9, Color.WHITE, 6)
	k.box(Mats.solid(Color("d9534f"), 0.7), Vector3(w * 0.5 + 0.9, 0.7, 1.3), Vector3(0.7, 1.4, 0.6))
	return k.build()


# ------------------------------------------------------------ Rumah tetangga
static func tetangga(variant: int) -> ArrayMesh:
	var k: Kit = Kit.new()
	var cols: Array = [Color("e9d8b4"), Color("c7e0c4"), Color("f0c9c1"), Color("c4d8ea"), Color("f2e4a8")]
	var wc: Color = cols[variant % cols.size()]
	var wall: Material = Mats.tex("plaster", 3.0, wc)
	var roof: Material = Mats.tex("roof_tile", 2.0, Color(0.95, 0.75, 0.68) if variant % 2 == 0 else Color(0.62, 0.66, 0.7))
	k.box(Mats.tex("grass", 6.0), Vector3(0, 0.03, 0), Vector3(PW, 0.06, PD))
	k.box(Mats.tex("tile", 3.0, Color(0.9, 0.88, 0.84)), Vector3(0, 0.09, 2.6), Vector3(PW - 1.0, 0.06, 4.0))
	k.box(wall, Vector3(0, 1.6, -1.2), Vector3(7.6, 3.0, 5.0))
	k.box(Mats.solid(wc.darkened(0.2), 0.8), Vector3(0, 0.4, 1.33), Vector3(7.64, 0.5, 0.06))
	k.gable(roof, wall, Vector3(0, 3.1, -1.2), 5.8, 7.6, 1.6, 0.5, 0.14, Color(1.0, 0.85, 0.78))
	k.box(Mats.tex("tile", 2.0, Color(0.85, 0.82, 0.78)), Vector3(0, 0.2, 2.0), Vector3(7.6, 0.14, 1.4))
	for sx in [-3.5, 3.5]:
		k.cyl(Mats.solid(Color("f2ece0"), 0.7), Vector3(sx, 1.5, 2.6), 0.08, 0.08, 2.6, Color.WHITE, 6)
	_door(k, Vector3(0, 0.3, 1.34))
	var glass: Material = Mats.solid(Color(0.55, 0.75, 0.85, 0.85), 0.1)
	_window(k, Vector3(-2.4, 1.7, 1.34), 1.2, 1.1, glass)
	_window(k, Vector3(2.4, 1.7, 1.34), 1.2, 1.1, glass)
	Polish.tree(k, Vector3(-4.8, 0.1, 3.4), 0.9, variant)
	Polish.planter(k, Vector3(2.3, 0.1, 2.5))
	if variant % 2 == 0:
		Polish.motor(k, Vector3(3.2, 0.1, 3.8), 0.0, Color("2980b9"))
	return k.build()
