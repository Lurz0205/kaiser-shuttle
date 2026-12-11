extends SceneTree

func _init() -> void:
	print("\n=== RUNNING TEST: FPS-GRADE NETCODE & DEAD RECKONING ===")
	call_deferred("_run_netcode_tests")

func _run_netcode_tests() -> void:
	var main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await main_scene.get_tree().process_frame
	
	# Start PvP match as Guest so ai_rival is opponent puppet on right court
	main_scene._on_menu_start_pvp_match("ROOM1", false, "nishikawa", 11, 1, "p1", "wall", "HOST", "GUEST")
	await main_scene.get_tree().process_frame
	
	print("--- Test 1: Remote Puppet Dead Reckoning Movement ---")
	var rival = main_scene.ai_rival
	rival.is_remote_puppet = true
	rival.is_ai = false
	rival.global_position = Vector2(900.0, rival.current_ground_y)
	rival.net_target_pos = Vector2(900.0, rival.current_ground_y)
	rival.has_net_target = true
	rival.velocity = Vector2(-200.0, 0.0) # Moving left toward net
	
	var initial_x = rival.global_position.x
	# Simulate 5 physics frames at 60Hz
	for i in range(5):
		rival._physics_process(1.0 / 60.0)
	
	if rival.global_position.x >= initial_x:
		printerr("FAIL: Expected rival position < ", initial_x, ", got: ", rival.global_position.x)
		quit(1)
		return
	print("  PASS: Remote puppet moves continuously via velocity extrapolation: from %f to %f" % [initial_x, rival.global_position.x])
	
	print("--- Test 2: Convergence toward authoritative network target ---")
	# Target shifts to 850.0 and velocity is zero
	rival.net_target_pos = Vector2(850.0, rival.current_ground_y)
	rival.velocity = Vector2.ZERO
	var prev_dist = abs(rival.global_position.x - 850.0)
	for i in range(10):
		rival._physics_process(1.0 / 60.0)
	var new_dist = abs(rival.global_position.x - 850.0)
	if new_dist >= prev_dist:
		printerr("FAIL: Expected rival to converge to 850.0! Initial dist: ", prev_dist, ", new dist: ", new_dist)
		quit(1)
		return
	print("  PASS: Remote puppet smoothly smoothed toward net_target_pos (current pos: %f, target: 850.0)" % rival.global_position.x)
	
	print("--- Test 3: Fixed Network Tick Rate Throttling ---")
	if main_scene.PVP_NET_TICK_RATE != 30.0:
		printerr("FAIL: Expected 30.0 tick rate, got: ", main_scene.PVP_NET_TICK_RATE)
		quit(1)
		return
	if abs(main_scene.PVP_NET_SYNC_INTERVAL - (1.0 / 30.0)) >= 0.0001:
		printerr("FAIL: Interval mismatch: ", main_scene.PVP_NET_SYNC_INTERVAL)
		quit(1)
		return
	print("  PASS: 30Hz Fixed Tick Rate interval confirmed (prevents TCP bufferbloat & packet flooding)")

	print("\nALL FPS-GRADE NETCODE TESTS PASSED SUCCESSFULLY!")
	quit(0)
