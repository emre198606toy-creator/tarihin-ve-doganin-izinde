extends Control
# Yer secme ekrani.
const YERLER := [["Göbeklitepe", "gobeklitepe"], ["Efes", "efes"], ["Aspendos Tiyatrosu", "aspendos"], ["Side", "side"], ["Cami Meydanı", "meydan"]]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var arka := TextureRect.new()
	var g := Gradient.new(); g.set_color(0, Color("2f78c9")); g.set_color(1, Color("f0cf97"))
	var t := GradientTexture2D.new(); t.gradient = g; t.fill_to = Vector2(0, 1)
	arka.texture = t
	arka.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arka.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(arka)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 40)
	add_child(v)
	var baslik := Label.new()
	baslik.text = "Tarihin ve Doğanın İzinde\nNereyi keşfedelim?"
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baslik.add_theme_font_size_override("font_size", 46)
	baslik.add_theme_constant_override("outline_size", 10)
	baslik.add_theme_color_override("font_outline_color", Color("17325c"))
	v.add_child(baslik)
	var izgara := GridContainer.new()
	izgara.columns = 3
	izgara.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	izgara.add_theme_constant_override("h_separation", 24)
	izgara.add_theme_constant_override("v_separation", 24)
	v.add_child(izgara)
	var kayit := ConfigFile.new()
	kayit.load("user://kayit.cfg")
	for y in YERLER:
		var b := Button.new()
		var ad: String = y[0]
		b.text = ad + ("\n★ Tamamlandı" if kayit.get_value("tamam", ad, false) else "\nKeşfet")
		b.custom_minimum_size = Vector2(360, 140)
		b.add_theme_font_size_override("font_size", 30)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("17325c"); sb.border_color = Color("e9c36a")
		sb.set_border_width_all(4); sb.set_corner_radius_all(24)
		for durum in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(durum, sb)
		b.pressed.connect(func(): get_tree().change_scene_to_file("res://%s.tscn" % y[1]))
		izgara.add_child(b)
