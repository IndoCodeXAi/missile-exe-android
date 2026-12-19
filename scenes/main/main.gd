extends Node3D
## M1 greybox flight: launch, steer camera-relative with a touch joystick,
## thread the obstacle course, hit the target. Crash = instant restart.

const ROCKET_PATH := "res://assets/models/rocket.glb"
const START_POS := Vector3(0.0, 2.0, 14.0)
const TARGET_POS := Vector3(0.0, 2.6, -118.0)
const CRUISE_SPEED := 17.0
const TURN_RATE := 1.55 # radians per second at full stick
const PITCH_LIMIT := 1.05
const BUILDING_COLORS: Array[Color] = [
	Color(0.96, 0.85, 0.62), Color(0.72, 0.85, 0.96), Color(0.96, 0.72, 0.66),
	Color(0.78, 0.92, 0.72), Color(0.94, 0.9, 0.96), Color(0.98, 0.8, 0.55),
]
const ROOF_COLORS: Array[Color] = [
	Color(0.85, 0.3, 0.22), Color(0.25, 0.45, 0.8), Color(0.95, 0.55, 0.18),
]

enum State { READY, FLYING, CRASHED, FINISHED }

var _state: State = State.READY
var _rocket: Node3D
var _camera: Camera3D
var _target: MeshInstance3D
var _hud_time: Label
var _hud_status: Label
var _hud_speed: Label
var _stick_base: ColorRect
var _stick_knob: ColorRect
var _obstacles: Array[AABB] = []

var _velocity := Vector3.ZERO
var _yaw := 0.0 # 0 = facing -Z
var _pitch := 0.0
var _time := 0.0
var _best_time := 0.0
var _state_timer := 0.0
var _stick := Vector2.ZERO
var _touch_id := -1
var _touch_origin := Vector2.ZERO


func _ready() -> void:
	_build_environment()
	_build_course()
	_build_rocket()
	_build_ui()
	_reset_run()


func _process(delta: float) -> void:
	match _state:
		State.READY:
			_state_timer += delta
			_rocket.position.y = START_POS.y + sin(_state_timer * 2.2) * 0.08
			_update_camera(delta)
		State.FLYING:
			_time += delta
			_step_flight(delta)
			_update_camera(delta)
		State.CRASHED, State.FINISHED:
			_state_timer += delta
			_update_camera(delta)
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _state == State.READY:
				_launch()
			elif _state == State.CRASHED or _state == State.FINISHED:
				if _state_timer > 0.45:
					_reset_run()
			elif _touch_id == -1:
				_touch_id = touch.index
				_touch_origin = touch.position
				_show_stick(touch.position, Vector2.ZERO)
		elif touch.index == _touch_id:
			_touch_id = -1
			_stick = Vector2.ZERO
			_hide_stick()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_id:
			var offset := drag.position - _touch_origin
			_stick = (offset / 110.0).limit_length(1.0)
			_show_stick(_touch_origin, _stick * 55.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		if _state == State.READY:
			_launch()
		elif _state == State.CRASHED or _state == State.FINISHED:
			_reset_run()


func _keyboard_stick() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		v.y += 1.0
	return v.limit_length(1.0)


func _launch() -> void:
	_state = State.FLYING
	_time = 0.0
	_velocity = Vector3(0, 0, -CRUISE_SPEED)


func _reset_run() -> void:
	_state = State.READY
	_state_timer = 0.0
	_time = 0.0
	_yaw = 0.0
	_pitch = 0.0
	_velocity = Vector3.ZERO
	_stick = Vector2.ZERO
	_touch_id = -1
	_rocket.position = START_POS
	_rocket.rotation = Vector3.ZERO
	_hide_stick()


func _step_flight(delta: float) -> void:
	var stick := _stick
	if stick == Vector2.ZERO:
		stick = _keyboard_stick()

	# Camera-relative steering: stick right turns right on screen,
	# stick up climbs. Heading is yaw/pitch, speed stays at cruise.
	_yaw -= stick.x * TURN_RATE * delta
	_pitch = clampf(_pitch - stick.y * TURN_RATE * 0.85 * delta, -PITCH_LIMIT, PITCH_LIMIT)

	var forward := Vector3(
		-sin(_yaw) * cos(_pitch), sin(_pitch), -cos(_yaw) * cos(_pitch)
	)
	_velocity = forward * CRUISE_SPEED
	_rocket.position += _velocity * delta
	_rocket.rotation = Vector3(-_pitch, _yaw, -stick.x * 0.55)

	if _rocket.position.distance_to(TARGET_POS) < 2.3:
		_finish()
		return
	if _rocket.position.y < 0.45 or _rocket.position.y > 26.0 \
			or absf(_rocket.position.x) > 30.0 or _rocket.position.z > 24.0 \
			or _rocket.position.z < -140.0:
		_crash()
		return
	for box in _obstacles:
		if box.grow(0.42).has_point(_rocket.position):
			_crash()
			return


func _crash() -> void:
	_state = State.CRASHED
	_state_timer = 0.0


func _finish() -> void:
	_state = State.FINISHED
	_state_timer = 0.0
	if _best_time == 0.0 or _time < _best_time:
		_best_time = _time


func _update_camera(delta: float) -> void:
	var behind := Vector3(sin(_yaw), 0.0, cos(_yaw))
	var desired := _rocket.position + behind * 8.5 + Vector3(0, 3.1, 0)
	if _state == State.READY:
		desired = START_POS + Vector3(4.6, 2.2, 7.5)
	var weight := clampf(delta * 5.5, 0.0, 1.0)
	_camera.position = _camera.position.lerp(desired, weight)
	var look := _rocket.position + Vector3(-sin(_yaw), 0.12, -cos(_yaw)) * 7.0
	if _camera.position.distance_to(look) > 0.05:
		_camera.look_at(look, Vector3.UP)


func _material(color: Color, emission := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if emission > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = emission
	return mat


func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color,
		emission := 0.0, solid := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color, emission)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	parent.add_child(node)
	if solid:
		_obstacles.append(AABB(pos - size * 0.5, size))
	return node


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.45, 0.75, 0.95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.9, 0.95)
	env.ambient_light_energy = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.83, 0.96)
	env.fog_density = 0.006
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)

	_camera = Camera3D.new()
	_camera.position = START_POS + Vector3(4.6, 2.2, 7.5)
	_camera.fov = 72.0
	add_child(_camera)


func _build_course() -> void:
	var course := Node3D.new()
	course.name = "Course"
	add_child(course)

	# Grass ground and white guide rails down the whole course.
	_box(course, Vector3(44.0, 0.2, 170.0), Vector3(0, -0.1, -55), Color(0.35, 0.72, 0.32))
	_box(course, Vector3(0.14, 0.14, 150.0), Vector3(-7.5, 0.07, -55), Color(0.96, 0.96, 0.94), 0.0)
	_box(course, Vector3(0.14, 0.14, 150.0), Vector3(7.5, 0.07, -55), Color(0.96, 0.96, 0.94), 0.0)

	# Launcher pad.
	_box(course, Vector3(3.2, 0.5, 4.2), Vector3(0, 0.25, 14.6), Color(0.55, 0.58, 0.62))
	_box(course, Vector3(3.4, 0.12, 0.3), Vector3(0, 0.56, 12.7), Color(0.9, 0.22, 0.16), 0.0)

	# Bright low-poly city blocks flanking the course (solid).
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261219
	for i in range(30):
		var side := -1.0 if i % 2 == 0 else 1.0
		var height := rng.randf_range(2.5, 9.0)
		var pos := Vector3(side * rng.randf_range(11.0, 17.0), height * 0.5, 12.0 - float(i) * 4.6)
		_box(course, Vector3(3.2, height, 3.2), pos, BUILDING_COLORS[i % BUILDING_COLORS.size()], 0.0, true)
		_box(course, Vector3(3.35, 0.1, 3.35), pos + Vector3(0, height * 0.5 + 0.05, 0),
			ROOF_COLORS[i % ROOF_COLORS.size()], 0.0)

	# Slalom gates: pairs of pillars with a gap to thread, alternating offsets.
	var gate_z := [-14.0, -34.0, -54.0, -74.0, -94.0]
	var gate_x := [0.0, -2.6, 2.6, -2.2, 0.0]
	for i in range(gate_z.size()):
		var gx: float = gate_x[i]
		var gz: float = gate_z[i]
		_box(course, Vector3(1.1, 8.0, 1.1), Vector3(gx - 3.4, 4.0, gz), Color(0.96, 0.94, 0.9), 0.0, true)
		_box(course, Vector3(1.1, 8.0, 1.1), Vector3(gx + 3.4, 4.0, gz), Color(0.96, 0.94, 0.9), 0.0, true)
		_box(course, Vector3(7.9, 0.35, 0.35), Vector3(gx, 8.1, gz), Color(0.9, 0.22, 0.16), 0.0)
		_box(course, Vector3(0.3, 0.3, 0.3), Vector3(gx, 2.6, gz), Color(1.0, 0.78, 0.15), 0.0)

	# Floating blocks to dodge between gates.
	_box(course, Vector3(3.4, 2.2, 1.2), Vector3(2.8, 3.2, -24), Color(0.78, 0.45, 0.24), 0.0, true)
	_box(course, Vector3(3.4, 2.2, 1.2), Vector3(-3.0, 4.6, -44), Color(0.78, 0.45, 0.24), 0.0, true)
	_box(course, Vector3(4.2, 1.6, 1.2), Vector3(0.0, 1.4, -64), Color(0.78, 0.45, 0.24), 0.0, true)
	_box(course, Vector3(3.4, 2.6, 1.2), Vector3(3.2, 4.2, -84), Color(0.78, 0.45, 0.24), 0.0, true)
	_box(course, Vector3(3.4, 2.2, 1.2), Vector3(-2.8, 3.0, -104), Color(0.78, 0.45, 0.24), 0.0, true)

	# Target ring + board at the end.
	var torus := TorusMesh.new()
	torus.inner_radius = 1.5
	torus.outer_radius = 1.9
	torus.material = _material(Color(0.9, 0.22, 0.16), 0.0)
	_target = MeshInstance3D.new()
	_target.mesh = torus
	_target.position = TARGET_POS
	course.add_child(_target)
	_box(course, Vector3(0.35, TARGET_POS.y, 0.35), Vector3(0, TARGET_POS.y * 0.5, TARGET_POS.z - 0.4),
		Color(0.55, 0.58, 0.62))


func _build_rocket() -> void:
	_rocket = Node3D.new()
	_rocket.name = "Rocket"
	_rocket.position = START_POS
	add_child(_rocket)

	if ResourceLoader.exists(ROCKET_PATH):
		var scene := load(ROCKET_PATH) as PackedScene
		if scene:
			var model := scene.instantiate() as Node3D
			model.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			model.scale = Vector3.ONE * 1.15
			_rocket.add_child(model)
			return

	var body := CylinderMesh.new()
	body.top_radius = 0.32
	body.bottom_radius = 0.38
	body.height = 1.7
	body.material = _material(Color(0.12, 0.16, 0.28))
	var body_node := MeshInstance3D.new()
	body_node.mesh = body
	body_node.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_rocket.add_child(body_node)


func _label(parent: Node, text: String, pos: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_label(layer, "MISSILE.EXE", Vector2(32, 22), 44, Color(0.85, 0.18, 0.14))
	_hud_time = _label(layer, "0.00", Vector2(34, 78), 40, Color(0.12, 0.16, 0.28))
	_hud_speed = _label(layer, "", Vector2(34, 126), 26, Color(0.2, 0.3, 0.45))
	_hud_status = _label(layer, "", Vector2(0, 300), 46, Color(0.85, 0.18, 0.14))
	_hud_status.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hud_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_status.position = Vector2(-400, 270)
	_hud_status.size = Vector2(800, 70)

	_stick_base = ColorRect.new()
	_stick_base.color = Color(1, 1, 1, 0.25)
	_stick_base.size = Vector2(150, 150)
	_stick_base.visible = false
	layer.add_child(_stick_base)
	_stick_knob = ColorRect.new()
	_stick_knob.color = Color(0.9, 0.22, 0.16, 0.65)
	_stick_knob.size = Vector2(62, 62)
	_stick_knob.visible = false
	layer.add_child(_stick_knob)


func _show_stick(origin: Vector2, knob_offset: Vector2) -> void:
	_stick_base.visible = true
	_stick_knob.visible = true
	_stick_base.position = origin - _stick_base.size * 0.5
	_stick_knob.position = origin + knob_offset - _stick_knob.size * 0.5


func _hide_stick() -> void:
	if _stick_base:
		_stick_base.visible = false
		_stick_knob.visible = false


func _update_hud() -> void:
	_hud_time.text = "%.2f" % _time
	_hud_speed.text = "%d km/j" % int(_velocity.length() * 3.6) if _state == State.FLYING else ""
	match _state:
		State.READY:
			_hud_status.text = "Sentuh layar untuk meluncur"
		State.FLYING:
			_hud_status.text = ""
		State.CRASHED:
			_hud_status.text = "NABRAK! Sentuh untuk coba lagi"
		State.FINISHED:
			_hud_status.text = "TARGET KENA! %.2f dtk (terbaik %.2f) - sentuh untuk ulang" % [_time, _best_time]
	if _target:
		_target.rotation.z += get_process_delta_time() * 0.9
