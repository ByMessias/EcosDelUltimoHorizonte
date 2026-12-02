extends SceneTree
var map

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var overview := Image.create(1280,900,false,Image.FORMAT_RGBA8)
	overview.fill(Color("#101b23"))
	var index: int = 0
	map = load("res://scenes/map_v8.tscn").instantiate()
	map.save_path = "user://tests/art_capture_%s/campaign.json" % Time.get_ticks_usec()
	root.add_child(map)
	current_scene = map
	map.player.controlled = false
	map.combat.controls_enabled = false
	for id in map.rooms:
		map.change_room(id,Vector2(90,144))
		for enemy in map.room.enemies:
			enemy.set_physics_process(false)
		for frame in range(8):
			map.player.step(1.0/60.0,0,false,false,false)
			await physics_frame
		var camera = map.player.get_node("Camera2D")
		camera.reset_smoothing()
		camera.force_update_scroll()
		await RenderingServer.frame_post_draw
		var capture_image := root.get_texture().get_image()
		var error := capture_image.save_png("res://docs/evidencias/ARTE_V02_%s.png" % id)
		if error != OK:
			push_error("Captura fallida: "+id)
			quit(1)
			return
		capture_image.resize(320,180,Image.INTERPOLATE_LANCZOS)
		overview.blit_rect(capture_image,Rect2i(0,0,320,180),Vector2i((index%4)*320,(index/4)*180))
		index += 1
	overview.save_png("res://docs/evidencias/ARTE_V02_18_salas.png")
	print("ARTE_V02_CAPTURE_OK: 18 salas renderizadas")
	quit()
