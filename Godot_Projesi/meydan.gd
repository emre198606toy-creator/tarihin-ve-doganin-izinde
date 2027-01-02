extends Node3D
# Cami meydani: hazir 3D model + doseme, agaclar ve yuruyus kontrolu. 1 birim = 1 metre.
const OLCEK := 50.0
const YARI := Vector2(51.0, 52.0)   # binanin carpisma siniri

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
	l.text = "Cami Meydanı\nSol tarafı sürükle: yürü · Sağ tarafı sürükle: etrafa bak"
	l.add_theme_font_size_override("font_size", 22)
	kart.add_child(l)
	kart.position = Vector2(20, 20)
	kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arayuz.add_child(kart)

func _ciz() -> void:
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
		if e.pressed:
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
	var g := yuru + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if g != Vector2.ZERO:
		var v := Vector3(g.x, 0, g.y).rotated(Vector3.UP, yaw) * 9.0 * minf(d, 0.05)
		var p := cam.position
		for eksen in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
			var yeni: Vector3 = p + eksen
			if absf(yeni.x) > YARI.x or absf(yeni.z) > YARI.y:
				p = yeni
		p.x = clampf(p.x, -140, 140); p.z = clampf(p.z, -140, 140)
		cam.position = p
	_kamera()
	arayuz.queue_redraw()

func _kamera() -> void:
	cam.rotation = Vector3(pitch, yaw, 0)
