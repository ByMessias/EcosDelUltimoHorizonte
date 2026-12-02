extends Node2D

func _ready() -> void:
	print("E01_READY: escena mínima cargada")
	if "--e01-smoke" in OS.get_cmdline_user_args():
		await get_tree().process_frame
		get_tree().quit(0)
