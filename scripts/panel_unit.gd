extends "res://scripts/modal.gd"
## Pilih unit yang akan dihias.

const D = preload("res://scripts/data.gd")


func _ready() -> void:
	start("HIAS KONTRAKAN", Vector2(620, 900))


func _fill() -> void:
	var any: bool = false
	for p in D.PLOTS:
		var id: String = String(p["id"])
		var st: Dictionary = G.plots[id]
		if int(st["tier"]) <= 0:
			continue
		var us: Array = st["units"]
		for i in us.size():
			any = true
			var tid: String = String(us[i])
			var who: String = "Kosong" if tid == "" else String((G.tenants[tid] as Dictionary)["name"])
			var cnt: int = G.decor_count(id, i)
			var b: Button = UI.button("%s unit %d  -  %s  (%d perabot)" % [id, i + 1, who, cnt], 20, tid != "", Vector2(0, 58))
			var pid: String = id
			var ui: int = i
			b.pressed.connect(func() -> void:
				request.emit("hias", "%s:%d" % [pid, ui])
				close())
			content.add_child(b)
	if not any:
		note("Belum ada kontrakan yang berdiri. Beli lahan dan bangun dulu.", UI.MUTED)
