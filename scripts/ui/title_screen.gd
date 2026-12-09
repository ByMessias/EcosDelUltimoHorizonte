extends Node
@export var save_path: String = "user://campaign_e06_debug.json"
@export var settings_path: String = "user://menu_settings.cfg"
@export var anchor_path: String = "user://anchor_options.cfg"
var menu
var launches: int = 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg in ["--final-review","--ending-review","--final-smoke","--e11-smoke","--e13-smoke","--e14-perf","--living-smoke","--art-gallery","--animation-review"]:
			get_tree().call_deferred("change_scene_to_file","res://scenes/e09_e10_campaign.tscn")
			return
	if "--menu-review" in args or "--menu-smoke" in args:
		save_path="user://tests/menu_review_%s/campaign.json" % Time.get_ticks_usec()
		settings_path=save_path.get_base_dir().path_join("menu.cfg")
		anchor_path=save_path.get_base_dir().path_join("anchor.cfg")
	menu=preload("res://scenes/ui/game_menu.tscn").instantiate()
	menu.save_path=save_path
	menu.settings_path=settings_path
	menu.anchor_path=anchor_path
	add_child(menu)
	menu.launch_requested.connect(launch_game)
	print("MENU_READY: inicio, partida, controles, opciones, música y créditos")
	if "--menu-smoke" in args: await export_check()

func launch_game() -> void:
	if launches>0: return
	launches+=1
	if "--menu-smoke" in OS.get_cmdline_user_args(): return
	for node in menu.main.get_children(): node.disabled=true
	start_campaign.call_deferred()

func start_campaign() -> void:
	if DisplayServer.get_name()!="headless":
		var fade:=create_tween().set_parallel(true)
		fade.tween_property(menu.music,"volume_db",-40.0,0.3)
		fade.tween_property(menu.view,"modulate:a",0.0,0.3)
		await fade.finished
	var game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path=save_path
	game.options_path=anchor_path
	game.ui_settings_path=settings_path
	game.opening_requested=menu.launching_new_campaign
	get_tree().root.add_child(game)
	get_tree().current_scene=game
	queue_free()

func export_check() -> void:
	menu.finish_intro()
	var valid: bool=not menu.service.has_files()
	menu.new_pressed()
	valid=menu.service.inspect().valid and launches==1 and valid
	var before:=FileAccess.get_file_as_string(save_path)
	menu.new_pressed()
	valid=menu.mode=="new" and valid
	menu.back_to_main()
	valid=FileAccess.get_file_as_string(save_path)==before and valid
	menu.show_controls()
	valid=menu.mode=="controls" and valid
	menu.show_options()
	valid=menu.change_option("music",0.3) and valid
	var reloaded=preload("res://scripts/ui/menu_preferences.gd").new(settings_path,anchor_path)
	valid=is_equal_approx(reloaded.values.music,0.3) and valid
	valid=(menu.music.playing or DisplayServer.get_name()=="headless") and menu.music.stream.get_length()>30 and valid
	await get_tree().process_frame
	print("MENU_EXPORT: ","PASS" if valid else "FAIL")
	menu.stop_audio()
	await get_tree().create_timer(0.15,true).timeout
	get_tree().quit(0 if valid else 1)
