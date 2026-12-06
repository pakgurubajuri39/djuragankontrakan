extends RefCounted
## Model 3D kios Pasar Kampung. Lokal: pusat kios (0,0,0), depan menghadap +Z, lebar 2.1, kedalaman 2.6.

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")
const Biz = preload("res://scripts/biz.gd")


static func kios(biz: String, built: bool, rented: bool) -> ArrayMesh:
	var k: Kit = Kit.new()
	k.box(Mats.solid(Color("b8b2a6"), 0.9), Vector3(0, 0.04, 0), Vector3(2.1, 0.08, 2.6))
	if not built:
		# lahan kosong dengan patok
		for sx in [-0.9, 0.9]:
			for sz in [-1.1, 1.1]:
				k.box(Mats.solid(Color("8a6a3a"), 0.8), Vector3(sx, 0.35, sz), Vector3(0.08, 0.6, 0.08))
		k.box(Mats.solid(Color("ffd23f"), 0.7), Vector3(0, 0.9, 1.1), Vector3(1.4, 0.4, 0.06))
		return k.build()
	var col: Color = Color("8d949c")
	if biz != "":
		col = (Biz.TYPES[biz] as Dictionary)["color"]
	var wall: Material = Mats.tex("plaster", 2.0, Color("f4ecd8"))
	k.box(wall, Vector3(0, 1.0, -0.8), Vector3(2.0, 2.0, 0.9))
	k.box(Mats.solid(Color("5b6470"), 0.7), Vector3(0, 2.05, -0.5), Vector3(2.15, 0.12, 1.7))
	if biz == "":
		k.box(Mats.solid(Color("8a8f86"), 0.9), Vector3(0, 0.9, -0.33), Vector3(1.8, 1.7, 0.06))
		k.box(Mats.solid(Color("ffd23f"), 0.6), Vector3(0, 1.8, 0.0), Vector3(1.6, 0.3, 0.06))
		return k.build()
	# meja / etalase
	k.box(Mats.tex("wood", 1.0), Vector3(0, 0.5, 0.15), Vector3(1.8, 0.9, 0.7))
	k.box(Mats.solid(col.lightened(0.35), 0.6), Vector3(0, 0.97, 0.15), Vector3(1.9, 0.08, 0.8))
	# kanopi bergaris warna usaha
	for i in 7:
		var c: Color = col if i % 2 == 0 else Color("fff8e8")
		k.box(Mats.solid(c, 0.8), Vector3(-0.9 + 0.3 * float(i), 1.85, 0.8), Vector3(0.3, 0.06, 1.3), Color.WHITE, Basis(Vector3.RIGHT, 0.25))
	k.box(Mats.solid(col.darkened(0.2), 0.6), Vector3(0, 2.4, -0.3), Vector3(1.9, 0.5, 0.08))
	# properti khas
	match biz:
		"warmindo", "nasgor", "baso":
			for i in 3:
				k.cyl(Mats.solid(Color("dddddd"), 0.4, 0.5), Vector3(-0.5 + float(i) * 0.5, 1.12, 0.15), 0.18, 0.2, 0.3, Color.WHITE, 8)
			k.box(Mats.solid(Color("4a4f58"), 0.7), Vector3(0.65, 0.35, 1.0), Vector3(0.5, 0.1, 0.5))
			k.cyl(Mats.solid(col, 0.6), Vector3(0.65, 0.2, 1.0), 0.2, 0.2, 0.4, Color.WHITE, 8)
		"laundry":
			for i in 2:
				k.box(Mats.solid(Color("e8eef2"), 0.4, 0.3), Vector3(-0.45 + float(i) * 0.9, 0.55, -0.2), Vector3(0.6, 0.8, 0.5))
				k.cyl(Mats.solid(Color("4fb6e8"), 0.2), Vector3(-0.45 + float(i) * 0.9, 0.55, 0.06), 0.2, 0.2, 0.06, Color.WHITE, 10, Basis(Vector3.RIGHT, PI * 0.5))
		"atm":
			k.box(Mats.solid(Color("1d5f9e"), 0.5, 0.3), Vector3(0, 0.95, -0.2), Vector3(0.9, 1.5, 0.5))
			k.box(Mats.solid(Color("9fe0ff"), 0.2), Vector3(0, 1.3, 0.06), Vector3(0.6, 0.4, 0.04))
		"minimarket":
			for r in 3:
				k.box(Mats.solid(Color("ffd23f") if r % 2 == 0 else Color("e53935"), 0.6), Vector3(0, 0.45 + float(r) * 0.45, -0.25), Vector3(1.7, 0.3, 0.3))
		"counter_hp":
			for i in 4:
				k.box(Mats.solid(Color("2b2f36"), 0.4), Vector3(-0.6 + float(i) * 0.4, 1.06, 0.15), Vector3(0.2, 0.1, 0.3))
	if rented:
		k.box(Mats.solid(Color("fff3c9"), 0.6), Vector3(0.75, 0.5, 1.2), Vector3(0.4, 0.5, 0.3))
	return k.build()
