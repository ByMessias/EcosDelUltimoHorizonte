extends GutTest
const BINDINGS=preload("res://scripts/ui/input_bindings.gd")
const MAP=preload("res://scripts/ui/campaign_map.gd")
var game
var folder: String

func before_each() -> void:
	folder="user://tests/e11_%s_%s" % [Time.get_ticks_usec(),randi()]
	game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path=folder.path_join("campaign.json")
	game.options_path=folder.path_join("anchor.cfg")
	game.ui_settings_path=folder.path_join("menu.cfg")
	add_child_autofree(game)
	await wait_physics_frames(2)
	game.player.controlled=false
	game.combat.controls_enabled=false

func after_each() -> void:
	get_tree().paused=false
	BINDINGS.new(folder.path_join("reset.bindings"))
	await wait_physics_frames(2)

func key(code: int) -> InputEventKey:
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.pressed=true
	return event

func test_map_reads_exploration_and_progress_without_writing_when_viewed() -> void:
	game.change_room("S02",Vector2(64,144))
	var before:=FileAccess.get_file_as_string(game.save_path)
	game.game_menu.show_pause()
	game.game_menu.show_map()
	assert_true(get_tree().paused)
	assert_eq(game.game_menu.mode,"map")
	var model: Dictionary=MAP.snapshot(game)
	assert_true(model.visited.has("S01"))
	assert_true(model.visited.has("S02"))
	assert_false(model.visited.has("S18"))
	assert_eq(FileAccess.get_file_as_string(game.save_path),before)
	assert_true(game.continue_game())
	assert_true(MAP.snapshot(game).visited.has("S02"),"Exploración persiste al cargar")

func test_shortcut_and_rupture_map_states_follow_real_progress() -> void:
	game.change_room("S03",Vector2(64,144))
	var closed:=false
	for edge in MAP.snapshot(game).edges:
		if edge.to=="S05" or edge.from=="S05": closed=not edge.open
	assert_true(closed)
	assert_true(game.defeat_centinel())
	assert_true(game.open_gate("S03_BRANCH"))
	# Use the actual gate identifier in room data, not a second map rule.
	for point in game.rooms.S03.points:
		if point.kind=="branch": assert_true(game.open_gate(point.gate))
	for edge in MAP.snapshot(game).edges:
		if edge.to=="S05" or edge.from=="S05": assert_true(edge.open)
	game.change_room("S01",Vector2(64,144))
	var before: Dictionary=game.progress.data.duplicate(true)
	before.shortcuts.append("S06_TO_S01")
	assert_true(game.progress.commit(before))
	var found:=false
	for edge in MAP.snapshot(game).edges:
		if edge.shortcut and edge.to=="S06": found=edge.open
	assert_true(found)

func test_key_rebind_changes_actual_input_persists_and_keeps_pad() -> void:
	var bindings=game.game_menu.bindings
	var pad_before:=BINDINGS.label("jump","pad")
	assert_true(bindings.rebind("jump",key(KEY_K)))
	assert_true(key(KEY_K).is_action_pressed("jump"))
	assert_false(key(KEY_SPACE).is_action_pressed("jump"))
	BINDINGS.new(bindings.path)
	assert_true(key(KEY_K).is_action_pressed("jump"))
	assert_eq(BINDINGS.label("jump","pad"),pad_before)
	assert_false(bindings.rebind("heal",key(KEY_K)),"Conflicto rechazado")
	assert_false(bindings.rebind("jump",key(KEY_ESCAPE)),"Salida de interfaz reservada")
	assert_true(key(KEY_K).is_action_pressed("jump"))
	assert_true(bindings.reset())
	assert_true(key(KEY_SPACE).is_action_pressed("jump"))
	assert_false(key(KEY_K).is_action_pressed("jump"))

func test_pad_axis_rebind_and_mouse_are_independent_from_keyboard() -> void:
	var bindings=game.game_menu.bindings
	var event:=InputEventJoypadButton.new(); event.button_index=JOY_BUTTON_LEFT_SHOULDER; event.pressed=true
	assert_true(bindings.rebind("heal",event))
	assert_true(event.is_action_pressed("heal"))
	assert_true(key(KEY_Q).is_action_pressed("heal"))
	var axis:=InputEventJoypadMotion.new(); axis.axis=JOY_AXIS_TRIGGER_RIGHT; axis.axis_value=1.0
	assert_true(bindings.rebind("echo",axis))
	assert_true(axis.is_action_pressed("echo"))
	var mouse:=InputEventMouseButton.new(); mouse.button_index=MOUSE_BUTTON_RIGHT; mouse.pressed=true
	assert_true(bindings.rebind("attack",mouse))
	assert_true(mouse.is_action_pressed("attack"))
	assert_eq(BINDINGS.label("attack"),"Clic derecho")

func test_capture_cancel_never_closes_pause_or_changes_binding() -> void:
	game.game_menu.show_pause()
	game.game_menu.show_bindings()
	game.game_menu.start_capture("jump","key")
	game.game_menu._input(key(KEY_ESCAPE))
	assert_eq(game.game_menu.capture_action,"")
	assert_eq(game.game_menu.mode,"bindings")
	assert_true(get_tree().paused)
	assert_true(key(KEY_SPACE).is_action_pressed("jump"))

func test_map_pauses_real_boss_and_audio_and_diary_reads_live_tasks() -> void:
	game.change_room("S14",Vector2(180,144))
	game.boss.begin_pattern()
	game.campaign_audio.sync_track()
	assert_eq(game.campaign_audio.current_track,"combate")
	game.game_menu.show_pause(); game.game_menu.show_map()
	var remaining: float=game.boss.remaining
	await get_tree().create_timer(.12,true).timeout
	assert_eq(game.boss.remaining,remaining)
	assert_false(game.campaign_audio.music[game.campaign_audio.active].can_process())
	game.game_menu.show_journal()
	assert_eq(game.game_menu.mode,"journal")
	assert_true(game.game_menu.body.get_child(1).text.contains("FALTA"))
	game.game_menu.resume()
	assert_false(get_tree().paused)
	await wait_physics_frames(2)
	assert_lt(game.boss.remaining,remaining)

func test_audio_follows_sectors_and_real_damage_event_without_changing_save() -> void:
	var audio=game.campaign_audio
	assert_eq(audio.current_track,"refugio")
	game.change_room("S07",Vector2(64,144)); audio.sync_track()
	assert_eq(audio.current_track,"barrio")
	game.change_room("S13",Vector2(64,144)); audio.sync_track()
	assert_eq(audio.current_track,"asteria")
	var before:=FileAccess.get_file_as_string(game.save_path)
	game.combat.receive_damage(10)
	assert_eq(audio.effect_counts.get("herida",0),1)
	game.combat.visual_feedback("release")
	assert_eq(audio.effect_counts.get("ataque",0),1)
	assert_eq(FileAccess.get_file_as_string(game.save_path),before)
	assert_eq(audio.music[audio.active].bus,"Music")
	assert_eq(audio.effects[0].bus,"SFX")
	for track in audio.config.tracks.values():
		assert_gte(load("res://assets/audio/"+track).get_length(),15.9)

func test_legacy_save_map_does_not_invent_visited_rooms_or_change_endings() -> void:
	var data: Dictionary=game.progress.data.duplicate(true)
	for flag in data.missions.keys():
		if flag.begins_with("VISITED_"): data.missions.erase(flag)
	data.checkpoint="S07_CP"
	assert_true(game.progress.commit(data))
	assert_true(game.continue_game())
	var model:=MAP.snapshot(game)
	assert_true(model.visited.has("S07"))
	assert_false(model.visited.has("S02"))
	assert_eq(preload("res://scripts/ending_rules.gd").available(game.progress.data),["ARCHIVO","OLVIDO"])

func test_flash_setting_persists_and_reduces_real_effects_without_hiding_warnings() -> void:
	assert_true(game.game_menu.change_option("reduced_flashes",true))
	var settings=preload("res://scripts/ui/menu_preferences.gd").new(game.ui_settings_path)
	assert_true(settings.values.reduced_flashes)
	var fx=preload("res://scripts/presentation/motion_fx.gd").new()
	fx.burst(Vector2.ZERO,Color.WHITE,true)
	assert_true(fx.rings.is_empty())
	assert_gt(fx.particles.size(),0)
	assert_true(game.game_menu.change_option("reduced_flashes",false))
	fx.clear(); fx.burst(Vector2.ZERO,Color.WHITE,true)
	assert_eq(fx.rings.size(),1)

func test_invalid_binding_file_is_ignored_and_failed_save_keeps_actual_controls() -> void:
	var path:=folder.path_join("bad.bindings")
	var config:=ConfigFile.new()
	config.set_value("jump","key",{"kind":"key","code":"K"})
	config.set_value("heal","pad",{"kind":"axis","code":99,"sign":1})
	config.set_value("echo","key",{"kind":"key","code":KEY_ESCAPE})
	assert_eq(config.save(path),OK)
	var bindings=BINDINGS.new(path)
	assert_true(key(KEY_SPACE).is_action_pressed("jump"))
	bindings.path=folder.path_join("block/controls.cfg")
	var block:=FileAccess.open(folder.path_join("block"),FileAccess.WRITE)
	block.store_string("no es una carpeta"); block.close()
	assert_false(bindings.rebind("jump",key(KEY_K)))
	assert_true(key(KEY_SPACE).is_action_pressed("jump"))
	assert_false(key(KEY_K).is_action_pressed("jump"))

func test_epilogue_music_runs_while_safe_ending_panel_is_paused() -> void:
	game.prepare_review_content(true)
	assert_true(game.progress.prepare_attempt())
	assert_true(game.progress.win_boss("HORIZONTE"))
	game.change_room("S18",Vector2(260,144))
	assert_true(game.choose_ending("ARCHIVO"))
	assert_true(get_tree().paused)
	game.campaign_audio.sync_track()
	assert_eq(game.campaign_audio.current_track,"epilogo")
	assert_true(game.campaign_audio.music[game.campaign_audio.active].can_process())
	assert_true(game.prepare_again())
	game.campaign_audio.sync_track()
	assert_eq(game.campaign_audio.current_track,"asteria")
