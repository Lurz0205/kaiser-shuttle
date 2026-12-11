extends SceneTree

func _init() -> void:
	print("=== RUNNING TEST: FUJI BUFF & RANDOM AUDIO POOLS ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	# 1. Instantiate Main scene
	var main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await main_scene.get_tree().process_frame
	
	# Verify audio pool sizes
	print("--- Step 1: Checking Audio Pools in Main ---")
	if main_scene.sfx_string_streams.size() != 2:
		printerr("FAIL: sfx_string_streams should contain 2 streams, got: ", main_scene.sfx_string_streams.size())
		quit(1)
		return
	print("  OK: 2 string streams loaded.")
	
	if main_scene.sfx_squeak_streams.size() != 6:
		printerr("FAIL: sfx_squeak_streams should contain 6 streams, got: ", main_scene.sfx_squeak_streams.size())
		quit(1)
		return
	print("  OK: 6 squeak streams loaded.")
	
	# Test random selection with no consecutive repeat for string
	print("--- Step 2: Testing String Random No-Repeat ---")
	var prev_idx = -1
	for i in range(10):
		main_scene._play_sfx_string()
		var cur_idx = main_scene.last_string_idx
		if cur_idx == prev_idx:
			printerr("FAIL: Consecutive string repeat at call ", i)
			quit(1)
			return
		prev_idx = cur_idx
	print("  OK: 10 string plays without consecutive repeats.")
	
	# Test random selection with no consecutive repeat for squeak
	print("--- Step 3: Testing Squeak Random No-Repeat ---")
	prev_idx = -1
	for i in range(20):
		main_scene.last_squeak_msec = 0 # reset throttle for testing no-repeat
		main_scene._on_shoe_squeak()
		var cur_idx = main_scene.last_squeak_idx
		if cur_idx == prev_idx:
			printerr("FAIL: Consecutive squeak repeat at call ", i)
			quit(1)
			return
		prev_idx = cur_idx
	print("  OK: 20 squeak plays without consecutive repeats.")
	
	# Test Fuji Buff & Mechanics
	print("--- Step 4: Testing Fuji Tsubame Gaeshi Buff ---")
	var player = main_scene.get_node("Player")
	var ai = main_scene.get_node("AIRival")
	var shuttle = main_scene.get_node("Shuttlecock")
	
	player.stats.character_id = "fuji"
	player.stats.special_skill_id = "tsubame_gaeshi"
	player.stats.flow = 100.0
	player.balance = 50.0
	player.stats.accuracy = 80.0
	
	var fake_contact = Vector2(500.0, 300.0)
	shuttle.global_position = fake_contact
	var hit_status = {
		"quality": 1.0,
		"timing": "perfect",
		"reach_dist": 20.0,
		"shuttle_pos": fake_contact,
		"zone": "chest"
	}
	
	player._execute_hit("drop", hit_status)
	
	# Check suspension
	if not shuttle.is_suspended_in_smash_slowmo:
		printerr("FAIL: Fuji Tsubame Gaeshi did not suspend shuttlecock!")
		quit(1)
		return
		
	# Check target position buff (closer to net: 705 vs old 735)
	if player.pending_special_target.x != 705.0:
		printerr("FAIL: Target X should be 705.0 for buffed net drop, got: ", player.pending_special_target.x)
		quit(1)
		return
		
	# Check Fuji balance & accuracy buff
	if player.balance != 65.0:
		printerr("FAIL: Fuji balance should be buffed to 65.0, got: ", player.balance)
		quit(1)
		return
	if player.stats.accuracy != 90.0:
		printerr("FAIL: Fuji accuracy should be buffed to 90.0, got: ", player.stats.accuracy)
		quit(1)
		return
	print("  OK: Fuji execution buffs verified (target_x: 705, balance: 65, accuracy: 90).")
	
	# Release special
	player.execute_pending_special()
	print("  Flight duration buffed to: ", shuttle.flight_duration, "s (faster net drop)")
	if shuttle.flight_duration > 0.72:
		printerr("FAIL: Flight duration should be <= 0.70s for buffed Tsubame Gaeshi, got: ", shuttle.flight_duration)
		quit(1)
		return
		
	# Check opponent defending against Tsubame Gaeshi
	print("--- Step 5: Testing Opponent Defense Against Tsubame Gaeshi ---")
	ai.stats.stamina = 80.0
	ai.stats.accuracy = 80.0
	ai.balance = 80.0
	
	var ai_hit_status = {
		"quality": 0.8,
		"timing": "good",
		"reach_dist": 30.0,
		"shuttle_pos": Vector2(705.0, 580.0),
		"zone": "underhand"
	}
	
	ai._execute_hit("clear", ai_hit_status)
	
	# AI should suffer stamina and accuracy penalty
	if ai.stats.stamina >= 80.0:
		printerr("FAIL: Opponent should lose stamina defending Tsubame Gaeshi!")
		quit(1)
		return
	if ai.stats.accuracy >= 80.0:
		printerr("FAIL: Opponent should lose accuracy defending Tsubame Gaeshi!")
		quit(1)
		return
	if ai.balance >= 80.0:
		printerr("FAIL: Opponent should lose balance defending Tsubame Gaeshi!")
		quit(1)
		return
		
	# Non-perfect underhand return should be forced into Weak Return (Chance Ball)
	if shuttle.current_shot_type != "weak_return":
		printerr("FAIL: Return against Tsubame Gaeshi should be forced into weak_return, got: ", shuttle.current_shot_type)
		quit(1)
		return
	print("  OK: Opponent was forced into weak_return (Chance Ball) and suffered penalties!")
	
	print("=== ALL TESTS PASSED! ===")
	quit(0)
