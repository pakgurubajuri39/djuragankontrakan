extends "res://scripts/modal.gd"
## Tips: kotak tip penghuni + strategi naik level.

const Strategy = preload("res://scripts/strategy.gd")
var tab: int = 0
var _built: bool = false


func setup(t: int) -> void:
	tab = t


func _ready() -> void:
	start("TIPS", Vector2(660, 1000))


func _fill() -> void:
	if not _built:
		_built = true
		set_tabs(["Naik Level", "Kotak Tips"], tab, func(i: int) -> void:
			tab = i
			set_tabs(["Naik Level", "Kotak Tips"], tab, Callable(self, "_ct"))
			refill())
	if tab == 0:
		_level()
	else:
		_box()


func _ct(i: int) -> void:
	tab = i
	set_tabs(["Naik Level", "Kotak Tips"], tab, Callable(self, "_ct"))
	refill()


func _level() -> void:
	var c: VBoxContainer = add_card(Color("fff8dc"))
	c.add_child(UI.label("Level %d  >  Level %d" % [G.level, G.level + 1], 26, UI.DEEP))
	c.add_child(UI.bar(float(G.xp) / float(maxi(1, G.lvl_xp_need())), UI.SKY, 18))
	c.add_child(UI.label("XP %d / %d" % [G.xp, G.lvl_xp_need()], 18, UI.MUTED))
	for a in Strategy.advice():
		var d: Dictionary = a
		var k: VBoxContainer = add_card()
		k.add_child(UI.label(String(d["h"]), 22, UI.DEEP, HORIZONTAL_ALIGNMENT_LEFT, true))
		k.add_child(UI.label(String(d["t"]), 18, UI.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		if d.has("go"):
			var b: Button = UI.button("Buka", 20, true, Vector2(0, 48))
			var go: String = String(d["go"])
			b.pressed.connect(func() -> void:
				request.emit("go", go)
				close())
			k.add_child(b)


func _box() -> void:
	var c: VBoxContainer = add_card()
	c.add_child(UI.row("Tip tersimpan", "%d / %d" % [G.tips, G.tips_max], UI.MUTED, UI.DEEP, 26))
	c.add_child(UI.label("Penghuni yang puas kadang meninggalkan tip. Ambil sebelum kotak penuh.", 17, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT, true))
	var b: Button = UI.button("AMBIL TIP (%s)" % G.rp_short(50000 * G.level + 100000), 22, true, Vector2(0, 60))
	b.disabled = G.tips <= 0
	b.pressed.connect(func() -> void:
		G.claim_tip()
		refill())
	c.add_child(b)
