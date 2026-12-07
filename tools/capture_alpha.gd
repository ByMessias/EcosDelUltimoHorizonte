extends SceneTree
var game
var sheet: Image
func _initialize() -> void:
	call_deferred("capture")
func snapshot(filename: String) -> Image:
	await process_frame
	await process_frame
	game.player.get_node("Camera2D").force_update_scroll()
	await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	if picture.save_png("res://docs/evidencias/"+filename+".png")!=OK: push_error("No se pudo guardar "+filename); quit(1)
	return picture
func capture() -> void:
	game=load("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path="user://tests/alpha_capture_%s/campaign.json" % Time.get_ticks_usec()
	game.options_path=game.save_path.get_base_dir().path_join("anchor.cfg")
	game.ui_settings_path=game.save_path.get_base_dir().path_join("menu.cfg")
	root.add_child(game); current_scene=game
	game.set_physics_process(false)
	game.player.controlled=false
	game.combat.controls_enabled=false
	game.combat.set_physics_process(false)
	game.prepare_review_content(true)
	sheet=Image.create(1920,540,false,Image.FORMAT_RGB8)
	var index:=0
	for id in game.rooms:
		game.change_room(id,Vector2(320,144))
		game.room.echoes.controls_enabled=false
		for enemy in game.room.enemies: enemy.set_physics_process(false)
		var picture: Image=await snapshot("E12_"+id)
		picture.resize(320,180,Image.INTERPOLATE_NEAREST)
		picture.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(picture,Rect2i(0,0,320,180),Vector2i((index%6)*320,int(index/6)*180))
		index+=1
	sheet.save_png("res://docs/evidencias/E12_18_salas.png")
	for id in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		game.finale_ui.epilogue(id)
		await snapshot("E12_Final_"+id)
		game.finale_ui.close()
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree()
	await create_timer(.2,true).timeout
	print("E12_CAPTURE: PASS · 18 salas y tres composiciones de final; vistas preparadas")
	quit()
