extends Node3D
# Cami meydani: hazir 3D model + doseme, agaclar ve yuruyus kontrolu. 1 birim = 1 metre.
const OLCEK := 50.0
const YARI := Vector2(58.0, 60.0)   # binaya fazla yaklasinca model bozuk gorunur
const GOZ := 1.7
# [x, z, yukseklik]: ustune ziplanan taslar
const TASLAR := [[-10.0, 96.0, 0.9], [12.0, 78.0, 0.9], [15.0, 78.0, 1.8], [-52.0, 64.0, 0.9]]
# [x, y, z]: y=3.4 olanlar ancak ziplayarak alinir
const YILDIZ_YERLERI := [[0.0,1.2,100.0], [-10.0,2.2,96.0], [15.0,3.1,78.0], [9.0,3.4,92.0], [-34.0,1.2,86.0], [34.0,3.4,86.0],
	[-52.0,2.2,64.0], [52.0,1.2,66.0], [-72.0,3.4,20.0], [72.0,1.2,-20.0], [-40.0,1.2,-75.0], [40.0,3.4,-75.0]]
const BILGILER := [
	[0.0, 66.0, "Taç kapı", "Cami ve medreselerde süslemeli, yüksek ana giriş kapısına taç kapı denir."],
	[60.0, 62.0, "Minare", "Ezanın okunduğu yüksek yapıdır. Balkonuna şerefe, sivri tepesine külah denir."],
	[-66.0, 0.0, "Kemer", "Kemer, üstündeki ağırlığı iki yandaki ayaklara aktarır. Böylece geniş açıklıklar geçilir."],
	[0.0, -72.0, "Kubbe", "Yarım küre biçimli örtüdür. Küçük yarım kubbeler büyük kubbenin yükünü paylaşır."],
	[0.0, 84.0, "Şadırvan", "Cami avlularında abdest almak için yapılan, çevresinde muslukları olan çeşmedir."],
]

var dikey := 0.0
var yildizlar: Array = []
var okunan := {}
var aktif := -1
var sure := 0.0
var bitti := false
var isaretler: Array = []

var cam := Camera3D.new()
var yaw := 0.0
var pitch := 0.16
var yuru := Vector2.ZERO
var yon_id := -1
var bak_id := -1
var merkez := Vector2.ZERO
var top := Vector2.ZERO
var arayuz := Control.new()
var kart: PanelContainer
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 7
	_gok()
	_zemin()
	_bina()
	_agaclar()
	_oyun_nesneleri()
	cam.position = Vector3(0, 1.7, 112)
	cam.fov = 70
	cam.far = 2000
	add_child(cam)
	cam.current = true
	_arayuz()
	_kamera()

func _gok() -> void:
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("3f7fd0")
	sm.sky_horizon_color = Color("c4daee")
	sm.ground_horizon_color = Color("c4daee")
	sm.ground_bottom_color = Color("7b7468")
	var sky := Sky.new(); sky.sky_material = sm
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c3cfe0")
	env.ambient_light_energy = 0.58
	env.fog_enabled = true
	env.fog_light_color = Color("c4daee")
	env.fog_density = 0.0016
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env
	add_child(we)
	var gunes := DirectionalLight3D.new()
	gunes.rotation_degrees = Vector3(-42, 28, 0)
	gunes.light_color = Color("fff0d6")
	gunes.light_energy = 0.72
	gunes.shadow_enabled = true
	gunes.directional_shadow_max_distance = 220
	add_child(gunes)

func _ag(mesh: Mesh, mat: Material, yer: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = mat; mi.position = yer
	add_child(mi)
	return mi

func _duz(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.roughness = 0.95
	return m

func _zemin() -> void:
	var pm := PlaneMesh.new(); pm.size = Vector2(1200, 1200)
	var tas := ShaderMaterial.new(); tas.shader = preload("res://doseme.gdshader")
	_ag(pm, tas, Vector3.ZERO)
	var cim := _duz(Color.WHITE)
	cim.albedo_texture = _doku(Color("3f6326"), Color("6f9440"))
	cim.uv1_scale = Vector3(6, 9, 1)
	for x in [-34.0, 34.0]:
		var p := PlaneMesh.new(); p.size = Vector2(30, 40)
		_ag(p, cim, Vector3(x, 0.03, 86))
		var k := BoxMesh.new(); k.size = Vector3(31, 0.35, 0.5)
		for dz in [-20.2, 20.2]:
			_ag(k, _duz(Color("b9ad98")), Vector3(x, 0.17, 86 + dz))

func _doku(a: Color, b: Color) -> NoiseTexture2D:
	var g := Gradient.new(); g.set_color(0, a); g.set_color(1, b)
	var n := FastNoiseLite.new(); n.frequency = 0.08
	var t := NoiseTexture2D.new()
	t.noise = n; t.seamless = true; t.color_ramp = g; t.width = 256; t.height = 256
	return t

func _bina() -> void:
	var b: Node3D = preload("res://modeller/cami.glb").instantiate()
	b.scale = Vector3.ONE * OLCEK
	b.position.y = 0.628 * OLCEK - 0.25
	add_child(b)

# Puruzlu yaprak kumesi: kurenin yuzeyi gurultuyle bozulur.
func _yaprak(tohum: int) -> ArrayMesh:
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 28; s.rings = 18
	var n := FastNoiseLite.new(); n.seed = tohum; n.frequency = 1.7
	var d := s.get_mesh_arrays()
	var v: PackedVector3Array = d[Mesh.ARRAY_VERTEX]
	for i in v.size():
		v[i] *= 1.0 + 0.55 * n.get_noise_3dv(v[i] * 2.0)
	d[Mesh.ARRAY_VERTEX] = v
	var a := ArrayMesh.new(); a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
	var st := SurfaceTool.new(); st.create_from(a, 0); st.generate_normals()
	return st.commit()

func _agaclar() -> void:
	var yesil := _duz(Color.WHITE)
	yesil.albedo_texture = _doku(Color("1f3a17"), Color("55752c"))
	yesil.uv1_scale = Vector3(4, 3, 1)
	var govde := _duz(Color("5b4331"))
	var kume := [_yaprak(1), _yaprak(2), _yaprak(3)]
	var sap := CylinderMesh.new(); sap.top_radius = 0.22; sap.bottom_radius = 0.38; sap.height = 3.6
	# cinarlar
	for x in [-44.0, -24.0, 24.0, 44.0]:
		for z in [70.0, 86.0, 102.0]:
			var p := Vector3(x + rng.randf_range(-2, 2), 0, z + rng.randf_range(-2, 2))
			_ag(sap, govde, p + Vector3(0, 1.8, 0))
			for i in 4:
				var y := _ag(kume[rng.randi() % 3], yesil, p + Vector3(rng.randf_range(-1.6, 1.6), 4.6 + rng.randf_range(-0.6, 1.8), rng.randf_range(-1.6, 1.6)))
				y.scale = Vector3.ONE * rng.randf_range(1.7, 2.5)
				y.rotation.y = rng.randf() * TAU
	# serviler
	for x in [-62.0, 62.0]:
		for i in 9:
			var y := _ag(kume[i % 3], yesil, Vector3(x, 5.0, -48.0 + i * 13.0))
			y.scale = Vector3(1.4, 5.2, 1.4)

func _oyun_nesneleri() -> void:
	var tas := _duz(Color("b8aa90"))
	for t in TASLAR:
		var k := BoxMesh.new(); k.size = Vector3(2.6, t[2], 2.6)
		_ag(k, tas, Vector3(t[0], t[2] / 2.0, t[1]))
	# sadirvan
	var su := _duz(Color("3d9bc9")); su.roughness = 0.1
	for d in [[3.6, 0.8, 0.4, tas], [3.2, 0.1, 0.82, su], [0.5, 2.0, 1.4, tas], [1.4, 0.25, 2.4, tas]]:
		var c := CylinderMesh.new(); c.top_radius = d[0]; c.bottom_radius = d[0]; c.height = d[1]; c.radial_segments = 24
		_ag(c, d[3], Vector3(0, d[2], 84))
	# yildizlar
	var altin := _duz(Color("ffc928"))
	altin.emission_enabled = true; altin.emission = Color("ff9d00"); altin.emission_energy_multiplier = 0.5
	var mesh := _yildiz_mesh()
	for y in YILDIZ_YERLERI:
		yildizlar.append(_ag(mesh, altin, Vector3(y[0], y[1], y[2])))
	# bilgi noktalari: isikli sutun
	for b in BILGILER:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.3, 0.8, 1.0, 0.35)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var c := CylinderMesh.new(); c.top_radius = 0.7; c.bottom_radius = 0.7; c.height = 7.0
		var konum := Vector3(b[0], 3.5, b[1])
		if b[2] == "Şadırvan":
			konum.z += 5.0
		isaretler.append(_ag(c, m, konum))

func _yildiz_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: Array = []
	for i in 10:
		var r := 0.6 if i % 2 == 0 else 0.27
		var a := PI / 2 + i * PI / 5
		n.append(Vector3(cos(a) * r, sin(a) * r, 0))
	for i in 10:
		for z in [0.18, -0.18]:
			var ucgen := [Vector3(0, 0, z), n[i], n[(i + 1) % 10]]
			if z > 0: ucgen = [ucgen[0], ucgen[2], ucgen[1]]
			for v in ucgen:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func _zipla_merkezi() -> Vector2:
	return arayuz.size - Vector2(150, 150)

func zipla() -> void:
	if dikey == 0.0 and cam.position.y - GOZ <= _zemin_yuksekligi(cam.position) + 0.01:
		dikey = 6.5

func _tas_icinde(p: Vector3, t: Array) -> bool:
	return absf(p.x - t[0]) < 1.5 and absf(p.z - t[1]) < 1.5

func _zemin_yuksekligi(p: Vector3) -> float:
	var h := 0.0
	for t in TASLAR:
		if _tas_icinde(p, t) and p.y - GOZ >= t[2] - 0.15:
			h = maxf(h, t[2])
	return h

func _engel(eski: Vector3, yeni: Vector3) -> bool:
	if absf(yeni.x) < YARI.x and absf(yeni.z) < YARI.y:
		return true
	if Vector2(yeni.x, yeni.z - 84.0).length() < 4.0:
		return true
	for t in TASLAR:
		if _tas_icinde(yeni, t) and not _tas_icinde(eski, t) and yeni.y - GOZ < t[2] - 0.15:
			return true
	return false

func _oyun(d: float) -> void:
	if not bitti:
		sure += d
	var govde := cam.position - Vector3(0, 0.7, 0)
	for y in yildizlar:
		y.rotation.y += d * 2.0
		if y.visible and Vector2(y.position.x - govde.x, y.position.z - govde.z).length() < 1.6 and absf(y.position.y - govde.y) < 1.4:
			y.visible = false
	aktif = -1
	for i in BILGILER.size():
		if Vector2(isaretler[i].position.x - govde.x, isaretler[i].position.z - govde.z).length() < 4.0:
			aktif = i
			okunan[i] = true
			isaretler[i].visible = false
	if not bitti and kalan() == 0 and okunan.size() == BILGILER.size():
		bitti = true

func kalan() -> int:
	return yildizlar.filter(func(y): return y.visible).size()

# En yakin yildiz ya da bilgi noktasi.
func _hedef() -> Vector3:
	var en := Vector3.ZERO
	var u := INF
	var hepsi := yildizlar.filter(func(y): return y.visible) + isaretler.filter(func(y): return y.visible)
	for n in hepsi:
		var k: float = cam.position.distance_to(n.position)
		if k < u:
			u = k; en = n.position
	return en

func _yazi(metin: String, y: float, boy: int, renk := Color.WHITE) -> void:
	var font := ThemeDB.fallback_font
	var p := Vector2(0, y)
	arayuz.draw_string_outline(font, p, metin, HORIZONTAL_ALIGNMENT_CENTER, arayuz.size.x, boy, 8, Color(0, 0, 0, 0.75))
	arayuz.draw_string(font, p, metin, HORIZONTAL_ALIGNMENT_CENTER, arayuz.size.x, boy, renk)

func _oyun_ciz() -> void:
	var w := arayuz.size.x
	var bulunan := yildizlar.size() - kalan()
	var puan := bulunan * 10 + okunan.size() * 20
	var ust := "Yıldız %d/%d   Bilgi %d/%d   Puan %d" % [bulunan, yildizlar.size(), okunan.size(), BILGILER.size(), puan]
	arayuz.draw_rect(Rect2(w - 520, 20, 500, 52), Color(0.07, 0.13, 0.30, 0.86))
	arayuz.draw_string(ThemeDB.fallback_font, Vector2(w - 520, 55), ust, HORIZONTAL_ALIGNMENT_CENTER, 500, 24)
	if not bitti:
		var h := _hedef()
		var yerel := (h - cam.position).rotated(Vector3.UP, -yaw)
		var aci := atan2(yerel.x, -yerel.z)
		var m := Vector2(w - 70, 130)
		var ok := PackedVector2Array([Vector2(0, -34), Vector2(22, 22), Vector2(0, 10), Vector2(-22, 22)])
		for i in ok.size():
			ok[i] = m + ok[i].rotated(aci)
		arayuz.draw_colored_polygon(ok, Color("ffc928"))
		_ok_mesafe(m, Vector2(h.x - cam.position.x, h.z - cam.position.z).length())
	var z := _zipla_merkezi()
	arayuz.draw_circle(z, 85, Color(1.0, 0.6, 0.0, 0.85))
	arayuz.draw_string(ThemeDB.fallback_font, z + Vector2(-85, 11), "ZIPLA", HORIZONTAL_ALIGNMENT_CENTER, 170, 32)
	if bitti:
		arayuz.draw_rect(Rect2(Vector2.ZERO, arayuz.size), Color(0, 0, 0, 0.55))
		_yazi("Tebrikler! Keşif tamamlandı", arayuz.size.y * 0.4, 54, Color("ffd54a"))
		_yazi("Puan %d   Süre %d dk %d sn" % [puan, int(sure) / 60, int(sure) % 60], arayuz.size.y * 0.52, 34)
		_yazi("Yeniden oynamak için dokun", arayuz.size.y * 0.66, 28)
	elif aktif != -1:
		var r := Rect2(w * 0.5 - 420, arayuz.size.y - 190, 680, 130)
		arayuz.draw_rect(r, Color(0.07, 0.13, 0.30, 0.92))
		arayuz.draw_rect(r, Color("e9c36a"), false, 3.0)
		arayuz.draw_string(ThemeDB.fallback_font, r.position + Vector2(20, 36), BILGILER[aktif][2] + "  +20", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("ffd54a"))
		arayuz.draw_multiline_string(ThemeDB.fallback_font, r.position + Vector2(20, 70), BILGILER[aktif][3], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 22)

func _ok_mesafe(m: Vector2, uzaklik: float) -> void:
	arayuz.draw_string_outline(ThemeDB.fallback_font, m + Vector2(-60, 62), "%d m" % int(uzaklik), HORIZONTAL_ALIGNMENT_CENTER, 120, 22, 6, Color(0, 0, 0, 0.7))
	arayuz.draw_string(ThemeDB.fallback_font, m + Vector2(-60, 62), "%d m" % int(uzaklik), HORIZONTAL_ALIGNMENT_CENTER, 120, 22)

func _arayuz() -> void:
	var kat := CanvasLayer.new(); add_child(kat)
	arayuz.set_anchors_preset(Control.PRESET_FULL_RECT)
	arayuz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kat.add_child(arayuz)
	arayuz.draw.connect(_ciz)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.13, 0.30, 0.86)
	sb.border_color = Color("e9c36a")
	sb.set_border_width_all(3); sb.set_corner_radius_all(18); sb.set_content_margin_all(14)
	kart = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = "Cami Meydanı: yıldızları ve mavi ışıkları bul\nSol: yürü · Sağ: bak"
	l.add_theme_font_size_override("font_size", 22)
	kart.add_child(l)
	kart.position = Vector2(20, 20)
	kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arayuz.add_child(kart)

func _ciz() -> void:
	_oyun_ciz()
	if yon_id != -1:
		arayuz.draw_circle(merkez, 90, Color(1, 1, 1, 0.18))
		arayuz.draw_circle(top, 40, Color(1, 1, 1, 0.6))
	var font := ThemeDB.fallback_font
	var yazi := "3D model: “mosque” · ilhanseyfeddin (Sketchfab) · CC BY 4.0"
	var p := Vector2(20, arayuz.size.y - 16)
	arayuz.draw_string_outline(font, p, yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0, 0, 0, 0.7))
	arayuz.draw_string(font, p, yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and bitti:
			get_tree().reload_current_scene()
		elif e.pressed and e.position.distance_to(_zipla_merkezi()) < 110:
			zipla()
		elif e.pressed:
			if e.position.x < arayuz.size.x * 0.45 and yon_id == -1:
				yon_id = e.index; merkez = e.position; top = e.position
			elif bak_id == -1:
				bak_id = e.index
		else:
			if e.index == yon_id:
				yon_id = -1; yuru = Vector2.ZERO
			if e.index == bak_id:
				bak_id = -1
	elif e is InputEventScreenDrag:
		if e.index == yon_id:
			var v: Vector2 = (e.position - merkez).limit_length(90)
			top = merkez + v; yuru = v / 90.0
		elif e.index == bak_id:
			yaw -= e.relative.x * 0.004
			pitch = clampf(pitch - e.relative.y * 0.003, -0.6, 1.2)

func _process(d: float) -> void:
	d = minf(d, 0.05)
	if Input.is_action_just_pressed("ui_accept"):
		zipla()
	var g := yuru + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if g != Vector2.ZERO:
		var v := Vector3(g.x, 0, g.y).rotated(Vector3.UP, yaw) * 9.0 * d
		var p := cam.position
		for eksen in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
			var yeni: Vector3 = p + eksen
			if not _engel(p, yeni):
				p = yeni
		p.x = clampf(p.x, -140, 140); p.z = clampf(p.z, -140, 140)
		cam.position = p
	# ziplama ve dusme
	var taban := _zemin_yuksekligi(cam.position) + GOZ
	if dikey != 0.0 or cam.position.y > taban:
		dikey -= 16.0 * d
		cam.position.y += dikey * d
		if dikey <= 0.0 and cam.position.y <= taban:
			cam.position.y = taban
			dikey = 0.0
	_oyun(d)
	_kamera()
	arayuz.queue_redraw()

func _kamera() -> void:
	cam.rotation = Vector3(pitch, yaw, 0)
