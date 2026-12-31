extends CharacterBody3D

const SPEED := 6.5
var move_input := Vector2.ZERO   # dokunmatik joystick
var jump_requested := false
var cam_yaw := 0.0
var model := Node3D.new()
var limbs: Array[Node3D] = []
var phase := 0.0

func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35; cap.height = 1.8
	cs.shape = cap
	cs.position.y = 0.9
	add_child(cs)
	floor_max_angle = deg_to_rad(50)
	floor_snap_length = 0.4
	add_child(model)
	_box(model, Vector3(0, 1.12, 0), Vector3(0.6, 0.65, 0.34), Color("c8772f"))   # govde
	_box(model, Vector3(0, 1.15, 0.3), Vector3(0.46, 0.5, 0.26), Color("4d5b37"))  # sirt cantasi
	_ball(model, Vector3(0, 1.66, 0), 0.22, Color("d9a57c"))
	_cyl(model, Vector3(0, 1.82, 0), 0.38, 0.05, Color("7a5a35"))
	_cyl(model, Vector3(0, 1.91, 0), 0.21, 0.16, Color("7a5a35"))
	for side in [-1.0, 1.0]:
		limbs.append(_limb(Vector3(side * 0.16, 0.82, 0), 0.8, 0.22, Color("3d4a66")))
	for side in [-1.0, 1.0]:
		limbs.append(_limb(Vector3(side * 0.4, 1.38, 0), 0.62, 0.15, Color("c8772f")))

func _mesh(parent: Node3D, m: Mesh, pos: Vector3, c: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = pos
	var mt := StandardMaterial3D.new()
	mt.albedo_color = c
	mi.material_override = mt
	parent.add_child(mi)

func _box(p: Node3D, pos: Vector3, size: Vector3, c: Color) -> void:
	var m := BoxMesh.new(); m.size = size
	_mesh(p, m, pos, c)

func _ball(p: Node3D, pos: Vector3, r: float, c: Color) -> void:
	var m := SphereMesh.new(); m.radius = r; m.height = r * 2
	_mesh(p, m, pos, c)

func _cyl(p: Node3D, pos: Vector3, r: float, h: float, c: Color) -> void:
	var m := CylinderMesh.new(); m.top_radius = r; m.bottom_radius = r; m.height = h
	_mesh(p, m, pos, c)

func _limb(pivot: Vector3, length: float, w: float, c: Color) -> Node3D:
	var n := Node3D.new()
	n.position = pivot
	model.add_child(n)
	_box(n, Vector3(0, -length / 2, 0), Vector3(w, length, w), c)
	return n

func _physics_process(delta: float) -> void:
	var input := move_input
	var k := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	input = (input + k).limit_length(1.0)
	var dir := Vector3(input.x, 0, input.y).rotated(Vector3.UP, cam_yaw)
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	if is_on_floor():
		if jump_requested or Input.is_physical_key_pressed(KEY_SPACE):
			velocity.y = 7.0
	else:
		velocity.y -= 20.0 * delta
	jump_requested = false
	move_and_slide()
	_step_up(dir)
	var flat := Vector2(velocity.x, velocity.z).length()
	if dir.length() > 0.05:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), 12.0 * delta)
	phase += delta * flat * 1.7
	var swing := sin(phase) * 0.75 * clampf(flat / SPEED, 0.0, 1.0)
	limbs[0].rotation.x = swing
	limbs[1].rotation.x = -swing
	limbs[2].rotation.x = -swing
	limbs[3].rotation.x = swing

# Alcak basamaklara (merdiven, tiyatro sirasi) kendiliginden cik.
func _step_up(dir: Vector3) -> void:
	if not is_on_floor() or not is_on_wall() or dir.length() < 0.1:
		return
	var up := Vector3.UP * 0.5
	var ahead := dir.normalized() * 0.25
	if test_move(global_transform, up):
		return
	if test_move(global_transform.translated(up), ahead):
		return
	global_position += up + ahead
	apply_floor_snap()
