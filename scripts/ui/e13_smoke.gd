extends RefCounted
static func key(code: int, pressed: bool=true) -> InputEventKey:
	var event:=InputEventKey.new()
	event.physical_keycode=code; event.keycode=code; event.pressed=pressed
	return event
static func run(game) -> void:
	Input.use_accumulated_input=false
	var tree: SceneTree=game.get_tree()
	game.player.controlled=false; game.combat.controls_enabled=false
	var bindings=game.game_menu.bindings
	var valid: bool=not bindings.rebind("jump",key(KEY_C))
	valid=bindings.rebind("continue_game",key(KEY_H)) and valid
	valid=bindings.rebind("jump",key(KEY_C)) and valid
	game.change_room("S02",Vector2(64,144))
	game.player.controlled=true
	for frame in range(4): await tree.physics_frame
	Input.parse_input_event(key(KEY_C))
	for frame in range(2): await tree.physics_frame
	Input.parse_input_event(key(KEY_C,false))
	valid=valid and game.current_room=="S02" and game.player.velocity.y<0
	Input.parse_input_event(key(KEY_H))
	for frame in range(3): await tree.physics_frame
	Input.parse_input_event(key(KEY_H,false))
	valid=valid and game.current_room=="S01"
	for entry in [[KEY_TAB,"map"],[KEY_J,"journal"]]:
		Input.parse_input_event(key(entry[0]))
		for frame in range(2): await tree.physics_frame
		Input.parse_input_event(key(entry[0],false))
		valid=valid and tree.paused and (game.game_menu.mode=="map" if entry[1]=="map" else game.finale_ui.mode=="journal")
		Input.parse_input_event(key(entry[0]))
		for frame in range(2): await tree.physics_frame
		Input.parse_input_event(key(entry[0],false))
		valid=valid and not tree.paused
	valid=bindings.reset() and valid
	print("E13_EXPORT: ","PASS" if valid else "FAIL")
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree()
	await tree.create_timer(.15,true).timeout
	tree.quit(0 if valid else 1)
