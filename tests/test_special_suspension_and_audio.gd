extends SceneTree

func _init() -> void:
	print("=== RUNNING TEST: SPECIAL SUSPENSION & AUDIO VALIDATION ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	# 1. Test Audio Assets Loading
	print("--- Step 1: Testing Audio Streams ---")
	var audio_files = [
		"res://assets/audio/string.wav",
		"res://assets/audio/chem_cau.wav",
		"res://assets/audio/aoi_block.wav",
		"res://assets/audio/aoi_slowmo.wav",
		"res://assets/audio/fuji_wind.wav",
		"res://assets/audio/low_ball_play.wav",
		"res://assets/audio/smash.wav"
	]
	
	for path in audio_files:
		var stream = load(path)
		if stream == null:
			printerr("FAIL: Could not load audio: ", path)
			quit(1)
			return
		print("  OK: Loaded ", path, " (length: ", stream.get_length(), "s)")
	
	# 2. Test Player Suspension Mechanics
	print("--- Step 2: Testing Suspension Mechanics ---")
	var main_scene = load("res://scenes/Main.tscn")
	var root_node = main_scene.instantiate()
	root.add_child(root_node)
	
	# Wait for ready
	await root_node.get_tree().process_frame
	
	var player = root_node.get_node("Player")
	var shuttle = root_node.get_node("Shuttlecock")
	
	if not player or not shuttle:
		printerr("FAIL: Player or Shuttlecock not found in scene!")
		quit(1)
		return
		
	# Test Tsubame Gaeshi Suspension
	print("  Testing Tsubame Gaeshi contact suspension...")
	player.stats.character_id = "fuji"
	player.stats.special_skill_id = "tsubame_gaeshi"
	player.stats.flow = 100.0
	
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
	
	if not shuttle.is_suspended_in_smash_slowmo:
		printerr("FAIL: Shuttlecock was NOT suspended on tsubame_gaeshi!")
		quit(1)
		return
		
	if shuttle.is_active:
		printerr("FAIL: Shuttlecock is_active should be false during suspension!")
		quit(1)
		return
		
	if player.pending_special_target == Vector2.ZERO:
		printerr("FAIL: pending_special_target was not set!")
		quit(1)
		return
		
	print("  Tsubame Gaeshi suspension OK! Executing release...")
	player.execute_pending_special()
	
	if shuttle.is_suspended_in_smash_slowmo:
		printerr("FAIL: Shuttlecock still suspended after execute_pending_special!")
		quit(1)
		return
		
	if not shuttle.is_active:
		printerr("FAIL: Shuttlecock should be active after launch!")
		quit(1)
		return
		
	print("  Tsubame Gaeshi release OK!")
	
	# Test Mirage Counter Suspension
	print("  Testing Mirage Counter contact suspension...")
	player.stats.character_id = "wall"
	player.stats.special_skill_id = "mirage_counter"
	player.stats.flow = 100.0
	shuttle.is_smash = true
	shuttle.global_position = Vector2(400.0, 420.0)
	
	var hit_status_mc = {
		"quality": 0.9,
		"timing": "good",
		"reach_dist": 30.0,
		"shuttle_pos": Vector2(400.0, 420.0),
		"zone": "chest"
	}
	player._execute_hit("mirage_counter", hit_status_mc)
	
	if not shuttle.is_suspended_in_smash_slowmo:
		printerr("FAIL: Shuttlecock was NOT suspended on mirage_counter!")
		quit(1)
		return
		
	print("  Mirage Counter suspension OK! Executing release...")
	player.execute_pending_special()
	
	if shuttle.is_suspended_in_smash_slowmo or not shuttle.is_active:
		printerr("FAIL: Shuttlecock state incorrect after mirage_counter release!")
		quit(1)
		return
		
	print("  Mirage Counter release OK!")
	
	print("=== ALL TESTS PASSED! ===")
	quit(0)
