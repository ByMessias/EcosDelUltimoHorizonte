extends GutTest
const SERVICE=preload("res://scripts/ui/menu_campaign.gd")
const STORE=preload("res://scripts/save_store.gd")
const PROGRESS=preload("res://scripts/finale_progress.gd")
const PREFS=preload("res://scripts/ui/menu_preferences.gd")
var folder: String
var menu

func before_each() -> void:
	folder="user://tests/menu_%s_%s" % [Time.get_ticks_usec(),randi()]
	menu=preload("res://scenes/ui/game_menu.tscn").instantiate()
	menu.save_path=folder.path_join("campaign.json")
	menu.settings_path=folder.path_join("menu.cfg")
	menu.anchor_path=folder.path_join("anchor.cfg")
	add_child_autofree(menu)
	await wait_physics_frames(2)

func after_each() -> void:
	get_tree().paused=false
	PREFS.new(folder.path_join("reset.cfg")).apply()
	await wait_physics_frames(2)

func seed_legacy() -> Dictionary:
	var data: Dictionary=STORE.initial()
	data.checkpoint="S07_CP"
	data.items=["S05_ORUN_RECORD","H1_RUPTURE"]
	assert_true(STORE.new(menu.save_path).save_game(data))
	return data

func test_title_only_reads_save_and_disables_continue_when_missing_or_corrupt() -> void:
	menu.finish_intro()
	assert_true(menu.main.get_node("Continue").disabled)
	assert_false(menu.service.has_files())
	seed_legacy()
	var before:=FileAccess.get_file_as_string(menu.save_path)
	menu.refresh()
	assert_false(menu.main.get_node("Continue").disabled)
	assert_eq(FileAccess.get_file_as_string(menu.save_path),before,"Mirar el título no migra ni escribe")
	assert_false(FileAccess.file_exists(menu.save_path+".schema1"))
	for suffix in ["",".bak"]:
		var file:=FileAccess.open(menu.save_path+suffix,FileAccess.WRITE)
		file.store_string("{corrupto")
		file.close()
	menu.refresh()
	assert_true(menu.main.get_node("Continue").disabled)
	assert_eq(FileAccess.get_file_as_string(menu.save_path),"{corrupto")

func test_new_game_cancel_is_byte_preserving_and_confirm_archives_both_files() -> void:
	var previous:=seed_legacy()
	var main_before:=FileAccess.get_file_as_string(menu.save_path)
	var backup_before:=FileAccess.get_file_as_string(menu.save_path+".bak")
	menu.finish_intro()
	menu.new_pressed()
	assert_eq(menu.mode,"new")
	menu.back_to_main()
	assert_eq(FileAccess.get_file_as_string(menu.save_path),main_before)
	assert_eq(FileAccess.get_file_as_string(menu.save_path+".bak"),backup_before)
	assert_false(menu.service.start_new(),"El servicio también exige confirmación")
	assert_true(menu.service.start_new(true))
	var fresh: Dictionary=STORE.new(menu.save_path).load_game()
	assert_eq(fresh.checkpoint,"S01_CP")
	assert_true(fresh.items.is_empty())
	assert_eq(fresh.closure.status,"playing")
	assert_eq(STORE.new(menu.save_path).read_file(menu.save_path+".bak"),fresh)
	assert_eq(FileAccess.get_file_as_string(menu.service.archive_path.path_join("campaign.json")),main_before)
	assert_eq(FileAccess.get_file_as_string(menu.service.archive_path.path_join("campaign.json.bak")),backup_before)
	assert_eq(previous.items,["S05_ORUN_RECORD","H1_RUPTURE"])

func test_explicit_new_game_can_replace_corrupt_data_but_preserves_original() -> void:
	seed_legacy()
	for suffix in ["",".bak"]:
		var file:=FileAccess.open(menu.save_path+suffix,FileAccess.WRITE)
		file.store_string("datos ilegibles "+suffix)
		file.close()
	assert_true(menu.service.start_new(true))
	assert_true(menu.service.inspect().valid)
	assert_eq(FileAccess.get_file_as_string(menu.service.archive_path.path_join("campaign.json")),"datos ilegibles ")

func test_continue_recovers_backup_and_migrates_only_on_explicit_request() -> void:
	seed_legacy()
	var file:=FileAccess.open(menu.save_path,FileAccess.WRITE)
	file.store_string("{truncado")
	file.close()
	var status: Dictionary=menu.service.inspect()
	assert_true(status.valid)
	assert_true(status.recovered)
	assert_true(menu.service.prepare_continue())
	var progress=PROGRESS.new(menu.save_path)
	assert_true(progress.load_or_start())
	assert_eq(progress.data.checkpoint,"S07_CP")
	assert_true("S05_ORUN_RECORD" in progress.data.items)
	assert_true(FileAccess.file_exists(menu.save_path+".schema1"))

func test_continue_after_epilogue_returns_s16_preserving_history_and_decision_stays_s18() -> void:
	var progress=PROGRESS.new(menu.save_path)
	progress.data.checkpoint="S16_CP"
	progress.data.bosses.append("MARA")
	progress.data.missions["DESCARGA_PROBADA"]=true
	assert_true(progress.commit(progress.data))
	assert_true(progress.prepare_attempt())
	assert_true(progress.win_boss("HORIZONTE"))
	assert_true(menu.service.prepare_continue())
	assert_eq(STORE.new(menu.save_path).load_game().checkpoint,"S18_CP")
	assert_true(progress.choose("ARCHIVO"))
	assert_true(menu.service.prepare_continue())
	var restored: Dictionary=STORE.new(menu.save_path).load_game()
	assert_eq(restored.checkpoint,"S16_CP")
	assert_eq(restored.closure.seen,["ARCHIVO"])
	assert_true("HORIZONTE" not in restored.bosses)

func test_options_persist_independently_and_real_audio_buses_update() -> void:
	seed_legacy()
	var original:=FileAccess.get_file_as_string(menu.save_path)
	assert_true(menu.change_option("music",0.24))
	assert_true(menu.change_option("sfx",0.0))
	assert_true(menu.change_option("reduced_motion",true))
	assert_true(menu.preferences.set_anchor_toggle(true))
	var next=PREFS.new(menu.settings_path,menu.anchor_path)
	assert_almost_eq(float(next.values.music),0.24,0.001)
	assert_true(next.values.reduced_motion)
	assert_true(next.anchor_toggle())
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	assert_almost_eq(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))),0.24,0.001)
	assert_eq(FileAccess.get_file_as_string(menu.save_path),original)

func test_intro_can_be_skipped_without_starting_campaign_and_reduced_motion_omits_it() -> void:
	watch_signals(menu)
	var event:=InputEventAction.new()
	event.action="ui_accept"
	event.pressed=true
	menu._input(event)
	assert_false(menu.intro_active)
	assert_signal_not_emitted(menu,"launch_requested")
	assert_false(menu.service.has_files())
	assert_true(menu.preferences.change("reduced_motion",true))
	var other=preload("res://scenes/ui/game_menu.tscn").instantiate()
	other.save_path=menu.save_path
	other.settings_path=menu.settings_path
	other.anchor_path=menu.anchor_path
	add_child_autofree(other)
	assert_false(other.intro_active)
	assert_false(other.get_node("Root/Intro").visible)
	assert_gt(other.music.stream.get_length(),31.0)

func test_all_pages_and_buttons_fit_viewport_and_controls_follow_bindings() -> void:
	menu.finish_intro()
	for page in ["main","controls","options","credits","new"]:
		match page:
			"main": menu.back_to_main()
			"controls": menu.show_controls()
			"options": menu.show_options()
			"credits": menu.show_credits()
			"new":
				seed_legacy()
				menu.new_pressed()
		await get_tree().process_frame
		await get_tree().process_frame
		var parent=menu.main if page=="main" else menu.actions
		for node in parent.get_children():
			var projected: Rect2=node.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,node.size)
			assert_true(Rect2(0,0,320,180).encloses(projected),page+": "+node.text)
			if page=="main":
				var footer: Control=menu.get_node("Root/Footer")
				var footer_box: Rect2=footer.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,footer.size)
				assert_false(projected.intersects(footer_box),"Los botones no tapan la ayuda de navegación")
	assert_eq(menu.key_name("journal"),"J")
	assert_eq(menu.key_name("attack"),"Clic izquierdo")

func test_pause_menu_freezes_real_boss_and_assistance_changes_damage_without_endings() -> void:
	var game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path=folder.path_join("pause_campaign.json")
	game.options_path=folder.path_join("pause_anchor.cfg")
	game.ui_settings_path=folder.path_join("pause_menu.cfg")
	add_child_autofree(game)
	game.player.controlled=false
	game.combat.controls_enabled=false
	game.change_room("S14",Vector2(200,144))
	game.boss.begin_pattern()
	game.pause_game_menu()
	assert_true(get_tree().paused)
	var remaining: float=game.boss.remaining
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(game.boss.remaining,remaining)
	assert_true(game.game_menu.change_option("assist",true))
	var endings: Array[String]=game.RULES.available(game.progress.data)
	game.game_menu.resume()
	game.boss.set_physics_process(false)
	game.combat.set_physics_process(false)
	assert_false(get_tree().paused)
	assert_true(game.combat.receive_damage(10))
	assert_eq(game.combat.health,95.0)
	assert_eq(game.RULES.available(game.progress.data),endings)
	game.game_menu.show_pause()
	game.game_menu.show_controls()
	var back:=InputEventAction.new()
	back.action="ui_cancel"
	back.pressed=true
	game.game_menu._input(back)
	assert_eq(game.game_menu.mode,"")
	assert_true(get_tree().paused,"Volver desde controles conserva la pausa")
	game.game_menu._input(back)
	assert_false(get_tree().paused)
