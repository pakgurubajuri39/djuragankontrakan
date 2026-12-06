extends Node3D
## Warga yang berjalan di trotoar dan gang (gaya model manusia sama dengan human.gd).

const Human = preload("res://scripts/human.gd")

const NODES: Dictionary = {
	"a": Vector2(-34, -3.6), "b": Vector2(-3.6, -3.6), "c": Vector2(3.6, -3.6), "d": Vector2(34, -3.6),
	"e": Vector2(-34, 3.6), "f": Vector2(-3.6, 3.6), "g": Vector2(3.6, 3.6), "h": Vector2(34, 3.6),
	"i": Vector2(-3.6, -15.5), "j": Vector2(3.6, -15.5), "k": Vector2(-3.6, -32), "l": Vector2(3.6, -32),
	"w1": Vector2(-30, -15.5), "w2": Vector2(-17, -15.5), "e1": Vector2(30, -15.5), "e2": Vector2(17, -15.5),
	"wn": Vector2(-17, -26), "en": Vector2(17, -26), "m": Vector2(-3.6, 27), "n": Vector2(3.6, 27),
	"s1": Vector2(-17, 9), "s2": Vector2(-17, 15), "s3": Vector2(-3.6, 15), "s4": Vector2(-30, 15),
}
const EDGES: Array = [
	["a", "b"], ["b", "c"], ["c", "d"], ["e", "f"], ["f", "g"], ["g", "h"], ["b", "f"], ["c", "g"],
	["b", "i"], ["i", "k"], ["c", "j"], ["j", "l"], ["i", "w2"], ["w2", "w1"], ["j", "e2"], ["e2", "e1"],
	["w2", "wn"], ["e2", "en"], ["f", "s3"], ["s3", "m"], ["g", "n"], ["s3", "s2"], ["s2", "s1"], ["s2", "s4"],
]
const WARGA: Array = ["ibu", "mang", "neng", "aki", "ojol", "rt"]

var walkers: Array = []
var _adj: Dictionary = {}
var _sync_t: float = 0.0
var _scene: Node3D


func setup(scene: Node3D) -> void:
	_scene = scene
	for e in EDGES:
		var a: String = e[0]
		var b: String = e[1]
		if not _adj.has(a):
			_adj[a] = []
		if not _adj.has(b):
			_adj[b] = []
		(_adj[a] as Array).append(b)
		(_adj[b] as Array).append(a)
	_sync_t = 0.0
	_sync()


func _desired() -> int:
	if _scene.get("title_mode"):
		return 5
	var base: int = 4 + mini(8, G.occupied_count() / 3)
	if G.lite:
		base = mini(base, 6)
	var h: int = int(G.minutes / 60.0)
	if h >= 22 or h < 5:
		base = mini(base, 2)
	elif G.is_raining():
		base = maxi(2, base / 2)
	return base


func _sync() -> void:
	var want: int = _desired()
	while walkers.size() < want:
		_spawn()
	while walkers.size() > want:
		var w: Dictionary = walkers.pop_back()
		(w["n"] as Node).queue_free()


func _look() -> String:
	if not G.tenants.is_empty() and randf() < 0.5:
		var tid: String = String(G.tenants.keys().pick_random())
		return String((G.tenants[tid] as Dictionary)["look"])
	return String(WARGA.pick_random())


func _spawn() -> void:
	var keys: Array = NODES.keys()
	var from: String = String(keys.pick_random())
	var h: Human = Human.new()
	h.setup(_look())
	add_child(h)
	var p: Vector2 = NODES[from]
	h.position = Vector3(p.x, 0.12, p.y)
	var nxt: String = String((_adj[from] as Array).pick_random())
	walkers.append({"n": h, "from": from, "to": nxt, "prev": "", "wait": randf_range(0.0, 2.0), "speed": randf_range(1.0, 1.5)})


func _process(delta: float) -> void:
	_sync_t -= delta
	if _sync_t <= 0.0:
		_sync_t = 3.0
		_sync()
	var rain: bool = G.is_raining()
	for w in walkers:
		var h: Human = w["n"]
		h.set_umbrella(rain)
		if float(w["wait"]) > 0.0:
			w["wait"] = float(w["wait"]) - delta
			h.animate(delta, false)
			continue
		var a: Vector2 = NODES[String(w["to"])]
		var cur: Vector2 = Vector2(h.position.x, h.position.z)
		var d: Vector2 = a - cur
		var sp: float = float(w["speed"]) * (1.2 if rain else 1.0)
		if d.length() < sp * delta + 0.05:
			h.position = Vector3(a.x, 0.12, a.y)
			var cur_node: String = String(w["to"])
			var opts: Array = (_adj[cur_node] as Array).duplicate()
			if opts.size() > 1:
				opts.erase(String(w["from"]))
			w["from"] = cur_node
			w["to"] = String(opts.pick_random())
			if randf() < 0.3:
				w["wait"] = randf_range(1.0, 4.0)
			continue
		var dir: Vector2 = d.normalized()
		h.position += Vector3(dir.x, 0, dir.y) * sp * delta
		h.face(dir, delta)
		h.animate(delta, true)
