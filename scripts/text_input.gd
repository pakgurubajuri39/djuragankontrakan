extends "res://scripts/modal.gd"
## Keyboard layar bawaan game. Dipakai untuk mengetik nama dan token di HP/tablet,
## karena keyboard sistem sering tidak muncul pada canvas game (web mobile / beberapa Android).
## Keyboard fisik di PC tetap bisa dipakai saat panel ini terbuka.

var _title: String = "KETIK"
var _text: String = ""
var _max: int = 14
var _mode: String = "name"
var _cb: Callable
var _shift: bool = true
var _disp: Label
var _count: Label
var _letter_keys: Array = []
var _blink: float = 0.0
var _shift_btn: Button


func setup(title: String, text: String, maxlen: int, mode: String, cb: Callable) -> void:
	_title = title
	_text = text
	_max = maxlen
	_mode = mode
	_cb = cb
	_shift = _mode == "name" and text == ""


func _ready() -> void:
	start(_title, Vector2(680, 820))
	can_cancel = true


func _fill() -> void:
	var c: PanelContainer = UI.card(Color("ffffff"), 16, 14, UI.SKY)
	content.add_child(c)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	c.add_child(v)
	_disp = UI.label("", 34, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, false)
	_disp.custom_minimum_size = Vector2(0, 52)
	_disp.clip_text = true
	v.add_child(_disp)
	_count = UI.label("", 16, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	v.add_child(_count)
	_row("1234567890")
	_row("QWERTYUIOP")
	_row("ASDFGHJKL")
	var r4: HBoxContainer = _new_row()
	_shift_btn = UI.button("Aa", 24, _shift, Vector2(0, 66))
	_shift_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shift_btn.size_flags_stretch_ratio = 1.4
	_shift_btn.visible = _mode == "name"
	_shift_btn.pressed.connect(func() -> void:
		_shift = not _shift
		_refresh_keys())
	r4.add_child(_shift_btn)
	for ch in "ZXCVBNM":
		r4.add_child(_key(String(ch)))
	var bs: Button = UI.color_button("Hapus", UI.ORANGE, 20, Vector2(0, 66))
	bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bs.size_flags_stretch_ratio = 1.6
	bs.pressed.connect(_backspace)
	r4.add_child(bs)
	var r5: HBoxContainer = _new_row()
	r5.add_child(_key("-"))
	if _mode == "name":
		var sp: Button = UI.button("SPASI", 22, false, Vector2(0, 66))
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.size_flags_stretch_ratio = 5.0
		sp.pressed.connect(func() -> void: _add(" "))
		r5.add_child(sp)
		r5.add_child(_key("."))
	else:
		var pad: Control = Control.new()
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.size_flags_stretch_ratio = 6.0
		r5.add_child(pad)
	var r6: HBoxContainer = _new_row()
	var cancel: Button = UI.color_button("Batal", UI.RED, 24, Vector2(0, 70))
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel.pressed.connect(close)
	r6.add_child(cancel)
	var ok: Button = UI.button("OK", 28, true, Vector2(0, 70))
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.size_flags_stretch_ratio = 2.0
	ok.pressed.connect(_done)
	r6.add_child(ok)
	_refresh_keys()
	_update()


func _new_row() -> HBoxContainer:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	content.add_child(h)
	return h


func _row(chars: String) -> void:
	var h: HBoxContainer = _new_row()
	for ch in chars:
		h.add_child(_key(String(ch)))


func _key(ch: String) -> Button:
	var b: Button = UI.button(ch, 28, false, Vector2(0, 66))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.set_meta("ch", ch)
	b.pressed.connect(func() -> void:
		var base: String = String(b.get_meta("ch"))
		if base.length() == 1 and base.to_upper() != base.to_lower():
			_add(base.to_upper() if (_shift or _mode == "token") else base.to_lower())
		else:
			_add(base))
	if ch.to_upper() != ch.to_lower():
		_letter_keys.append(b)
	return b


func _refresh_keys() -> void:
	for b in _letter_keys:
		var base: String = String((b as Button).get_meta("ch"))
		(b as Button).text = base.to_upper() if (_shift or _mode == "token") else base.to_lower()
	if _shift_btn != null:
		_shift_btn.text = "AA" if _shift else "aa"


func _allowed(ch: String) -> bool:
	if ch.length() != 1:
		return false
	var code: int = ch.unicode_at(0)
	var alnum: bool = (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122)
	if _mode == "token":
		return alnum or ch == "-"
	return alnum or ch == " " or ch == "-" or ch == "." or ch == "'"


func _add(ch: String) -> void:
	if not _allowed(ch) or _text.length() >= _max:
		return
	if _mode == "token":
		ch = ch.to_upper()
	_text += ch
	# otomatis huruf besar di awal kata (hanya mode nama)
	if _mode == "name":
		_shift = ch == " "
		_refresh_keys()
	G.sfx("click")
	_update()


func _backspace() -> void:
	if _text.length() > 0:
		_text = _text.substr(0, _text.length() - 1)
		if _mode == "name":
			_shift = _text == "" or _text.ends_with(" ")
			_refresh_keys()
		G.sfx("click")
		_update()


func _done() -> void:
	var t: String = _text.strip_edges()
	if _cb.is_valid():
		_cb.call(t)
	close()


func _update() -> void:
	if _disp == null:
		return
	var caret: String = "|" if int(_blink * 2.0) % 2 == 0 else " "
	if _text == "":
		_disp.text = caret
	else:
		_disp.text = _text + caret
	_count.text = "%d / %d" % [_text.length(), _max]


func _process(delta: float) -> void:
	_blink += delta
	_update()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed:
		var k: InputEventKey = event
		if k.keycode == KEY_BACKSPACE:
			_backspace()
			get_viewport().set_input_as_handled()
		elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
			_done()
			get_viewport().set_input_as_handled()
		elif k.unicode >= 32 and k.unicode < 127:
			_add(char(k.unicode))
			get_viewport().set_input_as_handled()
