extends SceneTree

var frames = 0
var main_scene

func _init() -> void:
    process_frame.connect(_on_frame)

func _on_frame() -> void:
    frames += 1
    if frames == 1:
        print('Testing inputs & tuning...')
        var tuning = preload('res://resources/GameTuning.tres')
        assert(tuning.lift_flight_time == 1.85, 'Lift flight time must be 1.85')
        assert(tuning.clear_flight_time == 2.08, 'Clear flight time must be 2.08')
        assert(tuning.drop_flight_time == 1.05, 'Drop flight time must be 1.05')
        assert(tuning.smash_speed == 1390.0, 'Smash speed must be 1390')
        assert(tuning.boom_smash_speed == 1829.0, 'Boom smash speed must be 1829')
        print('✓ All GameTuning values verified matching speed tuning!')

        main_scene = preload('res://scenes/Main.tscn').instantiate()
        root.add_child(main_scene)
    elif frames == 3:
        var menu = main_scene.main_menu
        assert(menu != null, 'MainMenu exists in Main')
        assert(menu.pvp_room_input != null, 'pvp_room_input exists')
        assert(menu.top_name_input != null, 'top_name_input exists')
        assert(menu.pvp_name_input != null, 'pvp_name_input exists')
        
        menu.pvp_room_input.text = 'abcd'
        menu.pvp_room_input.focus_exited.emit()
        assert(menu.pvp_room_input.text == 'ABCD', 'Room input auto-uppercases on focus_exited')
        print('✓ Room input uppercase on focus exit verified!')

        menu.top_name_input.text = 'PlayerPro'
        menu.top_name_input.text_changed.emit('PlayerPro')
        assert(menu.pvp_player_name == 'PlayerPro', 'Player name updated')
        assert(menu.pvp_name_input.text == 'PlayerPro', 'PvP name input synchronized')
        print('✓ Name inputs synchronization verified!')

        print('ALL INPUT & TUNING CHECKS PASSED!')
        quit(0)
