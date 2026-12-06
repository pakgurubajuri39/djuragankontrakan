extends Control
## HUD portrait: kartu atas, pil, menu samping, navigasi bawah, toast.

const UI = preload("res://scripts/ui_kit.gd")

signal action(name: String)

var _name_l: Label
var _lv_l: Label
var _xp_bar: ProgressBar
var _xp_l: Label
var _date_l: Label
var _wx: Control
var _money_l: Label
var _asset_l: Label
var _bill_l: Label
var _bell_badge: PanelContainer
var _p_tips: PanelContainer
var _p_work: PanelContainer
var _p_bonus: PanelContainer
var _p_gem: PanelContainer
var _collect: Button
var _collect_l: Label
var _collect_amt: Label
var _b_misi: Button
var _b_pesan: Button
var _bd_misi: PanelContainer
var _bd_pesan: PanelContainer
var _bd_cand: PanelContainer
var _nav: Array = []
var _toasts: VBoxContainer
var _banner: Label
var _t: float = 0.0
var _upd: float = 0.0
var _left_col: VBoxContainer
var _right_col: VBoxContainer
var _branch_btns: Array = []
var _wx_kind: String = ""
var _top_box: VBoxContainer
var _nav_card: PanelContainer
const MAX_BAR_W: float = 860.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_top()
	_build_side()
	_build_nav()
	get_viewport().size_changed.connect(_fit_wide)
	_toasts = VBoxContainer.new()
	_toasts.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_toasts.anchor_top = 1.0
	_toasts.offset_top = -330
	_toasts.offset_bottom = -150
	_toasts.offset_left = 40
	_toasts.offset_right = -40
	_toasts.alignment = BoxContainer.ALIGNMENT_END
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)
	_banner = UI.outlined("", 64, Color("ffd23f"), Color("5a3a05"), 12)
	_banner.set_anchors_preset(Control.PRESET_CENTER)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.visible = false
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.grow_vertical = Control.GROW_DIRECTION_BOTH
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner)
	_fit_wide()
	G.toast.connect(toast)
	G.level_up.connect(_on_level_up)
	G.changed.connect(refresh)
	refresh()


# Layar lebar (landscape / jendela PC): kartu atas dan navigasi tidak melebar penuh.
func _fit_wide() -> void:
	var vs: Vector2 = get_viewport_rect().size
	var w: float = minf(vs.x, MAX_BAR_W)
	var side: float = (vs.x - w) * 0.5
	if _top_box != null:
		_top_box.offset_left = side + 12.0
		_top_box.offset_right = -(side + 12.0)
	if _nav_card != null:
		_nav_card.offset_left = side + 12.0
		_nav_card.offset_right = -(side + 12.0)
	if _toasts != null:
		_toasts.offset_left = side + 40.0
		_toasts.offset_right = -(side + 40.0)


# ------------------------------------------------------------ Atas
func _build_top() -> void:
	var top: VBoxContainer = VBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_right = -12
	top.offset_top = 12
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	_top_box = top
	var card: PanelContainer = UI.card(Color("fbfdff"), 22, 12)
	top.add_child(card)
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	card.add_child(hb)
	# kiri: identitas
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(270, 0)
	left.add_theme_constant_override("separation", 2)
	hb.add_child(left)
	var banner: PanelContainer = PanelContainer.new()
	banner.add_theme_stylebox_override("panel", UI.box(UI.YELLOW, UI.YELLOW_DARK, 2, 10, Color(0, 0, 0, 0), 4))
	banner.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var bl: Label = UI.label("DJURAGAN", 20, UI.INK)
	banner.add_child(bl)
	left.add_child(banner)
	_name_l = UI.label("", 28, UI.INK)
	_name_l.clip_text = true
	left.add_child(_name_l)
	var lv: HBoxContainer = HBoxContainer.new()
	lv.add_theme_constant_override("separation", 8)
	left.add_child(lv)
	_lv_l = UI.label("LV 1", 26, UI.DEEP)
	lv.add_child(_lv_l)
	_xp_bar = UI.bar(0.0, UI.SKY, 16)
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lv.add_child(_xp_bar)
	_xp_l = UI.label("", 16, UI.MUTED)
	left.add_child(_xp_l)
	# kanan: waktu & uang
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 1)
	hb.add_child(right)
	var dr: HBoxContainer = HBoxContainer.new()
	dr.alignment = BoxContainer.ALIGNMENT_END
	dr.add_theme_constant_override("separation", 6)
	right.add_child(dr)
	dr.add_child(UI.icon("cal", 26))
	_date_l = UI.label("", 19, UI.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	dr.add_child(_date_l)
	_wx = UI.icon("sun", 26)
	dr.add_child(_wx)
	var mr: HBoxContainer = HBoxContainer.new()
	mr.alignment = BoxContainer.ALIGNMENT_END
	mr.add_theme_constant_override("separation", 6)
	right.add_child(mr)
	mr.add_child(UI.icon("coin", 30))
	_money_l = UI.label("", 29, UI.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	mr.add_child(_money_l)
	var ar: HBoxContainer = HBoxContainer.new()
	ar.alignment = BoxContainer.ALIGNMENT_END
	ar.add_theme_constant_override("separation", 6)
	right.add_child(ar)
	ar.add_child(UI.label("Aset", 18, UI.MUTED))
	ar.add_child(UI.icon("building", 22))
	_asset_l = UI.label("", 20, UI.DEEP, HORIZONTAL_ALIGNMENT_RIGHT)
	ar.add_child(_asset_l)
	_bill_l = UI.label("", 18, UI.RED, HORIZONTAL_ALIGNMENT_RIGHT)
	right.add_child(_bill_l)
	# lonceng
	var bell: Button = UI.tile("bell", "", Vector2(70, 70), 12)
	bell.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bell.pressed.connect(func() -> void: action.emit("bell"))
	hb.add_child(bell)
	_bd_pesan = null
	_bell_badge = UI.add_badge(bell, 0)
	# pil
	var pr: HBoxContainer = HBoxContainer.new()
	pr.add_theme_constant_override("separation", 8)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(pr)
	_p_tips = UI.pill("tip", "Tips 0/1", Color("ffffffee"), UI.INK, 20)
	_p_work = UI.pill("worker", "Pekerja 2/2", Color("ffffffee"), UI.INK, 20)
	_p_bonus = UI.pill("bolt", "Bonus 2x", Color("ffffffee"), UI.INK, 20)
	_p_gem = UI.pill("gem", "10", Color("ffffffee"), UI.INK, 22)
	for p in [_p_tips, _p_work, _p_bonus]:
		(p as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pr.add_child(p)
	var gem_box: HBoxContainer = HBoxContainer.new()
	gem_box.add_theme_constant_override("separation", 4)
	pr.add_child(gem_box)
	gem_box.add_child(_p_gem)
	var plus: Control = UI.icon("plus", 44)
	gem_box.add_child(plus)
	UI.tappable(plus, func() -> void: action.emit("gems"))
	UI.tappable(_p_gem, func() -> void: action.emit("gems"))
	UI.tappable(_p_tips, func() -> void: action.emit("tips"))
	UI.tappable(_p_work, func() -> void: action.emit("workers"))
	UI.tappable(_p_bonus, func() -> void: action.emit("bonus"))


# ------------------------------------------------------------ Samping
func _build_side() -> void:
	_left_col = VBoxContainer.new()
	_left_col.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_left_col.position = Vector2(12, 262)
	_left_col.add_theme_constant_override("separation", 10)
	_left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_left_col)
	_b_misi = _side(_left_col, "quest", "Misi", "misi")
	_bd_misi = UI.add_badge(_b_misi, 0)
	_side(_left_col, "shop", "Toko", "toko")
	_side(_left_col, "user", "Juragan", "juragan")
	_branch_btns = []
	for b in ["jogja", "bali"]:
		var nm: String = "Jogja" if b == "jogja" else "Bali"
		var btn: Button = UI.tile("pin", "%s Lv15" % nm, Vector2(100, 92), 16, true)
		btn.pressed.connect(func() -> void: action.emit("cabang"))
		_left_col.add_child(btn)
		_branch_btns.append({"id": b, "btn": btn, "name": nm})
	_side(_left_col, "menu", "Menu", "menu")
	_right_col = VBoxContainer.new()
	_right_col.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_right_col.anchor_left = 1.0
	_right_col.anchor_right = 1.0
	_right_col.offset_left = -112
	_right_col.offset_right = -12
	_right_col.offset_top = 262
	_right_col.add_theme_constant_override("separation", 10)
	_right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_right_col)
	_collect = Button.new()
	_collect.focus_mode = Control.FOCUS_NONE
	_collect.custom_minimum_size = Vector2(100, 128)
	_collect.add_theme_stylebox_override("normal", UI.box(UI.YELLOW, UI.YELLOW_DARK, 3, 22, UI.YELLOW_DARK, 4))
	_collect.add_theme_stylebox_override("hover", UI.box(Color("ffe58a"), UI.YELLOW_DARK, 3, 22, UI.YELLOW_DARK, 4))
	_collect.add_theme_stylebox_override("pressed", UI.box(Color("f0b400"), UI.YELLOW_DARK, 3, 22, Color(0, 0, 0, 0), 4))
	var cv: VBoxContainer = VBoxContainer.new()
	cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 0)
	_collect.add_child(cv)
	var ci: Control = UI.icon("coin", 46)
	ci.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cv.add_child(ci)
	_collect_l = UI.label("AMBIL", 18, UI.INK, HORIZONTAL_ALIGNMENT_CENTER)
	cv.add_child(_collect_l)
	_collect_amt = UI.label("Rp 0", 17, UI.NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	cv.add_child(_collect_amt)
	UI.ignore_mouse(cv)
	_collect.pressed.connect(func() -> void: action.emit("collect"))
	_right_col.add_child(_collect)
	_side(_right_col, "brush", "Hias", "hias")
	_b_pesan = _side(_right_col, "chat", "Pesan", "pesan")
	_bd_pesan = UI.add_badge(_b_pesan, 0)
	_side(_right_col, "store", "Warung", "warung")
	_side(_right_col, "bank", "Pinjaman", "pinjaman")
	_side(_right_col, "invest", "Investasi", "investasi")


func _side(col: VBoxContainer, icon_kind: String, text: String, act: String) -> Button:
	var b: Button = UI.tile(icon_kind, text, Vector2(100, 92), 17)
	b.pressed.connect(func() -> void: action.emit(act))
	col.add_child(b)
	return b


# ------------------------------------------------------------ Bawah
func _build_nav() -> void:
	var card: PanelContainer = UI.card(Color("fbfdff"), 26, 8)
	card.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	card.anchor_top = 1.0
	card.offset_left = 12
	card.offset_right = -12
	card.offset_bottom = -12
	card.offset_top = -132
	add_child(card)
	_nav_card = card
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	card.add_child(hb)
	var items: Array = [["home", "Kontrakan", "nav_kontrakan"], ["people", "Calon\nPenghuni", "nav_penghuni"], ["trophy", "Peringkat", "nav_peringkat"],
		["building", "Aset &\nFasilitas", "nav_aset"], ["chart", "Keuangan", "nav_keuangan"]]
	_nav = []
	for it in items:
		var b: Button = UI.tile(String(it[0]), String(it[1]), Vector2(0, 108), 15)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var act: String = String(it[2])
		b.pressed.connect(func() -> void: action.emit(act))
		hb.add_child(b)
		_nav.append(b)
	_bd_cand = UI.badge(0, 30)
	_bd_cand.position = Vector2(96, -4)
	(_nav[1] as Button).add_child(_bd_cand)
	set_active(0)


func set_active(i: int) -> void:
	for j in _nav.size():
		var b: Button = _nav[j]
		var on: bool = j == i
		b.add_theme_stylebox_override("normal", UI.box(Color("ffe58a") if on else Color("fbfdff"), UI.YELLOW_DARK if on else UI.CARD_EDGE, 2, 20, Color(0, 0, 0, 0), 4))


# ------------------------------------------------------------ Pembaruan
func refresh() -> void:
	_name_l.text = G.player_name
	_lv_l.text = "LV %d" % G.level
	var need: int = G.lvl_xp_need()
	UI.set_bar(_xp_bar, float(G.xp) / float(maxi(1, need)))
	_xp_l.text = "XP %d / %d" % [G.xp, need] if G.level < 60 else "LEVEL MAKS"
	_date_l.text = "%s | %s" % [G.date_str(), G.clock_str()]
	_money_l.text = G.rp(G.money)
	_asset_l.text = G.rp_short(G.total_assets())
	_bill_l.text = "Tagihan %s/bln" % G.rp_short(G.bills_month())
	UI.set_badge(_bell_badge, G.unread_count())
	UI.set_pill(_p_tips, "Tips %d/%d" % [G.tips, G.tips_max])
	UI.set_pill(_p_work, "Pekerja %d/%d" % [G.workers_total - G.busy_workers(), G.workers_total])
	if G.bonus_left > 0.0:
		var m: int = int(G.bonus_left)
		UI.set_pill(_p_bonus, "2x %dj %dm" % [m / 60, m % 60])
	else:
		UI.set_pill(_p_bonus, "Bonus 2x")
	UI.set_pill(_p_gem, str(G.diamonds))
	var amt: int = int(G.pending)
	_collect_amt.text = G.rp_short(amt)
	UI.set_badge(_bd_misi, G.missions_claimable())
	UI.set_badge(_bd_pesan, G.unread_count())
	UI.set_badge(_bd_cand, G.candidate_badge())
	for bi in _branch_btns:
		var unlocked: bool = G.level >= 15
		var btn: Button = bi["btn"]
		var lab: Label = btn.get_meta("lab")
		lab.text = String(bi["name"]) + ("" if unlocked else " Lv15")
	var kind: String = "rain" if G.is_raining() else ("cloud" if G.cloud_target() > 0.5 else ("moon" if (G.minutes >= 1080.0 or G.minutes < 330.0) else "sun"))
	if kind != _wx_kind:
		_wx_kind = kind
		(_wx as Control).set("kind", kind)
		_wx.queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if G.pending >= 1.0:
		var k: float = 1.0 + sin(_t * 6.0) * 0.035
		_collect.pivot_offset = _collect.size * 0.5
		_collect.scale = Vector2(k, k)
	else:
		_collect.scale = Vector2.ONE
	_upd -= delta
	if _upd <= 0.0:
		_upd = 0.25
		refresh()


# ------------------------------------------------------------ Toast & banner
func toast(text: String) -> void:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(Color(0.09, 0.22, 0.36, 0.94), UI.SKY, 2, 18, Color(0, 0, 0, 0.3), 10))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = UI.label(text, 21, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	p.add_child(l)
	_toasts.add_child(p)
	while _toasts.get_child_count() > 3:
		_toasts.get_child(0).queue_free()
		_toasts.remove_child(_toasts.get_child(0))
	var tw: Tween = create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func _on_level_up(lv: int) -> void:
	_banner.text = "LEVEL %d!" % lv
	_banner.visible = true
	_banner.modulate = Color.WHITE
	_banner.pivot_offset = _banner.size * 0.5
	_banner.scale = Vector2(0.4, 0.4)
	var tw: Tween = create_tween()
	tw.tween_property(_banner, "scale", Vector2(1.0, 1.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func() -> void: _banner.visible = false)
