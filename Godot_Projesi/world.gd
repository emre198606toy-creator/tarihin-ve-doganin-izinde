extends Node3D
# Butun dunya kodla uretilir; disaridan model dosyasi gerekmez.

var rng := RandomNumberGenerator.new()
var mats := {}
var batches := {}          # [mesh_key, renk] -> Array[Transform3D]
var meshes := {}
var body := StaticBody3D.new()

const MARBLE := Color("e8dfcb")
const MARBLE2 := Color("d3c6a8")
const STONE := Color("a89b83")
const PAVE := Color("bdb098")
const TRUNK := Color("6b4a2f")

func _ready() -> void:
	rng.seed = 1453
	add_child(body)
	_meshes()
	_ground()
	_street()
	_library(Vector3(0, 0, -46))
	_theatre(Vector3(38, 0, -14))
	_temple(Vector3(-13, 0, -14))
	_fountain(Vector3(13, 0, 6))
	_spring(Vector3(-34, 0, 14))
	_old_olive(Vector3(24, 0, 28))
	_nature()
	_flush()

func _meshes() -> void:
	var box := BoxMesh.new()
	meshes["box"] = box
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.5; cyl.bottom_radius = 0.5; cyl.height = 1.0
	cyl.radial_segments = 12; cyl.rings = 1
	meshes["cyl"] = cyl
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0; cone.bottom_radius = 0.5; cone.height = 1.0
	cone.radial_segments = 9; cone.rings = 1
	meshes["cone"] = cone
	var ball := SphereMesh.new()
	ball.radius = 0.5; ball.height = 1.0; ball.radial_segments = 10; ball.rings = 5
	meshes["ball"] = ball
	var prism := PrismMesh.new()
	meshes["prism"] = prism

func mat(c: Color) -> StandardMaterial3D:
	if not mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.92
		mats[c] = m
	return mats[c]

func put(kind: String, c: Color, pos: Vector3, size: Vector3, rot := Vector3.ZERO) -> void:
	var key := [kind, c]
	if not batches.has(key):
		batches[key] = []
	var b := Basis.from_euler(rot) * Basis.from_scale(size)
	batches[key].append(Transform3D(b, pos))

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

func solid_box(pos: Vector3, size: Vector3, rot_y := 0.0) -> void:
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	cs.shape = s
	cs.position = pos
	cs.rotation.y = rot_y
	body.add_child(cs)

func solid_cyl(pos: Vector3, radius: float, height: float) -> void:
	var cs := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = radius; s.height = height
	cs.shape = s
	cs.position = pos
	body.add_child(cs)

func block(c: Color, pos: Vector3, size: Vector3, rot_y := 0.0) -> void:
	put("box", c, pos, size, Vector3(0, rot_y, 0))
	solid_box(pos, size, rot_y)

func column(p: Vector3, h: float, r := 0.45, broken := false) -> void:
	if broken:
		h *= rng.randf_range(0.25, 0.65)
	put("box", MARBLE2, p + Vector3(0, 0.15, 0), Vector3(r * 2.8, 0.3, r * 2.8))
	put("cyl", MARBLE, p + Vector3(0, 0.3 + h / 2, 0), Vector3(r * 2, h, r * 2))
	if not broken:
		put("box", MARBLE2, p + Vector3(0, 0.45 + h, 0), Vector3(r * 2.7, 0.3, r * 2.7))
	solid_cyl(p + Vector3(0, h / 2, 0), r * 1.1, h)

func _ground() -> void:
	put("box", Color("8c9a55"), Vector3(0, -0.5, 0), Vector3(130, 1, 130))
	solid_box(Vector3(0, -0.5, 0), Vector3(130, 1, 130))
	# toprak yamalari
	for i in 170:
		var p := Vector3(rng.randf_range(-60, 60), 0.0, rng.randf_range(-60, 60))
		var s := rng.randf_range(1.5, 6.0)
		var cols := [Color("99a35c"), Color("808f4b"), Color("b0a06c")]
		put("cyl", cols[i % 3], p + Vector3(0, 0.003 + i * 0.0001, 0), Vector3(s, 0.012, s))
	# deniz ve sinir tepeleri
	put("box", Color("2f7fa6"), Vector3(0, -0.6, 190), Vector3(500, 1, 250))
	for i in 44:
		var a := TAU * i / 44.0
		var p := Vector3(cos(a), 0, sin(a)) * rng.randf_range(78, 92)
		if p.z > 55:
			continue
		var s := rng.randf_range(22, 40)
		put("cone", Color("6f8150") if i % 2 else Color("7d8a5c"), p + Vector3(0, s * 0.18, 0), Vector3(s, s * 0.45, s))
	for side in [-1, 1]:
		solid_box(Vector3(side * 62, 3, 0), Vector3(2, 8, 130))
		solid_box(Vector3(0, 3, side * 62), Vector3(130, 8, 2))

func _street() -> void:
	for z in range(-36, 46, 2):
		for x in range(-3, 4, 2):
			var c := PAVE if (x + z) % 3 else MARBLE2
			put("box", c, Vector3(x, 0.02, z), Vector3(1.92, 0.04, 1.92))
	var i := 0
	for z in range(-30, 40, 7):
		column(Vector3(-5.8, 0, z), 4.2, 0.42, i % 3 == 1)
		column(Vector3(5.8, 0, z), 4.2, 0.42, i % 4 == 2)
		i += 1
	# devrik sutun parcalari
	for k in 14:
		var side := -1.0 if k % 2 else 1.0
		var p := Vector3(side * rng.randf_range(7, 10), 0.4, rng.randf_range(-26, 38))
		if p.distance_to(Vector3(13, 0.4, 6)) < 6:
			continue
		var yaw := rng.randf_range(0, PI)
		put("cyl", MARBLE2, p, Vector3(0.8, 1.8, 0.8), Vector3(PI / 2, yaw, 0))
		solid_box(p, Vector3(0.8, 0.8, 1.8), yaw)

func _library(o: Vector3) -> void:
	for s in 4:
		block(MARBLE2, o + Vector3(0, 0.12 + s * 0.24, 4.6 - s * 0.5), Vector3(19, 0.24, 3.0 - s * 0.1))
	block(MARBLE2, o + Vector3(0, 0.48, 0), Vector3(19, 0.96, 7))
	block(MARBLE, o + Vector3(0, 6.2, -2.6), Vector3(18, 10.5, 1.2))
	for x in [-5.2, 0.0, 5.2]:
		put("box", Color("3d3428"), o + Vector3(x, 2.9, -1.96), Vector3(2.0, 3.8, 0.1))
		put("box", MARBLE2, o + Vector3(x, 4.95, -1.9), Vector3(2.5, 0.35, 0.25))
		put("box", Color("3d3428"), o + Vector3(x, 8.6, -1.96), Vector3(1.6, 2.4, 0.1))
	for x in [-8.0, -6.4, -3.4, -1.8, 1.8, 3.4, 6.4, 8.0]:
		column(o + Vector3(x, 0.96, 0.3), 4.6, 0.38)
		column(o + Vector3(x, 6.9, 0.3), 3.4, 0.3)
	for x in [-7.2, -2.6, 2.6, 7.2]:
		put("box", MARBLE, o + Vector3(x, 6.6, 0.0), Vector3(2.8, 0.55, 2.4))
		put("box", MARBLE, o + Vector3(x, 11.2, 0.0), Vector3(2.8, 0.55, 2.4))
		put("prism", MARBLE2, o + Vector3(x, 11.95, 0.6), Vector3(3.0, 1.0, 1.0))

func _theatre(o: Vector3) -> void:
	# Yarim daire oturma siralari; acik tarafi batiya (sokaga) bakar.
	for tier in 8:
		var r := 8.0 + tier * 1.5
		var n := 16 + tier * 3
		var h := 0.45 * (tier + 1)
		for i in n:
			var a := -PI / 2 + PI * (i + 0.5) / n
			if tier < 7 and i == n / 2:
				continue  # merdiven gecidi
			var p := o + Vector3(cos(a) * r, h / 2, sin(a) * r)
			block(MARBLE2 if tier % 2 else STONE, p, Vector3(1.5, h, PI * r / n + 0.12), -a)
	put("cyl", Color("c9b891"), o + Vector3(0, 0.04, 0), Vector3(12, 0.06, 12))
	for z in [-8, -4, 4, 8]:
		column(o + Vector3(-7.5, 0, z), 3.2, 0.35, abs(z) == 8)

func _temple(o: Vector3) -> void:
	block(MARBLE2, o + Vector3(0, 0.25, 0), Vector3(8, 0.5, 9))
	block(MARBLE, o + Vector3(-2.6, 3.0, 0), Vector3(1.0, 5.0, 7))
	for z in [-3.4, -1.3, 1.3, 3.4]:
		column(o + Vector3(2.8, 0.5, z), 4.0, 0.38)
	put("box", MARBLE, o + Vector3(0.1, 5.35, 0), Vector3(7, 0.7, 8.4))
	put("prism", MARBLE2, o + Vector3(0.1, 6.5, 0), Vector3(8.4, 1.6, 7), Vector3(0, PI / 2, 0))

func _fountain(o: Vector3) -> void:
	for i in 14:
		var a := TAU * i / 14.0
		block(MARBLE2, o + Vector3(cos(a) * 3, 0.4, sin(a) * 3), Vector3(0.6, 0.8, 1.45), -a)
	put("cyl", Color("4aa3c4"), o + Vector3(0, 0.45, 0), Vector3(5.6, 0.1, 5.6))
	column(o, 2.4, 0.4)
	put("ball", Color("7cc4dc"), o + Vector3(0, 3.4, 0), Vector3(1.0, 0.7, 1.0))

func rock(p: Vector3, s: float) -> void:
	var c: Color = [Color("8d8678"), Color("7b7569"), Color("9a9282")][rng.randi() % 3]
	put("ball", c, p + Vector3(0, s * 0.25, 0), Vector3(s, s * 0.8, s * 0.9), Vector3(0, rng.randf() * TAU, 0))
	solid_cyl(p + Vector3(0, s * 0.3, 0), s * 0.4, s * 0.6)

func _spring(o: Vector3) -> void:
	put("cyl", Color("3f9bb5"), o + Vector3(0, 0.05, 0), Vector3(12, 0.08, 9))
	for i in 24:
		var a := TAU * i / 24.0
		if a > 0.2 and a < 1.3:
			continue
		rock(o + Vector3(cos(a) * 6.2, 0, sin(a) * 4.8), rng.randf_range(0.8, 1.6))
	for i in 7:
		rock(o + Vector3(-6.5 + rng.randf_range(-1, 1), 0, -3 + i), rng.randf_range(2.0, 3.6))
	put("box", Color("a9ddea"), o + Vector3(-5.2, 1.3, 0), Vector3(0.25, 2.6, 1.4), Vector3(0, 0, -0.35))

func olive(p: Vector3, s := 1.0) -> void:
	put("cyl", TRUNK, p + Vector3(0, 0.9 * s, 0), Vector3(0.4 * s, 1.8 * s, 0.4 * s))
	for i in 4:
		var d := Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(1.9, 2.7), rng.randf_range(-0.8, 0.8)) * s
		put("ball", Color("718a5a") if i % 2 else Color("84996a"), p + d, Vector3(1.7, 1.3, 1.7) * s)
	solid_cyl(p + Vector3(0, s, 0), 0.3 * s, 2 * s)

func cypress(p: Vector3) -> void:
	var h := rng.randf_range(4.0, 6.5)
	put("cyl", TRUNK, p + Vector3(0, 0.4, 0), Vector3(0.3, 0.8, 0.3))
	put("cone", Color("2f5436"), p + Vector3(0, 0.6 + h / 2, 0), Vector3(1.3, h, 1.3))
	solid_cyl(p + Vector3(0, 1, 0), 0.4, 2)

func _old_olive(o: Vector3) -> void:
	olive(o, 2.4)
	for i in 10:
		var a := TAU * i / 10.0
		rock(o + Vector3(cos(a) * 4, 0, sin(a) * 4), 0.6)

func _free(p: Vector3) -> bool:
	if abs(p.x) < 11 and p.z > -55 and p.z < 46:
		return false
	for c in [[Vector3(38, 0, -14), 23.0], [Vector3(-13, 0, -14), 9.0], [Vector3(13, 0, 6), 6.0],
			[Vector3(-34, 0, 14), 11.0], [Vector3(24, 0, 28), 7.0], [Vector3(0, 0, -46), 14.0]]:
		if p.distance_to(c[0]) < c[1]:
			return false
	return true

func _nature() -> void:
	var placed := 0
	while placed < 110:
		var p := Vector3(rng.randf_range(-58, 58), 0, rng.randf_range(-58, 56))
		if not _free(p):
			continue
		if placed % 3 == 0:
			cypress(p)
		elif placed % 3 == 1:
			olive(p, rng.randf_range(0.8, 1.2))
		else:
			rock(p, rng.randf_range(0.5, 1.8))
		placed += 1
	for i in 420:
		var p := Vector3(rng.randf_range(-55, 55), 0.12, rng.randf_range(-55, 55))
		if abs(p.x) < 5:
			continue
		var cols := [Color("d8483c"), Color("f2d14b"), Color("f4f1e8"), Color("8b6bb8")]
		put("cone", Color("5f7f3a"), p, Vector3(0.25, 0.35, 0.25))
		put("ball", cols[i % 4], p + Vector3(0, 0.18, 0), Vector3(0.16, 0.12, 0.16))
