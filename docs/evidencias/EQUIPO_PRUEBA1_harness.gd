extends SceneTree
var base := "C:/Users/ByMessias/Downloads/EcosDelUltimoHorizonte/docs/evidencias/"

func _initialize() -> void:
	call_deferred("audit")

func audit() -> void:
	var capture := "--review-capture" in OS.get_cmdline_user_args()
	for scene_path in ["res://Ecenas/Mundo_1_Refugio_de_Ceniza.tscn", "res://Ecenas/Mundo_2_Galerias_Hundidas.tscn"]:
		var packed = load(scene_path)
		var scene = packed.instantiate()
		root.add_child(scene)
		current_scene = scene
		for frame in range(60):
			await physics_frame
		var player = scene.get_node("Player")
		var anim = player.get_node("Sprite2D")
		print("SCENE: ", scene_path, " player=", player.global_position, " floor=",player.is_on_floor(), " scale=",player.global_scale)
		print("ANIMATIONS: ",anim.sprite_frames.get_animation_names())
		for name in anim.sprite_frames.get_animation_names():
			print("ANIM: ",name," frames=",anim.sprite_frames.get_frame_count(name)," fps=",anim.sprite_frames.get_animation_speed(name)," loop=",anim.sprite_frames.get_animation_loop(name))
		var area = player.get_node("AreaAtaque")
		var shape = area.get_node("CollisionShape2D")
		for facing in [-1,1]:
			area.position.x = player.ATTACK_OFFSET_X * facing
			var delta_x: float = shape.global_position.x - player.global_position.x
			print("ATTACK_SIDE: facing=",facing," center_dx=",delta_x," halfwidth=",shape.shape.size.x * shape.global_scale.x / 2.0)
		area.position.x = player.ATTACK_OFFSET_X
		if capture:
			await RenderingServer.frame_post_draw
			var file := "EQUIPO_PRUEBA1_" + ("Refugio" if "Mundo_1" in scene_path else "Galerias") + ".png"
			print("CAPTURE: ",root.get_texture().get_image().save_png(base + file))
		# Probar dash iniciado en el aire, sin tocar fuente ni progreso.
		player.position.y -= 180
		player.velocity = Vector2.ZERO
		await physics_frame
		Input.action_press("dash")
		await physics_frame
		await physics_frame
		print("AIR_DASH: ",player.is_dashing)
		Input.action_release("dash")
		scene.queue_free()
		await process_frame
		await process_frame
	print("REVIEW_RUNTIME_COMPLETED")
	quit()
