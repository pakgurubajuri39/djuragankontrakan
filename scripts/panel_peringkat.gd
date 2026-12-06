extends "res://scripts/modal.gd"


func _ready() -> void:
	start("PERINGKAT JURAGAN", Vector2(660, 1000))


func _fill() -> void:
	note("Peringkat berdasarkan total aset.")
	var board: Array = G.rivals_board()
	for i in board.size():
		var r: Dictionary = board[i]
		var me: bool = bool(r["me"])
		var c: PanelContainer = UI.card(Color("fff2b8") if me else Color("ffffff"), 16, 10, UI.YELLOW_DARK if me else UI.CARD_EDGE)
		content.add_child(c)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		c.add_child(h)
		var rk: Label = UI.label("#%d" % (i + 1), 28, UI.DEEP if i > 2 else UI.YELLOW_DARK)
		rk.custom_minimum_size = Vector2(70, 0)
		h.add_child(rk)
		if i < 3:
			h.add_child(UI.icon("trophy", 34))
		var n: Label = UI.label(String(r["name"]) + ("  (Kamu)" if me else ""), 23, UI.INK)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(n)
		h.add_child(UI.label(G.rp_short(int(r["assets"])), 22, UI.DEEP, HORIZONTAL_ALIGNMENT_RIGHT))
