extends SceneTree
var title
var game
var evidence_stage: String="E13"
func _initialize() -> void:
	if "--e14-capture" in OS.get_cmdline_user_args(): evidence_stage="E14"
	call_deferred("capture")
func snapshot(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://docs/evidencias/"+evidence_stage+"_"+id+".png")!=OK: push_error("Captura fallida"); quit(1)
func press(code: int, down: bool=true) -> void:
	Input.parse_input_event(load("res://scripts/ui/e13_smoke.gd").key(code,down))
func capture() -> void:
	Input.use_accumulated_input=false
	title=load("res://scenes/title_screen.tscn").instantiate()
	title.save_path="user://tests/e13_capture_%s/campaign.json" % Time.get_ticks_usec()
	title.settings_path=title.save_path.get_base_dir().path_join("menu.cfg")
	title.anchor_path=title.save_path.get_base_dir().path_join("anchor.cfg")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(title.save_path.get_base_dir()))
	var old:=ConfigFile.new(); old.set_value("jump","key",{"kind":"key","code":KEY_C}); old.save(title.settings_path+".bindings")
	root.add_child(title); current_scene=title
	title.menu.finish_intro(); title.menu.show_controls()
	await snapshot("Perfil_recuperado")
	title.menu.bindings.reset(); title.menu.show_bindings()
	await process_frame
	title.menu.get_node("Root/Panel/Margin/Column/Scroll").scroll_vertical=1000
	await snapshot("Cargar_checkpoint")
	title.menu.service.start_new(true); title.menu.back_to_main(); title.launch_game()
	await create_timer(.6).timeout
	game=current_scene
	game.player.controlled=false; game.combat.controls_enabled=false
	game.show_opening()
	await snapshot("Proposito_inicial")
	press(KEY_F)
	for frame in range(2): await physics_frame
	press(KEY_F,false)
	await snapshot("Objetivo_visible")
	game.progress.collect("H1_RUPTURE")
	game.change_room("S08",Vector2(600,144))
	for enemy in game.room.enemies: enemy.set_physics_process(false)
	game.interact()
	await snapshot("Encuentro_mercado")
	game.progress.collect("H3_ANCHOR")
	game.change_room("S12",Vector2(600,144))
	game.interact()
	await snapshot("Puerto_bloqueado")
	game.player.position=Vector2(550,144)
	var echo=game.room.echoes.platforms[0]
	game.room.echoes.request(echo)
	for frame in range(2): await physics_frame
	game.player.position=Vector2(550,107)
	game.room.echoes.anchor.begin(echo)
	if not game.interact(): push_error("El puerto no se pudo accionar desde el Eco"); quit(1); return
	await snapshot("Puerto_abierto")
	press(KEY_TAB)
	for frame in range(2): await physics_frame
	press(KEY_TAB,false)
	await snapshot("Mapa")
	press(KEY_TAB)
	for frame in range(2): await physics_frame
	press(KEY_TAB,false)
	if paused: push_error("El mapa se reabrió al cerrarlo"); quit(1); return
	press(KEY_J)
	for frame in range(2): await physics_frame
	press(KEY_J,false)
	await snapshot("Diario")
	press(KEY_J)
	for frame in range(2): await physics_frame
	press(KEY_J,false)
	if paused: push_error("El diario se reabrió al cerrarlo"); quit(1); return
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree()
	await create_timer(.2,true).timeout
	print(evidence_stage+"_CAPTURE: PASS · nueve vistas, puerto desde el Eco y cierre real de mapa/diario")
	quit()
