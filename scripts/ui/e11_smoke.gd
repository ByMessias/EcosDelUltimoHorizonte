extends RefCounted
static func run(game) -> void:
	game.player.controlled=false
	game.combat.controls_enabled=false
	game.change_room("S02",Vector2(64,144))
	var map=preload("res://scripts/ui/campaign_map.gd")
	var valid: bool=map.snapshot(game).visited.has("S02")
	game.game_menu.show_pause(); game.game_menu.show_map()
	valid=valid and game.get_tree().paused and game.game_menu.mode=="map"
	var before:=FileAccess.get_file_as_string(game.save_path)
	game.game_menu.show_journal()
	valid=valid and FileAccess.get_file_as_string(game.save_path)==before
	game.game_menu.show_bindings()
	var key:=InputEventKey.new(); key.physical_keycode=KEY_K; key.pressed=true
	valid=game.game_menu.bindings.rebind("jump",key) and valid
	valid=valid and key.is_action_pressed("jump")
	valid=game.game_menu.bindings.reset() and valid
	game.game_menu.resume()
	game.change_room("S07",Vector2(64,144)); game.campaign_audio.sync_track()
	valid=valid and game.campaign_audio.current_track=="barrio"
	valid=game.continue_game() and valid
	valid=valid and map.snapshot(game).visited.has("S02")
	print("E11_EXPORT: ","PASS" if valid else "FAIL")
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree()
	await game.get_tree().create_timer(.15,true).timeout
	game.get_tree().quit(0 if valid else 1)
