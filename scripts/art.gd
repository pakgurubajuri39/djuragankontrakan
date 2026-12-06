extends RefCounted




static func _p(o: Vector2, s: float, x: float, y: float) -> Vector2:
	return Vector2(o.x + x * s, o.y + y * s)


static func ell(c: CanvasItem, ctr: Vector2, rx: float, ry: float, col: Color, n: int = 20) -> void :
	var pts: = PackedVector2Array()
	for k in n:
		var a: = TAU * float(k) / float(n)
		pts.append(ctr + Vector2(cos(a) * rx, sin(a) * ry))
	c.draw_colored_polygon(pts, col)


static func poly(c: CanvasItem, o: Vector2, s: float, pts: Array, col: Color) -> void :
	var arr: = PackedVector2Array()
	for p in pts:
		arr.append(Vector2(o.x + p[0] * s, o.y + p[1] * s))
	c.draw_colored_polygon(arr, col)


static func rect(c: CanvasItem, o: Vector2, s: float, x: float, y: float, w: float, h: float, col: Color) -> void :
	c.draw_rect(Rect2(o.x + x * s, o.y + y * s, w * s, h * s), col)


static func txt(c: CanvasItem, p: Vector2, s: String, size: int, col: Color, anchor: int = 0, outline: int = 0, ocol: Color = Color(0, 0, 0, 0.85)) -> void :
	var f: Font = ThemeDB.fallback_font
	var w: = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x: = p.x
	if anchor == 1:
		x -= w * 0.5
	elif anchor == 2:
		x -= w
	if outline > 0:
		c.draw_string_outline(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, ocol)
	c.draw_string(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func star(c: CanvasItem, ctr: Vector2, r: float, col: Color) -> void :
	var pts: = PackedVector2Array()
	for k in 10:
		var a: = - PI / 2.0 + TAU * float(k) / 10.0
		var rr: = r if k % 2 == 0 else r * 0.45
		pts.append(ctr + Vector2(cos(a) * rr, sin(a) * rr))
	c.draw_colored_polygon(pts, col)


static func icon(c: CanvasItem, kind: String, ctr: Vector2, r: float) -> void :
	match kind:
		"padi":
			for k in 3:
				var dx: = (float(k) - 1.0) * r * 0.55
				c.draw_line(ctr + Vector2(dx * 0.5, r), ctr + Vector2(dx, - r * 0.2), Color("b8860b"), maxf(2.0, r * 0.14))
				ell(c, ctr + Vector2(dx, - r * 0.45), r * 0.2, r * 0.5, Color("f4c542"), 10)
		"ikan":
			ell(c, ctr, r * 0.85, r * 0.5, Color("f08a24"))
			c.draw_colored_polygon(PackedVector2Array([ctr + Vector2(r * 0.6, 0), ctr + Vector2(r * 1.15, - r * 0.5), ctr + Vector2(r * 1.15, r * 0.5)]), Color("e0701a"))
			c.draw_circle(ctr + Vector2( - r * 0.45, - r * 0.1), r * 0.12, Color.BLACK)
		"buah":
			c.draw_circle(ctr, r * 0.72, Color("f39c12"))
			c.draw_circle(ctr + Vector2( - r * 0.22, - r * 0.22), r * 0.2, Color("ffd27a"))
			ell(c, ctr + Vector2(r * 0.18, - r * 0.78), r * 0.32, r * 0.14, Color("3d9a40"), 10)
		"coin":
			c.draw_circle(ctr, r, Color("e6a817"))
			c.draw_circle(ctr, r * 0.78, Color("ffd34d"))
			star(c, ctr, r * 0.5, Color("e6a817"))
		"alam":
			ell(c, ctr, r * 0.9, r * 0.5, Color("4caf50"), 14)
			c.draw_line(ctr + Vector2( - r * 0.9, 0), ctr + Vector2(r * 0.9, 0), Color("2e7d32"), 2.0)
		"energi":
			c.draw_colored_polygon(PackedVector2Array([ctr + Vector2(r * 0.2, - r), ctr + Vector2( - r * 0.6, r * 0.15), ctr + Vector2( - r * 0.05, r * 0.15), 
				ctr + Vector2( - r * 0.25, r), ctr + Vector2(r * 0.6, - r * 0.2), ctr + Vector2(r * 0.05, - r * 0.2)]), Color("ffd34d"))
		"someah":
			c.draw_circle(ctr + Vector2( - r * 0.35, - r * 0.2), r * 0.45, Color("ef5b6e"))
			c.draw_circle(ctr + Vector2(r * 0.35, - r * 0.2), r * 0.45, Color("ef5b6e"))
			c.draw_colored_polygon(PackedVector2Array([ctr + Vector2( - r * 0.78, - r * 0.05), ctr + Vector2(r * 0.78, - r * 0.05), ctr + Vector2(0, r * 0.85)]), Color("ef5b6e"))



static func person(c: CanvasItem, pos: Vector2, kind: String, sc: float = 1.0, face: float = 1.0, t: float = 0.0, walking: bool = false) -> void :
	var skin: = Color("dba579")
	var shirt: = Color("b3282d")
	var pants: = Color("1b1b24")
	var skirt: = false
	var skirt_col: = Color("6b3b1f")
	match kind:
		"aki":
			shirt = Color("e6d9b8")
			skirt = true
			skirt_col = Color("6a4a2a")
			skin = Color("c98f63")
		"ibu":
			shirt = Color("3f8f7a")
			skirt = true
			skirt_col = Color("7a3f2b")
		"ojol":
			shirt = Color("2fa84f")
			pants = Color("2a2a33")
		"neng":
			shirt = Color("f2f2f2")
			skirt = true
			skirt_col = Color("c9302c")
	var sw: = sin(t * 11.0) * 4.0 * sc if walking else 0.0
	var bob: = absf(sin(t * 11.0)) * 1.8 * sc if walking else sin(t * 2.2) * 0.5 * sc
	ell(c, pos, 17.0 * sc, 6.0 * sc, Color(0, 0, 0, 0.28), 14)
	var o: = Vector2(pos.x, pos.y - bob)

	if kind == "ojol":
		rect(c, o, sc, - face * 17.0 - 7.0, -58.0, 14.0, 20.0, Color("1f8f3d"))
	elif kind == "neng":
		rect(c, o, sc, - face * 14.0 - 5.0, -56.0, 10.0, 18.0, Color("c0392b"))

	if skirt:
		if kind == "neng":
			poly(c, o, sc, [[-11, -30], [11, -30], [13, -19], [-13, -19]], skirt_col)
			rect(c, o, sc, -8.0 + sw * 0.25, -19.0, 5.0, 19.0, skin)
			rect(c, o, sc, 3.0 - sw * 0.25, -19.0, 5.0, 19.0, skin)
		else:
			poly(c, o, sc, [[-11, -30], [11, -30], [14, -3], [-14, -3]], skirt_col)
			c.draw_line(_p(o, sc, -12, -14), _p(o, sc, 12, -14), skirt_col.darkened(0.25), 2.0 * sc)
			ell(c, _p(o, sc, -5.0 + sw * 0.3, 0.0), 4.5 * sc, 2.5 * sc, Color("3a2a1e"), 8)
			ell(c, _p(o, sc, 5.0 - sw * 0.3, 0.0), 4.5 * sc, 2.5 * sc, Color("3a2a1e"), 8)
	else:
		rect(c, o, sc, -8.0 + sw * 0.5, -30.0, 6.5, 30.0, pants)
		rect(c, o, sc, 1.5 - sw * 0.5, -30.0, 6.5, 30.0, pants)
		ell(c, _p(o, sc, -5.0 + sw * 0.5, 0.0), 5.0 * sc, 2.6 * sc, Color("2c1d14"), 8)
		ell(c, _p(o, sc, 5.0 - sw * 0.5, 0.0), 5.0 * sc, 2.6 * sc, Color("2c1d14"), 8)

	rect(c, o, sc, -10.0, -55.0, 20.0, 27.0, shirt)
	if kind == "player":
		rect(c, o, sc, -10.0, -44.0, 20.0, 3.5, Color("f4f0e6"))
		rect(c, o, sc, -10.0, -32.0, 20.0, 3.0, Color("f1c40f"))
	elif kind == "ojol":
		rect(c, o, sc, -10.0, -46.0, 20.0, 3.0, Color("f4f0e6"))
	elif kind == "ibu":
		rect(c, o, sc, -3.0, -55.0, 6.0, 27.0, Color("2f6f5f"))

	var armc: = shirt.darkened(0.08)
	rect(c, o, sc, -14.5, -54.0 + sw * 0.4, 4.5, 20.0, armc)
	rect(c, o, sc, 10.0, -54.0 - sw * 0.4, 4.5, 20.0, armc)
	ell(c, _p(o, sc, -12.2, -33.0 + sw * 0.4), 2.6 * sc, 2.6 * sc, skin, 8)
	ell(c, _p(o, sc, 12.2, -33.0 - sw * 0.4), 2.6 * sc, 2.6 * sc, skin, 8)

	var hc: = _p(o, sc, 0, -64)
	match kind:
		"ibu":
			ell(c, hc + Vector2(0, 1.0 * sc), 11.5 * sc, 12.5 * sc, Color("e58fa8"))
			poly(c, o, sc, [[-11, -58], [11, -58], [13, -46], [-13, -46]], Color("e58fa8"))
			ell(c, hc + Vector2(face * 0.8 * sc, 1.5 * sc), 7.6 * sc, 8.6 * sc, skin)
		"ojol":
			ell(c, hc, 8.5 * sc, 9.5 * sc, skin)
			ell(c, hc + Vector2(0, -3.5 * sc), 10.5 * sc, 8.5 * sc, Color("27ae60"))
			rect(c, o, sc, -10.0 + face * 2.0, -66.0, 20.0, 3.0, Color("1e8449"))
		_:
			ell(c, hc, 8.5 * sc, 9.5 * sc, skin)
	match kind:
		"player":
			ell(c, hc + Vector2(0, -5.5 * sc), 8.8 * sc, 5.5 * sc, Color("1c1411"))
			rect(c, o, sc, -9.5, -71.0, 19.0, 5.0, Color("1f3c88"))
			rect(c, o, sc, -9.5, -69.0, 19.0, 1.2, Color("f1c40f"))
			poly(c, o, sc, [[face * 9.0, -69], [face * 16.0, -73], [face * 15.0, -64]], Color("1f3c88"))
		"aki":
			ell(c, hc + Vector2(0, -6.0 * sc), 8.2 * sc, 4.5 * sc, Color("ececec"))
			rect(c, o, sc, -9.5, -71.0, 19.0, 4.5, Color("5a3b1e"))
			poly(c, o, sc, [[-6, -58], [6, -58], [4, -49], [0, -46], [-4, -49]], Color("f2f2f2"))
			c.draw_line(_p(o, sc, face * 15.0, -34.0), _p(o, sc, face * 17.0, 0.0), Color("6b4423"), 3.0 * sc)
		"neng":
			ell(c, hc + Vector2(0, -5.0 * sc), 8.8 * sc, 5.8 * sc, Color("2a1a14"))
			ell(c, hc + Vector2( - face * 10.0 * sc, -1.0 * sc), 3.5 * sc, 7.0 * sc, Color("2a1a14"), 10)

	var ex: = face * 1.6
	c.draw_circle(_p(o, sc, -3.2 + ex, -63.0), 1.2 * sc, Color("1a1410"))
	c.draw_circle(_p(o, sc, 3.2 + ex, -63.0), 1.2 * sc, Color("1a1410"))
	c.draw_line(_p(o, sc, -2.0 + ex, -58.5), _p(o, sc, 2.0 + ex, -58.5), Color("8a4a3a"), 1.2 * sc)


static func group(c: CanvasItem, pos: Vector2, sc: float, t: float) -> void :
	person(c, pos + Vector2(-26.0 * sc, 4.0 * sc), "neng", sc * 0.9, 1.0, t)
	person(c, pos + Vector2(26.0 * sc, 4.0 * sc), "ojol", sc * 0.9, -1.0, t + 1.0)
	person(c, pos, "ibu", sc, 1.0, t + 2.0)



static func tree(c: CanvasItem, pos: Vector2, s: float = 1.0, v: int = 0, t: float = 0.0) -> void :
	ell(c, pos, 30.0 * s, 9.0 * s, Color(0, 0, 0, 0.22), 14)
	c.draw_rect(Rect2(pos.x - 5.0 * s, pos.y - 38.0 * s, 10.0 * s, 38.0 * s), Color("6b4423"))
	c.draw_rect(Rect2(pos.x + 1.0 * s, pos.y - 38.0 * s, 4.0 * s, 38.0 * s), Color("57361c"))
	var greens: = [[Color("2d7a31"), Color("3f9a42"), Color("5cb85a")], [Color("2f8456"), Color("42a56a"), Color("66c183")], [Color("4a8a2a"), Color("69ad3a"), Color("8cc653")]]
	var g: Array = greens[v % 3]
	var sw: = sin(t * 1.3 + pos.x * 0.02) * 1.5 * s
	ell(c, pos + Vector2(sw, -62.0 * s), 36.0 * s, 28.0 * s, g[0])
	ell(c, pos + Vector2(-20.0 * s + sw, -50.0 * s), 24.0 * s, 20.0 * s, g[0])
	ell(c, pos + Vector2(21.0 * s + sw, -52.0 * s), 24.0 * s, 20.0 * s, g[0])
	ell(c, pos + Vector2(-5.0 * s + sw, -72.0 * s), 28.0 * s, 20.0 * s, g[1])
	ell(c, pos + Vector2(-10.0 * s + sw, -78.0 * s), 14.0 * s, 9.0 * s, g[2])
	ell(c, pos + Vector2(14.0 * s + sw, -66.0 * s), 10.0 * s, 7.0 * s, g[2])


static func palm(c: CanvasItem, pos: Vector2, s: float = 1.0, t: float = 0.0, nuts: bool = true) -> void :
	ell(c, pos, 20.0 * s, 6.0 * s, Color(0, 0, 0, 0.22), 12)
	var sway: = sin(t * 1.2 + pos.x * 0.03) * 4.0 * s
	var pts: = PackedVector2Array()
	for k in 7:
		var u: = float(k) / 6.0
		pts.append(Vector2(pos.x + 10.0 * s * u * u + sway * u * u, pos.y - 125.0 * s * u))
	c.draw_polyline(pts, Color("7a5530"), 7.0 * s)
	c.draw_polyline(pts, Color("96693b"), 3.0 * s)
	var top: = pts[6]
	for k in 8:
		var a: = - PI + PI * float(k) / 7.0
		var tip: = top + Vector2(cos(a) * 52.0 * s, sin(a) * 18.0 * s + 22.0 * s + absf(cos(a)) * 8.0 * s)
		var mid: = top + Vector2(cos(a) * 28.0 * s, sin(a) * 18.0 * s - 6.0 * s)
		c.draw_line(top, mid, Color("2f8f3a"), 8.0 * s)
		c.draw_line(mid, tip, Color("3aa346"), 5.5 * s)
	if nuts:
		c.draw_circle(top + Vector2(-4.0 * s, 6.0 * s), 5.0 * s, Color("8a6a2a"))
		c.draw_circle(top + Vector2(4.0 * s, 7.0 * s), 5.0 * s, Color("7a5a22"))


static func bamboo(c: CanvasItem, pos: Vector2, s: float = 1.0, t: float = 0.0) -> void :
	ell(c, pos, 26.0 * s, 7.0 * s, Color(0, 0, 0, 0.2), 12)
	for k in 5:
		var bx: = pos.x + (float(k) - 2.0) * 9.0 * s
		var h: = (105.0 + float(k % 3) * 22.0) * s
		var lean: = sin(t * 1.1 + float(k)) * 2.5 * s + (float(k) - 2.0) * 2.0 * s
		var top: = Vector2(bx + lean, pos.y - h)
		c.draw_line(Vector2(bx, pos.y), top, Color("6fa83a"), 4.5 * s)
		c.draw_line(Vector2(bx + 1.0, pos.y), top + Vector2(1.0, 0), Color("8fc653"), 1.6 * s)
		for n in 4:
			var u: = float(n + 1) / 5.0
			var np: = Vector2(bx + lean * u, pos.y - h * u)
			c.draw_line(np + Vector2(-3, 0), np + Vector2(3, 0), Color("4d7c28"), 1.5 * s)
		for l in 3:
			var dir: = -1.0 if l % 2 == 0 else 1.0
			ell(c, top + Vector2(dir * 10.0 * s, 4.0 * float(l) * s), 11.0 * s, 3.5 * s, Color("4fa23a"), 8)


static func banana(c: CanvasItem, pos: Vector2, s: float = 1.0, t: float = 0.0) -> void :
	ell(c, pos, 24.0 * s, 7.0 * s, Color(0, 0, 0, 0.2), 12)
	c.draw_line(pos, pos + Vector2(0, -50.0 * s), Color("7aa84a"), 7.0 * s)
	var base: = pos + Vector2(0, -48.0 * s)
	for k in 6:
		var a: = - PI + PI * float(k) / 5.0 + sin(t * 1.4 + float(k)) * 0.04
		var dir: = Vector2(cos(a), sin(a) * 0.65 + 0.12)
		var perp: = Vector2( - dir.y, dir.x)
		var l: = 56.0 * s
		var w: = 12.0 * s
		c.draw_colored_polygon(PackedVector2Array([base, base + dir * l * 0.5 + perp * w, base + dir * l, base + dir * l * 0.5 - perp * w]), Color("4aa046") if k % 2 == 0 else Color("3b8f3c"))
		c.draw_line(base, base + dir * l, Color("2f7a30"), 1.2)


static func bush(c: CanvasItem, pos: Vector2, s: float = 1.0, flowers: bool = false) -> void :
	ell(c, pos + Vector2(0, 2.0 * s), 22.0 * s, 6.0 * s, Color(0, 0, 0, 0.18), 10)
	ell(c, pos + Vector2(-9.0 * s, -8.0 * s), 12.0 * s, 10.0 * s, Color("2f8a3a"))
	ell(c, pos + Vector2(9.0 * s, -8.0 * s), 12.0 * s, 10.0 * s, Color("2f8a3a"))
	ell(c, pos + Vector2(0, -13.0 * s), 13.0 * s, 11.0 * s, Color("43a54a"))
	if flowers:
		for k in 4:
			c.draw_circle(pos + Vector2((float(k) - 1.5) * 7.0 * s, -10.0 * s - float(k % 2) * 6.0 * s), 2.2 * s, Color("ff7aa8") if k % 2 == 0 else Color("ffe066"))



static func rumah(c: CanvasItem, p: Vector2) -> void :
	ell(c, p + Vector2(0, 2), 120.0, 12.0, Color(0, 0, 0, 0.22), 18)
	rect(c, p, 1.0, -92.0, -82.0, 184.0, 82.0, Color("c9a26a"))
	for k in 11:
		c.draw_line(p + Vector2(-92, -78.0 + float(k) * 7.5), p + Vector2(92, -78.0 + float(k) * 7.5), Color("a98147"), 1.4)
	for k in 24:
		c.draw_line(p + Vector2(-90.0 + float(k) * 7.8, -82), p + Vector2(-90.0 + float(k) * 7.8, 0), Color("b58f56"), 1.0)
	rect(c, p, 1.0, -15.0, -58.0, 30.0, 58.0, Color("6b4423"))
	rect(c, p, 1.0, -12.0, -55.0, 24.0, 55.0, Color("85572d"))
	c.draw_circle(p + Vector2(8, -28), 2.0, Color("f1c40f"))
	for wx in [-68.0, 40.0]:
		rect(c, p, 1.0, wx, -64.0, 30.0, 32.0, Color("4a3220"))
		rect(c, p, 1.0, wx + 3.0, -61.0, 24.0, 26.0, Color("a9d6e5"))
		c.draw_line(p + Vector2(wx + 15, -61), p + Vector2(wx + 15, -35), Color("4a3220"), 2.0)
		c.draw_line(p + Vector2(wx + 3, -48), p + Vector2(wx + 27, -48), Color("4a3220"), 2.0)
	rect(c, p, 1.0, -104.0, -8.0, 208.0, 9.0, Color("8a5a2f"))
	rect(c, p, 1.0, -104.0, -8.0, 208.0, 2.5, Color("a87a44"))

	poly(c, p, 1.0, [[-122, -78], [122, -78], [80, -170], [-80, -170]], Color("3d2c1e"))
	for k in 8:
		var yy: = -84.0 - float(k) * 11.0
		var inset: = float(k) * 5.5
		c.draw_line(p + Vector2(-120.0 + inset, yy), p + Vector2(120.0 - inset, yy), Color("574130"), 2.0)
	rect(c, p, 1.0, -122.0, -80.0, 244.0, 6.0, Color("2a1d13"))
	c.draw_line(p + Vector2(-8, -176), p + Vector2(12, -154), Color("6b4423"), 3.0)
	c.draw_line(p + Vector2(8, -176), p + Vector2(-12, -154), Color("6b4423"), 3.0)
	bush(c, p + Vector2(-84, 2), 0.9, true)
	bush(c, p + Vector2(86, 2), 0.9, true)


static func leuit(c: CanvasItem, p: Vector2) -> void :
	ell(c, p + Vector2(0, 2), 64.0, 9.0, Color(0, 0, 0, 0.22), 14)
	for x in [-38.0, -14.0, 14.0, 38.0]:
		rect(c, p, 1.0, x - 4.0, -34.0, 8.0, 34.0, Color("6b4423"))
		ell(c, p + Vector2(x, -30.0), 11.0, 3.5, Color("8a5a2f"), 10)
	poly(c, p, 1.0, [[-46, -36], [46, -36], [54, -96], [-54, -96]], Color("d4b57a"))
	for k in 6:
		c.draw_line(p + Vector2(-50.0 + float(k) * 0.4, -42.0 - float(k) * 9.5), p + Vector2(50.0 - float(k) * 0.4, -42.0 - float(k) * 9.5), Color("b3935a"), 1.5)
	rect(c, p, 1.0, -10.0, -86.0, 20.0, 26.0, Color("6b4423"))
	poly(c, p, 1.0, [[-64, -92], [64, -92], [30, -150], [-30, -150]], Color("3d2c1e"))
	for k in 5:
		var yy: = -98.0 - float(k) * 10.5
		c.draw_line(p + Vector2(-62.0 + float(k) * 6.6, yy), p + Vector2(62.0 - float(k) * 6.6, yy), Color("5a4332"), 2.0)
	c.draw_line(p + Vector2(46, -60), p + Vector2(60, 0), Color("6b4423"), 3.0)
	c.draw_line(p + Vector2(60, -60), p + Vector2(74, 0), Color("6b4423"), 3.0)
	for k in 5:
		c.draw_line(p + Vector2(48.0 + float(k) * 2.5, -52.0 + float(k) * 11.0), p + Vector2(62.0 + float(k) * 2.5, -52.0 + float(k) * 11.0), Color("8a5a2f"), 2.0)


static func bale(c: CanvasItem, p: Vector2) -> void :
	ell(c, p + Vector2(0, 2), 118.0, 11.0, Color(0, 0, 0, 0.22), 18)
	rect(c, p, 1.0, -92.0, -100.0, 184.0, 70.0, Color("5b3a24"))
	rect(c, p, 1.0, -100.0, -30.0, 200.0, 30.0, Color("a0703a"))
	rect(c, p, 1.0, -100.0, -30.0, 200.0, 5.0, Color("c18a4d"))
	rect(c, p, 1.0, -28.0, -14.0, 56.0, 14.0, Color("8a5a2f"))
	rect(c, p, 1.0, -22.0, -9.0, 44.0, 3.0, Color("b57d44"))
	for x in [-92.0, -32.0, 24.0, 84.0]:
		rect(c, p, 1.0, x, -104.0, 9.0, 76.0, Color("7a4a24"))
		rect(c, p, 1.0, x + 6.0, -104.0, 3.0, 76.0, Color("5e3a1a"))
	poly(c, p, 1.0, [[-118, -98], [118, -98], [72, -158], [-72, -158]], Color("b8452a"))
	for k in 6:
		var yy: = -104.0 - float(k) * 9.0
		var inset: = float(k) * 7.5
		c.draw_line(p + Vector2(-116.0 + inset, yy), p + Vector2(116.0 - inset, yy), Color("8f321d"), 2.0)
	rect(c, p, 1.0, -118.0, -100.0, 236.0, 6.0, Color("7a2a18"))
	rect(c, p, 1.0, -75.0, -163.0, 150.0, 6.0, Color("5e2314"))
	ell(c, p + Vector2(104, -58), 6.0, 16.0, Color("8a5a2f"), 10)
	c.draw_line(p + Vector2(104, -76), p + Vector2(104, -100), Color("3a2a1e"), 1.5)


static func warung(c: CanvasItem, p: Vector2, up: int, t: float) -> void :
	ell(c, p + Vector2(0, 2), 150.0, 12.0, Color(0, 0, 0, 0.22), 18)
	rect(c, p, 1.0, -128.0, -96.0, 256.0, 96.0, Color("b98d55"))
	for k in 12:
		c.draw_line(p + Vector2(-128, -92.0 + float(k) * 8.0), p + Vector2(128, -92.0 + float(k) * 8.0), Color("9c733f"), 1.2)
	rect(c, p, 1.0, -118.0, -86.0, 236.0, 86.0, Color("5a3a22"))

	rect(c, p, 1.0, -112.0, -62.0, 224.0, 4.0, Color("8a5a2f"))
	rect(c, p, 1.0, -112.0, -34.0, 224.0, 4.0, Color("8a5a2f"))
	var goods: = [Color("e74c3c"), Color("f1c40f"), Color("3498db"), Color("2ecc71"), Color("e67e22"), Color("ecf0f1"), Color("9b59b6")]
	for k in 22:
		var gx: = -108.0 + float(k) * 10.0
		rect(c, p, 1.0, gx, -76.0, 7.0, 13.0, goods[(k * 3) % goods.size()])
		rect(c, p, 1.0, gx, -48.0, 7.0, 13.0, goods[(k * 5 + 2) % goods.size()])
	for k in 3:
		c.draw_circle(p + Vector2(-80.0 + float(k) * 14.0, -22.0), 8.0, Color("2f80ed"))
	for k in 2:
		ell(c, p + Vector2(60.0 + float(k) * 16.0, -20.0), 7.0, 11.0, Color("7fb23a"), 10)

	rect(c, p, 1.0, -158.0, -112.0, 66.0, 50.0, Color("b32727"))
	rect(c, p, 1.0, -158.0, -112.0, 66.0, 4.0, Color("d94a4a"))
	txt(c, p + Vector2(-125, -92), "WARUNG", 15, Color.WHITE, 1)
	rect(c, p, 1.0, -152.0, -84.0, 54.0, 20.0, Color("f4eadb"))
	txt(c, p + Vector2(-125, -69), "LEMBUR", 12, Color("6b3a1a"), 1)
	c.draw_line(p + Vector2(-158, -62), p + Vector2(-158, 0), Color("6b4423"), 4.0)
	c.draw_line(p + Vector2(-92, -62), p + Vector2(-92, 0), Color("6b4423"), 4.0)

	poly(c, p, 1.0, [[-150, -96], [150, -96], [118, -170], [-118, -170]], Color("c0502f"))
	for k in 7:
		var yy: = -102.0 - float(k) * 10.0
		var inset: = float(k) * 4.6
		c.draw_line(p + Vector2(-148.0 + inset, yy), p + Vector2(148.0 - inset, yy), Color("983a21"), 2.0)
	rect(c, p, 1.0, -150.0, -98.0, 300.0, 6.0, Color("7a2f1a"))

	if up >= 1:
		for k in 10:
			var x0: = -130.0 + float(k) * 26.0
			poly(c, p, 1.0, [[x0, -90], [x0 + 26.0, -90], [x0 + 22.0, -76], [x0 + 4.0, -76]], Color("ffffff") if k % 2 == 0 else Color("d94a4a"))
	if up >= 2:
		for x in [-100.0, -30.0, 40.0, 105.0]:
			c.draw_line(p + Vector2(x, -88), p + Vector2(x, -82), Color("3a2a1e"), 1.0)
			var glow: = 0.85 + 0.15 * sin(t * 3.0 + x)
			c.draw_circle(p + Vector2(x, -76), 11.0, Color(1.0, 0.85, 0.3, 0.22 * glow))
			c.draw_circle(p + Vector2(x, -76), 5.5, Color("ffd86b"))
		bush(c, p + Vector2(-128, 6), 0.9, true)
		bush(c, p + Vector2(128, 6), 0.9, true)
	if up >= 3:
		for x in [-146.0, 146.0]:
			c.draw_line(p + Vector2(x, -170), p + Vector2(x, -228), Color("6b4423"), 3.0)
			var wave: = sin(t * 3.0 + x) * 4.0
			poly(c, p, 1.0, [[x, -226], [x + (30.0 if x > 0 else -30.0), -216 + wave], [x, -206]], Color("e74c3c") if x > 0 else Color("f1c40f"))
		rect(c, p, 1.0, -60.0, -186.0, 120.0, 16.0, Color("d4a017"))
		txt(c, p + Vector2(0, -173), "SEREN TAUN", 12, Color("3b2410"), 1)

	rect(c, p, 1.0, -70.0, -34.0, 140.0, 34.0, Color("a05a2c"))
	rect(c, p, 1.0, -66.0, -30.0, 132.0, 24.0, Color(0.75, 0.9, 0.95, 0.75))
	for k in 12:
		rect(c, p, 1.0, -62.0 + float(k) * 10.5, -26.0, 7.0, 10.0, goods[(k * 2) % goods.size()])
	rect(c, p, 1.0, -74.0, -40.0, 148.0, 7.0, Color("c67a3a"))


static func pasar(c: CanvasItem, p: Vector2, t: float) -> void :
	ell(c, p + Vector2(0, 2), 120.0, 10.0, Color(0, 0, 0, 0.2), 16)
	var cols: = [[Color("e67e22"), Color("fdf2e0")], [Color("2f80ed"), Color("fdf2e0")]]
	for i in 2:
		var cx: = -60.0 + float(i) * 120.0
		var cc: Array = cols[i]
		for x in [-48.0, 48.0]:
			rect(c, p, 1.0, cx + x - 3.0, -100.0, 6.0, 100.0, Color("6b4423"))
		rect(c, p, 1.0, cx - 50.0, -88.0, 100.0, 40.0, Color("e6d3a8"))
		for k in 6:
			poly(c, p, 1.0, [[cx - 54.0 + float(k) * 18.0, -108], [cx - 36.0 + float(k) * 18.0, -108], [cx - 38.0 + float(k) * 18.0, -88], [cx - 52.0 + float(k) * 18.0, -88]], cc[k % 2])
		rect(c, p, 1.0, cx - 52.0, -30.0, 104.0, 30.0, Color("8a5a2f"))
		rect(c, p, 1.0, cx - 52.0, -32.0, 104.0, 5.0, Color("b57d44"))
		for k in 7:
			var fc: = [Color("e74c3c"), Color("f39c12"), Color("7bc043"), Color("f1c40f")]
			c.draw_circle(p + Vector2(cx - 40.0 + float(k) * 13.0, -36.0 - float(k % 2) * 3.0), 6.0, fc[(k + i) % 4])
		if i == 0:
			for k in 3:
				ell(c, p + Vector2(cx - 30.0 + float(k) * 22.0, -52.0), 9.0, 12.0, Color("b8860b"), 10)
		else:
			for k in 3:
				ell(c, p + Vector2(cx - 30.0 + float(k) * 22.0, -52.0), 9.0, 8.0, Color("3d9a40"), 10)
	c.draw_line(p + Vector2(-10, -100), p + Vector2(-10, -88), Color("3a2a1e"), 1.5)


static func saung(c: CanvasItem, p: Vector2) -> void :
	ell(c, p + Vector2(0, 2), 60.0, 8.0, Color(0, 0, 0, 0.2), 14)
	for x in [-40.0, 40.0]:
		rect(c, p, 1.0, x - 3.0, -46.0, 6.0, 46.0, Color("b08a4a"))
	rect(c, p, 1.0, -48.0, -24.0, 96.0, 6.0, Color("c9a560"))
	for k in 9:
		c.draw_line(p + Vector2(-46.0 + float(k) * 11.0, -24), p + Vector2(-46.0 + float(k) * 11.0, -18), Color("9c7a3c"), 1.2)
	poly(c, p, 1.0, [[-66, -48], [66, -48], [34, -96], [-34, -96]], Color("d1b259"))
	for k in 5:
		var yy: = -52.0 - float(k) * 9.0
		c.draw_line(p + Vector2(-64.0 + float(k) * 6.0, yy), p + Vector2(64.0 - float(k) * 6.0, yy), Color("a88a3a"), 2.0)
	rect(c, p, 1.0, -66.0, -50.0, 132.0, 4.0, Color("8f7430"))



static func rice(c: CanvasItem, r: Rect2, state: int, left: int, t: float, sway_on: bool) -> void :
	if state == 0:
		for k in 5:
			c.draw_line(Vector2(r.position.x + 20.0 + float(k) * 40.0, r.position.y + 40.0), Vector2(r.position.x + 36.0 + float(k) * 40.0, r.position.y + 40.0), Color("5b4a35"), 2.0)
		return
	var rows: = 5
	var cols: = 9
	var stems: = PackedVector2Array()
	var heads: = PackedVector2Array()
	var ripe: = state == 2
	var dens: = clampi(left, 1, 5)
	for rr in rows:
		for cc in cols:
			if ripe and (cc + rr * 2) % 5 >= dens:
				continue
			var bx: = r.position.x + 16.0 + float(cc) * (r.size.x - 32.0) / float(cols - 1)
			var by: = r.position.y + 30.0 + float(rr) * (r.size.y - 44.0) / float(rows - 1)
			var sw: = sin(t * 2.0 + bx * 0.05 + by * 0.07) * 2.5 if sway_on else 0.0
			var h: = 20.0 if ripe else 9.0
			for k in 3:
				var dx: = (float(k) - 1.0) * 4.0
				stems.append(Vector2(bx, by))
				var tip: = Vector2(bx + dx + sw + (3.0 if ripe else 0.0) * absf(dx) * 0.4, by - h + absf(dx) * 0.6)
				stems.append(tip)
				heads.append(tip)
				heads.append(tip + Vector2(2.0 if ripe else 0.0, 4.0 if ripe else -3.0))
	if ripe:
		c.draw_multiline(stems, Color("a9a43a"), 2.0)
		c.draw_multiline(heads, Color("f2c230"), 3.5)
	else:
		c.draw_multiline(stems, Color("4fa84a"), 2.0)



static func mountain(c: CanvasItem, w: float, base_y: float, amp: float, col: Color, seed_off: float) -> void :
	var pts: = PackedVector2Array()
	var x: = 0.0
	while x <= w + 40.0:
		var y: = base_y - amp * (0.55 + 0.3 * sin(x * 0.0042 + seed_off) + 0.15 * sin(x * 0.011 + seed_off * 2.3))
		pts.append(Vector2(x, y))
		x += 40.0
	pts.append(Vector2(w + 40.0, base_y + 4.0))
	pts.append(Vector2(0, base_y + 4.0))
	c.draw_colored_polygon(pts, col)


static func cloud(c: CanvasItem, p: Vector2, s: float, col: Color = Color(1, 1, 1, 0.85)) -> void :
	ell(c, p, 40.0 * s, 14.0 * s, col, 14)
	ell(c, p + Vector2(-26.0 * s, 4.0 * s), 26.0 * s, 11.0 * s, col, 14)
	ell(c, p + Vector2(28.0 * s, 5.0 * s), 28.0 * s, 11.0 * s, col, 14)
	ell(c, p + Vector2(4.0 * s, -10.0 * s), 24.0 * s, 12.0 * s, col, 14)


static func sky(c: CanvasItem, rect_: Rect2, top: Color, bottom: Color) -> void :
	var r: = rect_
	c.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([top, top, bottom, bottom]))


static func title_scene(c: CanvasItem, size: Vector2, t: float) -> void :
	sky(c, Rect2(Vector2.ZERO, size), Color("6fb3e8"), Color("ffe2a8"))

	var sun: = Vector2(size.x * 0.74, size.y * 0.36)
	for k in 14:
		var a: = TAU * float(k) / 14.0 + t * 0.06
		c.draw_line(sun + Vector2(cos(a), sin(a)) * 96.0, sun + Vector2(cos(a), sin(a)) * 170.0, Color(1, 0.95, 0.6, 0.25), 6.0)
	c.draw_circle(sun, 120.0, Color(1, 0.95, 0.65, 0.18))
	c.draw_circle(sun, 84.0, Color(1, 0.93, 0.55, 0.5))
	c.draw_circle(sun, 62.0, Color("fff3b0"))

	for k in 5:
		var cx: = fmod(float(k) * 330.0 + t * (6.0 + float(k) * 2.0), size.x + 300.0) - 150.0
		cloud(c, Vector2(cx, 70.0 + float(k % 3) * 55.0), 1.0 + float(k % 2) * 0.4)

	mountain(c, size.x, size.y * 0.58, 210.0, Color("7fb0b5"), 0.4)
	mountain(c, size.x, size.y * 0.62, 170.0, Color("5f9a6e"), 2.1)
	mountain(c, size.x, size.y * 0.67, 120.0, Color("3f8453"), 4.2)

	for k in 4:
		var bx: = fmod(t * 36.0 + float(k) * 190.0, size.x + 100.0) - 50.0
		var by: = 140.0 + float(k) * 26.0 + sin(t * 2.0 + float(k)) * 8.0
		var fl: = sin(t * 9.0 + float(k)) * 5.0
		c.draw_polyline(PackedVector2Array([Vector2(bx - 9, by - fl), Vector2(bx, by), Vector2(bx + 9, by - fl)]), Color("3a3a4a"), 2.0)

	var layers: = 6
	for k in layers:
		var y0: = size.y * 0.66 + float(k) * size.y * 0.062
		var pts: = PackedVector2Array()
		var x: = 0.0
		while x <= size.x + 30.0:
			pts.append(Vector2(x, y0 + sin(x * 0.006 + float(k) * 1.7) * (14.0 + float(k) * 3.0)))
			x += 30.0
		pts.append(Vector2(size.x + 30.0, size.y + 80.0))
		pts.append(Vector2(0, size.y + 80.0))
		var g: = Color("6cc04a").lerp(Color("2f8f3a"), float(k % 2) * 0.55 + float(k) * 0.05)
		c.draw_colored_polygon(pts, g)
		c.draw_polyline(PackedVector2Array(pts.slice(0, pts.size() - 2)), Color("a97c4a"), 4.0)
		for s in 10:
			var sx: = fmod(float(s) * 173.0 + float(k) * 61.0 + t * 4.0, size.x)
			c.draw_line(Vector2(sx, y0 + 18.0 + float(k) * 3.0), Vector2(sx + 26.0, y0 + 18.0 + float(k) * 3.0), Color(1, 1, 1, 0.12), 2.0)

	palm(c, Vector2(size.x * 0.93, size.y * 0.86), 1.5, t)
	palm(c, Vector2(size.x * 0.86, size.y * 0.78), 1.1, t + 1.0)
	c.draw_set_transform(Vector2(size.x * 0.64, size.y * 0.78), 0.0, Vector2(1.6, 1.6))
	saung(c, Vector2.ZERO)
	c.draw_set_transform(Vector2(size.x * 0.52, size.y * 0.74), 0.0, Vector2(1.1, 1.1))
	leuit(c, Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	person(c, Vector2(size.x * 0.58, size.y * 0.9), "player", 1.7, -1.0, t)
	banana(c, Vector2(size.x * 0.99, size.y * 0.98), 2.0, t)
	bamboo(c, Vector2(size.x * 0.97, size.y * 0.7), 1.3, t)
