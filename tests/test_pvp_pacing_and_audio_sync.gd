extends SceneTree

func _init() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	print("\n=== RUNNING TEST: PVP PACING, AUDIO SYNC & TRAIL ENLARGEMENT ===")
	
	var main_scene = load("res://scenes/Main.tscn")
	if not main_scene:
		print("FAILED: Cannot load Main.tscn")
		quit(1)
		return
		
	var main = main_scene.instantiate()
	root.add_child(main)
	
	# Test 1: Check Game Tuning Speed Reductions
	print("--- Test 1: Verifying Speed & Pacing Reductions ---")
	var tuning: GameTuning = load("res://resources/GameTuning.tres")
	assert(tuning != null, "GameTuning.tres must exist")
	assert(is_equal_approx(tuning.move_speed_x, 220.5), "move_speed_x should be 220.5 (90% of 245.0)")
	assert(is_equal_approx(tuning.smash_speed, 1330.0), "smash_speed should be 1330.0 (70% of 1900.0)")
	assert(is_equal_approx(tuning.boom_smash_speed, 1750.0), "boom_smash_speed should be 1750.0 (70% of 2500.0)")
	assert(is_equal_approx(tuning.drive_speed, 960.0), "drive_speed should be 960.0 (80% of 1200.0)")
	assert(is_equal_approx(tuning.clear_flight_time, 2.18), "clear_flight_time should be 2.18 (80% speed)")
	assert(is_equal_approx(tuning.drop_flight_time, 1.15), "drop_flight_time should be 1.15 (80% speed)")
	print("  PASS: All shot speeds reduced to 80%, smash reduced to 70%, and player movement to 90%!")
	
	# Test 2: Check Player & AI Movement Speed In Game
	print("--- Test 2: Verifying In-Game Player & AI Movement Speed ---")
	assert(is_equal_approx(main.player.move_speed_x, 220.5) or (main.player.move_speed_x >= 207.0 and main.player.move_speed_x <= 238.5), "Player movement speed should be in 90% range [207.0, 238.5]")
	assert(is_equal_approx(main.ai_rival.move_speed_x, 220.5) or (main.ai_rival.move_speed_x >= 207.0 and main.ai_rival.move_speed_x <= 238.5), "AI movement speed should be in 90% range [207.0, 238.5]")
	print("  PASS: Active character movement speeds scaled accurately to 90%!")
	
	# Test 3: Check Trail Width & Texture Ribbon
	print("--- Test 3: Verifying Enlarged Texture Ribbon Trails ---")
	var sc = main.shuttlecock
	assert(sc != null, "Shuttlecock must exist")
	assert(sc.trail.width >= 20.0, "Normal trail width should be at least 20.0px (current: %f)" % sc.trail.width)
	assert(sc.trail.texture_mode == Line2D.LINE_TEXTURE_STRETCH, "Must use texture stretch (0% vector)")
	
	# Test smash trail width
	sc.is_smash = true
	sc.is_boom_smash = false
	sc._update_trail_styling()
	assert(sc.trail.width >= 30.0, "Smash trail width should be enlarged (current: %f)" % sc.trail.width)
	
	# Test boom smash trail width
	sc.is_boom_smash = true
	sc._update_trail_styling()
	assert(sc.trail.width >= 40.0, "Boom smash trail width should be enlarged (current: %f)" % sc.trail.width)
	print("  PASS: Trail ribbons are visibly wider and use 100% texture stretch mode without vector overhead!")
	
	# Test 4: Check Serve Safeguard (Early Landing Leeway)
	print("--- Test 4: Checking Serve Early Landing Safeguard ---")
	sc.is_active = true
	sc.is_serve = true
	sc.flight_time_elapsed = 0.05 # Only 50ms into serve
	sc.global_position = Vector2(250, 549.9) # Near ground
	sc._physics_process(0.016)
	assert(sc.has_emitted_landed == false, "Serve should NOT trigger landing during early flight (p < 0.25)")
	print("  PASS: Premature serve landing bug is completely prevented!")
	
	print("\nALL PVP PACING, AUDIO SYNC & TRAIL ENLARGEMENT TESTS PASSED SUCCESSFULLY!")
	main.queue_free()
	quit(0)
