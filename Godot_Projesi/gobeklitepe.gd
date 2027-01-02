extends "res://bolum.gd"
# Gobeklitepe: T bicimli dikili taslar ve cember duvarlar (temsili).
const CEMBERLER := [[0.0, 0.0, 11.0], [-24.0, -8.0, 8.0], [22.0, -14.0, 8.5]]

func _kur() -> void:
	ad = "Göbeklitepe"
	baslangic = Vector3(0, 0, 32)
	sinir = 55.0
	gok(Color("4a86c8"), Color("ead9bd"), Vector3(-30, 50, 0), 0.003)
	zemin(Color("8f6f45"), Color("c7a873"))
	tepeler(mat(Color("8a744c"), Color("b59a6a"), 0.02), 260.0)
	var tas := mat(Color("a8946c"), Color("ddcba4"), 0.35)
	var koyu := mat(Color("7d6a4a"), Color("ad9871"), 0.5)
	for c in CEMBERLER:
		var n := int(c[2] * 3.4)
		for i in n:
			var a := TAU * i / n
			if absf(wrapf(a - PI / 2, -PI, PI)) < 0.32:
				continue  # giris
			var x: float = c[0] + cos(a) * c[2]
			var z: float = c[1] + sin(a) * c[2]
			var h := rng.randf_range(0.8, 1.1)
			var w := silindir(koyu, Vector3(x, h / 2.0, z), 1.15, 0.9, h)
			w.rotation.y = rng.randf() * TAU
			kutular.append([x, z, 0.9, 0.9, h])
		for i in 7:
			var a := TAU * i / 7.0 + PI / 2 + TAU / 14.0
			_t_tasi(tas, c[0] + cos(a) * (c[2] - 1.9), c[1] + sin(a) * (c[2] - 1.9), 3.0, -a + PI / 2)
		for yan in [-1.6, 1.6]:
			_t_tasi(tas, c[0] + yan, c[1], 5.2, PI / 2)
	taslar_serp(tas, 500, 70.0, 12.0)
	yildiz_yerleri = [[0.0,18.0,false], [0.0,4.0,false], [11.0,0.0,false], [-11.0,0.0,true], [0.0,-11.0,false], [-24.0,-4.0,false],
		[-24.0,-16.0,true], [22.0,-9.0,false], [30.5,-14.0,false], [12.0,16.0,true]]
	bilgiler = [
		[0.0, 13.5, "Göbeklitepe", "Şanlıurfa yakınındadır. En eski yapıları yaklaşık 11-12 bin yıl önceye uzanır."],
		[0.0, -3.5, "T biçimli taşlar", "Büyük T taşlarının bazıları 5 metreyi aşar. Kollar ve eller işlendiği için insanı andırdıkları düşünülür."],
		[-24.0, -8.0, "Hayvan kabartmaları", "Taşlarda tilki, yaban domuzu, yılan ve kuş gibi hayvan figürleri bulunur."],
		[22.0, -14.0, "Dünya Mirası", "Göbeklitepe 2018 yılında UNESCO Dünya Mirası Listesi'ne alındı."],
	]

func _t_tasi(m: Material, x: float, z: float, h: float, don: float) -> void:
	var b := Basis(Vector3.UP, don)
	kutu(m, Vector3(x, h * 0.42, z), Vector3(h * 0.22, h * 0.84, h * 0.11), Vector3(0, don, 0))
	kutu(m, Vector3(x, h * 0.92, z) + b * Vector3(h * 0.04, 0, 0), Vector3(h * 0.46, h * 0.17, h * 0.13), Vector3(0, don, 0))
	kutular.append([x, z, 0.6, 0.6, h])
