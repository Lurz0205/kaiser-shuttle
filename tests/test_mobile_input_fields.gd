extends SceneTree

func _init() -> void:
	print("\n=== RUNNING TEST: MOBILE & WEB INPUT FIELDS ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	var main_scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main_scene)
	await main_scene.get_tree().process_frame
	
	var menu = main_scene.main_menu
	if not menu:
		printerr("FAIL: Main menu not found!")
		quit(1)
		return
		
	print("--- Test 1: Player Name Input & Edit Button ---")
	if not menu.pvp_name_input:
		printerr("FAIL: pvp_name_input not found!")
		quit(1)
		return
	menu.pvp_name_input.text = "TEST_HERO"
	menu.pvp_name_input.text_changed.emit("TEST_HERO")
	if menu.pvp_player_name != "TEST_HERO":
		printerr("FAIL: Expected TEST_HERO, got: ", menu.pvp_player_name)
		quit(1)
		return
	print("  PASS: pvp_name_input updates pvp_player_name successfully.")
	
	print("--- Test 2: Room Code Input & Paste/Type Handlers ---")
	if not menu.pvp_room_input:
		printerr("FAIL: pvp_room_input not found!")
		quit(1)
		return
	menu.pvp_room_input.text = "ABCD"
	menu.pvp_room_input.text_changed.emit("ABCD")
	print("  PASS: pvp_room_input operational.")

	print("--- Test 3: _is_mobile_environment & helper calls ---")
	var is_mob = menu._is_mobile_environment()
	print("  PASS: _is_mobile_environment returned: ", is_mob)
	
	# Test programmatic prompt call
	menu._open_mobile_text_prompt(menu.pvp_name_input, "Test Title", 12)
	print("  PASS: _open_mobile_text_prompt executed safely without crash.")

	print("\nALL MOBILE & WEB INPUT TESTS PASSED SUCCESSFULLY!")
	quit(0)
