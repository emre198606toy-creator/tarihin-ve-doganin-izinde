extends "res://bolum.gd"
# Gobeklitepe: T bicimli dikili taslar ve cember duvarlar (temsili).
const CEMBERLER := [[0.0, 0.0, 11.0], [-24.0, -8.0, 8.0], [22.0, -14.0, 8.5]]

func _kur() -> void:
	ad = "Göbeklitepe"
	baslangic = Vector3(0, 0, 32)
	sinir = 55.0
	gok(Color("3f7cc2"), Color("e6d3b4"), Vector3(-34, 50, 0), 0.0025)
	zemin(Color("7a5c38"), Color("b8945f"), 0.09)
	_tepe_halkasi()
	var tas := mat(Color("9c875f"), Color("e2d2aa"), 0.45)
	var duvar := mat(Color("6f5d40"), Color("b7a279"), 0.6)
	var kayalar := [_kaya(3), _kaya(8), _kaya(15), _kaya(21)]
	var dizi: Array = [[], [], [], []]
	for c in CEMBERLER:
		var cevre: float = TAU * c[2]
		for sira in 5:
			var adet := int(cevre / 0.62)
			for i in adet:
				var a := TAU * (i + 0.5 * (sira % 2)) / adet
				if absf(wrapf(a - PI / 2, -PI, PI)) < 0.32:
					continue  # giris
				var r: float = c[2] + rng.randf_range(-0.12, 0.12)
				var yer := Vector3(c[0] + cos(a) * r, 0.11 + sira * 0.2, c[1] + sin(a) * r)
				var olcek := Vector3(rng.randf_range(0.3, 0.46), rng.randf_range(0.12, 0.17), rng.randf_range(0.34, 0.5))
				dizi[rng.randi() % 4].append(Transform3D(Basis(Vector3.UP, -a + PI / 2 + rng.randf_range(-0.2, 0.2)) * Basis.from_scale(olcek), yer))
		for i in int(cevre / 1.2):
			var a := TAU * i / int(cevre / 1.2)
			if absf(wrapf(a - PI / 2, -PI, PI)) >= 0.32:
				kutular.append([c[0] + cos(a) * c[2], c[1] + sin(a) * c[2], 0.65, 0.65, 1.0])
		for i in 7:
			var a := TAU * i / 7.0 + PI / 2 + TAU / 14.0
			_t_tasi(tas, c[0] + cos(a) * (c[2] - 1.9), c[1] + sin(a) * (c[2] - 1.9), 3.0, -a + PI / 2, i)
		for i in 2:
			_t_tasi(tas, c[0] + (-1.6 if i == 0 else 1.6), c[1], 5.2, PI / 2, i + 1)
	# dokuntu taslari
	for i in 900:
		var a := rng.randf() * TAU
		var u := rng.randf_range(12.0, 70.0)
		var o := rng.randf_range(0.06, 0.3) if rng.randf() < 0.95 else rng.randf_range(0.5, 1.1)
		dizi[rng.randi() % 4].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(o, o * 0.55, o)), Vector3(cos(a) * u, o * 0.15, sin(a) * u)))
	for i in 4:
		_cok(kayalar[i], duvar, dizi[i])
	_otlar()
	yildiz_yerleri = [[0.0,18.0,false], [0.0,4.0,false], [11.0,0.0,false], [-11.0,0.0,true], [0.0,-11.0,false], [-24.0,-4.0,false],
		[-24.0,-16.0,true], [22.0,-9.0,false], [30.5,-14.0,false], [12.0,16.0,true]]
	bilgiler = [
		[0.0, 13.5, "Göbeklitepe", "Şanlıurfa yakınındadır. En eski yapıları yaklaşık 11-12 bin yıl önceye uzanır."],
		[0.0, -3.5, "T biçimli taşlar", "Büyük T taşlarının bazıları 5 metreyi aşar. Kollar ve eller işlendiği için insanı andırdıkları düşünülür."],
		[-24.0, -8.0, "Hayvan kabartmaları", "Taşlarda tilki, yaban domuzu, yılan ve kuş gibi hayvan figürleri bulunur."],
		[22.0, -14.0, "Dünya Mirası", "Göbeklitepe 2018 yılında UNESCO Dünya Mirası Listesi'ne alındı."],
	]

# Koseli, asinmis tas: gurultuyle bozulmus kure, duz yuzlu.
func _kaya(tohum: int) -> ArrayMesh:
	var k := SphereMesh.new(); k.radius = 1.0; k.height = 2.0; k.radial_segments = 11; k.rings = 7
	var n := FastNoiseLite.new(); n.seed = tohum; n.frequency = 1.1
	var d := k.get_mesh_arrays()
	var v: PackedVector3Array = d[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = d[Mesh.ARRAY_INDEX]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1)
	for i in idx:
		var p := v[i]
		# kureyi kutuya yaklastir
		p = Vector3(signf(p.x) * pow(absf(p.x), 0.6), signf(p.y) * pow(absf(p.y), 0.6), signf(p.z) * pow(absf(p.z), 0.6))
		st.add_vertex(p * (1.0 + 0.4 * n.get_noise_3dv(v[i] * 1.5)))
	st.generate_normals()
	return st.commit()

func _cok(mesh: Mesh, m: Material, donusumler: Array) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh
	mm.instance_count = donusumler.size()
	for i in donusumler.size():
		mm.set_instance_transform(i, donusumler[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m
	add_child(mi)

# Kenarlari kirik, yuzeyi dalgali tas blok.
func _asinmis(boy: Vector3, tohum: int) -> ArrayMesh:
	var k := BoxMesh.new(); k.size = boy
	k.subdivide_width = 6; k.subdivide_height = 20; k.subdivide_depth = 4
	var n := FastNoiseLite.new(); n.seed = tohum; n.frequency = 1.3
	var d := k.get_mesh_arrays()
	var v: PackedVector3Array = d[Mesh.ARRAY_VERTEX]
	var yari := boy / 2.0
	for i in v.size():
		var p := v[i]
		var kose := Vector3(clampf(p.x, -yari.x + 0.07, yari.x - 0.07), clampf(p.y, -yari.y + 0.07, yari.y - 0.07), clampf(p.z, -yari.z + 0.07, yari.z - 0.07))
		p = kose + (p - kose).normalized() * 0.07
		v[i] = p + Vector3(n.get_noise_3dv(p), n.get_noise_3dv(p + Vector3(9, 0, 0)) * 0.6, n.get_noise_3dv(p + Vector3(0, 9, 0))) * 0.09
	d[Mesh.ARRAY_VERTEX] = v
	var a := ArrayMesh.new(); a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
	var st := SurfaceTool.new(); st.create_from(a, 0); st.generate_normals()
	return st.commit()

func _t_tasi(m: Material, x: float, z: float, h: float, don: float, sira: int) -> void:
	var b := Basis(Vector3.UP, don)
	var gen := h * 0.22
	var kalin := h * 0.11
	var govde := Vector3(x, h * 0.42, z)
	ag(_asinmis(Vector3(gen, h * 0.86, kalin), sira + int(x * 7)), m, govde, Vector3(0, don, 0))
	ag(_asinmis(Vector3(h * 0.47, h * 0.17, h * 0.13), sira + int(z * 5)), m, Vector3(x, h * 0.92, z) + b * Vector3(h * 0.04, 0, 0), Vector3(0, don, 0))
	kutular.append([x, z, 0.6, 0.6, h])
	var kabartma := mat(Color("cdbb8a"), Color("fdf1cc"), 0.9)
	kabartma.cull_mode = BaseMaterial3D.CULL_DISABLED
	for yuz in [-1.0, 1.0]:
		var on: float = yuz * (kalin / 2.0 + 0.04)
		var sekil := _hayvan(sira % 3)
		ag(sekil, kabartma, govde + b * Vector3(0, h * 0.06, on), Vector3(0, don + (0.0 if yuz > 0 else PI), 0)).scale = Vector3(gen * 0.85, gen * 0.85, 1)
		if h > 4.0:
			# kemer ve kollar
			kutu(kabartma, govde + b * Vector3(0, -h * 0.1, on), Vector3(gen * 0.96, 0.14, 0.07), Vector3(0, don, 0))
			kutu(kabartma, govde + b * Vector3(gen * 0.18, -h * 0.03, on), Vector3(gen * 0.6, 0.1, 0.07), Vector3(0, don, 0.25))

# Yassi hayvan silueti (tilki, domuz, kus); -0.5..0.5 araliginda.
func _hayvan(tur: int) -> ArrayMesh:
	var sekiller := [
		[[-0.5,0.05],[-0.3,0.2],[-0.18,0.08],[0.18,0.08],[0.28,0.28],[0.33,0.16],[0.5,0.08],[0.3,0.0],[0.22,-0.28],[0.15,-0.28],[0.13,-0.07],[-0.1,-0.07],[-0.14,-0.28],[-0.21,-0.28],[-0.2,-0.02],[-0.32,0.08]],
		[[-0.45,0.12],[-0.2,0.24],[0.15,0.2],[0.3,0.1],[0.5,0.02],[0.48,-0.08],[0.25,-0.1],[0.22,-0.25],[0.13,-0.25],[0.1,-0.12],[-0.2,-0.12],[-0.23,-0.25],[-0.32,-0.25],[-0.34,-0.08]],
		[[-0.42,-0.05],[-0.15,0.1],[0.05,0.12],[0.12,0.4],[0.28,0.42],[0.45,0.34],[0.26,0.32],[0.24,0.05],[0.1,-0.08],[0.08,-0.3],[0.02,-0.3],[-0.01,-0.1],[-0.2,-0.08]],
	]
	var nokta := PackedVector2Array()
	for q in sekiller[tur]:
		nokta.append(Vector2(q[0], q[1]))
	var ucgen := Geometry2D.triangulate_polygon(nokta)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1)
	# on yuz ve kenarlar (kabartma kalinligi)
	var on := func(q: Vector2) -> Vector3: return Vector3(q.x, q.y, 0.05)
	var arka := func(q: Vector2) -> Vector3: return Vector3(q.x, q.y, -0.05)
	for i in range(0, ucgen.size(), 3):
		var p0 := nokta[ucgen[i]]; var p1 := nokta[ucgen[i + 1]]; var p2 := nokta[ucgen[i + 2]]
		if (p1 - p0).cross(p2 - p0) > 0:
			var g := p1; p1 = p2; p2 = g
		for q in [p0, p1, p2]:
			st.add_vertex(on.call(q))
	for i in nokta.size():
		var p0 := nokta[i]
		var p1 := nokta[(i + 1) % nokta.size()]
		for v in [on.call(p0), on.call(p1), arka.call(p1), on.call(p0), arka.call(p1), arka.call(p0)]:
			st.add_vertex(v)
	st.generate_normals()
	var mesh := st.commit()
	return mesh

# Kuru ot kumeleri.
func _otlar() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a := rng.randf() * TAU
		var dip := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.0, 0.18)
		var yan := Vector3(-sin(a), 0, cos(a)) * 0.018
		var uc := dip * 2.2 + Vector3(0, rng.randf_range(0.18, 0.42), 0)
		for v in [dip - yan, uc, dip + yan]:
			st.set_normal(Vector3.UP); st.add_vertex(v)
	var demet := st.commit()
	var ot := StandardMaterial3D.new()
	ot.albedo_color = Color("c9ad5c"); ot.cull_mode = BaseMaterial3D.CULL_DISABLED; ot.roughness = 1.0
	var t: Array = []
	for i in 2600:
		var a := rng.randf() * TAU
		var u := sqrt(rng.randf()) * 65.0
		var o := rng.randf_range(0.6, 1.5)
		t.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(o, o, o)), Vector3(cos(a) * u, 0, sin(a) * u)))
	_cok(demet, ot, t)

# Engebeli uzak tepeler: gurultuyle yukseltilen halka.
func _tepe_halkasi() -> void:
	var n := FastNoiseLite.new(); n.seed = 4; n.frequency = 0.011; n.fractal_octaves = 5
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nokta := func(i: int, j: int) -> Vector3:
		var a := TAU * (i % 120) / 120.0
		var r := 110.0 + j * 18.0
		var x := cos(a) * r
		var z := sin(a) * r
		var kenar := sin(PI * j / 14.0)
		return Vector3(x, -0.5 + kenar * maxf(0.0, 13.0 + 38.0 * n.get_noise_2d(x, z)), z)
	for i in 120:
		for j in 14:
			for v in [nokta.call(i, j), nokta.call(i + 1, j), nokta.call(i + 1, j + 1), nokta.call(i, j), nokta.call(i + 1, j + 1), nokta.call(i, j + 1)]:
				st.add_vertex(v)
	st.generate_normals()
	var m := mat(Color("6d5c36"), Color("a89058"), 0.025)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	ag(st.commit(), m, Vector3.ZERO)
