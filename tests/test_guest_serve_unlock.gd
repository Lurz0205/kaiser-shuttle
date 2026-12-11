extends SceneTree

func _init() -> void:
	print("\n=== RUNNING TEST: GUEST SERVE UNLOCK & FORCE SERVE ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	var main_inst = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_inst)
	await main_inst.get_tree().process_frame

	# Simulate Guest state in SERVE phase
	main_inst.is_pvp_active = true
	main_inst.is_pvp_host = false
	main_inst.current_state = main_inst.MatchState.SERVE
	main_inst.current_server = "ai"
	main_inst.player.is_serving_phase = true
	main_inst.serve_cooldown = 0.5
	main_inst.is_point_transition_active = true

	print("--- Test 1: opp_serve packet handling bypasses local cooldowns ---")
	var packet = {"t": "opp_serve", "shot_type": "clear"}
	main_inst._on_network_packet_received(packet)

	assert(main_inst.is_point_transition_active == false, "is_point_transition_active should be reset")
	assert(main_inst.serve_cooldown == 0.0, "serve_cooldown should be reset to 0")
	assert(main_inst.player.is_serving_phase == false, "Guest player movement must be UNLOCKED")
	assert(main_inst.shuttlecock.is_active == true, "Shuttlecock must be active and flying")
	print("  PASS: Guest successfully unlocked player movement and launched shuttlecock on opp_serve.")

	print("--- Test 2: opp_shot packet handling safeguards ---")
	main_inst.player.is_serving_phase = true
	var shot_packet = {"t": "opp_shot", "type": "smash", "x": 500, "y": 300, "vx": -300, "vy": 100}
	main_inst._on_network_packet_received(shot_packet)
	assert(main_inst.player.is_serving_phase == false, "Guest player movement must be UNLOCKED on opp_shot")
	print("  PASS: Guest player movement unlocked on opp_shot.")

	print("\nALL GUEST SERVE UNLOCK TESTS PASSED SUCCESSFULLY!")
	main_inst.queue_free()
	quit(0)
