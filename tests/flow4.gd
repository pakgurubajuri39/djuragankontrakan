extends SceneTree
func _initialize() -> void:
	await process_frame
	var m: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	for i in 10:
		await process_frame
	var g: Node = root.get_node("G")
	g.new_game("Budi", "Kos")
	m.goto("world")
	for i in 60:
		await process_frame
	var Biz: GDScript = load("res://scripts/biz.gd")
	g.money = 900000000
	g.level = 10
	for i in 5:
		Biz.build_slot(i)
	Biz.open_own(0, "warmindo"); Biz.open_own(1, "baso"); Biz.open_own(2, "atm"); Biz.open_own(3, "laundry"); Biz.open_own(4, "minimarket")
	g.warung_level = 1
	var w: Node = m.current
	w.close_panels() if w.has_method("close_panels") else null
	for n in w.get_children():
		if n is CanvasLayer: n.visible = false
	w.scene.focus(Vector3(12, 0, 15), 14.0)
	for i in 40:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/k3d.png")
	quit()
