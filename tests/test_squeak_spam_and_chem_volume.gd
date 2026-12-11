extends SceneTree

func _init() -> void:
	print("=== RUNNING TEST: SQUEAK SPAM & CHEM CAU VOLUME ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	var main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await main_scene.get_tree().process_frame
	
	# 1. Verify AI squeak is disconnected
	print("--- Step 1: Verify AI Squeak is Disconnected ---")
	var ai = main_scene.get_node("AIRival")
	var is_ai_connected = ai.shoe_squeak_triggered.is_connected(main_scene._on_shoe_squeak)
	if is_ai_connected:
		printerr("FAIL: AI shoe_squeak_triggered should NOT be connected to _on_shoe_squeak!")
		quit(1)
		return
	print("  OK: AI shoe squeak is completely disabled.")
	
	# 2. Verify Player squeak is connected
	var player = main_scene.get_node("Player")
	var is_player_connected = player.shoe_squeak_triggered.is_connected(main_scene._on_shoe_squeak)
	if not is_player_connected:
		printerr("FAIL: Player shoe_squeak_triggered should be connected!")
		quit(1)
		return
	print("  OK: Player shoe squeak is connected.")
	
	# 3. Verify SFXChem volume_db
	print("--- Step 2: Verify SFXChem Volume ---")
	var sfx_chem = main_scene.get_node("Audio/SFXChem")
	if sfx_chem.volume_db < 6.0:
		printerr("FAIL: SFXChem volume_db should be >= 6.0, got: ", sfx_chem.volume_db)
		quit(1)
		return
	print("  OK: SFXChem volume_db is boosted to: ", sfx_chem.volume_db)
	
	# 4. Verify Squeak Spam Handling (No overlap, rate-limited)
	print("--- Step 3: Verify Squeak Spam Rate-Limiting ---")
	main_scene.last_squeak_msec = 0
	main_scene._on_shoe_squeak()
	var first_squeak_time = main_scene.last_squeak_msec
	
	# Immediate second call should be ignored by rate limiter (no overlap)
	main_scene._on_shoe_squeak()
	if main_scene.last_squeak_msec != first_squeak_time:
		printerr("FAIL: Rapid spam squeak was not rate-limited!")
		quit(1)
		return
	print("  OK: Immediate spam squeak properly throttled (no overlap).")
	
	print("=== ALL TESTS PASSED! ===")
	quit(0)
