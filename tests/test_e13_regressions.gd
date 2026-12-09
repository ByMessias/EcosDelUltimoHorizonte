extends GutTest
const BINDINGS=preload("res://scripts/ui/input_bindings.gd")
var game
var folder: String
var previous_accumulation: bool

func before_each() -> void:
	previous_accumulation=Input.use_accumulated_input
	Input.use_accumulated_input=false
	folder="user://tests/e13_%s_%s" % [Time.get_ticks_usec(),randi()]
	game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path=folder.path_join("campaign.json")
	game.options_path=folder.path_join("anchor.cfg")
	game.ui_settings_path=folder.path_join("menu.cfg")
	add_child_autofree(game)
	game.player.controlled=false
	game.combat.controls_enabled=false
	await wait_physics_frames(4)

func after_each() -> void:
	get_tree().paused=false
	for code in [KEY_C,KEY_H,KEY_M,KEY_P,KEY_SPACE,KEY_J]: send_key(code,false)
	BINDINGS.new(folder.path_join("reset.bindings"))
	await wait_physics_frames(2)
	Input.use_accumulated_input=previous_accumulation

func key(code: int, pressed: bool=true) -> InputEventKey:
	var event:=InputEventKey.new()
	event.physical_keycode=code; event.keycode=code; event.pressed=pressed
	return event

func send_key(code: int, pressed: bool=true) -> void:
	Input.parse_input_event(key(code,pressed))

func test_reload_checkpoint_binding_is_not_silently_shared_with_jump() -> void:
	assert_false(game.game_menu.bindings.rebind("jump",key(KEY_C)),"C ya carga el checkpoint: debe rechazarse el conflicto")
	assert_true(key(KEY_SPACE).is_action_pressed("jump"),"El salto anterior sigue operativo")
	assert_true(key(KEY_C).is_action_pressed("continue_game"))

func test_move_checkpoint_key_then_jump_with_c_without_loading() -> void:
	var moved: bool=game.game_menu.bindings.rebind("continue_game",key(KEY_H))
	assert_true(moved,"La carga existente puede reasignarse antes de liberar C")
	if not moved: return
	assert_true(game.game_menu.bindings.rebind("jump",key(KEY_C)))
	game.change_room("S02",Vector2(64,144))
	game.player.controlled=true
	await wait_physics_frames(4)
	send_key(KEY_C)
	await wait_physics_frames(2)
	send_key(KEY_C,false)
	assert_eq(game.current_room,"S02","Saltar no recarga S01")
	assert_lt(game.player.velocity.y,0.0,"La tecla reasignada produce salto físico")
	send_key(KEY_H)
	await wait_physics_frames(3)
	send_key(KEY_H,false)
	assert_eq(game.current_room,"S01","Solo la nueva tecla de carga vuelve al checkpoint")

func test_remapped_map_and_pause_freeze_real_boss_and_resume() -> void:
	assert_true(game.game_menu.bindings.rebind("world_map",key(KEY_M)))
	assert_true(game.game_menu.bindings.rebind("pause_echo",key(KEY_P)))
	game.change_room("S14",Vector2(180,144))
	game.boss.begin_pattern()
	send_key(KEY_M)
	await wait_physics_frames(2)
	send_key(KEY_M,false)
	assert_true(get_tree().paused)
	assert_eq(game.game_menu.mode,"map")
	var remaining: float=game.boss.remaining
	await get_tree().create_timer(.12,true).timeout
	assert_eq(game.boss.remaining,remaining)
	send_key(KEY_M)
	await wait_physics_frames(2)
	send_key(KEY_M,false)
	assert_false(get_tree().paused)
	assert_lt(game.boss.remaining,remaining)
	send_key(KEY_P)
	await wait_physics_frames(2)
	send_key(KEY_P,false)
	assert_true(get_tree().paused)
	game.game_menu.resume()

func test_reload_uses_new_key_after_restart_and_keeps_unique_items() -> void:
	var moved: bool=game.game_menu.bindings.rebind("continue_game",key(KEY_H))
	assert_true(moved)
	if not moved: return
	assert_true(game.progress.collect("S02_FIRST_ARCHIVE"))
	BINDINGS.new(game.game_menu.bindings.path)
	game.change_room("S02",Vector2(64,144))
	await wait_physics_frames(2)
	send_key(KEY_H)
	await wait_physics_frames(3)
	send_key(KEY_H,false)
	assert_eq(game.current_room,"S01")
	assert_eq(game.progress.data.items.count("S02_FIRST_ARCHIVE"),1)
	assert_false(game.progress.collect("S02_FIRST_ARCHIVE"))

func test_journal_toggle_consumes_one_press_without_reopening() -> void:
	send_key(KEY_J)
	await wait_physics_frames(2)
	send_key(KEY_J,false)
	assert_eq(game.finale_ui.mode,"journal")
	assert_true(get_tree().paused)
	send_key(KEY_J)
	await wait_physics_frames(3)
	send_key(KEY_J,false)
	assert_eq(game.finale_ui.mode,"")
	assert_false(get_tree().paused)

func test_legacy_profile_with_c_collision_recovers_without_overwriting_original() -> void:
	var path:=folder.path_join("legacy.bindings")
	var config:=ConfigFile.new()
	config.set_value("jump","key",{"kind":"key","code":KEY_C})
	assert_eq(config.save(path),OK)
	var before:=FileAccess.get_file_as_string(path)
	var bindings=BINDINGS.new(path)
	assert_false(bindings.repair_notice.is_empty())
	assert_true(key(KEY_SPACE).is_action_pressed("jump"))
	assert_false(key(KEY_C).is_action_pressed("jump"))
	assert_true(key(KEY_C).is_action_pressed("continue_game"))
	assert_eq(FileAccess.get_file_as_string(path),before,"No sobrescribe un perfil solo por leerlo")
	assert_true(bindings.rebind("jump",key(KEY_K)))
	var reopened=BINDINGS.new(path)
	assert_true(reopened.repair_notice.is_empty())
	assert_true(key(KEY_K).is_action_pressed("jump"))

func test_multiple_duplicate_bindings_recover_to_a_usable_profile() -> void:
	var path:=folder.path_join("conflicts.bindings")
	var config:=ConfigFile.new()
	for action in ["jump","heal","world_map"]: config.set_value(action,"key",{"kind":"key","code":KEY_K})
	assert_eq(config.save(path),OK)
	var bindings=BINDINGS.new(path)
	assert_false(bindings.repair_notice.is_empty())
	var seen: Dictionary={}
	for action in BINDINGS.ACTIONS:
		for event in InputMap.action_get_events(action):
			if not event is InputEventKey: continue
			var code: int=event.physical_keycode if event.physical_keycode else event.keycode
			assert_false(seen.has(code),"Una tecla, una acción jugable")
			seen[code]=action
