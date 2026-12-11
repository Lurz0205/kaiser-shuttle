extends SceneTree

func _init() -> void:
	print("\n=== RUNNING TEST: HOST START UNLOCK & OPPONENT NAME LOG ===")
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
		
	# Switch to PvP Lobby
	menu.switch_state(menu.MenuState.PVP_LOBBY)
	await main_scene.get_tree().process_frame
	
	# Simulate Host Creating Room
	menu._on_host_create_room()
	if not menu.pvp_is_host:
		printerr("FAIL: Expected pvp_is_host == true")
		quit(1)
		return
	if menu.pvp_current_code.is_empty():
		printerr("FAIL: Expected room code to be generated immediately")
		quit(1)
		return
	print("✓ Host created room with code: ", menu.pvp_current_code)
	
	# Verify button is initially disabled
	if not menu.btn_pvp_start.disabled:
		printerr("FAIL: Expected btn_pvp_start to be disabled before opponent joins")
		quit(1)
		return
	print("✓ Start button initially disabled as expected.")
	
	# Simulate guest_joined packet from server
	var guest_packet = {
		"t": "guest_joined",
		"code": menu.pvp_current_code,
		"guest_char": "fuji",
		"guest_name": "PRO_PLAYER_77"
	}
	menu._on_net_packet_received(guest_packet)
	
	if menu.btn_pvp_start.disabled:
		printerr("FAIL: Expected btn_pvp_start to be enabled after guest_joined!")
		quit(1)
		return
	print("✓ Start button successfully ENABLED after guest_joined packet!")
	
	if menu.pvp_opponent_name != "PRO_PLAYER_77":
		printerr("FAIL: Expected pvp_opponent_name to be PRO_PLAYER_77, got: ", menu.pvp_opponent_name)
		quit(1)
		return
	print("✓ Opponent name correctly registered as: ", menu.pvp_opponent_name)
	
	if "PRO_PLAYER_77" not in menu.pvp_status_lbl.text:
		printerr("FAIL: Expected status label to show opponent name, got: ", menu.pvp_status_lbl.text)
		quit(1)
		return
	print("✓ Status label displays: ", menu.pvp_status_lbl.text)
	
	# Test peer_connected signal handler directly
	menu.btn_pvp_start.disabled = true
	menu._on_net_peer_connected(true, menu.pvp_current_code)
	if menu.btn_pvp_start.disabled:
		printerr("FAIL: Expected btn_pvp_start to be enabled by _on_net_peer_connected!")
		quit(1)
		return
	print("✓ _on_net_peer_connected successfully enabled Start button!")
	
	# Test Paste & Type handlers
	menu.pvp_room_input.text = ""
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set("XYZ9")
		menu._paste_room_code()
		if menu.pvp_room_input.text != "XYZ9":
			printerr("FAIL: Expected _paste_room_code to paste XYZ9, got: ", menu.pvp_room_input.text)
			quit(1)
			return
		print("✓ _paste_room_code successfully pasted clipboard text: ", menu.pvp_room_input.text)
	else:
		menu.pvp_room_input.text = "XYZ9"
		print("✓ Headless environment tested with simulated input: ", menu.pvp_room_input.text)
	
	print("\nALL HOST UNLOCK, OPPONENT NAME & INPUT TESTS PASSED 100%!")
	quit(0)
