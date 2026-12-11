extends SceneTree

func _init() -> void:
	print("--- BEGIN TEST: STADIUM, CHANCE BALL, AOI COUNTER & AUDIO ---")
	
	# 1. Test lobby theme audio
	var lobby_stream = load("res://assets/audio/lobby_theme.ogg")
	assert(lobby_stream != null, "Lobby theme must exist and load!")
	print("[PASS] lobby_theme.ogg loaded successfully: ", lobby_stream)
	
	# 2. Test menu banner image
	var banner_tex = load("res://assets/images/menu_banner.png")
	assert(banner_tex != null, "Menu banner image must exist and load!")
	print("[PASS] menu_banner.png loaded successfully (size: %s)" % str(banner_tex.get_size()))
	
	# 3. Test smash.wav
	var smash_stream = load("res://assets/audio/smash.wav")
	assert(smash_stream != null, "smash.wav must load!")
	print("[PASS] smash.wav loaded successfully (length: %.2fs)" % smash_stream.get_length())
	
	# 4. Test Chance ball duration and apex in shuttlecock.gd
	var ShuttlecockScene = load("res://scenes/Shuttlecock.tscn")
	var shuttle = ShuttlecockScene.instantiate()
	root.add_child(shuttle)
	shuttle.launch_to_target_2d(Vector2(360, 500), Vector2(880, 550), "weak_return")
	assert(abs(shuttle.flight_duration - 1.62) < 0.01, "Chance ball duration must be 1.62s!")
	assert(abs(shuttle.h_apex - 390.0) < 0.01, "Chance ball apex must be 390px!")
	assert(shuttle.is_weak_return == true, "shuttle.is_weak_return must be true!")
	print("[PASS] Chance ball speed reduced ~15%: flight_duration = " + str(shuttle.flight_duration) + "s, h_apex = " + str(shuttle.h_apex))
	
	# 5. Test AOI Mirage Counter against Chance Ball
	var PlayerScene = load("res://scenes/Player.tscn")
	var aoi_player = PlayerScene.instantiate()
	root.add_child(aoi_player)
	var CharacterStats = load("res://scripts/core/character_stats.gd")
	aoi_player.stats = CharacterStats.create_wall()
	aoi_player.stats.flow = 100.0 # Full flow
	aoi_player.shuttlecock = shuttle
	
	var shot_res = [""]
	aoi_player.shot_hit.connect(func(shot_name, _is_smash, _quality, _is_perfect, _is_jump, _contact_pos):
		shot_res[0] = shot_name
	)
	
	# Simulate hitting a chance ball with smash key (L)
	var hit_status = {
		"quality": 0.9,
		"is_perfect": true,
		"height_status": "good",
		"zone": "overhead",
		"timing_diff": 0.0
	}
	aoi_player._execute_hit("smash", hit_status)
	assert(shot_res[0] == "mirage_counter", "AOI must activate mirage_counter against Chance Ball! Got: " + shot_res[0])
	print("[PASS] AOI activated mirage_counter against Chance Ball successfully!")
	
	# Simulate hitting a chance ball with drop key (K) or clear key (J)
	aoi_player.stats.flow = 100.0
	shot_res[0] = ""
	aoi_player._execute_hit("drop", hit_status)
	assert(shot_res[0] == "mirage_counter", "AOI auto-counter must trigger on drop against Chance Ball when full Flow! Got: " + shot_res[0])
	print("[PASS] AOI auto-counter triggered on drop against Chance Ball successfully!")
	
	# 6. Test Main Scene file integrity
	var MainScene = load("res://scenes/Main.tscn")
	assert(MainScene != null, "Main.tscn must load!")
	var main_state = MainScene.get_state()
	var found_bgm = false
	for i in range(main_state.get_node_count()):
		if main_state.get_node_name(i) == "BGMLobby":
			found_bgm = true
			break
	assert(found_bgm, "BGMLobby must be defined in Main.tscn!")
	print("[PASS] Main.tscn packed scene has BGMLobby node configured!")
	
	# 7. Test MainMenuController with Banner
	var MainMenuControllerClass = load("res://scripts/ui/main_menu_controller.gd")
	var menu = MainMenuControllerClass.new()
	root.add_child(menu)
	menu._ready()
	assert(menu.title_panel != null, "title_panel must be created!")
	var found_banner = false
	for c in menu.title_panel.get_children():
		if c is TextureRect and c.texture == banner_tex:
			found_banner = true
			break
	assert(found_banner, "menu_banner.png must be added to title_panel!")
	print("[PASS] MainMenuController includes banner_rect with menu_banner.png!")
	
	# Cleanup
	shuttle.queue_free()
	aoi_player.queue_free()
	menu.queue_free()
	
	print("--- ALL TESTS COMPLETED AND PASSED! ---")
	quit(0)
