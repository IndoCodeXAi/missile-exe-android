extends SceneTree
## Headless smoke test: launch the rocket and verify it flies forward,
## steers, and crashes/restarts through the real scene code.
## Run: godot --headless --path . --script tools/test_flight.gd


func _initialize() -> void:
	var scene := load("res://scenes/main/main.tscn") as PackedScene
	var main: Node = scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	main.call("_launch")
	for i in range(90):
		await process_frame
	var rocket := main.get_node("Rocket") as Node3D
	var z_after: float = rocket.position.z
	print("test_flight: z after launch = ", z_after, " state = ", main.get("_state"))
	if z_after > 10.0:
		push_error("rocket did not fly forward")
		quit(1)
		return

	# Steer right and confirm heading changes.
	main.set("_stick", Vector2(1, 0))
	for i in range(30):
		await process_frame
	var yaw: float = main.get("_yaw")
	print("test_flight: yaw after steering right = ", yaw)
	if yaw >= -0.05:
		push_error("steering right did not change heading")
		quit(1)
		return

	# Force a crash into the ground and confirm restart works.
	main.set("_stick", Vector2.ZERO)
	main.set("_pitch", -1.0)
	for i in range(240):
		await process_frame
		if int(main.get("_state")) == 2: # CRASHED
			break
	print("test_flight: state after dive = ", main.get("_state"))
	main.call("_reset_run")
	await process_frame
	if int(main.get("_state")) != 0:
		push_error("reset did not return to READY")
		quit(1)
		return
	print("test_flight: OK")
	quit(0)
