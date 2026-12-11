extends SceneTree

func _init() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	print("\n=== RUNNING TEST: HUD GAUGES & LOW GRAPHICS MODE ===")
	
	var main_scene = load("res://scenes/main.tscn")
	if not main_scene:
		print("FAILED: Cannot load main.tscn")
		quit(1)
		return
		
	var main = main_scene.instantiate()
	root.add_child(main)
	
	# Test 1: Check HUD Gauges (Stamina, Accuracy, Flow)
	print("--- Test 1: Checking HUD Athletic Gauges ---")
	assert(main.stamina_bar_bg_player != null, "stamina_bar_bg_player must exist")
	assert(main.accuracy_bar_bg_player != null, "accuracy_bar_bg_player must exist")
	assert(main.flow_bar_bg_player != null, "flow_bar_bg_player must exist")
	assert(main.stamina_bar_bg_ai != null, "stamina_bar_bg_ai must exist")
	assert(main.accuracy_bar_bg_ai != null, "accuracy_bar_bg_ai must exist")
	assert(main.flow_bar_bg_ai != null, "flow_bar_bg_ai must exist")
	print("  PASS: All 3 gauges (Stamina, Accuracy, Flow) are created on the HUD!")
	
	# Test 2: Gauge positioning and sizing
	print("--- Test 2: Verifying Gauge Layout on Scoreboard ---")
	assert(main.flow_bar_bg_player.offset_top == 93.0, "Player Flow bar top offset should be 93.0")
	assert(main.flow_bar_bg_player.offset_bottom == 96.5, "Player Flow bar bottom offset should be 96.5")
	assert(main.flow_bar_bg_ai.offset_top == 93.0, "AI Flow bar top offset should be 93.0")
	print("  PASS: Flow bar layout is perfectly aligned underneath accuracy bar.")
	
	# Test 3: Shuttlecock low graphics mode disabling trail
	print("--- Test 3: Shuttlecock Low Graphics Trail Disabling ---")
	var sc = main.shuttlecock
	assert(sc != null, "Shuttlecock must exist")
	
	# Enable low graphics mode
	sc.set_low_graphics(true)
	assert(sc.low_graphics_mode == true, "low_graphics_mode should be true")
	assert(sc.trail.visible == false, "Trail visibility should be false in low graphics")
	
	# Update trail while in low graphics mode
	sc.global_position = Vector2(500, 300)
	sc._update_trail()
	assert(sc.trail_points.size() == 0, "trail_points must be empty in low graphics mode")
	assert(sc.trail.get_point_count() == 0, "Trail Line2D points must be 0 in low graphics mode")
	print("  PASS: Low graphics mode completely disables trail points and rendering!")
	
	# Disable low graphics mode
	sc.set_low_graphics(false)
	assert(sc.low_graphics_mode == false, "low_graphics_mode should be false")
	assert(sc.trail.visible == true, "Trail visibility should be restored when low graphics is disabled")
	sc._update_trail()
	assert(sc.trail_points.size() > 0, "trail_points should populate when low graphics is off")
	print("  PASS: Trail re-enables properly when low graphics is toggled off!")
	
	# Test 4: Desktop vs Web behavior
	print("--- Test 4: Desktop vs Web Settings Behavior ---")
	if not OS.has_feature("web"):
		assert(main.low_graphics_mode == false, "Desktop version must default to max graphics (low_graphics_mode = false)")
		assert(main.btn_low_gfx_toggle == null, "Desktop version must NOT have low graphics toggle button in Settings")
		print("  PASS: Desktop (.exe) version maintains MAX graphics with no low graphics option.")
	
	print("\nALL HUD GAUGES & LOW GRAPHICS TESTS PASSED SUCCESSFULLY!")
	main.queue_free()
	quit(0)
