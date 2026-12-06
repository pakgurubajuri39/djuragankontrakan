extends SceneTree
# Memeriksa semua script bisa dimuat tanpa galat parse.
func _initialize() -> void:
	var bad: int = 0
	var d: DirAccess = DirAccess.open("res://scripts")
	for f in d.get_files():
		if f.ends_with(".gd"):
			var s: Resource = load("res://scripts/" + f)
			if s == null or not (s as GDScript).can_instantiate():
				print("GAGAL: ", f)
				bad += 1
	print("selesai, gagal=", bad)
	quit(bad)
