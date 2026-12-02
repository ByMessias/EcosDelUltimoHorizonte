extends SceneTree
func _initialize() -> void:
	for path in ["res://Assets/Player/Nero/Nero_Animaciones_8x9_8frames_Corregido.png", "res://Assets/Enemigos/Vigia_de_Ceniza_8x5.png", "res://Assets/Fondos_Mundos_Asteria/Mundo_02_Galerias_Hundidas/Capa_Superior.png"]:
		var image := Image.load_from_file(path)
		print("IMAGE: ",path," size=",image.get_size()," alpha=",image.detect_alpha()," used=",image.get_used_rect())
		if "Nero_Animaciones" in path:
			var feet: Array[int] = []
			for x in range(8):
				var box := image.get_region(Rect2i(x*768,0,768,768)).get_used_rect()
				feet.append(box.end.y)
			print("NERO_IDLE_ALPHA_BOTTOMS: ",feet)
	quit()
