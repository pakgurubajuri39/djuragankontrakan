extends "res://scripts/modal.gd"

const D = preload("res://scripts/data.gd")
var _i: int = 0
var _title: Label
var _text: Label
var _dots: Label


func _ready() -> void:
	start("PANDUAN", Vector2(660, 820))
	var c: VBoxContainer = add_card(Color("ffffff"))
	_title = UI.label("", 30, UI.DEEP, HORIZONTAL_ALIGNMENT_CENTER, true)
	c.add_child(_title)
	_text = UI.label("", 23, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	c.add_child(_text)
	_dots = UI.label("", 22, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(_dots)
	var nav: HBoxContainer = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 10)
	var prev: Button = UI.button("Sebelumnya", 22, false)
	prev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev.pressed.connect(func() -> void:
		_i = maxi(0, _i - 1)
		_show())
	var nxt: Button = UI.button("Berikutnya", 22, true)
	nxt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nxt.pressed.connect(func() -> void:
		if _i >= D.GUIDE.size() - 1:
			close()
		else:
			_i += 1
			_show())
	nav.add_child(prev)
	nav.add_child(nxt)
	content.add_child(nav)
	_show()


func _show() -> void:
	var g: Dictionary = D.GUIDE[_i]
	_title.text = String(g["title"])
	_text.text = String(g["text"])
	_dots.text = "%d / %d" % [_i + 1, D.GUIDE.size()]
