extends SceneTree
var game
func _initialize() -> void:
	call_deferred("capture")
func screenshot(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://docs/evidencias/E11_"+id+".png")!=OK: quit(1)
func capture() -> void:
	game=load("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path="user://tests/e11_capture_%s/campaign.json" % Time.get_ticks_usec()
	game.options_path=game.save_path.get_base_dir().path_join("anchor.cfg")
	game.ui_settings_path=game.save_path.get_base_dir().path_join("menu.cfg")
	root.add_child(game)
	current_scene=game
	game.player.controlled=false
	game.combat.controls_enabled=false
	game.change_room("S02",Vector2(64,144))
	game.change_room("S03",Vector2(64,144))
	game.game_menu.show_pause()
	await screenshot("Pausa")
	game.game_menu.show_map()
	await screenshot("Mapa_inicial")
	game.game_menu.show_journal()
	await screenshot("Diario")
	game.game_menu.show_bindings()
	await screenshot("Reasignacion")
	game.game_menu.start_capture("jump","key")
	await screenshot("Captura_control")
	game.game_menu.capture_action=""
	game.game_menu.show_options()
	await screenshot("Opciones")
	game.game_menu.resume()
	for id in game.rooms: game.change_room(id,Vector2(64,144))
	game.change_room("S16",Vector2(380,144))
	game.game_menu.show_pause(); game.game_menu.show_map()
	await screenshot("Mapa_completo")
	game.game_menu.stop_audio()
	game.campaign_audio._exit_tree()
	await create_timer(.2,true).timeout
	print("E11_CAPTURE_OK: siete vistas reales con progreso aislado")
	quit()
