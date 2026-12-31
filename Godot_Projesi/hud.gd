extends CanvasLayer

var game
var root := Control.new()
var counter := Label.new()
var guide := Label.new()
var card := PanelContainer.new()
var card_title := Label.new()
var card_text := Label.new()
var stick := Control.new()
var move_id := -1
var look_id := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO
var jump: Button

func _ready() -> void:
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	stick.set_anchors_preset(Control.PRESET_FULL_RECT)
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.draw.connect(_draw_stick)
	root.add_child(stick)
	_label(counter, 30)
	counter.position = Vector2(28, 20)
	root.add_child(counter)
	_label(guide, 24)
	guide.position = Vector2(28, 64)
	root.add_child(guide)
	jump = _button("ZIPLA", Control.PRESET_BOTTOM_RIGHT, Vector2(-190, -150), Vector2(160, 110))
	var time := _button("Gün batımı", Control.PRESET_TOP_RIGHT, Vector2(-220, 20), Vector2(190, 64))
	time.pressed.connect(func():
		game.set_time(not game.sunset)
		time.text = "Gündüz" if game.sunset else "Gün batımı")
	var again := _button("Baştan", Control.PRESET_TOP_RIGHT, Vector2(-380, 20), Vector2(140, 64))
	again.pressed.connect(func():
		# Yanlislikla silinmesin diye iki kez dokunmak gerekir.
		if again.text == "Emin misin?":
			game.reset()
		else:
			again.text = "Emin misin?"
			get_tree().create_timer(3.0).timeout.connect(func(): again.text = "Baştan"))
	_card()

func _label(l: Label, size: int) -> void:
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 8)

func _button(text: String, preset: int, offset: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 26)
	root.add_child(b)
	b.set_anchors_preset(preset)
	b.offset_left = offset.x; b.offset_top = offset.y
	b.offset_right = offset.x + size.x; b.offset_bottom = offset.y + size.y
	return b

func _card() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.09, 0.07, 0.94)
	sb.set_corner_radius_all(18)
	sb.set_content_margin_all(28)
	sb.border_color = Color("d9b45a")
	sb.set_border_width_all(3)
	card.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	card.add_child(v)
	_label(card_title, 34)
	card_title.add_theme_color_override("font_color", Color("ffd76a"))
	card_text.add_theme_font_size_override("font_size", 25)
	card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_text.custom_minimum_size = Vector2(640, 0)
	v.add_child(card_title)
	v.add_child(card_text)
	var ok := Button.new()
	ok.text = "Devam et"
	ok.custom_minimum_size = Vector2(0, 72)
	ok.add_theme_font_size_override("font_size", 28)
	ok.pressed.connect(func(): card.hide())
	v.add_child(ok)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(card)
	root.add_child(center)
	card.hide()

func show_card(title: String, text: String) -> void:
	if game.found.size() == game.places.size():
		text += "\n\nTebrikler! Bütün damgaları topladın."
	card_title.text = title
	card_text.text = text
	card.show()
	_release()

func refresh() -> void:
	counter.text = "Damga: %d / %d" % [game.found.size(), game.places.size()]

func update_guide() -> void:
	var best := []
	var best_d := INF
	for p in game.places:
		var d: float = game.player.position.distance_to(p[2])
		if not game.found.has(p[0]) and d < best_d:
			best = p
			best_d = d
	if best.is_empty():
		guide.text = "Tüm yerler keşfedildi"
		return
	var to: Vector3 = (best[2] - game.player.position).rotated(Vector3.UP, -game.player.cam_yaw)
	var dirs := ["ileride", "sağ ileride", "sağda", "sağ geride", "geride", "sol geride", "solda", "sol ileride"]
	var i := posmod(roundi(atan2(to.x, -to.z) / (PI / 4)), 8)
	guide.text = "Sıradaki: %s, %d m %s" % [best[1], roundi(best_d), dirs[i]]

func _release() -> void:
	move_id = -1
	look_id = -1
	game.player.move_input = Vector2.ZERO
	stick.queue_redraw()

# Zipla, yurume parmagi basiliyken de calissin (ikinci parmak).
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and not card.visible and jump.get_global_rect().has_point(e.position):
		game.player.jump_requested = true
		get_viewport().set_input_as_handled()

# Sol yari: hareket. Sag yari: kamerayi cevir.
func _unhandled_input(e: InputEvent) -> void:
	if card.visible:
		return
	var width := root.size.x
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.x < width * 0.45 and move_id == -1:
				move_id = e.index
				origin = e.position
				knob = e.position
			elif look_id == -1:
				look_id = e.index
		else:
			if e.index == move_id:
				move_id = -1
				game.player.move_input = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
		stick.queue_redraw()
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			var v: Vector2 = (e.position - origin).limit_length(90)
			knob = origin + v
			game.player.move_input = v / 90.0
			stick.queue_redraw()
		elif e.index == look_id:
			game.look(e.relative)

func _draw_stick() -> void:
	var c := origin if move_id != -1 else Vector2(170, stick.size.y - 160)
	var k := knob if move_id != -1 else c
	stick.draw_circle(c, 90, Color(1, 1, 1, 0.18))
	stick.draw_circle(k, 40, Color(1, 1, 1, 0.55))
