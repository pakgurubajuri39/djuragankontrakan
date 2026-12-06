extends "res://scripts/modal.gd"


func _ready() -> void:
	start("MENU", Vector2(560, 760))
	_btn("Simpan Permainan", "save", true)
	_btn("Muat Permainan", "load_menu", false)
	_btn("Pengaturan", "settings", false)
	_btn("Panduan", "guide", false)
	_btn("Kembali ke Judul", "title", false)
	var back: Button = UI.button("Lanjut Bermain", 24, true, Vector2(0, 66))
	back.pressed.connect(close)
	content.add_child(back)


func _btn(text: String, kind: String, prim: bool) -> void:
	var b: Button = UI.button(text, 24, prim, Vector2(0, 66))
	b.pressed.connect(func() -> void:
		request.emit(kind, "")
		close())
	content.add_child(b)
