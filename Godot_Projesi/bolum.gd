extends Node3D
# Butun bolumlerin ortak kismi: yuruyus, ziplama, yildizlar, bilgi noktalari, arayuz. 1 birim = 1 metre.
const GOZ := 1.7

# Bolumlerin _kur() icinde doldurdugu alanlar
var ad := ""
var kaynak_yazi := ""
var baslangic := Vector3(0, 0, 30)
var bakis_yonu := 0.0
var sinir := 70.0
var kutular: Array = []    # [x, z, yari_x, yari_z, yukseklik]
var yildiz_yerleri: Array = []  # [x, z, yuksek_mi]
var bilgiler: Array = []   # [x, z, baslik, metin]

var cam := Camera3D.new()
var yaw := 0.0
var pitch := 0.1
var yuru := Vector2.ZERO
var yon_id := -1
var bak_id := -1
var merkez := Vector2.ZERO
var top := Vector2.ZERO
var arayuz := Control.new()
var dikey := 0.0
var yildizlar: Array = []
var isaretler: Array = []
var okunan := {}
var aktif := -1
var sure := 0.0
var bitti := false
var rng := RandomNumberGenerator.new()
var mats := {}

func _ready() -> void:
	rng.seed = 11
	_kur()
	_oyun_nesneleri()
	cam.position = Vector3(baslangic.x, yukseklik(baslangic.x, baslangic.z) + GOZ, baslangic.z)
	yaw = bakis_yonu
	cam.fov = 70
	cam.far = 2000
	add_child(cam)
	cam.current = true
	var kat := CanvasLayer.new(); add_child(kat)
	arayuz.set_anchors_preset(Control.PRESET_FULL_RECT)
	arayuz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kat.add_child(arayuz)
	arayuz.draw.connect(_ciz)
	cam.rotation = Vector3(pitch, yaw, 0)

func _kur() -> void:
	pass

# Bolumun egimli/basamakli zemini varsa bunu degistirir.
func arazi(_x: float, _z: float) -> float:
	return 0.0

func yukseklik(x: float, z: float) -> float:
	var h := arazi(x, z)
	for k in kutular:
		if absf(x - k[0]) < k[2] and absf(z - k[1]) < k[3]:
			h = maxf(h, k[4])
	return h

# ---------- sahne yardimcilari ----------
func gok(ust: Color, ufuk: Color, gunes_acisi: Vector3, sis := 0.0016) -> void:
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = ust
	sm.sky_horizon_color = ufuk
	sm.ground_horizon_color = ufuk
	sm.ground_bottom_color = Color("7b7468")
	var sky := Sky.new(); sky.sky_material = sm
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c3cfe0")
	env.ambient_light_energy = 0.42
	env.fog_enabled = true
	env.fog_light_color = ufuk
	env.fog_density = sis
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env
	add_child(we)
	var gunes := DirectionalLight3D.new()
	gunes.rotation_degrees = gunes_acisi
	gunes.light_color = Color("ffeccc")
	gunes.light_energy = 0.62
	gunes.shadow_enabled = true
	gunes.directional_shadow_max_distance = 110
	add_child(gunes)

func doku(a: Color, b: Color, siklik := 0.08) -> NoiseTexture2D:
	var g := Gradient.new(); g.set_color(0, a); g.set_color(1, b)
	var n := FastNoiseLite.new(); n.frequency = siklik; n.fractal_octaves = 5
	var t := NoiseTexture2D.new()
	t.noise = n; t.seamless = true; t.color_ramp = g; t.width = 256; t.height = 256
	return t

# Dunya koordinatina gore lekeli tas/toprak.
func mat(a: Color, b: Color, olcek := 0.25) -> StandardMaterial3D:
	var key := [a, b, olcek]
	if not mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = doku(a, b, 0.03)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * olcek
		m.roughness = 0.95
		# yuzey puruzu
		var puruz := NoiseTexture2D.new()
		var n := FastNoiseLite.new(); n.frequency = 0.045; n.fractal_octaves = 4
		puruz.noise = n; puruz.seamless = true; puruz.as_normal_map = true; puruz.bump_strength = 6.0
		m.normal_enabled = true; m.normal_texture = puruz; m.normal_scale = 0.8
		mats[key] = m
	return mats[key]

func ag(mesh: Mesh, m: Material, yer: Vector3, don := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = m; mi.position = yer; mi.rotation = don
	add_child(mi)
	return mi

func kutu(m: Material, yer: Vector3, boy: Vector3, don := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = boy
	return ag(b, m, yer, don)

# Gorunen ve uzerine cikilabilen/carpilan blok. y = tabani.
func blok(m: Material, x: float, z: float, y: float, boy: Vector3) -> void:
	kutu(m, Vector3(x, y + boy.y / 2.0, z), boy)
	kutular.append([x, z, boy.x / 2.0 + 0.25, boy.z / 2.0 + 0.25, y + boy.y])

func silindir(m: Material, yer: Vector3, r_alt: float, r_ust: float, h: float, don := Vector3.ZERO) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.bottom_radius = r_alt; c.top_radius = r_ust; c.height = h; c.radial_segments = 24
	return ag(c, m, yer, don)

var _yivli := {}
# Yivli antik sutun govdesi (yaricap 1, boy 1).
func _yivli_mesh() -> ArrayMesh:
	if _yivli.has(0):
		return _yivli[0]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 96
	var p := func(i: int, y: float) -> Vector3:
		var a := TAU * i / n
		var r := (1.0 - 0.07 * absf(sin(a * 8.0))) * (1.0 - 0.14 * y)
		return Vector3(cos(a) * r, y, sin(a) * r)
	for i in n:
		for v in [p.call(i, 0.0), p.call(i + 1, 0.0), p.call(i + 1, 1.0), p.call(i, 0.0), p.call(i + 1, 1.0), p.call(i, 1.0)]:
			st.add_vertex(v)
	st.generate_normals()
	_yivli[0] = st.commit()
	return _yivli[0]

# Kaide, yivli govde ve baslik.
func sutun(m: Material, x: float, z: float, y: float, h: float, r: float, carp := true) -> void:
	kutu(m, Vector3(x, y + r * 0.2, z), Vector3(r * 2.7, r * 0.4, r * 2.7))
	var g := ag(_yivli_mesh(), m, Vector3(x, y + r * 0.4, z))
	g.scale = Vector3(r, h - r * 1.4, r)
	silindir(m, Vector3(x, y + h - r * 0.75, z), r * 0.88, r * 1.3, r * 0.5)
	kutu(m, Vector3(x, y + h - r * 0.25, z), Vector3(r * 2.7, r * 0.5, r * 2.7))
	if carp:
		kutular.append([x, z, r + 0.35, r + 0.35, y + h])

# Zemin: iki renkli gurultulu duzlem.
func zemin(a: Color, b: Color, olcek := 0.06, boy := 900.0) -> void:
	var pm := PlaneMesh.new(); pm.size = Vector2(boy, boy)
	ag(pm, mat(a, b, olcek), Vector3.ZERO)

# Dagilmis tas parcalari.
func taslar_serp(m: Material, adet: int, yaricap: float, bos := 0.0) -> void:
	var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 7; s.rings = 3
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = s
	mm.instance_count = adet
	for i in adet:
		var a := rng.randf() * TAU
		var u := rng.randf_range(bos, yaricap)
		var b := Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf())).scaled(Vector3(rng.randf_range(0.2, 0.9), rng.randf_range(0.15, 0.4), rng.randf_range(0.2, 0.9)))
		var x := cos(a) * u
		var z := sin(a) * u
		mm.set_instance_transform(i, Transform3D(b, Vector3(x, arazi(x, z) + 0.05, z)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m
	add_child(mi)

# Uzak tepeler.
func tepeler(m: Material, uzaklik: float) -> void:
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 20; s.rings = 8
	for i in 14:
		var a := TAU * i / 14.0 + rng.randf() * 0.3
		var t := ag(s, m, Vector3(cos(a) * uzaklik, -4, sin(a) * uzaklik))
		t.scale = Vector3(rng.randf_range(60, 120), rng.randf_range(16, 38), rng.randf_range(60, 120))

# ---------- oyun ----------
func _oyun_nesneleri() -> void:
	var altin := StandardMaterial3D.new()
	altin.albedo_color = Color("ffc928")
	altin.emission_enabled = true; altin.emission = Color("ff9d00"); altin.emission_energy_multiplier = 0.5
	var mesh := _yildiz_mesh()
	for y in yildiz_yerleri:
		var h := yukseklik(y[0], y[1]) + (3.4 if y[2] else 1.2)
		yildizlar.append(ag(mesh, altin, Vector3(y[0], h, y[1])))
	var isik := StandardMaterial3D.new()
	isik.albedo_color = Color(0.3, 0.8, 1.0, 0.35)
	isik.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	isik.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for b in bilgiler:
		var h := yukseklik(b[0], b[1])
		isaretler.append(silindir(isik, Vector3(b[0], h + 3.5, b[1]), 0.6, 0.6, 7.0))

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

func _menu_kutusu() -> Rect2:
	return Rect2(20, 20, 150, 60)

func zipla() -> void:
	if dikey == 0.0 and cam.position.y - GOZ <= yukseklik(cam.position.x, cam.position.z) + 0.05:
		dikey = 6.5

func kalan() -> int:
	return yildizlar.filter(func(y): return y.visible).size()

func puan() -> int:
	return (yildizlar.size() - kalan()) * 10 + okunan.size() * 20

func _oyun(d: float) -> void:
	if not bitti:
		sure += d
	var govde := cam.position - Vector3(0, 0.7, 0)
	for y in yildizlar:
		y.rotation.y += d * 2.0
		if y.visible and Vector2(y.position.x - govde.x, y.position.z - govde.z).length() < 1.6 and absf(y.position.y - govde.y) < 1.4:
			y.visible = false
	aktif = -1
	for i in bilgiler.size():
		if Vector2(bilgiler[i][0] - govde.x, bilgiler[i][1] - govde.z).length() < 3.5:
			aktif = i
			okunan[i] = true
			isaretler[i].visible = false
	if not bitti and kalan() == 0 and okunan.size() == bilgiler.size():
		bitti = true
		var kayit := ConfigFile.new()
		kayit.load("user://kayit.cfg")
		kayit.set_value("tamam", ad, true)
		kayit.save("user://kayit.cfg")

func _hedef() -> Vector3:
	var en := Vector3.ZERO
	var u := INF
	for n in yildizlar + isaretler:
		if n.visible and cam.position.distance_to(n.position) < u:
			u = cam.position.distance_to(n.position); en = n.position
	return en

func _process(d: float) -> void:
	d = minf(d, 0.05)
	if Input.is_action_just_pressed("ui_accept"):
		zipla()
	var g := yuru + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var ayak := cam.position.y - GOZ
	if g != Vector2.ZERO:
		var v := Vector3(g.x, 0, g.y).rotated(Vector3.UP, yaw) * 8.0 * d
		var p := cam.position
		for eksen in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
			var yeni: Vector3 = p + eksen
			# alcak basamaga yurunur, yuksek olan engeldir
			if yukseklik(yeni.x, yeni.z) <= ayak + 0.55:
				p = yeni
		cam.position.x = clampf(p.x, -sinir, sinir)
		cam.position.z = clampf(p.z, -sinir, sinir)
	var taban := yukseklik(cam.position.x, cam.position.z) + GOZ
	if dikey == 0.0 and cam.position.y - taban < 0.6:
		cam.position.y = move_toward(cam.position.y, taban, 5.0 * d)
	else:
		dikey -= 16.0 * d
		cam.position.y += dikey * d
		if dikey <= 0.0 and cam.position.y <= taban:
			cam.position.y = taban
			dikey = 0.0
	_oyun(d)
	cam.rotation = Vector3(pitch, yaw, 0)
	arayuz.queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			if bitti or _menu_kutusu().has_point(e.position):
				get_tree().change_scene_to_file("res://menu.tscn")
			elif e.position.distance_to(_zipla_merkezi()) < 110:
				zipla()
			elif e.position.x < arayuz.size.x * 0.45 and yon_id == -1:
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
			pitch = clampf(pitch - e.relative.y * 0.003, -0.8, 1.2)

# ---------- arayuz ----------
func _yazi(metin: String, p: Vector2, gen: float, boy: int, renk := Color.WHITE) -> void:
	var font := ThemeDB.fallback_font
	arayuz.draw_string_outline(font, p, metin, HORIZONTAL_ALIGNMENT_CENTER, gen, boy, 7, Color(0, 0, 0, 0.75))
	arayuz.draw_string(font, p, metin, HORIZONTAL_ALIGNMENT_CENTER, gen, boy, renk)

func _ciz() -> void:
	var w := arayuz.size.x
	var lacivert := Color(0.07, 0.13, 0.30, 0.88)
	if yon_id != -1:
		arayuz.draw_circle(merkez, 90, Color(1, 1, 1, 0.18))
		arayuz.draw_circle(top, 40, Color(1, 1, 1, 0.6))
	var m := _menu_kutusu()
	arayuz.draw_rect(m, lacivert)
	arayuz.draw_rect(m, Color("e9c36a"), false, 3.0)
	_yazi("◀ Menü", m.position + Vector2(0, 40), m.size.x, 26)
	_yazi(ad, Vector2(190, 58), 320, 28, Color("ffe9a8"))
	arayuz.draw_rect(Rect2(w - 520, 20, 500, 52), lacivert)
	_yazi("Yıldız %d/%d   Bilgi %d/%d   Puan %d" % [yildizlar.size() - kalan(), yildizlar.size(), okunan.size(), bilgiler.size(), puan()], Vector2(w - 520, 55), 500, 24)
	if kaynak_yazi != "":
		arayuz.draw_string_outline(ThemeDB.fallback_font, Vector2(20, arayuz.size.y - 16), kaynak_yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0, 0, 0, 0.7))
		arayuz.draw_string(ThemeDB.fallback_font, Vector2(20, arayuz.size.y - 16), kaynak_yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	if not bitti:
		var h := _hedef()
		var yerel := (h - cam.position).rotated(Vector3.UP, -yaw)
		var c := Vector2(w - 70, 130)
		var ok := PackedVector2Array([Vector2(0, -34), Vector2(22, 22), Vector2(0, 10), Vector2(-22, 22)])
		for i in ok.size():
			ok[i] = c + ok[i].rotated(atan2(yerel.x, -yerel.z))
		arayuz.draw_colored_polygon(ok, Color("ffc928"))
		_yazi("%d m" % int(Vector2(yerel.x, yerel.z).length()), c + Vector2(-60, 62), 120, 22)
	var z := _zipla_merkezi()
	arayuz.draw_circle(z, 85, Color(1.0, 0.6, 0.0, 0.85))
	_yazi("ZIPLA", z + Vector2(-85, 11), 170, 32)
	if bitti:
		arayuz.draw_rect(Rect2(Vector2.ZERO, arayuz.size), Color(0, 0, 0, 0.55))
		_yazi("Tebrikler! Keşif tamamlandı", Vector2(0, arayuz.size.y * 0.4), w, 54, Color("ffd54a"))
		_yazi("Puan %d   Süre %d dk %d sn" % [puan(), int(sure) / 60, int(sure) % 60], Vector2(0, arayuz.size.y * 0.52), w, 34)
		_yazi("Menüye dönmek için dokun", Vector2(0, arayuz.size.y * 0.66), w, 28)
	elif aktif != -1:
		var r := Rect2(w * 0.5 - 420, arayuz.size.y - 210, 680, 150)
		arayuz.draw_rect(r, Color(0.07, 0.13, 0.30, 0.93))
		arayuz.draw_rect(r, Color("e9c36a"), false, 3.0)
		arayuz.draw_string(ThemeDB.fallback_font, r.position + Vector2(20, 36), bilgiler[aktif][2] + "  +20", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("ffd54a"))
		arayuz.draw_multiline_string(ThemeDB.fallback_font, r.position + Vector2(20, 70), bilgiler[aktif][3], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 22)
