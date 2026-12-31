extends Node3D
# Stilize Istanbul: Bogaz, Galata Kulesi, Kiz Kulesi, 15 Temmuz Sehitler Koprusu.
# Her sey kodla uretilir. Kiyilar ve olcekler gercegine birebir degildir.

var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var mats := {}
var batches := {}
var meshes := {}
var cam := Camera3D.new()
var hud: CanvasLayer
var sun_dir := Vector3(0.25, 0.22, -0.94).normalized()

const GALATA := Vector3(-62, 0, 70)
const KIZ := Vector3(14, 0, -30)
const BRIDGE_Z := -270.0

# baslik, isaret noktasi, kamera yeri, bakis, metin
var places := [
	["Galata Kulesi", Vector3(-62, 52, 70), Vector3(-28, 56, 122), Vector3(-60, 37, 62),
		"Cenevizliler tarafından 1348'de yükseltilen kule, İstanbul silüetinin en tanınan yapılarındandır."],
	["Kız Kulesi", Vector3(14, 20, -30), Vector3(32, 30, 28), Vector3(10, 11, -36),
		"Boğaz'ın girişinde küçük bir adacıkta duran kule, tarih boyunca fener ve gözetleme yeri olarak kullanıldı; efsaneleriyle ünlüdür."],
	["15 Temmuz Şehitler Köprüsü", Vector3(-36, 76, BRIDGE_Z), Vector3(-45, 80, -150), Vector3(10, 30, -285),
		"1973'te açılan köprü, İstanbul Boğazı üzerinde Avrupa ile Asya'yı birleştiren ilk köprüdür."],
]
var overview := [Vector3(10, 95, 215), Vector3(-10, 20, -20)]

# kamera
var touring := true
var tour_t := 0.0
var pos := Vector3(10, 95, 215)
var yaw := 0.0
var pitch := -0.3
var move_input := Vector2.ZERO
var climb := 0.0

func _ready() -> void:
	rng.seed = 1453
	noise.seed = 7
	noise.frequency = 0.012
	_sky()
	_meshes()
	_water()
	_land()
	_city()
	_galata()
	_kiz()
	_bridge()
	_skyline()
	_mosque(Vector3(-135, 0, -15), 1.0)
	_mosque(Vector3(150, 0, -120), 0.8)
	_boats()
	_flush()
	_markers()
	add_child(cam)
	cam.fov = 62
	cam.far = 3000
	cam.current = true
	hud = preload("res://ist_hud.gd").new()
	hud.game = self
	add_child(hud)
	_update_camera(0.0)

func _sky() -> void:
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://sky.gdshader")
	sm.set_shader_parameter("sun_dir", sun_dir)
	var sky := Sky.new()
	sky.sky_material = sm
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("93a3c4")
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.1
	env.fog_enabled = true
	env.fog_light_color = Color("e9b98a")
	env.fog_density = 0.00055
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	# Isik yandan gelir: hem sicak gun batimi rengi hem yapilarda derinlik.
	sun.rotation_degrees = Vector3(-24, 58, 0)
	sun.light_color = Color("ffc27a")
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 320
	add_child(sun)

func _meshes() -> void:
	meshes["box"] = BoxMesh.new()
	for d in [["cyl", 0.5, 24], ["cone", 0.0, 24], ["roof", 0.0, 4]]:
		var c := CylinderMesh.new()
		c.top_radius = d[1]; c.bottom_radius = 0.5; c.height = 1.0
		c.radial_segments = d[2]; c.rings = 1
		meshes[d[0]] = c
	var ball := SphereMesh.new()
	ball.radius = 0.5; ball.height = 1.0; ball.radial_segments = 14; ball.rings = 7
	meshes["ball"] = ball
	var tree := SphereMesh.new()
	tree.radius = 0.5; tree.height = 1.0; tree.radial_segments = 7; tree.rings = 4
	meshes["tree"] = tree

func mat(c: Color) -> StandardMaterial3D:
	if not mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.85
		mats[c] = m
	return mats[c]

func put(kind: String, c: Color, p: Vector3, size: Vector3, rot := Vector3.ZERO) -> void:
	var key := [kind, c]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(Basis.from_euler(rot) * Basis.from_scale(size), p))

# Iki nokta arasina kiris (halat, aski).
func beam(a: Vector3, b: Vector3, w: float, c: Color) -> void:
	var d := b - a
	var basis := Basis.looking_at(d.normalized(), Vector3.RIGHT if abs(d.normalized().y) > 0.99 else Vector3.UP)
	basis = basis * Basis.from_scale(Vector3(w, w, d.length()))
	var key := ["box", c]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(basis, (a + b) / 2))

func _flush() -> void:
	for key in batches:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[key[0]]
		mm.instance_count = batches[key].size()
		for i in batches[key].size():
			mm.set_instance_transform(i, batches[key][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mat(key[1])
		add_child(mi)

func _water() -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(5000, 5000)
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://water.gdshader")
	sm.set_shader_parameter("sun_dir", sun_dir)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = sm
	add_child(mi)

# Kiyi cizgileri: Avrupa solda ve onde, Anadolu sagda.
func west_shore(z: float) -> float:
	var x := -18.0 + sin(z * 0.011) * 26.0 - maxf(0.0, -z - 150.0) * 0.06
	if z > 20.0:
		x += (z - 20.0) * 0.55
	return x

func east_shore(z: float) -> float:
	return 100.0 + sin(z * 0.014 + 1.7) * 22.0 + maxf(0.0, z) * 0.6 - maxf(0.0, -z - 340.0) * 0.12

# Karadaki yukseklik; deniz uzerinde -1.
func height(x: float, z: float) -> float:
	var inland := maxf(west_shore(z) - x, x - east_shore(z))
	if z < -720.0:
		inland = maxf(inland, -720.0 - z)
	if inland <= 0.0:
		return -1.0
	var h := 1.6 + smoothstep(4.0, 150.0, inland) * (26.0 + noise.get_noise_2d(x, z) * 30.0)
	# Galata cevresi duz tutulur ki kule net gorunsun.
	var g := Vector2(x - GALATA.x, z - GALATA.z).length()
	return lerpf(7.0, h, smoothstep(14.0, 60.0, g)) if g < 60.0 else h

func _land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 8.0
	var x := -700.0
	while x < 700.0:
		var z := -1000.0
		while z < 420.0:
			var q := [Vector2(x, z), Vector2(x + step, z), Vector2(x + step, z + step), Vector2(x, z + step)]
			var v := []
			var any := false
			for p in q:
				var h := height(p.x, p.y)
				any = any or h > 0.0
				v.append(Vector3(p.x, h if h > 0.0 else -1.5, p.y))
			if any:
				for i in [0, 1, 2, 0, 2, 3]:
					var n := noise.get_noise_2d(v[i].x * 4.0, v[i].z * 4.0)
					var c := Color("34502a").lerp(Color("5f7038"), clampf(n + 0.5, 0, 1))
					if v[i].y < 2.2:
						c = Color("8d8272")
					st.set_color(c)
					st.add_vertex(v[i])
			z += step
		x += step
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)

func _city() -> void:
	var walls := [Color("e9dcc3"), Color("d9b48a"), Color("f1ebdd"), Color("c98d6d"), Color("cfc6b4"), Color("e3c6a0")]
	var roofs := [Color("a94a2c"), Color("bd5b34"), Color("8f3f28")]
	var houses := []
	var tints := []
	var z := -640.0
	while z < 340.0:
		var x := -380.0
		while x < 420.0:
			var p := Vector3(x + rng.randf_range(-2.2, 2.2), 0, z + rng.randf_range(-2.2, 2.2))
			x += 8.5
			var h := height(p.x, p.z)
			var inland := maxf(west_shore(p.z) - p.x, p.x - east_shore(p.z))
			if h < 0.0 or inland < 4.0:
				continue
			p.y = h
			if Vector2(p.x - GALATA.x, p.z - GALATA.z).length() < 11.0 or p.distance_to(Vector3(-135, h, -15)) < 26.0 \
					or p.distance_to(Vector3(150, h, -120)) < 22.0:
				continue
			var green := noise.get_noise_2d(p.x * 2.5 + 500.0, p.z * 2.5)
			if green > 0.18 or rng.randf() < 0.12 or inland > 230.0:
				for k in 2:
					var s := rng.randf_range(3.2, 5.5)
					put("tree", Color("41582a") if k else Color("56702f"),
						p + Vector3(rng.randf_range(-3, 3), s * 0.35, rng.randf_range(-3, 3)), Vector3(s, s * 0.9, s))
				continue
			var w := rng.randf_range(4.2, 6.8)
			var d := rng.randf_range(4.2, 6.8)
			var tall := rng.randf_range(3.5, 8.0)
			var yr := rng.randf_range(-0.25, 0.25)
			houses.append(Transform3D(Basis(Vector3.UP, yr) * Basis.from_scale(Vector3(w, tall + 3.0, d)),
				p + Vector3(0, tall / 2 - 1.5, 0)))
			tints.append(walls[rng.randi() % walls.size()])
			# Dort yuzlu kiremit cati (kare tabanli piramit).
			var rb := Basis(Vector3.UP, yr) * Basis.from_scale(Vector3(w * 1.06, 2.1, d * 1.06)) * Basis(Vector3.UP, PI / 4) * Basis.from_scale(Vector3(1.414, 1, 1.414))
			var key := ["roof", roofs[rng.randi() % 3]]
			if not batches.has(key):
				batches[key] = []
			batches[key].append(Transform3D(rb, p + Vector3(0, tall + 1.05, 0)))
		z += 8.5
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = meshes["box"]
	mm.instance_count = houses.size()
	for i in houses.size():
		mm.set_instance_transform(i, houses[i])
		mm.set_instance_custom_data(i, tints[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://house.gdshader")
	mi.material_override = sm
	add_child(mi)

func _galata() -> void:
	var o := Vector3(GALATA.x, 7, GALATA.z)
	var stone := Color("bfab8a")
	var trim := Color("e2d5bb")
	var dark := Color("2c2a30")
	put("cyl", stone, o + Vector3(0, 13, 0), Vector3(11, 28, 11))
	for y in [2.0, 9.0, 17.0, 26.5]:
		put("cyl", trim, o + Vector3(0, y, 0), Vector3(11.5, 0.5, 11.5))
	for y in [6.0, 13.0, 21.0]:
		for i in 8:
			var a: float = TAU * i / 8.0 + y
			put("box", dark, o + Vector3(sin(a) * 5.45, y, cos(a) * 5.45), Vector3(0.8, 1.7, 0.3), Vector3(0, a, 0))
	# kemerli kat
	put("cyl", trim, o + Vector3(0, 30, 0), Vector3(12, 5.6, 12))
	for i in 14:
		var a := TAU * i / 14.0
		var d := Vector3(sin(a), 0, cos(a))
		put("box", dark, o + d * 5.95 + Vector3(0, 29.6, 0), Vector3(1.4, 2.8, 0.25), Vector3(0, a, 0))
		put("cyl", dark, o + d * 5.93 + Vector3(0, 31.0, 0), Vector3(1.4, 0.3, 1.4), Vector3(PI / 2, a, 0))
	# balkon ve korkuluk
	put("cyl", stone, o + Vector3(0, 33.2, 0), Vector3(14, 0.8, 14))
	for i in 40:
		var a := TAU * i / 40.0
		put("box", dark, o + Vector3(sin(a) * 6.8, 34.4, cos(a) * 6.8), Vector3(0.15, 1.6, 0.15))
		put("box", dark, o + Vector3(sin(a) * 6.8, 35.2, cos(a) * 6.8), Vector3(1.15, 0.15, 0.15), Vector3(0, a, 0))
	put("cyl", trim, o + Vector3(0, 36.2, 0), Vector3(9.6, 5.2, 9.6))
	for i in 12:
		var a := TAU * i / 12.0
		put("box", dark, o + Vector3(sin(a) * 4.75, 36.0, cos(a) * 4.75), Vector3(1.1, 2.4, 0.25), Vector3(0, a, 0))
	put("cyl", trim, o + Vector3(0, 39.1, 0), Vector3(11, 0.7, 11))
	put("cone", Color("56657a"), o + Vector3(0, 47.4, 0), Vector3(10.4, 16, 10.4))
	put("cyl", Color("d8a83c"), o + Vector3(0, 57.0, 0), Vector3(0.35, 4.5, 0.35))
	for d in [[55.8, 1.3], [57.4, 0.9], [59.4, 0.5]]:
		put("ball", Color("e8b844"), o + Vector3(0, d[0], 0), Vector3.ONE * d[1])

func _kiz() -> void:
	var o := KIZ
	var white := Color("eee7da")
	var red := Color("a8432b")
	put("box", Color("6d665c"), o + Vector3(0, 0.3, 0), Vector3(24, 1.6, 17))
	put("box", Color("cfc8ba"), o + Vector3(0, 1.3, 0), Vector3(21, 0.6, 14))
	for i in 70:
		var a := TAU * i / 70.0
		put("tree", Color("58524a"), o + Vector3(cos(a) * 13.0, 0.3, sin(a) * 9.5), Vector3.ONE * rng.randf_range(1.6, 2.8))
	put("box", white, o + Vector3(3.5, 3.4, 0), Vector3(10, 3.8, 8))
	put("roof", red, o + Vector3(3.5, 6.5, 0), Vector3(15, 2.6, 12), Vector3(0, PI / 4, 0))
	for x in [0.5, 2.5, 4.5, 6.5]:
		put("box", Color("33303a"), o + Vector3(x, 3.4, 4.05), Vector3(0.8, 1.5, 0.1))
	put("box", white, o + Vector3(-4, 6.6, 0), Vector3(5.6, 10.2, 5.6))
	put("box", Color("cfc8ba"), o + Vector3(-4, 11.9, 0), Vector3(7, 0.5, 7))
	put("cyl", white, o + Vector3(-4, 14.0, 0), Vector3(4.6, 3.8, 4.6))
	for i in 8:
		var a := TAU * i / 8.0
		put("box", Color("33303a"), o + Vector3(-4 + sin(a) * 2.28, 14.1, cos(a) * 2.28), Vector3(0.8, 1.6, 0.15), Vector3(0, a, 0))
	put("ball", Color("56657a"), o + Vector3(-4, 16.0, 0), Vector3(5, 4, 5))
	put("cone", Color("56657a"), o + Vector3(-4, 18.6, 0), Vector3(1.8, 2.6, 1.8))
	put("cyl", Color("d8d0c0"), o + Vector3(-4, 22.0, 0), Vector3(0.18, 5, 0.18))
	put("box", Color("d01e1e"), o + Vector3(-2.9, 23.6, 0), Vector3(2.2, 1.3, 0.1))

func cable_y(x: float, x0: float, x1: float) -> float:
	var u := (x - x0) / (x1 - x0) * 2.0 - 1.0
	return 30.0 + u * u * 40.0

func _bridge() -> void:
	var z := BRIDGE_Z
	var steel := Color("d5d8de")
	var x0 := west_shore(z) - 6.0
	var x1 := east_shore(z) + 6.0
	var deck := 26.0
	put("box", Color("8d929c"), Vector3((x0 + x1) / 2, deck - 0.9, z), Vector3(x1 - x0 + 190, 1.6, 15))
	put("box", Color("3b3d44"), Vector3((x0 + x1) / 2, deck, z), Vector3(x1 - x0 + 190, 0.3, 12))
	for i in 46:
		var cols := [Color("d9a521"), Color("e8e8e8"), Color("b8342c"), Color("22262e")]
		put("box", cols[i % 4], Vector3(rng.randf_range(x0 - 60, x1 + 60), deck + 0.7, z + (-3.0 if i % 2 else 3.0)), Vector3(3, 1.1, 1.6))
	for x in [x0, x1]:
		for s in [-6.6, 6.6]:
			put("box", steel, Vector3(x, 34, z + s), Vector3(3.4, 74, 2.6))
		for y in [20.0, 52.0, 69.0]:
			put("box", steel, Vector3(x, y, z), Vector3(3, 2.4, 14))
	for s in [-6.6, 6.6]:
		var n := 30
		for i in n:
			var a: float = lerpf(x0, x1, i / float(n))
			var b: float = lerpf(x0, x1, (i + 1) / float(n))
			beam(Vector3(a, cable_y(a, x0, x1), z + s), Vector3(b, cable_y(b, x0, x1), z + s), 0.7, steel)
			if i > 0:
				beam(Vector3(a, deck, z + s), Vector3(a, cable_y(a, x0, x1), z + s), 0.22, steel)
		beam(Vector3(x0, 70, z + s), Vector3(x0 - 85, deck, z + s), 0.7, steel)
		beam(Vector3(x1, 70, z + s), Vector3(x1 + 85, deck, z + s), 0.7, steel)

func _skyline() -> void:
	var glass := [Color("7d879c"), Color("96909c"), Color("6c7890")]
	for i in 70:
		var x := rng.randf_range(-620, 620)
		var z := rng.randf_range(-950, -760)
		var h := rng.randf_range(30, 120) if i % 4 == 0 else rng.randf_range(18, 55)
		var w := rng.randf_range(9, 18)
		var base := maxf(height(x, z), 0.0)
		put("box", glass[i % 3], Vector3(x, base + h / 2 - 2, z), Vector3(w, h, w))
		put("roof", glass[(i + 1) % 3], Vector3(x, base + h + 3, z), Vector3(w * 1.2, 10, w * 1.2), Vector3(0, PI / 4, 0))

func _mosque(c: Vector3, s: float) -> void:
	var o := Vector3(c.x, maxf(height(c.x, c.z), 1.0), c.z)
	var stone := Color("ddd3c0")
	var lead := Color("6f7f92")
	put("box", stone, o + Vector3(0, 5, 0) * s, Vector3(26, 11, 24) * s)
	put("cyl", stone, o + Vector3(0, 12, 0) * s, Vector3(17, 4, 17) * s)
	put("ball", lead, o + Vector3(0, 14, 0) * s, Vector3(17, 13, 17) * s)
	for d in [Vector2(-10, -9), Vector2(10, -9), Vector2(-10, 9), Vector2(10, 9)]:
		put("ball", lead, o + Vector3(d.x, 10.5, d.y) * s, Vector3(8, 6.5, 8) * s)
	for d in [Vector2(-16, -14), Vector2(16, -14), Vector2(-16, 14), Vector2(16, 14)]:
		put("cyl", stone, o + Vector3(d.x, 17, d.y) * s, Vector3(2, 34, 2) * s)
		put("cyl", stone, o + Vector3(d.x, 24, d.y) * s, Vector3(3.2, 1, 3.2) * s)
		put("cone", lead, o + Vector3(d.x, 38, d.y) * s, Vector3(2.3, 8, 2.3) * s)

func _boats() -> void:
	var spots := [Vector2(40, 40), Vector2(62, -80), Vector2(30, -170), Vector2(68, 95), Vector2(50, -360), Vector2(16, 72)]
	for z in [40.0, 14.0, -12.0]:
		spots.append(Vector2(west_shore(z) + 9.0, z))
	for p in spots:
		var yr := rng.randf_range(-0.5, 0.5) + PI / 2
		var b := Basis(Vector3.UP, yr)
		var o: Vector3 = Vector3(p.x, 0, p.y)
		put("box", Color("f4f1ea"), o + Vector3(0, 1.1, 0), Vector3(12, 2, 4), Vector3(0, yr, 0))
		put("roof", Color("f4f1ea"), o + b * Vector3(7.4, 1.1, 0), Vector3(2.8, 2, 4), Vector3(0, yr, -PI / 2))
		put("box", Color("e4ded2"), o + Vector3(0, 2.8, 0), Vector3(8.5, 1.5, 3.2), Vector3(0, yr, 0))
		put("box", Color("3b4552"), o + Vector3(0, 2.9, 0), Vector3(8.6, 0.6, 3.25), Vector3(0, yr, 0))
		put("cyl", Color("c9932c"), o + Vector3(0, 4.3, 0), Vector3(1.3, 1.7, 1.3))
		# kopuk izi
		for i in range(1, 9):
			put("box", Color("cfe0e2"), o - b * Vector3(6.0 + i * 2.6, 0, 0) + Vector3(0, 0.05, 0), Vector3(1.8, 0.05, 2.0 - i * 0.2), Vector3(0, yr, 0))

var rings: Array[MeshInstance3D] = []

func _markers() -> void:
	for p in places:
		var t := TorusMesh.new()
		t.inner_radius = 1.7; t.outer_radius = 2.4
		var mi := MeshInstance3D.new()
		mi.mesh = t
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color("ffe28a")
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.disable_fog = true
		mi.material_override = m
		var basis_holder := Node3D.new()
		basis_holder.position = p[1]
		add_child(basis_holder)
		mi.rotation.x = PI / 2
		m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		basis_holder.add_child(mi)
		rings.append(mi)

# ---- kamera ----
const LEG := 9.0   # turda her durak (saniye)

func stop_pose(i: int) -> Array:
	return overview if i == 0 else [places[i - 1][2], places[i - 1][3]]

func start_tour() -> void:
	touring = true
	tour_t = 0.0

func take_control() -> void:
	if not touring:
		return
	touring = false
	pos = cam.position
	var f := -cam.basis.z
	yaw = atan2(-f.x, -f.z)
	pitch = asin(clampf(f.y, -1, 1))
	hud.hide_card()

func look(rel: Vector2) -> void:
	take_control()
	yaw -= rel.x * 0.004
	pitch = clampf(pitch - rel.y * 0.003, -1.2, 0.4)

func _update_camera(delta: float) -> void:
	if touring:
		tour_t += delta
		var n := places.size() + 1
		var i := int(tour_t / LEG) % n
		var u := fmod(tour_t, LEG) / LEG
		var from := stop_pose(i)
		var to := stop_pose((i + 1) % n)
		var k := smoothstep(0.42, 1.0, u)   # once bekle, sonra uc
		var p: Vector3 = from[0].lerp(to[0], k)
		p.y += sin(k * PI) * 25.0
		var target: Vector3 = from[1].lerp(to[1], k)
		var drift := Vector3(sin(tour_t * 0.25) * 4.0, sin(tour_t * 0.17) * 1.5, 0)
		cam.position = p + drift
		cam.look_at(target)
		if hud:
			if i > 0 and u < 0.42:
				hud.show_card(i - 1)
			else:
				hud.hide_card()
	else:
		var b := Basis.from_euler(Vector3(pitch, yaw, 0))
		var dir := b * Vector3(move_input.x, 0, move_input.y)
		dir.y += climb
		pos += dir * 55.0 * delta
		pos.x = clampf(pos.x, -350, 350)
		pos.z = clampf(pos.z, -550, 330)
		pos.y = clampf(pos.y, maxf(height(pos.x, pos.z), 0.0) + 14.0, 200.0)
		cam.position = pos
		cam.basis = b
		var near := -1
		var best := 85.0
		for i in places.size():
			var d := pos.distance_to(places[i][1])
			if d < best:
				best = d
				near = i
		if near >= 0:
			hud.show_card(near)
		else:
			hud.hide_card()

func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for r in rings:
		r.scale = Vector3.ONE * (1.0 + sin(t * 3.0) * 0.12)
		if cam.is_inside_tree():
			r.get_parent().look_at(cam.position, Vector3.UP, true)
	_update_camera(delta)
