extends Node3D

# Lightweight first playable prototype. All geometry is generated in code
# to keep the initial repository small and avoid unlicensed railway assets.

var speed := 0.0
var throttle := 0.0
var brake := 0.0
var camera_mode := 0
var train: Node3D
var camera: Camera3D
var speed_label: Label
var throttle_slider: HSlider
var brake_slider: HSlider

const MAX_SPEED := 120.0
const ACCELERATION := 5.5
const BRAKING := 18.0

func _ready() -> void:
	_build_world()
	_build_train()
	_build_ui()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _process(delta: float) -> void:
	var acceleration := throttle * ACCELERATION - brake * BRAKING
	speed = clampf(speed + acceleration * delta, 0.0, MAX_SPEED)
	train.position.z -= speed * delta / 3.6
	_update_camera(delta)
	if is_instance_valid(speed_label):
		speed_label.text = "SPEED  %03d km/h   |   THROTTLE %d%%   |   BRAKE %d%%" % [roundi(speed), roundi(throttle * 100.0), roundi(brake * 100.0)]

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.84)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	sun.light_energy = 1.1
	add_child(sun)

	var ground := _box(Vector3(0, -0.65, -160), Vector3(80, 0.5, 420), Color(0.20, 0.38, 0.20))
	add_child(ground)

	for i in range(42):
		var z := -float(i) * 10.0
		_add_track_piece(z)
		if i % 2 == 0:
			_add_tree(Vector3(-5.5, 0, z - 3))
			_add_tree(Vector3(5.5, 0, z - 7))

func _add_track_piece(z: float) -> void:
	var sleeper := _box(Vector3(0, -0.22, z), Vector3(2.5, 0.16, 0.55), Color(0.28, 0.20, 0.14))
	add_child(sleeper)
	for x in [-0.78, 0.78]:
		var rail := _box(Vector3(x, -0.08, z), Vector3(0.12, 0.16, 10.0), Color(0.55, 0.58, 0.60))
		add_child(rail)

func _add_tree(pos: Vector3) -> void:
	var trunk := _box(pos + Vector3(0, 0.8, 0), Vector3(0.22, 1.6, 0.22), Color(0.28, 0.16, 0.08))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.9
	mesh.height = 1.8
	crown.mesh = mesh
	crown.position = pos + Vector3(0, 2.0, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.34, 0.14)
	crown.material_override = mat
	add_child(crown)

func _build_train() -> void:
	train = Node3D.new()
	train.position = Vector3(0, 0.45, 5)
	add_child(train)
	var body := _box(Vector3(0, 0.65, 0), Vector3(2.1, 1.35, 5.2), Color(0.78, 0.16, 0.10))
	train.add_child(body)
	var cab := _box(Vector3(0, 1.55, 1.25), Vector3(1.85, 0.75, 1.5), Color(0.12, 0.22, 0.34))
	train.add_child(cab)
	var windshield := _box(Vector3(0, 1.62, 2.02), Vector3(1.35, 0.42, 0.06), Color(0.10, 0.28, 0.38))
	train.add_child(windshield)
	for x in [-0.82, 0.82]:
		for z in [-1.6, 1.6]:
			var wheel := _cylinder(Vector3(x, -0.05, z), 0.38, 0.18, Color(0.08, 0.08, 0.09))
			train.add_child(wheel)
	camera = Camera3D.new()
	camera.position = Vector3(0, 4.0, 11.0)
	camera.rotation_degrees = Vector3(-12, 0, 0)
	camera.current = true
	train.add_child(camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.02
	panel.anchor_top = 0.03
	panel.anchor_right = 0.98
	panel.anchor_bottom = 0.30
	layer.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	speed_label = Label.new()
	speed_label.text = "SPEED  000 km/h"
	speed_label.add_theme_font_size_override("font_size", 20)
	info.add_child(speed_label)
	var hint := Label.new()
	hint.text = "INDIAN RAILWAYS SIMULATOR  |  PROTOTYPE"
	info.add_child(hint)
	var controls := VBoxContainer.new()
	controls.custom_minimum_size.x = 240
	row.add_child(controls)
	var t_label := Label.new()
	t_label.text = "THROTTLE"
	controls.add_child(t_label)
	throttle_slider = HSlider.new()
	throttle_slider.min_value = 0
	throttle_slider.max_value = 1
	throttle_slider.step = 0.05
	throttle_slider.value = 0
	throttle_slider.value_changed.connect(func(v): throttle = v)
	controls.add_child(throttle_slider)
	var b_label := Label.new()
	b_label.text = "BRAKE"
	controls.add_child(b_label)
	brake_slider = HSlider.new()
	brake_slider.min_value = 0
	brake_slider.max_value = 1
	brake_slider.step = 0.05
	brake_slider.value_changed.connect(func(v): brake = v)
	controls.add_child(brake_slider)
	var buttons := HBoxContainer.new()
	controls.add_child(buttons)
	var horn := Button.new()
	horn.text = "HORN"
	horn.pressed.connect(_horn)
	buttons.add_child(horn)
	var cam := Button.new()
	cam.text = "CAMERA"
	cam.pressed.connect(_switch_camera)
	buttons.add_child(cam)

func _horn() -> void:
	# Sound will be added with an original/licensed horn asset in a later milestone.
	speed_label.text = "HORN!   SPEED %03d km/h" % roundi(speed)

func _switch_camera() -> void:
	camera_mode = (camera_mode + 1) % 2
	if camera_mode == 0:
		camera.position = Vector3(0, 4, 11)
		camera.rotation_degrees = Vector3(-12, 0, 0)
	else:
		camera.position = Vector3(0, 2.8, -1.5)
		camera.rotation_degrees = Vector3(-4, 180, 0)

func _update_camera(_delta: float) -> void:
	pass

func _box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	node.material_override = material
	return node

func _cylinder(pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.rotation_degrees.z = 90
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	node.material_override = material
	return node
