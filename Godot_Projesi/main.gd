extends Node3D

const SAVE := "user://damgalar.cfg"
# id, baslik, yer, bilgi
var places := [
	["celsus", "Celsus Kütüphanesi", Vector3(0, 0, -39), "MS 2. yüzyılda, Roma yöneticisi Celsus anısına oğlu tarafından yaptırıldı. Yapı aynı zamanda Celsus'un mezarını barındırır."],
	["tiyatro", "Büyük Tiyatro", Vector3(36, 0, -14), "Efes'in Büyük Tiyatrosu yaklaşık 25 bin kişilikti. Oyunların yanında halk toplantıları da burada yapılırdı."],
	["tapinak", "Hadrian Tapınağı", Vector3(-7.5, 0, -14), "Kuretler Caddesi üzerindeki bu küçük tapınak, 2. yüzyılda İmparator Hadrian'a adandı."],
	["cesme", "Antik Çeşme", Vector3(8.5, 0, 6), "Roma kentlerinde su, kemerler ve künklerle taşınır; anıtsal çeşmelerden halka dağıtılırdı."],
	["pinar", "Kaya Pınarı", Vector3(-27, 0, 17), "Temiz su kaynakları antik yerleşimlerin yerini belirleyen en önemli etkenlerdendi. Doğayı koru, iz bırakma."],
	["zeytin", "Yaşlı Zeytin", Vector3(24, 0, 23.5), "Zeytin ağacı yüzlerce yıl yaşayabilir. Ege'de binlerce yıldır besin, yağ ve barış simgesi olmuştur."],
]
var found := {}
var markers := {}
var player: CharacterBody3D
var cam := Camera3D.new()
var pitch := -0.32
var distance := 7.5
var sun := DirectionalLight3D.new()
var env := Environment.new()
var sky_mat := ProceduralSkyMaterial.new()
var sunset := false
var hud: CanvasLayer

func _ready() -> void:
	_sky()
	add_child(preload("res://world.gd").new())
	player = preload("res://player.gd").new()
	player.position = Vector3(0, 0.1, 32)
	add_child(player)
	cam.fov = 68
	cam.far = 400
	add_child(cam)
	cam.current = true
	_load()
	for p in places:
		_marker(p)
	hud = preload("res://hud.gd").new()
	hud.game = self
	add_child(hud)
	hud.refresh()
	_camera(1.0)

func _sky() -> void:
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.fog_density = 0.004
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	add_child(sun)
	set_time(false)

func set_time(evening: bool) -> void:
	sunset = evening
	sun.rotation_degrees = Vector3(-16, 62, 0) if evening else Vector3(-52, 35, 0)
	sun.light_color = Color("ffb070") if evening else Color("fff3df")
	sun.light_energy = 0.9 if evening else 0.72
	sky_mat.sky_top_color = Color("43518a") if evening else Color("4f8fd0")
	sky_mat.sky_horizon_color = Color("f0a06a") if evening else Color("c4dcec")
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color("4a4438")
	env.ambient_light_color = Color("8d7a92") if evening else Color("a8b4c4")
	env.ambient_light_energy = 0.65 if evening else 0.42
	env.fog_light_color = sky_mat.sky_horizon_color

func _marker(p: Array) -> void:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.55; t.outer_radius = 0.75
	m.mesh = t
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.albedo_color = Color("5fd68a") if found.has(p[0]) else Color("ffcc33")
	m.material_override = mt
	m.position = p[2] + Vector3(0, 2.6, 0)
	m.rotation.x = PI / 2
	add_child(m)
	markers[p[0]] = m

func _process(delta: float) -> void:
	for m in markers.values():
		m.rotation.y += delta * 1.6
	for p in places:
		if found.has(p[0]):
			continue
		var d: Vector3 = player.position - p[2]
		if Vector2(d.x, d.z).length() < 3.2:
			discover(p)
	hud.update_guide()
	_camera(delta)

func discover(p: Array) -> void:
	found[p[0]] = true
	markers[p[0]].material_override.albedo_color = Color("5fd68a")
	_save()
	hud.refresh()
	hud.show_card(p[1], p[3])

func look(rel: Vector2) -> void:
	player.cam_yaw -= rel.x * 0.006
	pitch = clampf(pitch - rel.y * 0.004, -1.1, 0.12)

func _camera(delta: float) -> void:
	var target := player.position + Vector3(0, 1.6, 0)
	var back := Basis.from_euler(Vector3(pitch, player.cam_yaw, 0)) * Vector3(0, 0, 1)
	var wanted := target + back * distance
	# Kamera duvarin icine girmesin.
	var q := PhysicsRayQueryParameters3D.create(target, wanted)
	q.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		wanted = hit.position - back * 0.3
	wanted.y = maxf(wanted.y, 0.4)
	cam.position = cam.position.lerp(wanted, clampf(delta * 14.0, 0.0, 1.0))
	cam.look_at(target)

func _load() -> void:
	var f := ConfigFile.new()
	if f.load(SAVE) == OK:
		for id in f.get_value("oyun", "bulunan", []):
			found[id] = true

func _save() -> void:
	var f := ConfigFile.new()
	f.set_value("oyun", "bulunan", found.keys())
	f.save(SAVE)

func reset() -> void:
	found.clear()
	_save()
	get_tree().reload_current_scene()
