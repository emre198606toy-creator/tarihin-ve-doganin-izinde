extends "res://bolum.gd"
# Side: deniz kiyisindaki Apollon Tapinagi (temsili).
func _kur() -> void:
	ad = "Side"
	baslangic = Vector3(16, 0, 34)
	bakis_yonu = 0.42
	sinir = 44.0
	gok(Color("3d5f9e"), Color("ffc08a"), Vector3(-14, 62, 0), 0.0012)
	var kum := mat(Color("a98c62"), Color("d9bf90"), 0.12)
	# kara ve deniz
	kutu(kum, Vector3(0, -1.0, 24), Vector3(100, 2.0, 76))
	var deniz := StandardMaterial3D.new()
	deniz.albedo_color = Color("1d6f93"); deniz.roughness = 0.08; deniz.metallic = 0.4
	var n := NoiseTexture2D.new(); n.noise = FastNoiseLite.new(); n.seamless = true; n.as_normal_map = true; n.bump_strength = 5.0
	deniz.normal_enabled = true; deniz.normal_texture = n; deniz.uv1_scale = Vector3(120, 120, 1)
	var pm := PlaneMesh.new(); pm.size = Vector2(1600, 1600)
	ag(pm, deniz, Vector3(0, -0.7, 0))
	var m := mat(Color("cabb9d"), Color("f6ecd8"), 0.35)
	# kiyi taslari
	for i in 60:
		var k := silindir(mat(Color("6e604a"), Color("998769"), 0.5), Vector3(-50 + i * 1.7, -0.5, -14 + rng.randf_range(-1.5, 1.5)), 1.6, 0.8, 1.6)
		k.rotation.y = rng.randf() * TAU
	# engel: denize dusulmez
	kutular.append([0.0, -42.0, 60.0, 27.0, 99.0])
	# tapinak platformu ve basamaklari
	for i in 3:
		blok(m, -2, -2, i * 0.4, Vector3(22 - i * 1.6, 0.4, 16 - i * 1.6))
	# ayakta kalan sutunlar ve ust yapi
	for i in 5:
		sutun(m, -9.0 + i * 3.2, -6.0, 1.2, 9.0, 0.55)
	sutun(m, 3.8, -2.8, 1.2, 9.0, 0.55)
	kutu(m, Vector3(-2.6, 10.7, -6.0), Vector3(14.6, 1.0, 1.7))
	kutu(m, Vector3(3.8, 10.7, -4.4), Vector3(1.7, 1.0, 4.9))
	kutu(m, Vector3(-2.6, 11.4, -6.0), Vector3(15.2, 0.4, 2.1))
	var p := PrismMesh.new(); p.size = Vector3(9.0, 2.2, 1.6); p.left_to_right = 1.0
	ag(p, m, Vector3(-0.2, 12.7, -6.0))
	# devrik sutun parcalari
	for d in [[-16.0, 10.0], [-13.0, 13.0], [10.0, 8.0], [14.0, -6.0], [-20.0, -4.0]]:
		silindir(m, Vector3(d[0], 0.55, d[1]), 0.55, 0.55, 1.1)
		kutular.append([d[0], d[1], 0.8, 0.8, 1.1])
	blok(m, 8.0, 16.0, 0, Vector3(2.6, 0.8, 2.0))
	taslar_serp(m, 220, 34.0, 13.0)
	yildiz_yerleri = [[8.0,24.0,false], [8.0,16.0,false], [-16.0,10.0,false], [10.0,8.0,true], [-2.0,3.0,false], [-2.0,-2.0,true],
		[-10.0,-3.0,false], [14.0,-6.0,false], [-20.0,-4.0,true], [24.0,6.0,false]]
	bilgiler = [
		[-2.0, 7.5, "Apollon Tapınağı", "MS 2. yüzyılda deniz kıyısında yapıldı. Apollon, ışık ve sanat tanrısı kabul edilirdi."],
		[-14.0, 4.0, "Yeniden dikilen sütunlar", "Bugün ayakta görülen sütunlar, yapılan kazı ve onarım çalışmalarıyla yeniden dikildi."],
		[16.0, 14.0, "Side adı", "Side sözcüğünün eski bir Anadolu dilinde “nar” anlamına geldiği kabul edilir."],
		[-22.0, 18.0, "Liman kenti", "Side, antik çağda Akdeniz'in önemli liman kentlerinden biriydi."],
	]
