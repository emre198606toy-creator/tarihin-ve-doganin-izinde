extends CanvasLayer

var game
var root := Control.new()
var card := PanelContainer.new()
var title := Label.new()
var body := Label.new()
var pointer := Control.new()
var tour: Button
var up: Button
var down: Button
var current := -1
var move_id := -1
var look_id := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO

func _ready() -> void:
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	pointer.set_anchors_preset(Control.PRESET_FULL_RECT)
	pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pointer.draw.connect(_draw_overlay)
	root.add_child(pointer)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.13, 0.30, 0.88)
	sb.border_color = Color("e9c36a")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(22)
	sb.set_content_margin_all(22)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 14
	card.add_theme_stylebox_override("panel", sb)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_theme_font_size_override("font_size", 21)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(390, 0)
	v.add_child(title)
	v.add_child(body)
	root.add_child(card)
	card.hide()
	tour = _button("Turu başlat", Control.PRESET_TOP_RIGHT, Vector2(-250, 22), Vector2(220, 64))
	tour.pressed.connect(func(): game.start_tour())
	up = _button("▲", Control.PRESET_BOTTOM_RIGHT, Vector2(-130, -230), Vector2(100, 90))
	down = _button("▼", Control.PRESET_BOTTOM_RIGHT, Vector2(-130, -125), Vector2(100, 90))

func _button(text: String, preset: int, offset: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 28)
	root.add_child(b)
	b.set_anchors_preset(preset)
	b.offset_left = offset.x; b.offset_top = offset.y
	b.offset_right = offset.x + size.x; b.offset_bottom = offset.y + size.y
	return b

func show_card(i: int) -> void:
	if current != i:
		current = i
		title.text = game.places[i][0]
		body.text = game.places[i][4]
		card.modulate.a = 0.0
		card.reset_size()
		create_tween().tween_property(card, "modulate:a", 1.0, 0.5)
	card.show()

func hide_card() -> void:
	card.hide()
	current = -1

func _process(_d: float) -> void:
	game.climb = float(up.button_pressed) - float(down.button_pressed)
	tour.visible = not game.touring
	if card.visible:
		# Kart, isaretin bos kalan tarafina yerlesir.
		var p: Vector2 = game.cam.unproject_position(game.places[current][1])
		var view := root.size
		var x := p.x - card.size.x - 90 if p.x > view.x * 0.5 else p.x + 90
		card.position = Vector2(clampf(x, 20, view.x - card.size.x - 20), clampf(p.y - card.size.y - 20, 100, view.y - card.size.y - 20))
	pointer.queue_redraw()

func _draw_overlay() -> void:
	if card.visible and not game.cam.is_position_behind(game.places[current][1]):
		var p: Vector2 = game.cam.unproject_position(game.places[current][1])
		var edge := Vector2(clampf(p.x, card.position.x, card.position.x + card.size.x), clampf(p.y, card.position.y, card.position.y + card.size.y))
		pointer.draw_line(p, edge, Color("ffe9a8"), 3.0, true)
		pointer.draw_circle(p, 7, Color("fff3c4"))
	if move_id != -1:
		pointer.draw_circle(origin, 90, Color(1, 1, 1, 0.18))
		pointer.draw_circle(knob, 40, Color(1, 1, 1, 0.55))
	var font := ThemeDB.fallback_font
	var hint := "Uçmak için sol tarafı sürükle, bakmak için sağ tarafı" if game.touring else "Altın halkalara yaklaş"
	pointer.draw_string_outline(font, Vector2(30, pointer.size.y - 28), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 6, Color(0, 0, 0, 0.6))
	pointer.draw_string(font, Vector2(30, pointer.size.y - 28), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.x < root.size.x * 0.45 and move_id == -1:
				move_id = e.index
				origin = e.position
				knob = e.position
			elif look_id == -1:
				look_id = e.index
		else:
			if e.index == move_id:
				move_id = -1
				game.move_input = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			game.take_control()
			var v: Vector2 = (e.position - origin).limit_length(90)
			knob = origin + v
			game.move_input = v / 90.0
		elif e.index == look_id:
			game.look(e.relative)
