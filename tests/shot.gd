extends SceneTree
# Tangkapan layar (butuh xvfb): xvfb-run -a godot --path . -s tests/shot.gd -- out.png [x z size]

func _initialize() -> void:
	await process_frame
	await process_frame
	var g: Node = root.get_node("G")
	g.in_game = true
	g.new_game("Tester")
	g.minutes = 600.0
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "/tmp/shot.png"
	root.content_scale_size = Vector2i(720, 1280)
	var S: GDScript = load("res://scripts/scene3d.gd")
	var s: Node3D = S.new()
	root.add_child(s)
	s.setup()
	g.plots["A2"]["owned"] = true
	g.plots["A2"]["tier"] = 2
	g.plots["A2"]["units"] = ["1", "", "1", "", "", "1"]
	g.plots["A3"]["owned"] = true
	g.plots["A3"]["tier"] = 3
	g.plots["A3"]["units"] = ["1", "1", "", "", "1", "", "", "1"]
	g.plots["A4"]["owned"] = true
	g.plots["A4"]["build_to"] = 1
	g.plots["A4"]["build_left"] = 300.0
	g.plots["B1"]["owned"] = true
	g.warung_level = 2
	g.plots_changed.emit()
	if args.size() >= 4:
		s.cam_target = Vector3(float(args[1]), 0, float(args[2]))
		s.cam_size = float(args[3])
	for i in 40:
		await process_frame
	print("A1=", g.plots["A1"], " sig=", s._plots["A1"]["sig"], " A2=", s._plots["A2"]["sig"], " lvl=", g.level)
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png(out)
	print("saved ", out, " ", img.get_size())
	quit()
