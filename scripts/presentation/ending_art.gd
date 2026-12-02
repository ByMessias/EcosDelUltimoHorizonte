extends Node2D
## Composición de epílogo sin texto ni decisiones: E10 suministrará el final.
@export_enum("archivo","olvido","transformacion") var ending: String = "archivo"
var assets: Dictionary = {}

func _ready() -> void:
	for id in ["asteria_background","refugio_background","mecanismo_recordado","mecanismo_presente","nero","orun","lyra","veya","mara"]:
		assets[id] = load("res://assets/game/%s.png" % id)
	if "--ending-art-capture" in OS.get_cmdline_user_args():
		for id in ["archivo","olvido","transformacion"]:
			ending = id
			queue_redraw()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://assets/game/ending_%s.png" % id)
		print("ENDING_ART_CAPTURE_OK: tres composiciones, sin lógica de finales")
		get_tree().quit()

func figure(id: String, at: Vector2, height: float, tint := Color.WHITE) -> void:
	var texture: Texture2D = assets[id]
	var width := height*texture.get_width()/texture.get_height()
	draw_texture_rect(texture,Rect2(at-Vector2(width/2,height),Vector2(width,height)),false,tint)

func _draw() -> void:
	if assets.is_empty():
		return
	var archive := ending=="archivo"
	var forgetting := ending=="olvido"
	draw_texture_rect(assets["asteria_background" if archive else "refugio_background"],Rect2(0,0,320,180),false,Color(0.22,0.28,0.33) if forgetting else Color(0.6,0.72,0.8) if archive else Color(1.0,0.85,0.64))
	draw_rect(Rect2(0,143,320,37),Color("#101b23"))
	figure("mecanismo_presente" if forgetting else "mecanismo_recordado",Vector2(240,143),75,Color(0.35,0.4,0.45) if forgetting else Color.WHITE)
	if archive:
		for x in range(206,276,10):
			draw_line(Vector2(x,73),Vector2(x,143),Color(0.5,0.9,0.95,0.3),1)
		figure("veya",Vector2(194,143),42)
		figure("mara",Vector2(284,143),41)
	elif not forgetting:
		# No figura consciente de Veya ni Mara en Transformación.
		figure("orun",Vector2(42,143),33)
		figure("lyra",Vector2(75,143),37)
		for i in range(5):
			draw_rect(Rect2(190+i*8,126-i*7,3,2),Color("#d6c7a1"))
	var tint := Color(0.6,0.68,0.72) if forgetting else Color.WHITE
	# Primer frame idle: silueta de Nero, sin copiar o alterar el estado de campaña.
	draw_texture_rect_region(assets.nero,Rect2(91,94,58,58),Rect2(0,0,192,192),tint)
	if not archive and not forgetting:
		draw_line(Vector2(237,107),Vector2(247,116),Color("#101b23"),3)
		draw_line(Vector2(247,116),Vector2(239,128),Color("#101b23"),3)
