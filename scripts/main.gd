extends Node3D

const ROAD_WIDTH := 12.0
const SEGMENT_LENGTH := 24.0
const SEGMENT_COUNT := 14

var speed := 0.0
var distance := 0.0
var steering := 0.0
var car: Node3D
var camera: Camera3D
var speed_label: Label
var distance_label: Label
var left_pressed := false
var right_pressed := false
var gas_pressed := false
var brake_pressed := false
var road_segments: Array[Node3D] = []

func _ready() -> void:
	_build_world()
	_build_car()
	_build_camera()
	_build_ui()

func _process(delta: float) -> void:
	var steer_input := float(right_pressed) - float(left_pressed)
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		steer_input -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		steer_input += 1.0
	steering = move_toward(steering, clampf(steer_input, -1.0, 1.0), delta * 4.0)

	if gas_pressed or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		speed = move_toward(speed, 190.0, delta * 65.0)
	else:
		speed = move_toward(speed, 75.0, delta * 18.0)
	if brake_pressed or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		speed = move_toward(speed, 0.0, delta * 120.0)

	distance += speed * delta / 3600.0
	car.position.x = clampf(car.position.x + steering * delta * (2.5 + speed * 0.025), -4.2, 4.2)
	car.rotation.z = lerpf(car.rotation.z, -steering * 0.12, delta * 5.0)
	_update_road(delta)
	camera.position = camera.position.lerp(Vector3(car.position.x * 0.45, 5.2, 10.5), delta * 3.0)
	camera.look_at(car.position + Vector3(0, 0.4, -8), Vector3.UP)
	speed_label.text = "TEZLIK  %03d km/soat" % int(speed)
	distance_label.text = "MASOFA  %.2f km" % distance

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.65, 0.72, 0.82)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.3
	add_child(sun)

	var ground := _box(Vector3(100, 0.2, 420), Color(0.12, 0.38, 0.16))
	ground.position = Vector3(0, -0.25, -150)
	add_child(ground)

	for i in SEGMENT_COUNT:
		var segment := Node3D.new()
		segment.position.z = -float(i) * SEGMENT_LENGTH
		add_child(segment)
		_make_road_segment(segment)
		road_segments.append(segment)

func _make_road_segment(parent: Node3D) -> void:
	var road := _box(Vector3(ROAD_WIDTH, 0.12, SEGMENT_LENGTH), Color(0.12, 0.13, 0.15))
	parent.add_child(road)
	road.position.y = -0.08
	for x in [-1.9, 1.9]:
		var line := _box(Vector3(0.12, 0.025, SEGMENT_LENGTH * 0.42), Color(0.95, 0.88, 0.55))
		line.position = Vector3(x, 0.0, 0)
		parent.add_child(line)
	for side in [-1.0, 1.0]:
		var curb := _box(Vector3(0.45, 0.22, SEGMENT_LENGTH), Color(0.85, 0.12, 0.1))
		curb.position = Vector3(side * 6.2, 0.0, 0)
		parent.add_child(curb)

func _build_car() -> void:
	car = Node3D.new()
	add_child(car)
	car.position = Vector3(0, 0.35, 2.0)
	var body := _box(Vector3(1.8, 0.65, 3.4), Color(0.04, 0.32, 0.95))
	body.position.y = 0.35
	car.add_child(body)
	var cabin := _box(Vector3(1.35, 0.62, 1.55), Color(0.08, 0.12, 0.18))
	cabin.position = Vector3(0, 0.95, -0.25)
	car.add_child(cabin)
	for x in [-0.95, 0.95]:
		for z in [-1.05, 1.05]:
			var wheel := _box(Vector3(0.28, 0.55, 0.72), Color(0.025, 0.025, 0.03))
			wheel.position = Vector3(x, 0.0, z)
			car.add_child(wheel)
	var windshield := _box(Vector3(1.25, 0.38, 0.08), Color(0.2, 0.55, 0.72))
	windshield.position = Vector3(0, 1.0, -1.02)
	car.add_child(windshield)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 5.2, 10.5)
	camera.fov = 72
	add_child(camera)
	camera.current = true
	camera.look_at(Vector3(0, 0.5, -8), Vector3.UP)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.04, 0.08, 0.72)
	panel.position = Vector2(18, 18)
	panel.size = Vector2(300, 104)
	layer.add_child(panel)

	speed_label = Label.new()
	speed_label.position = Vector2(34, 30)
	speed_label.add_theme_font_size_override("font_size", 25)
	speed_label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(speed_label)

	distance_label = Label.new()
	distance_label.position = Vector2(34, 70)
	distance_label.add_theme_font_size_override("font_size", 18)
	distance_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1))
	layer.add_child(distance_label)

	_add_hold_button(layer, "◀", Vector2(24, 1080), Vector2(112, 112), "left")
	_add_hold_button(layer, "▶", Vector2(148, 1080), Vector2(112, 112), "right")
	_add_hold_button(layer, "GAZ", Vector2(548, 1035), Vector2(140, 140), "gas")
	_add_hold_button(layer, "TORMOZ", Vector2(548, 1180), Vector2(140, 80), "brake")

func _add_hold_button(layer: CanvasLayer, caption: String, pos: Vector2, button_size: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = button_size
	button.add_theme_font_size_override("font_size", 24)
	button.modulate = Color(0.78, 0.88, 1.0, 0.92)
	layer.add_child(button)
	button.button_down.connect(func(): _set_control(action, true))
	button.button_up.connect(func(): _set_control(action, false))

func _set_control(action: String, pressed: bool) -> void:
	match action:
		"left": left_pressed = pressed
		"right": right_pressed = pressed
		"gas": gas_pressed = pressed
		"brake": brake_pressed = pressed

func _update_road(delta: float) -> void:
	var movement := speed * delta * 0.22
	for segment in road_segments:
		segment.position.z += movement
		if segment.position.z > SEGMENT_LENGTH:
			segment.position.z -= SEGMENT_LENGTH * SEGMENT_COUNT

func _box(dimensions: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh_instance.material_override = material
	return mesh_instance
