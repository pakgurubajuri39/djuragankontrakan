extends SceneTree
# Alur lengkap + tangkapan layar: xvfb-run godot -s tests/flow.gd -- /tmp/prefix

var prefix: String = "/tmp/f"

func _shot(name: String) -> void:
	for i in 6:
		await process_frame
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png("%s_%s.png" % [prefix, name])
	print("shot ", name)

func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		prefix = args[0]
	await process_frame
	await process_frame
	var m: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(m)
	for i in 10:
		await process_frame
	await _shot("title")
	var g: Node = root.get_node("G")
	g.new_game("Budi")
	m.goto("world")
	for i in 60:
		await process_frame
	var w: Node = m.current
	g.minutes = 600.0
	await _shot("world")
	g.money = 500000000
	g.level = 20
	w._open_plot("A2")
	await _shot("plot_sale")
	g.buy_plot("A2")
	g.add_message("bocor", [g.tenants.keys()[0]])
	await _shot("dialog")
	w.close_panels()
	w._open_plot("A2")
	await _shot("plot_empty")
	g.start_build("A2", 1)
	w.close_panels()
	w._open_plot("A1")
	await _shot("plot_built")
	w._on_action("nav_penghuni")
	await _shot("penghuni")
	w._on_action("nav_keuangan")
	await _shot("keuangan")
	w._on_action("nav_aset")
	await _shot("aset")
	w._on_action("misi")
	await _shot("misi")
	w._on_action("pesan")
	await _shot("pesan")
	w._on_action("nav_peringkat")
	await _shot("peringkat")
	w.close_panels()
	w._start_hias("A1:0")
	await _shot("hias")
	w._end_hias()
	w._on_action("menu")
	await _shot("menu")
	quit()
