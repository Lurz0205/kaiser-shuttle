extends SceneTree

func _init() -> void:
	print("=== RUNNING TEST: AOI SOUND FLOW & NO SKILL BANNERS ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	var main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await main_scene.get_tree().process_frame
	
	var label_banner = main_scene.get_node("HUD/LabelBanner")
	var player = main_scene.get_node("Player")
	var shuttle = main_scene.get_node("Shuttlecock")
	var sfx_aoi_block = main_scene.get_node("Audio/SFXAoiBlock")
	var sfx_aoi_slowmo = main_scene.get_node("Audio/SFXAoiSlowmo")
	var sfx_phong = main_scene.get_node("Audio/SFXPong")
	
	# 1. Test Match Start: No "LOVE ALL, PLAY!" banner on screen
	print("--- Step 1: Testing Match Start Banner ---")
	main_scene._on_menu_start_match("nishikawa", "wall", 1)
	if label_banner.text == "LOVE ALL, PLAY!" and label_banner.visible:
		printerr("FAIL: LOVE ALL, PLAY! should not be displayed on screen!")
		quit(1)
		return
	print("  OK: No LOVE ALL, PLAY! banner on screen.")
	
	# 2. Test Nishikawa Golden Smash: No banner
	print("--- Step 2: Testing Nishikawa Golden Smash Banner ---")
	player.stats.character_id = "nishikawa"
	player.stats.special_skill_id = "golden_smash"
	player.stats.flow = 100.0
	main_scene._on_shot_hit("boom_smash", true, 1.0, true, true, Vector2(500, 300), "player")
	if label_banner.text.contains("GOLDEN SMASH") and label_banner.visible:
		printerr("FAIL: Nishikawa skill name should NOT be displayed on screen!")
		quit(1)
		return
	print("  OK: No Nishikawa skill banner on screen.")
	
	# 3. Test Fuji Tsubame Gaeshi: No banner
	print("--- Step 3: Testing Fuji Tsubame Gaeshi Banner ---")
	main_scene._on_shot_hit("tsubame_gaeshi", false, 1.0, true, false, Vector2(500, 300), "player")
	if label_banner.text.contains("TSUBAME GAESHI") and label_banner.visible:
		printerr("FAIL: Fuji skill name should NOT be displayed on screen!")
		quit(1)
		return
	print("  OK: No Fuji skill banner on screen.")
	
	# 4. Test AOI Mirage Counter Audio Flow:
	# At start of slowmo: only aoi_slowmo plays, aoi_block does NOT play!
	print("--- Step 4: Testing AOI Sound Timing ---")
	sfx_aoi_block.stop()
	sfx_aoi_slowmo.stop()
	sfx_phong.stop()
	
	# Setup AOI player state
	player.stats.character_id = "wall"
	player.stats.special_skill_id = "mirage_counter"
	player.stats.flow = 100.0
	shuttle.is_smash = true
	shuttle.global_position = Vector2(400, 420)
	
	var hit_status_mc = {
		"quality": 0.9,
		"timing": "good",
		"reach_dist": 30.0,
		"shuttle_pos": Vector2(400, 420),
		"zone": "chest"
	}
	player._execute_hit("mirage_counter", hit_status_mc)
	
	# Verify that in _on_shot_hit("mirage_counter"), aoi_block was NOT played on contact
	if sfx_aoi_block.playing:
		printerr("FAIL: aoi_block should NOT play at the start of slowmo!")
		quit(1)
		return
		
	# Verify that aoi_slowmo IS playing
	if not sfx_aoi_slowmo.playing:
		printerr("FAIL: aoi_slowmo should play during slowmo!")
		quit(1)
		return
	print("  OK: During slowmo, only aoi_slowmo plays (aoi_block does not play).")
	
	# Verify no banner for Aoi
	if label_banner.text.contains("MIRAGE COUNTER") and label_banner.visible:
		printerr("FAIL: Aoi skill banner should NOT be displayed on screen!")
		quit(1)
		return
	print("  OK: No Aoi skill banner on screen.")
	
	print("=== ALL TESTS PASSED! ===")
	quit(0)
