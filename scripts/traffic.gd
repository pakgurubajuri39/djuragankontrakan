extends Node3D
## Lalu lintas jalan raya dengan lampu lalu lintas di perempatan.

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")
const Human = preload("res://scripts/human.gd")

const KINDS: Dictionary = {
	"motor": {"w": 36, "vmax": 7.5, "len": 1.9},
	"mobil": {"w": 26, "vmax": 6.5, "len": 4.0},
	"angkot": {"w": 16, "vmax": 5.5, "len": 4.4},
	"becak": {"w": 6, "vmax": 2.6, "len": 3.0},
}
const CYCLE: float = 30.0
const STOP: float = 4.4
const LANE: float = 1.5

var south_limit: float = 62.0
var vehicles: Array = []
var active: bool = true
var _timer: float = 1.0
var _t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _mat_ew: StandardMaterial3D
var _mat_ns: StandardMaterial3D


func setup(scene: Node3D) -> void:
	_rng.randomize()
	_mat_ew = _lamp_mat()
	_mat_ns = _lamp_mat()
	var k: Kit = Kit.new()
	for c in [Vector3(4.8, 0, -4.8), Vector3(-4.8, 0, 4.8)]:
		_pole(k, c, _mat_ew)
	for c in [Vector3(-4.8, 0, -4.8), Vector3(4.8, 0, 4.8)]:
		_pole(k, c, _mat_ns)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = k.build()
	add_child(mi)


func _lamp_mat() -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.emission_enabled = true
	m.albedo_color = Color("3fbf63")
	m.emission = Color("3fbf63")
	m.emission_energy_multiplier = 2.0
	return m


func _pole(k: Kit, c: Vector3, lamp: Material) -> void:
	k.cyl(Mats.solid(Color("3a3f48"), 0.5, 0.5), c + Vector3(0, 1.6, 0), 0.07, 0.09, 3.2, Color.WHITE, 6)
	k.box(Mats.solid(Color("23272e"), 0.6), c + Vector3(0, 3.4, 0), Vector3(0.4, 0.5, 0.4))
	k.sph(lamp, c + Vector3(0, 3.4, 0), Vector3(0.17, 0.17, 0.17), Color.WHITE, 8, 5)


# 0 hijau, 1 kuning, 2 merah
func light_state(axis: int) -> int:
	var c: float = fmod(_t, CYCLE)
	if axis == 0:
		if c < 12.0:
			return 0
		return 1 if c < 14.0 else 2
	if c < 15.0:
		return 2
	if c < 27.0:
		return 0
	return 1 if c < 29.0 else 2


func _col(s: int) -> Color:
	return [Color("3fbf63"), Color("ffd23f"), Color("ff3b30")][s]


func clear() -> void:
	for v in vehicles:
		(v["n"] as Node).queue_free()
	vehicles = []


func _process(delta: float) -> void:
	if not active:
		return
	_t += delta
	for a in 2:
		var m: StandardMaterial3D = _mat_ew if a == 0 else _mat_ns
		var c: Color = _col(light_state(a))
		m.albedo_color = c
		m.emission = c
	_timer -= delta
	var cap: int = 8 if G.lite else 14
	if _timer <= 0.0 and vehicles.size() < cap:
		_spawn()
		_timer = _rng.randf_range(1.2, 3.2)
	var slow: float = 0.8 if G.is_raining() else 1.0
	for i in range(vehicles.size() - 1, -1, -1):
		var v: Dictionary = vehicles[i]
		var dir: float = v["dir"]
		var pos: float = v["pos"]
		var target: float = float(v["vmax"]) * slow
		for o in vehicles:
			if o == v or o["axis"] != v["axis"] or o["dir"] != dir:
				continue
			var gap: float = ((float(o["pos"]) - pos) * dir) - (float(o["len"]) + float(v["len"])) * 0.5
			if gap > -0.5 and gap < 2.5 + float(v["v"]) * 0.8:
				target = minf(target, float(o["v"]) if gap > 1.0 else 0.0)
		var front: float = (pos + dir * float(v["len"]) * 0.5) * dir
		var d: float = -STOP - front
		if d > -0.2 and d < 3.5 + float(v["v"]) * 0.9:
			var st: int = light_state(int(v["axis"]))
			if st == 2 or (st == 1 and d > 1.8):
				target = 0.0
		var cur: float = v["v"]
		cur = move_toward(cur, target, (4.0 if target > cur else 10.0) * delta)
		v["v"] = cur
		pos += dir * cur * delta
		v["pos"] = pos
		var n: Node3D = v["n"]
		if int(v["axis"]) == 0:
			n.position = Vector3(pos, 0.0, float(v["lane"]))
		else:
			n.position = Vector3(float(v["lane"]), 0.0, pos)
		for h in v["humans"]:
			(h as Node3D).call("animate", delta, false)
		var out: bool = false
		if int(v["axis"]) == 0:
			out = absf(pos) > 66.0
		else:
			out = (dir > 0.0 and pos > south_limit) or (dir < 0.0 and pos < -64.0)
		if out:
			n.queue_free()
			vehicles.remove_at(i)


func _pick_kind() -> String:
	var total: int = 0
	for k in KINDS.keys():
		total += int(KINDS[k]["w"])
	var r: int = _rng.randi() % total
	for k in KINDS.keys():
		r -= int(KINDS[k]["w"])
		if r < 0:
			return String(k)
	return "motor"


func _spawn() -> void:
	var axis: int = 0 if _rng.randf() < 0.55 else 1
	var dir: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var kind: String = _pick_kind()
	var start: float
	if axis == 0:
		start = -64.0 * dir
	else:
		start = -62.0 if dir > 0.0 else south_limit
	for o in vehicles:
		if o["axis"] == axis and o["dir"] == dir and absf(float(o["pos"]) - start) < 9.0:
			return
	var lane: float
	var rot: float
	if axis == 0:
		lane = -LANE if dir > 0.0 else LANE
		rot = 0.0 if dir > 0.0 else PI
	else:
		lane = LANE if dir > 0.0 else -LANE
		rot = -PI / 2.0 if dir > 0.0 else PI / 2.0
	var node: Node3D = Node3D.new()
	var humans: Array = []
	_model(kind, node, humans)
	node.rotation.y = rot
	add_child(node)
	var info: Dictionary = KINDS[kind]
	vehicles.append({"n": node, "axis": axis, "dir": dir, "pos": start, "lane": lane, "v": float(info["vmax"]) * 0.6,
		"vmax": float(info["vmax"]) * _rng.randf_range(0.85, 1.05), "len": float(info["len"]), "humans": humans})


func _wheel(k: Kit, c: Vector3, r: float, w: float) -> void:
	k.cyl(Mats.solid(Color("1a1a1a"), 0.9), c, r, r, w, Color.WHITE, 12, Basis(Vector3.RIGHT, PI / 2.0))
	k.cyl(Mats.solid(Color("b0b0b0"), 0.4, 0.6), c + Vector3(0, 0, signf(c.z) * w * 0.52), r * 0.45, r * 0.45, 0.02, Color.WHITE, 8, Basis(Vector3.RIGHT, PI / 2.0))


func _add_human(parent: Node3D, humans: Array, kind: String, pos: Vector3, sit: bool, yaw: float = PI / 2.0) -> void:
	var h: Human = Human.new()
	h.setup(kind)
	h.position = pos
	h.rotation.y = yaw
	parent.add_child(h)
	if sit:
		h.sit(true)
	humans.append(h)


func _model(kind: String, parent: Node3D, humans: Array) -> void:
	var k: Kit = Kit.new()
	var cols: Array = [Color("c0392b"), Color("2c3e50"), Color("ecf0f1"), Color("7f8c8d"), Color("2980b9"), Color("f1c40f"), Color("1e1e24")]
	var col: Color = cols[_rng.randi() % cols.size()]
	var glass: Material = Mats.solid(Color(0.15, 0.2, 0.25, 0.85), 0.1)
	var body: Material = Mats.solid(col, 0.4, 0.3)
	var black: Material = Mats.solid(Color("151515"), 0.8)
	match kind:
		"motor":
			_wheel(k, Vector3(0.7, 0.3, 0), 0.3, 0.12)
			_wheel(k, Vector3(-0.7, 0.3, 0), 0.3, 0.14)
			k.box(body, Vector3(0.25, 0.62, 0), Vector3(1.1, 0.2, 0.2), Color.WHITE, Basis(Vector3.BACK, 0.2))
			k.box(body, Vector3(0.35, 0.78, 0), Vector3(0.55, 0.32, 0.34))
			k.box(black, Vector3(-0.25, 0.8, 0), Vector3(0.7, 0.12, 0.28))
			k.cyl(black, Vector3(0.66, 0.65, 0), 0.03, 0.03, 0.8, Color.WHITE, 6, Basis(Vector3.BACK, -0.3))
			k.box(black, Vector3(0.58, 1.08, 0), Vector3(0.06, 0.06, 0.7))
			k.sph(Mats.glow(Color("fff4c0"), 2.0), Vector3(0.78, 0.9, 0), Vector3(0.07, 0.07, 0.1), Color.WHITE, 8, 4)
			if not G.lite:
				_add_human(parent, humans, "ojol" if _rng.randf() < 0.5 else "mang", Vector3(-0.2, -0.1, 0), true)
		"mobil":
			for sx in [-1.2, 1.2]:
				for sz in [-0.85, 0.85]:
					_wheel(k, Vector3(sx, 0.34, sz), 0.34, 0.24)
			k.box(body, Vector3(0, 0.72, 0), Vector3(4.0, 0.7, 1.7))
			k.box(body, Vector3(1.4, 0.95, 0), Vector3(1.1, 0.12, 1.6), Color.WHITE, Basis(Vector3.BACK, -0.2))
			k.box(glass, Vector3(-0.2, 1.3, 0), Vector3(2.1, 0.62, 1.52))
			k.box(body, Vector3(-0.2, 1.66, 0), Vector3(2.2, 0.08, 1.6))
			for sz in [-0.6, 0.6]:
				k.box(Mats.glow(Color("fff4c0"), 2.0), Vector3(2.0, 0.82, sz), Vector3(0.05, 0.16, 0.3))
				k.box(Mats.glow(Color("ff3030"), 1.2), Vector3(-2.0, 0.82, sz), Vector3(0.05, 0.16, 0.3))
		"angkot":
			for sx in [-1.4, 1.4]:
				for sz in [-0.9, 0.9]:
					_wheel(k, Vector3(sx, 0.36, sz), 0.36, 0.24)
			var green: Material = Mats.solid(Color("2fa84f"), 0.4, 0.2)
			k.box(green, Vector3(0, 1.15, 0), Vector3(4.4, 1.5, 1.8))
			k.box(Mats.solid(Color("f4f4f4"), 0.5), Vector3(0, 0.82, 0), Vector3(4.42, 0.2, 1.82))
			k.box(glass, Vector3(-0.3, 1.5, 0), Vector3(3.4, 0.55, 1.84))
			k.box(glass, Vector3(2.05, 1.35, 0), Vector3(0.1, 0.6, 1.5))
			k.box(Mats.solid(Color("f4f4f4"), 0.5), Vector3(0, 1.93, 0), Vector3(4.2, 0.1, 1.7))
			for sz in [-0.65, 0.65]:
				k.box(Mats.glow(Color("fff4c0"), 2.0), Vector3(2.2, 0.8, sz), Vector3(0.05, 0.16, 0.3))
		"becak":
			for sz in [-0.58, 0.58]:
				_wheel(k, Vector3(1.0, 0.32, sz), 0.32, 0.08)
			_wheel(k, Vector3(-0.95, 0.36, 0), 0.36, 0.08)
			k.box(Mats.solid(Color("c0392b"), 0.5), Vector3(0.95, 0.62, 0), Vector3(1.0, 0.14, 1.0))
			k.box(Mats.solid(Color("c0392b"), 0.5), Vector3(0.5, 0.95, 0), Vector3(0.1, 0.6, 0.95))
			k.box(Mats.solid(Color("f1c40f"), 0.6), Vector3(1.1, 1.45, 0), Vector3(1.6, 0.06, 1.25), Color.WHITE, Basis(Vector3.BACK, -0.25))
			k.box(Mats.solid(Color("555555"), 0.5, 0.5), Vector3(-0.5, 0.65, 0), Vector3(1.0, 0.05, 0.05))
			k.box(black, Vector3(-0.72, 0.92, 0), Vector3(0.3, 0.08, 0.2))
			if not G.lite:
				_add_human(parent, humans, "mang", Vector3(-0.68, 0.0, 0), true)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = k.build()
	parent.add_child(mi)
