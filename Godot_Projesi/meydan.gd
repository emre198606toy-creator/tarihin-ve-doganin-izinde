extends "res://bolum.gd"
# Cami meydani: hazir 3D model (CC BY) + doseme, sadirvan, agaclar.
const OLCEK := 50.0

func _kur() -> void:
	ad = "Cami Meydanı"
	kaynak_yazi = "3D model: “mosque” · ilhanseyfeddin (Sketchfab) · CC BY 4.0"
	baslangic = Vector3(0, 0, 112)
	sinir = 140.0
	# binaya fazla yaklasinca model bozuk gorundugu icin genis engel
	kutular = [[0.0, 0.0, 58.0, 60.0, 99.0], [0.0, 84.0, 4.0, 4.0, 0.9], [-10.0, 96.0, 1.5, 1.5, 0.9],
		[12.0, 78.0, 1.5, 1.5, 0.9], [15.0, 78.0, 1.5, 1.5, 1.8], [-52.0, 64.0, 1.5, 1.5, 0.9]]
	yildiz_yerleri = [[0.0,100.0,false], [-10.0,96.0,false], [15.0,78.0,false], [9.0,92.0,true], [-34.0,86.0,false], [34.0,86.0,true],
		[-52.0,64.0,false], [52.0,66.0,false], [-72.0,20.0,true], [72.0,-20.0,false], [-40.0,-75.0,false], [40.0,-75.0,true]]
	bilgiler = [
		[0.0, 66.0, "Taç kapı", "Cami ve medreselerde süslemeli, yüksek ana giriş kapısına taç kapı denir."],
		[60.0, 62.0, "Minare", "Ezanın okunduğu yüksek yapıdır. Balkonuna şerefe, sivri tepesine külah denir."],
		[-66.0, 0.0, "Kemer", "Kemer, üstündeki ağırlığı iki yandaki ayaklara aktarır. Böylece geniş açıklıklar geçilir."],
		[0.0, -72.0, "Kubbe", "Yarım küre biçimli örtüdür. Küçük yarım kubbeler büyük kubbenin yükünü paylaşır."],
		[0.0, 90.0, "Şadırvan", "Cami avlularında abdest almak için yapılan, çevresinde muslukları olan çeşmedir."],
	]
	gok(Color("3f7fd0"), Color("c4daee"), Vector3(-42, 28, 0))
	var pm := PlaneMesh.new(); pm.size = Vector2(1200, 1200)
	var tas := ShaderMaterial.new(); tas.shader = preload("res://doseme.gdshader")
	ag(pm, tas, Vector3.ZERO)
	var b: Node3D = preload("res://modeller/cami.glb").instantiate()
	b.scale = Vector3.ONE * OLCEK
	b.position.y = 0.628 * OLCEK - 0.25
	add_child(b)
	var t := mat(Color("a89a80"), Color("d2c6ac"))
	for k in kutular.slice(2):
		kutu(t, Vector3(k[0], k[4] / 2.0, k[1]), Vector3(2.6, k[4], 2.6))
	var su := StandardMaterial3D.new(); su.albedo_color = Color("3d9bc9"); su.roughness = 0.1
	silindir(t, Vector3(0, 0.4, 84), 3.6, 3.6, 0.8)
	silindir(su, Vector3(0, 0.82, 84), 3.2, 3.2, 0.1)
	silindir(t, Vector3(0, 1.4, 84), 0.5, 0.5, 2.0)
	silindir(t, Vector3(0, 2.4, 84), 1.4, 1.4, 0.25)
	_agaclar()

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
	var cim := mat(Color("3f6326"), Color("6f9440"), 0.3)
	for x in [-34.0, 34.0]:
		var p := PlaneMesh.new(); p.size = Vector2(30, 40)
		ag(p, cim, Vector3(x, 0.03, 86))
	var yesil := mat(Color("1f3a17"), Color("55752c"), 0.6)
	var govde := mat(Color("46321f"), Color("6b5038"), 0.8)
	var kume := [_yaprak(1), _yaprak(2), _yaprak(3)]
	for x in [-44.0, -24.0, 24.0, 44.0]:
		for z in [70.0, 86.0, 102.0]:
			var p := Vector3(x + rng.randf_range(-2, 2), 0, z + rng.randf_range(-2, 2))
			silindir(govde, p + Vector3(0, 1.8, 0), 0.38, 0.22, 3.6)
			for i in 4:
				var y := ag(kume[rng.randi() % 3], yesil, p + Vector3(rng.randf_range(-1.6, 1.6), 4.6 + rng.randf_range(-0.6, 1.8), rng.randf_range(-1.6, 1.6)))
				y.scale = Vector3.ONE * rng.randf_range(1.7, 2.5)
	for x in [-62.0, 62.0]:
		for i in 9:
			var y := ag(kume[i % 3], yesil, Vector3(x, 5.0, -48.0 + i * 13.0))
			y.scale = Vector3(1.4, 5.2, 1.4)
