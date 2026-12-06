extends "res://scripts/modal.gd"

var save_mode: bool = true


func setup(save: bool) -> void:
	save_mode = save


func _ready() -> void:
	start("SIMPAN PERMAINAN" if save_mode else "MUAT PERMAINAN", Vector2(660, 820))


func _fill() -> void:
	for i in range(0 if not save_mode else 1, G.SLOT_COUNT + 1):
		var c: VBoxContainer = add_card(Color("ffffff"))
		var lab: Label = UI.label(G.slot_label(i), 20, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		c.add_child(lab)
		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		c.add_child(h)
		var empty: bool = G.slot_info(i).is_empty()
		var act: Button = UI.button("Simpan" if save_mode else "Muat", 22, true, Vector2(0, 50))
		act.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		act.disabled = (not save_mode) and empty
		act.pressed.connect(func() -> void: _do(i))
		h.add_child(act)
		if not empty:
			var del: Button = UI.color_button("Hapus", UI.RED, 20, Vector2(110, 50))
			del.pressed.connect(func() -> void:
				G.delete_slot(i)
				refill())
			h.add_child(del)


func _do(i: int) -> void:
	if save_mode:
		if G.save_slot(i):
			G.toast.emit("Tersimpan di Slot %d" % i)
			G.sfx("good")
			refill()
		else:
			G.toast.emit("Gagal menyimpan")
	else:
		request.emit("load", str(i))
		close()
