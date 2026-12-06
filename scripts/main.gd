extends Node

const TitleScreen = preload("res://scripts/title.gd")
const WorldScreen = preload("res://scripts/world.gd")

var current: Node = null
var _fade: ColorRect
var _busy: bool = false


func _ready() -> void:
	G.main = self
	_setup_desktop_window()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	G.web_stage("Menyiapkan layar judul...")
	await get_tree().process_frame
	await get_tree().process_frame
	_switch("title", {})


# Windows/Linux/macOS: jendela landscape 16:9 di tengah layar; bisa diubah ukurannya ke portrait.
func _setup_desktop_window() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile"):
		return
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_min_size(Vector2i(360, 360))
	var scr: Rect2i = DisplayServer.screen_get_usable_rect()
	var want: Vector2i = Vector2i(1280, 720)
	if want.x > scr.size.x - 40 or want.y > scr.size.y - 60:
		want = Vector2i(maxi(640, scr.size.x - 80), maxi(360, scr.size.y - 100))
	DisplayServer.window_set_size(want)
	DisplayServer.window_set_position(scr.position + (scr.size - want) / 2)


func goto(screen: String, data: Dictionary = {}) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw: Tween = create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.3)
	await tw.finished
	if screen == "world":
		G.web_stage("Membangun kawasan kontrakan 3D...")
		await get_tree().process_frame
		await get_tree().process_frame
	_switch(screen, data)
	var tw2: Tween = create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.4)
	await tw2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func _switch(screen: String, data: Dictionary) -> void:
	if current != null:
		current.queue_free()
		current = null
	var n: Node = null
	match screen:
		"title":
			n = TitleScreen.new()
		"world":
			n = WorldScreen.new()
	if n == null:
		return
	if n.has_method("setup"):
		n.call("setup", data)
	add_child(n)
	current = n
