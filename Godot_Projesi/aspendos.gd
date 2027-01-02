extends "res://bolum.gd"
# Aspendos: yarim daire basamakli oturma yerleri ve sahne binasi (temsili).
const IC := 14.0
const SIRA := 1.1
const YUKS := 0.45
const ADET := 18

func arazi(x: float, z: float) -> float:
	if z > 0.0:
		return 0.0
	var r := Vector2(x, z).length()
	if r < IC:
		return 0.0
	return minf(floorf((r - IC) / SIRA) + 1.0, ADET) * YUKS

func _kur() -> void:
	ad = "Aspendos Tiyatrosu"
	baslangic = Vector3(0, 0, 7)
	sinir = 45.0
	gok(Color("3a76c4"), Color("d6e2ec"), Vector3(-48, 35, 0))
	zemin(Color("8f7d55"), Color("bfab7c"))
	tepeler(mat(Color("566436"), Color("8a8f55"), 0.02), 260.0)
	var m := mat(Color("b39c74"), Color("e3d2ad"), 0.35)
	var m2 := mat(Color("a48e68"), Color("d2bf99"), 0.35)
	var merdiven := [PI * 0.25, PI * 0.5, PI * 0.75]
	for s in ADET:
		var r := IC + s * SIRA
		var h := (s + 1) * YUKS
		var n := int(PI * r / 2.0)
		for i in n:
			var a := PI * (i + 0.5) / n
			var ara := merdiven.any(func(q): return absf(a - q) * r < 1.1)
			kutu(m2 if ara else m, Vector3(cos(a) * r + cos(a) * SIRA / 2, h / 2.0, -sin(a) * r - sin(a) * SIRA / 2), Vector3(PI * (r + SIRA) / n + 0.05, h, SIRA), Vector3(0, a - PI / 2, 0))
	# ust kemerli galeri
	var ust := IC + ADET * SIRA + 1.5
	for i in 37:
		var a := PI * i / 36.0
		sutun(m, cos(a) * ust, -sin(a) * ust, ADET * YUKS, 4.2, 0.35, false)
		if i < 36:
			var b := a + PI / 72.0
			kutu(m, Vector3(cos(b) * ust, ADET * YUKS + 4.6, -sin(b) * ust), Vector3(PI * ust / 36.0 + 0.1, 0.9, 1.0), Vector3(0, b - PI / 2, 0))
	# sahne binasi
	var karanlik := mat(Color("231c13"), Color("453827"), 0.5)
	blok(m, 0, 16, 0, Vector3(66, 16, 3))
	blok(m2, 0, 12.6, 0, Vector3(44, 1.6, 3.4))
	for i in 13:
		var x := -30.0 + i * 5.0
		for kat in [[3.4, 2.6], [8.2, 2.2], [12.4, 1.6]]:
			var y: float = kat[0]
			var h: float = kat[1]
			kutu(karanlik, Vector3(x, y, 14.45), Vector3(1.4, h, 0.15))
			silindir(karanlik, Vector3(x, y + h / 2.0, 14.45), 0.7, 0.7, 0.15, Vector3(PI / 2, 0, 0))
		if i % 2 == 0:
			sutun(m, x + 2.5, 13.9, 6.0, 4.0, 0.28, false)
	kutu(m, Vector3(0, 10.5, 14.2), Vector3(66, 0.5, 0.9))
	kutu(m, Vector3(0, 16.3, 15.8), Vector3(68, 0.7, 4.2))
	for x in [-34.0, 34.0]:
		blok(m2, x, 8, 0, Vector3(6, 14, 18))
	taslar_serp(m, 60, 12.0, 3.0)
	yildiz_yerleri = [[0.0,0.0,false], [-8.0,4.0,true], [12.0,12.5,false], [-18.0,12.5,false], [0.0,-19.0,false], [-17.0,-17.0,true],
		[19.0,-16.0,false], [0.0,-33.0,false], [-28.0,-14.0,false], [27.0,-18.0,true]]
	bilgiler = [
		[6.0, 6.0, "Aspendos", "Antalya'nın Serik ilçesindedir. Dünyanın en iyi korunmuş Roma tiyatrolarından biridir."],
		[-6.0, 9.0, "Sahne binası", "Oyuncuların arkasındaki yüksek duvar süslemeliydi ve sesi seyircilere doğru yansıtmaya yardım ederdi."],
		[0.0, -24.0, "Basamaklar", "Seyirciler yarım daire biçimindeki taş sıralarda otururdu. Böylece herkes sahneyi görebilirdi."],
		[-22.0, -22.0, "Mimar Zenon", "Tiyatro MS 2. yüzyılda, Marcus Aurelius döneminde mimar Zenon tarafından yapıldı."],
	]
