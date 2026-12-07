extends SceneTree
var title
var menu

func _initialize() -> void:
	call_deferred("capture")

func image(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://docs/evidencias/MENU_%s.png" % id)!=OK:
		push_error("Captura fallida: "+id)
		quit(1)

func capture() -> void:
	title=load("res://scenes/title_screen.tscn").instantiate()
	title.save_path="user://tests/menu_capture_%s/campaign.json" % Time.get_ticks_usec()
	title.settings_path=title.save_path.get_base_dir().path_join("menu.cfg")
	title.anchor_path=title.save_path.get_base_dir().path_join("anchor.cfg")
	root.add_child(title)
	current_scene=title
	menu=title.menu
	await create_timer(1.7).timeout
	await image("Introduccion")
	menu.finish_intro()
	await image("Inicio")
	menu.show_controls()
	await image("Controles")
	menu.show_options()
	await image("Opciones")
	menu.show_credits()
	await image("Creditos")
	menu.service.start_new(true)
	menu.back_to_main()
	await image("Continuar")
	menu.new_pressed()
	await image("Nueva_partida")
	menu.back_to_main()
	title.launch_game()
	await create_timer(0.6).timeout
	var game=current_scene
	game.pause_game_menu()
	await image("Pausa")
	game.game_menu.show_options()
	await image("Opciones_pausa")
	game.game_menu.stop_audio()
	await create_timer(0.3,true).timeout
	print("MENU_CAPTURE_OK: nueve vistas; arranque, páginas y pausa real")
	quit()
