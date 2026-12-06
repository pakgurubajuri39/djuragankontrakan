extends Node3D
## Interior 3D satu unit kontrakan untuk fitur "Hias Kontrakan". Furnitur prosedural gaya meshkit.

signal cell_tapped(cx: int, cz: int)
signal item_tapped(index: int)

const Mats = preload("res://scripts/mats.gd")
const Kit = preload("res://scripts/meshkit.gd")

const GW: int = 6
const GD: int = 5

# w, d dalam sel (1 sel = 1 m)
const CATALOG: Array = [
	{"id": "kasur", "name": "Kasur", "w": 2, "d": 2, "cost": 800000},
	{"id": "lemari", "name": "Lemari", "w": 1, "d": 1, "cost": 600000},
	{"id": "meja", "name": "Meja Belajar", "w": 2, "d": 1, "cost": 500000},
	{"id": "kursi", "name": "Kursi", "w": 1, "d": 1, "cost": 200000},
	{"id": "tv", "name": "TV & Rak", "w": 2, "d": 1, "cost": 1500000},
	{"id": "kulkas", "name": "Kulkas", "w": 1, "d": 1, "cost": 1800000},
	{"id": "ac", "name": "Kipas Angin", "w": 1, "d": 1, "cost": 350000},
	{"id": "karpet", "name": "Karpet", "w": 2, "d": 2, "cost": 300000},
	{"id": "tanaman", "name": "Tanaman", "w": 1, "d": 1, "cost": 150000},
	{"id": "lampu", "name": "Lampu Berdiri", "w": 1, "d": 1, "cost": 250000},
	{"id": "kompor", "name": "Kompor & Rak", "w": 2, "d": 1, "cost": 700000},
	{"id": "sofa", "name": "Sofa Kecil", "w": 2, "d": 1, "cost": 1200000},
]
const WALL_COLORS: Array = [Color("f3e6c4"), Color("cfe8f5"), Color("f5d0d8"), Color("d4ecd0"), Color("f7e08a")]
const FLOOR_COLORS: Array = [Color("cfc3ae"), Color("f0cfa4"), Color("aeb8c2"), Color("ddd6ca"), Color("d3ab7c")]

var plot_id: String = ""
var unit: int = 0
var data: Dictionary = {}
var selected: int = -1
var _cam: Camera3D
var _shell: MeshInstance3D
var _items: MeshInstance3D
var _sel: MeshInstance3D
var _cursor: MeshInstance3D
var cursor_cell: Vector2i = Vector2i(2, 2)
var _env: WorldEnvironment
var _light: DirectionalLight3D


static func catalog_def(id: String) -> Dictionary:
	for c in CATALOG:
		if String(c["id"]) == id:
			return c
	return {}


func setup(pid: String, u: int) -> void:
	plot_id = pid
	unit = u
	data = G.unit_decor(pid, u).duplicate(true)


func _ready() -> void:
	_light = DirectionalLight3D.new()
	_light.rotation_degrees = Vector3(-52, 35, 0)
	_light.light_energy = 0.42
	_light.shadow_enabled = not G.lite
	add_child(_light)
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("bfe3f5")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff4e0")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_env = WorldEnvironment.new()
	_env.environment = env
	add_child(_env)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.size = 10.5
	get_viewport().size_changed.connect(_fit_cam)
	_cam.near = 0.5
	_cam.far = 80.0
	add_child(_cam)
	_fit_cam()
	var tgt: Vector3 = Vector3(GW * 0.5, 0.6, GD * 0.5)
	var yaw: float = deg_to_rad(45.0)
	var pitch: float = deg_to_rad(34.0)
	var off: Vector3 = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * 22.0
	_cam.current = true
	_cam.look_at_from_position(tgt + off, tgt, Vector3.UP)
	_shell = MeshInstance3D.new()
	add_child(_shell)
	_items = MeshInstance3D.new()
	add_child(_items)
	_sel = MeshInstance3D.new()
	add_child(_sel)
	_cursor = MeshInstance3D.new()
	var k: Kit = Kit.new()
	k.box(Mats.glow(Color("ffd23f"), 1.2), Vector3(0.5, 0.04, 0.5), Vector3(0.96, 0.04, 0.96))
	_cursor.mesh = k.build()
	add_child(_cursor)
	rebuild()


func _fit_cam() -> void:
	if _cam == null:
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x > vs.y:
		_cam.keep_aspect = Camera3D.KEEP_HEIGHT
		_cam.size = 10.5 * 1280.0 / 720.0
	else:
		_cam.keep_aspect = Camera3D.KEEP_WIDTH
		_cam.size = 10.5


func _exit_tree() -> void:
	pass


func rebuild() -> void:
	_build_shell()
	_build_items()
	_cursor.position = Vector3(float(cursor_cell.x), 0.02, float(cursor_cell.y))


func _build_shell() -> void:
	var k: Kit = Kit.new()
	var wc: Color = WALL_COLORS[int(data.get("wall", 0)) % WALL_COLORS.size()]
	var fc: Color = FLOOR_COLORS[int(data.get("floor", 0)) % FLOOR_COLORS.size()]
	var wall: Material = Mats.solid(wc, 0.95)
	var fl: Material = Mats.tex("wood", 2.0, fc) if (int(data.get("floor", 0)) == 1 or int(data.get("floor", 0)) == 4) else Mats.solid(fc, 0.6)
	var h: float = 3.0
	k.box(fl, Vector3(GW * 0.5, -0.06, GD * 0.5), Vector3(GW + 0.4, 0.12, GD + 0.4))
	# dua dinding belakang (x=0 dan z=0 terlihat dari kamera yang menghadap sudut itu)
	k.box(wall, Vector3(-0.1, h * 0.5, GD * 0.5), Vector3(0.2, h, GD + 0.4))
	k.box(wall, Vector3(GW * 0.5, h * 0.5, -0.1), Vector3(GW + 0.4, h, 0.2))
	var trim: Material = Mats.solid(wc.darkened(0.15), 0.8)
	k.box(trim, Vector3(0.04, 0.1, GD * 0.5), Vector3(0.1, 0.2, GD))
	k.box(trim, Vector3(GW * 0.5, 0.1, 0.04), Vector3(GW, 0.2, 0.1))
	# jendela di dinding z=0
	var glass: Material = Mats.solid(Color(0.45, 0.68, 0.85, 1.0), 0.1)
	k.box(Mats.solid(Color("f6f6f2"), 0.7), Vector3(2.0, 1.7, 0.02), Vector3(1.5, 1.3, 0.12))
	k.box(glass, Vector3(2.0, 1.7, 0.05), Vector3(1.3, 1.1, 0.06))
	# pintu di dinding x=0
	k.box(Mats.solid(Color("4a3220"), 0.8), Vector3(0.0, 1.05, 3.9), Vector3(0.12, 2.1, 1.0))
	k.box(Mats.solid(Color("85572d"), 0.7), Vector3(0.05, 1.05, 3.9), Vector3(0.06, 1.95, 0.85))
	# lantai tepi
	_shell.mesh = k.build()


func _footprint(it: Dictionary) -> Vector2i:
	var d: Dictionary = catalog_def(String(it["id"]))
	var w: int = int(d["w"])
	var dd: int = int(d["d"])
	if int(it["rot"]) % 2 == 1:
		return Vector2i(dd, w)
	return Vector2i(w, dd)


func _build_items() -> void:
	var k: Kit = Kit.new()
	var items: Array = data.get("items", [])
	for i in items.size():
		var it: Dictionary = items[i]
		_furniture(k, it)
	_items.mesh = k.build()
	# kotak seleksi
	var ks: Kit = Kit.new()
	if selected >= 0 and selected < items.size():
		var it2: Dictionary = items[selected]
		var fp: Vector2i = _footprint(it2)
		ks.box(Mats.glow(Color("3fbf63"), 1.3), Vector3(float(it2["x"]) + float(fp.x) * 0.5, 0.05, float(it2["z"]) + float(fp.y) * 0.5), Vector3(float(fp.x), 0.05, float(fp.y)))
	_sel.mesh = ks.build()


func can_place(id: String, x: int, z: int, rot: int, ignore: int = -1) -> bool:
	var d: Dictionary = catalog_def(id)
	var w: int = int(d["w"])
	var dd: int = int(d["d"])
	if rot % 2 == 1:
		var tmp: int = w
		w = dd
		dd = tmp
	if x < 0 or z < 0 or x + w > GW or z + dd > GD:
		return false
	var items: Array = data.get("items", [])
	for i in items.size():
		if i == ignore:
			continue
		var it: Dictionary = items[i]
		# karpet boleh ditumpuk furnitur
		if String(it["id"]) == "karpet" or id == "karpet":
			if String(it["id"]) == id:
				pass
			else:
				continue
		var fp: Vector2i = _footprint(it)
		if x < int(it["x"]) + fp.x and x + w > int(it["x"]) and z < int(it["z"]) + fp.y and z + dd > int(it["z"]):
			return false
	return true


func add_item(id: String, x: int, z: int, rot: int = 0) -> bool:
	if not can_place(id, x, z, rot):
		return false
	var items: Array = data.get("items", [])
	items.append({"id": id, "x": x, "z": z, "rot": rot})
	data["items"] = items
	selected = items.size() - 1
	rebuild()
	return true


func remove_selected() -> void:
	var items: Array = data.get("items", [])
	if selected >= 0 and selected < items.size():
		items.remove_at(selected)
		selected = -1
		rebuild()


func rotate_selected() -> bool:
	var items: Array = data.get("items", [])
	if selected < 0 or selected >= items.size():
		return false
	var it: Dictionary = items[selected]
	var nr: int = (int(it["rot"]) + 1) % 4
	if can_place(String(it["id"]), int(it["x"]), int(it["z"]), nr, selected):
		it["rot"] = nr
		rebuild()
		return true
	return false


func move_selected_to(x: int, z: int) -> bool:
	var items: Array = data.get("items", [])
	if selected < 0 or selected >= items.size():
		return false
	var it: Dictionary = items[selected]
	if can_place(String(it["id"]), x, z, int(it["rot"]), selected):
		it["x"] = x
		it["z"] = z
		rebuild()
		return true
	return false


func set_wall(i: int) -> void:
	data["wall"] = i
	rebuild()


func set_floor(i: int) -> void:
	data["floor"] = i
	rebuild()


func commit() -> void:
	G.set_unit_decor(plot_id, unit, data)


func item_at(x: int, z: int) -> int:
	var items: Array = data.get("items", [])
	for i in range(items.size() - 1, -1, -1):
		var it: Dictionary = items[i]
		var fp: Vector2i = _footprint(it)
		if x >= int(it["x"]) and x < int(it["x"]) + fp.x and z >= int(it["z"]) and z < int(it["z"]) + fp.y:
			if String(it["id"]) == "karpet":
				continue
			return i
	for i in range(items.size() - 1, -1, -1):
		var it2: Dictionary = items[i]
		var fp2: Vector2i = _footprint(it2)
		if x >= int(it2["x"]) and x < int(it2["x"]) + fp2.x and z >= int(it2["z"]) and z < int(it2["z"]) + fp2.y:
			return i
	return -1


func _unhandled_input(event: InputEvent) -> void:
	var pos: Vector2 = Vector2.INF
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION:
			pos = mb.position
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			pos = st.position
	if pos == Vector2.INF:
		return
	var o: Vector3 = _cam.project_ray_origin(pos)
	var n: Vector3 = _cam.project_ray_normal(pos)
	if absf(n.y) < 0.001:
		return
	var t: float = (0.4 - o.y) / n.y
	var hit: Vector3 = o + n * t
	var cx: int = int(floor(hit.x))
	var cz: int = int(floor(hit.z))
	if cx < 0 or cz < 0 or cx >= GW or cz >= GD:
		return
	var idx: int = item_at(cx, cz)
	if idx >= 0:
		selected = idx
		rebuild()
		item_tapped.emit(idx)
	else:
		if selected >= 0:
			move_selected_to(cx, cz)
		else:
			cursor_cell = Vector2i(cx, cz)
			rebuild()
		cell_tapped.emit(cx, cz)


# ------------------------------------------------------------ Furnitur
func _furniture(k: Kit, it: Dictionary) -> void:
	var id: String = String(it["id"])
	var fp: Vector2i = _footprint(it)
	var rot: int = int(it["rot"])
	var base: Vector3 = Vector3(float(it["x"]) + float(fp.x) * 0.5, 0.0, float(it["z"]) + float(fp.y) * 0.5)
	var b: Basis = Basis(Vector3.UP, -float(rot) * PI * 0.5)
	var wood: Material = Mats.tex("wood", 1.3)
	var dark: Material = Mats.solid(Color("2f3640"), 0.6)
	match id:
		"kasur":
			k.box(wood, base + b * Vector3(0, 0.22, 0), Vector3(1.8, 0.3, 1.9), Color.WHITE, b)
			k.box(Mats.solid(Color("8fc6ee"), 0.9), base + b * Vector3(0, 0.46, 0.1), Vector3(1.7, 0.2, 1.6), Color.WHITE, b)
			k.box(Mats.solid(Color("ffffff"), 0.9), base + b * Vector3(0, 0.62, -0.7), Vector3(1.2, 0.16, 0.4), Color.WHITE, b)
			k.box(wood, base + b * Vector3(0, 0.75, -0.95), Vector3(1.8, 0.7, 0.08), Color.WHITE, b)
		"lemari":
			k.box(wood, base + b * Vector3(0, 0.95, 0), Vector3(0.9, 1.9, 0.6), Color.WHITE, b)
			k.box(Mats.solid(Color("3b2410"), 0.7), base + b * Vector3(0, 0.95, 0.31), Vector3(0.04, 1.7, 0.02), Color.WHITE, b)
		"meja":
			k.box(wood, base + b * Vector3(0, 0.72, 0), Vector3(1.8, 0.07, 0.8), Color.WHITE, b)
			for sx in [-0.8, 0.8]:
				k.box(wood, base + b * Vector3(sx, 0.36, 0), Vector3(0.07, 0.72, 0.7), Color.WHITE, b)
			k.box(Mats.solid(Color("ffd23f"), 0.7), base + b * Vector3(-0.5, 0.82, 0), Vector3(0.3, 0.12, 0.4), Color.WHITE, b)
		"kursi":
			k.box(wood, base + b * Vector3(0, 0.45, 0), Vector3(0.5, 0.06, 0.5), Color.WHITE, b)
			k.box(wood, base + b * Vector3(0, 0.8, -0.22), Vector3(0.5, 0.7, 0.06), Color.WHITE, b)
			for sx in [-0.2, 0.2]:
				for sz in [-0.2, 0.2]:
					k.box(wood, base + b * Vector3(sx, 0.22, sz), Vector3(0.05, 0.44, 0.05), Color.WHITE, b)
		"tv":
			k.box(wood, base + b * Vector3(0, 0.3, 0), Vector3(1.8, 0.6, 0.6), Color.WHITE, b)
			k.box(dark, base + b * Vector3(0, 1.0, 0), Vector3(1.4, 0.8, 0.08), Color.WHITE, b)
			k.box(Mats.glow(Color("5aa9ff"), 0.6), base + b * Vector3(0, 1.0, 0.05), Vector3(1.3, 0.7, 0.02), Color.WHITE, b)
		"kulkas":
			k.box(Mats.solid(Color("e8eef2"), 0.3, 0.3), base + b * Vector3(0, 0.8, 0), Vector3(0.8, 1.6, 0.7), Color.WHITE, b)
			k.box(Mats.solid(Color("9aa4ad"), 0.4, 0.5), base + b * Vector3(0.3, 1.0, 0.36), Vector3(0.04, 0.5, 0.03), Color.WHITE, b)
		"ac":
			k.cyl(dark, base + b * Vector3(0, 0.45, 0), 0.22, 0.28, 0.05, Color.WHITE, 12)
			k.cyl(Mats.solid(Color("8a95a0"), 0.5, 0.5), base + b * Vector3(0, 0.25, 0), 0.04, 0.04, 0.5, Color.WHITE, 6)
			k.cyl(Mats.solid(Color("dbe6ee"), 0.5), base + b * Vector3(0, 0.9, 0), 0.32, 0.32, 0.06, Color.WHITE, 14, Basis(Vector3.RIGHT, PI / 2.0))
		"karpet":
			k.box(Mats.solid(Color("e8553d"), 0.95), base + Vector3(0, 0.02, 0), Vector3(float(fp.x) - 0.2, 0.03, float(fp.y) - 0.2))
			k.box(Mats.solid(Color("ffd23f"), 0.95), base + Vector3(0, 0.04, 0), Vector3(float(fp.x) - 0.6, 0.03, float(fp.y) - 0.6))
		"tanaman":
			k.cyl(Mats.solid(Color("a0522d"), 0.8), base + Vector3(0, 0.2, 0), 0.2, 0.15, 0.4, Color.WHITE, 8)
			k.sph(Mats.leaf(), base + Vector3(0, 0.65, 0), Vector3(0.34, 0.36, 0.34), Color("3f9a42"), 8, 5)
			k.sph(Mats.leaf(), base + Vector3(0.1, 0.9, 0.05), Vector3(0.22, 0.26, 0.22), Color("57b04e"), 8, 5)
		"lampu":
			k.cyl(dark, base + Vector3(0, 0.75, 0), 0.03, 0.03, 1.5, Color.WHITE, 6)
			k.cyl(dark, base + Vector3(0, 0.03, 0), 0.2, 0.2, 0.05, Color.WHITE, 10)
			k.cyl(Mats.glow(Color("fff1b8"), 1.4), base + Vector3(0, 1.6, 0), 0.2, 0.28, 0.3, Color.WHITE, 10)
		"kompor":
			k.box(Mats.solid(Color("cfd5da"), 0.4, 0.4), base + b * Vector3(0, 0.45, 0), Vector3(1.8, 0.9, 0.6), Color.WHITE, b)
			k.box(dark, base + b * Vector3(-0.4, 0.92, 0), Vector3(0.5, 0.03, 0.4), Color.WHITE, b)
			k.cyl(Mats.solid(Color("9aa4ad"), 0.4, 0.5), base + b * Vector3(0.4, 1.05, 0), 0.2, 0.2, 0.25, Color.WHITE, 10)
		"sofa":
			k.box(Mats.solid(Color("3a7bd5"), 0.9), base + b * Vector3(0, 0.3, 0), Vector3(1.8, 0.5, 0.8), Color.WHITE, b)
			k.box(Mats.solid(Color("2f66b5"), 0.9), base + b * Vector3(0, 0.7, -0.32), Vector3(1.8, 0.5, 0.16), Color.WHITE, b)
			for sx in [-0.85, 0.85]:
				k.box(Mats.solid(Color("2f66b5"), 0.9), base + b * Vector3(sx, 0.5, 0), Vector3(0.14, 0.6, 0.8), Color.WHITE, b)
