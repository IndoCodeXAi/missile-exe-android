extends Node3D
## M0 foundation scene: proves the Godot project, the Sculta GLB rocket,
## and the Android export pipeline on a real phone. Gameplay arrives in M1.

const ROCKET_PATH := "res://assets/models/rocket.glb"

var _rocket: Node3D
var _target: MeshInstance3D
var _time := 0.0


func _ready() -> void:
	_build_environment()
	_build_course()
	_build_rocket()
	_build_ui()


func _process(delta: float) -> void:
	_time += delta
	if _rocket:
		_rocket.position.y = 1.6 + sin(_time * 2.0) * 0.12
		_rocket.rotation.z = sin(_time * 1.4) * 0.08
	if _target:
		_target.rotation.z += delta * 0.8


func _material(color: Color, emission := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if emission > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = emission
	return mat


func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, emission := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color, emission)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	parent.add_child(node)
	return node


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.03, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.55, 0.6)
	env.ambient_light_energy = 0.7
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_energy = 1.1
	add_child(sun)

	var camera := Camera3D.new()
	add_child(camera)
	camera.look_at_from_position(
		Vector3(5.2, 3.4, 7.5), Vector3(0.0, 1.4, -2.0), Vector3.UP
	)


func _build_course() -> void:
	var course := Node3D.new()
	course.name = "Course"
	add_child(course)

	# Runway strip and neon guide rails.
	_box(course, Vector3(4.0, 0.2, 26.0), Vector3(0, -0.1, -8), Color(0.03, 0.09, 0.1))
	_box(course, Vector3(0.12, 0.12, 26.0), Vector3(-2.0, 0.06, -8), Color(0.1, 0.94, 0.78), 1.6)
	_box(course, Vector3(0.12, 0.12, 26.0), Vector3(2.0, 0.06, -8), Color(0.1, 0.94, 0.78), 1.6)

	# Terminal-style city blocks on both sides.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(14):
		var side := -1.0 if i % 2 == 0 else 1.0
		var height := rng.randf_range(1.5, 5.0)
		var pos := Vector3(side * rng.randf_range(4.5, 7.0), height * 0.5, 2.0 - float(i) * 1.7)
		_box(course, Vector3(1.6, height, 1.6), pos, Color(0.04, 0.12, 0.14))
		_box(course, Vector3(1.7, 0.08, 1.7), pos + Vector3(0, height * 0.5 + 0.04, 0),
			Color(0.1, 0.84, 0.94) if i % 3 else Color(1.0, 0.48, 0.1), 1.2)

	# Target ring at the end of the strip.
	var torus := TorusMesh.new()
	torus.inner_radius = 1.15
	torus.outer_radius = 1.45
	torus.material = _material(Color(1.0, 0.48, 0.1), 1.8)
	_target = MeshInstance3D.new()
	_target.mesh = torus
	_target.position = Vector3(0, 1.7, -13.0)
	course.add_child(_target)


func _build_rocket() -> void:
	_rocket = Node3D.new()
	_rocket.name = "Rocket"
	_rocket.position = Vector3(0, 1.6, 1.5)
	add_child(_rocket)

	if ResourceLoader.exists(ROCKET_PATH):
		var scene := load(ROCKET_PATH) as PackedScene
		if scene:
			var model := scene.instantiate() as Node3D
			# Sculta models are Y-up; tip the nose toward -Z (course direction).
			model.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			_rocket.add_child(model)
			return

	# Fallback primitive if the GLB is missing, so M0 never renders empty.
	var body := CylinderMesh.new()
	body.top_radius = 0.32
	body.bottom_radius = 0.38
	body.height = 1.7
	body.material = _material(Color(0.92, 1.0, 0.97))
	var body_node := MeshInstance3D.new()
	body_node.mesh = body
	body_node.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_rocket.add_child(body_node)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var title := Label.new()
	title.text = "MISSILE.EXE"
	title.position = Vector2(36, 28)
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(0.1, 0.94, 0.78))
	layer.add_child(title)

	var status := Label.new()
	status.text = "M0 fondasi OK - roket Sculta termuat. Gameplay terbang datang di M1."
	status.position = Vector2(38, 100)
	status.add_theme_font_size_override("font_size", 26)
	status.add_theme_color_override("font_color", Color(0.85, 1.0, 0.96))
	layer.add_child(status)
