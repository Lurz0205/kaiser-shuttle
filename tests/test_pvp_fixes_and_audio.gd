extends SceneTree

func _init() -> void:
	print("=== RUNNING TEST: PVP FIXES, SCOREBOARD SYNC & AUDIO ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	var main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await main_scene.get_tree().process_frame
	
	var scoreboard = main_scene.get_node("HUD/BWFScoreboard")
	var sfx_smash = main_scene.get_node("Audio/SFXSmash")
	
	# -------------------------------------------------------------
	# Test 1: Player Names on PVP Scoreboard
	# -------------------------------------------------------------
	print("--- Test 1: Player Names on PVP Scoreboard ---")
	main_scene._on_menu_start_pvp_match("ABCD", true, "nishikawa", 11, 3, "p1", "wall", "THIEN_TAI", "CAO_THU")
	if scoreboard.name_p1.text != "THIEN_TAI" or scoreboard.name_p2.text != "CAO_THU":
		printerr("FAIL: Expected THIEN_TAI and CAO_THU on scoreboard, got: ", scoreboard.name_p1.text, " vs ", scoreboard.name_p2.text)
		quit(1)
		return
	print("  PASS: Custom player names displayed on scoreboard.")

	# -------------------------------------------------------------
	# Test 2: BWF Scoreboard Multi-Set Syncing (Guest Perspective)
	# -------------------------------------------------------------
	print("--- Test 2: BWF Scoreboard Multi-Set Syncing ---")
	# Simulate guest syncing 3-set match state with Set 1 finished (11-9, winner p1), Set 2 active (5-3)
	scoreboard.sync_full_state([11, 5, 0], [9, 3, 0], [0, -1, -1], 1, 3)
	if scoreboard.scores_p1[0] != 11 or scoreboard.scores_p2[0] != 9:
		printerr("FAIL: Set 1 score mismatch! Expected 11-9, got: ", scoreboard.scores_p1[0], "-", scoreboard.scores_p2[0])
		quit(1)
		return
	if scoreboard.scores_p1[1] != 5 or scoreboard.scores_p2[1] != 3:
		printerr("FAIL: Set 2 score mismatch! Expected 5-3, got: ", scoreboard.scores_p1[1], "-", scoreboard.scores_p2[1])
		quit(1)
		return
	if scoreboard.current_active_set != 1:
		printerr("FAIL: Active set should be 1, got: ", scoreboard.current_active_set)
		quit(1)
		return
	if scoreboard.score_p1_s1.text != "11" or scoreboard.score_p2_s1.text != "9":
		printerr("FAIL: Label for Set 1 not displaying 11-9, got: ", scoreboard.score_p1_s1.text, "-", scoreboard.score_p2_s1.text)
		quit(1)
		return
	if scoreboard.score_p1_s2.text != "5" or scoreboard.score_p2_s2.text != "3":
		printerr("FAIL: Label for Set 2 not displaying 5-3, got: ", scoreboard.score_p1_s2.text, "-", scoreboard.score_p2_s2.text)
		quit(1)
		return
	print("  PASS: Multi-set scoreboard display synced accurately across all columns.")

	# -------------------------------------------------------------
	# Test 3: Audio Mismatch Fix (Drop & Clear shots NEVER play smash audio)
	# -------------------------------------------------------------
	print("--- Test 3: Audio Mismatch Fix ---")
	if sfx_smash.playing: sfx_smash.stop()
	
	# Simulate a jump drop shot with high quality (which previously passed is_smash=true from network)
	main_scene._on_shot_hit("drop", false, 0.95, true, true, Vector2(600, 300), "player")
	if sfx_smash.playing:
		printerr("FAIL: sfx_smash played for a drop shot!")
		quit(1)
		return
	if main_scene.current_shot_max_speed > 130.0:
		printerr("FAIL: Drop shot was given smash speed: ", main_scene.current_shot_max_speed)
		quit(1)
		return
	print("  PASS: Drop shot did NOT play smash sound or get smash speed.")
	
	# Simulate a clear shot
	if sfx_smash.playing: sfx_smash.stop()
	main_scene._on_shot_hit("clear", false, 0.9, true, true, Vector2(300, 300), "player")
	if sfx_smash.playing:
		printerr("FAIL: sfx_smash played for a clear shot!")
		quit(1)
		return
	print("  PASS: Clear shot did NOT play smash sound.")
	
	# Simulate an actual smash shot
	if sfx_smash.playing: sfx_smash.stop()
	main_scene._on_shot_hit("smash", true, 0.9, false, true, Vector2(400, 200), "player")
	if not sfx_smash.playing:
		printerr("FAIL: sfx_smash did NOT play for an actual smash!")
		quit(1)
		return
	print("  PASS: Actual smash correctly triggered smash sound and kinematics.")

	# -------------------------------------------------------------
	# Test 4: Weak Connection Consecutive Scoring Spam Protection
	# -------------------------------------------------------------
	print("--- Test 4: Score Spam Protection & Serve Lockout ---")
	main_scene.current_state = main_scene.MatchState.RALLY
	main_scene.is_point_transition_active = false
	var initial_player_score = main_scene.score_player
	
	# Simulate shuttlecock landing to end point
	main_scene._confirm_shuttlecock_landed(Vector2(900, 550), false)
	if not main_scene.is_point_transition_active:
		printerr("FAIL: is_point_transition_active should be true immediately after point ends!")
		quit(1)
		return
	var score_after_point = main_scene.score_player
	if score_after_point != initial_player_score + 1:
		printerr("FAIL: Score did not increment by 1!")
		quit(1)
		return
		
	# Now simulate spamming landing/scoring while point transition is active
	main_scene._confirm_shuttlecock_landed(Vector2(900, 550), false)
	if main_scene.score_player != score_after_point:
		printerr("FAIL: Score spam occurred! Score changed during point transition.")
		quit(1)
		return
	print("  PASS: Consecutive score spam blocked by transition lock.")
	
	# Now test serve lockout: while serve_cooldown > 0, _execute_serve must reject
	main_scene._setup_serve("player")
	if main_scene.serve_cooldown <= 0.0 or not main_scene.is_point_transition_active:
		printerr("FAIL: serve_cooldown or is_point_transition_active not initialized in _setup_serve!")
		quit(1)
		return
	main_scene._execute_serve("player", "clear")
	if main_scene.current_state != main_scene.MatchState.SERVE:
		printerr("FAIL: _execute_serve succeeded during serve cooldown!")
		quit(1)
		return
	print("  PASS: Premature serve execution blocked during serve cooldown.")

	print("\nALL 4 PVP & AUDIO TESTS PASSED SUCCESSFULLY!")
	quit(0)
