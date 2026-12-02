extends SceneTree
## Capturas del motor durante acciones reales del visor; sin IA generada ni retoques.
var review
const TIMES := [0.35, 0.50, 0.55, 0.65, 0.85, 1.05, 1.25, 1.7]

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	review = load("res://scenes/art_review/animaciones.tscn").instantiate()
	root.add_child(review)
	current_scene = review
	review.auto_play = false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/evidencias/ANIM_V01_frames"))
	var sheet := Image.create_empty(1280, 900, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#101b23"))
	for page in range(review.TITLES.size()):
		review.enter_page(page)
		for frame in range(TIMES.size()):
			while review.demo_time < TIMES[frame]:
				await physics_frame
			await RenderingServer.frame_post_draw
			var picture := root.get_texture().get_image()
			if frame == (5 if page == 5 else 3):
				var thumb := picture.duplicate()
				thumb.resize(320,180,Image.INTERPOLATE_NEAREST)
				sheet.blit_rect(thumb,Rect2i(0,0,320,180),Vector2i((page%4)*320,int(page/4.0)*180))
			picture.resize(640,360,Image.INTERPOLATE_NEAREST)
			var path := "res://docs/evidencias/ANIM_V01_frames/%02d_%02d.png" % [page,frame]
			if picture.save_png(path) != OK:
				push_error("No se pudo guardar " + path)
				quit(1)
				return
		print("ANIM_V01_CAPTURE: ",page," ",review.TITLES[page])
	sheet.save_png("res://docs/evidencias/ANIM_V01_contacto.png")
	print("ANIM_V01_CAPTURE_OK: 17 acciones, ocho fotogramas por acción")
	quit()
