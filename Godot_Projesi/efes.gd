extends "res://bolum.gd"
# Efes: Celsus Kutuphanesi cephesi ve sutunlu yol (temsili).
func _kur() -> void:
	ad = "Efes"
	baslangic = Vector3(0, 0, 46)
	sinir = 60.0
	gok(Color("3878c8"), Color("cfe0ee"), Vector3(-40, 22, 0))
	zemin(Color("77703f"), Color("b5a671"))
	tepeler(mat(Color("5f6b38"), Color("8f9459"), 0.02), 250.0)
	var m := mat(Color("c4b394"), Color("f1e7d2"), 0.3)
	var koyu := mat(Color("8d7d63"), Color("b8a888"), 0.4)
	var yol := mat(Color("a9a193"), Color("d8d2c4"), 0.5)
	# mermer yol
	for i in 30:
		for x in 4:
			kutu(yol, Vector3(-3.6 + x * 2.4 + (i % 2) * 0.3, 0.04, -6.0 + i * 2.0), Vector3(2.3, 0.08, 1.9))
	# merdivenler
	for i in 4:
		blok(m, 0, -9.0 - i * 0.6, i * 0.35, Vector3(24, 0.35, 3.0 - i * 0.5))
	blok(m, 0, -14.5, 0, Vector3(24, 1.4, 6))
	# arka duvar ve kapilar
	blok(koyu, 0, -18.5, 0, Vector3(23, 17, 1.6))
	var karanlik := mat(Color("1c1712"), Color("3a3027"), 0.5)
	for x in [-6.5, 0.0, 6.5]:
		kutu(karanlik, Vector3(x, 3.6, -17.65), Vector3(2.6, 4.4, 0.1))
		kutu(m, Vector3(x, 6.0, -17.5), Vector3(3.4, 0.4, 0.5))
		kutu(karanlik, Vector3(x, 10.8, -17.65), Vector3(2.0, 2.8, 0.1))
		kutu(m, Vector3(x, 12.4, -17.5), Vector3(2.7, 0.35, 0.5))
	# iki kat, cift sutunlar
	for x in [-10.2, -8.4, -4.0, -2.2, 2.2, 4.0, 8.4, 10.2]:
		sutun(m, x, -15.6, 1.4, 6.4, 0.42)
		sutun(m, x, -16.0, 8.9, 5.2, 0.34, false)
	for x in [-9.3, -3.1, 3.1, 9.3]:
		kutu(m, Vector3(x, 8.3, -16.2), Vector3(3.4, 1.0, 2.6))
		kutu(m, Vector3(x, 14.6, -16.6), Vector3(3.2, 1.0, 2.2))
		_alinlik(m, Vector3(x, 15.9, -16.6), 3.4, 1.6)
	kutu(m, Vector3(0, 9.0, -17.2), Vector3(23, 0.5, 1.4))
	kutu(m, Vector3(0, 17.3, -18.2), Vector3(23, 0.7, 2.0))
	# yol boyunca sutunlar, bazilari yikik
	for i in 9:
		for x in [-7.5, 7.5]:
			var h := 5.2 if rng.randf() < 0.6 else rng.randf_range(1.2, 3.2)
			if h > 5.0:
				sutun(m, x, -2.0 + i * 5.0, 0, h, 0.38)
			else:
				silindir(m, Vector3(x, h / 2.0, -2.0 + i * 5.0), 0.38, 0.36, h)
				kutular.append([x, -2.0 + i * 5.0, 0.7, 0.7, h])
	# devrilmis parcalar
	for p in [[-12.0, 8.0], [12.0, 14.0], [-11.0, 26.0], [13.0, -2.0]]:
		blok(m, p[0], p[1], 0, Vector3(2.4, 0.9, 1.4))
		silindir(m, Vector3(p[0] + 2.5, 0.4, p[1] + 1.0), 0.4, 0.4, 2.2, Vector3(0, rng.randf() * 3.0, PI / 2))
	taslar_serp(m, 350, 55.0, 11.0)
	yildiz_yerleri = [[0.0,32.0,false], [0.0,18.0,true], [-12.0,8.0,false], [12.0,14.0,false], [-11.0,26.0,true], [0.0,-12.5,false],
		[-9.0,-13.0,true], [9.0,-13.0,true], [17.0,2.0,false], [-17.0,-2.0,false]]
	bilgiler = [
		[0.0, -8.0, "Celsus Kütüphanesi", "MS 2. yüzyılın başında, Romalı yönetici Celsus'un anısına oğlu tarafından yaptırıldı. Celsus'un mezarı yapının altındadır."],
		[-7.5, 13.0, "Sütunlu yollar", "Antik kentlerde ana yolların iki yanı sütunlarla süslenirdi."],
		[14.0, 22.0, "Büyük Tiyatro", "Efes'in büyük tiyatrosu yaklaşık 25 bin kişi alabiliyordu."],
		[-14.0, 14.0, "Artemis Tapınağı", "Efes yakınındaki Artemis Tapınağı, Antik Dünyanın Yedi Harikası'ndan biriydi."],
	]

func _alinlik(m: Material, yer: Vector3, gen: float, h: float) -> void:
	var p := PrismMesh.new(); p.size = Vector3(gen, h, 1.8)
	ag(p, m, yer)
