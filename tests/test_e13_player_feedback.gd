extends GutTest
var game
var previous_accumulation: bool
func before_each() -> void:
	previous_accumulation=Input.use_accumulated_input
	Input.use_accumulated_input=false
	Input.action_release("interact")
	Input.action_release("echo")
	game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path="user://tests/e13_feedback_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	game.options_path=game.save_path.get_base_dir().path_join("anchor.cfg")
	game.ui_settings_path=game.save_path.get_base_dir().path_join("menu.cfg")
	add_child_autofree(game)
	game.player.controlled=false; game.combat.controls_enabled=false
	await wait_physics_frames(3)
func after_each() -> void:
	Input.use_accumulated_input=previous_accumulation
	Input.action_release("echo")
	get_tree().paused=false
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_F,false))
	await wait_physics_frames(2)

func test_s12_port_can_be_used_while_standing_on_its_powered_echo() -> void:
	assert_true(game.progress.collect("H3_ANCHOR"))
	game.change_room("S12",Vector2(550,144))
	var echo=game.room.echoes.platforms[0]
	assert_true(game.room.echoes.request(echo))
	await wait_physics_frames(1)
	game.player.position=Vector2(550,107)
	assert_true(game.room.echoes.anchor.begin(echo))
	assert_eq(game.nearest_point().get("kind",""),"anchor_port","El puerto sigue al alcance al estar sobre el Eco")
	game.overlay.show_notice("Falta abrir el puerto.")
	assert_true(game.interact())
	assert_eq(game.overlay.notice_left,0.0,"El aviso anterior desaparece al resolver el requisito")
	assert_true(game.progress.data.missions.get("S12_PORT_OPEN",false))
	game.player.position=Vector2(600,144)
	assert_true(game.interact())
	await wait_physics_frames(3)
	assert_eq(game.current_room,"S13")

func test_locked_s12_door_explains_missing_step_while_player_stays_near_it() -> void:
	game.change_room("S12",Vector2(600,144))
	assert_false(game.interact())
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(game.overlay.prompt.text.contains("Ancla"),"La etiqueta de puerta no debe ocultar el motivo")
	assert_false(game.progress.data.missions.get("S12_PORT_OPEN",false))

func test_interact_key_closes_npc_dialogue_without_reopening() -> void:
	game.player.position=Vector2(150,144)
	var helper=preload("res://scripts/ui/e13_smoke.gd")
	Input.parse_input_event(helper.key(KEY_F))
	await wait_physics_frames(2)
	Input.parse_input_event(helper.key(KEY_F,false))
	assert_eq(game.finale_ui.mode,"message")
	# La primera pulsación completa la frase; las siguientes avanzan la conversación.
	for press in range(12):
		if game.finale_ui.mode.is_empty(): break
		Input.parse_input_event(helper.key(KEY_F))
		await wait_physics_frames(2)
		Input.parse_input_event(helper.key(KEY_F,false))
		await wait_physics_frames(1)
	await wait_physics_frames(3)
	assert_eq(game.finale_ui.mode,"")
	assert_false(get_tree().paused)

func test_market_door_requires_real_encounter_and_clearance_persists() -> void:
	assert_true(game.progress.collect("H1_RUPTURE"))
	game.change_room("S08",Vector2(600,144))
	assert_false(game.interact())
	for enemy in game.room.enemies:
		assert_true(enemy.receive_attack(1000,true,game.player))
	await wait_physics_frames(3)
	assert_true(game.progress.data.missions.get("S08_ENCOUNTER_CLEARED",false))
	assert_true(game.interact())
	await wait_physics_frames(3)
	assert_eq(game.current_room,"S09")
	assert_true(game.progress.load_or_start())
	assert_true(game.progress.data.missions.get("S08_ENCOUNTER_CLEARED",false))

func test_testimony_reward_requires_encounter_and_legacy_item_remains_valid() -> void:
	game.change_room("S11",Vector2(450,144))
	assert_false(game.interact())
	assert_false("S11_TESTIMONY" in game.progress.data.items)
	assert_true(game.progress.collect("S11_TESTIMONY"))
	assert_true(game.permitted("S11_ENCOUNTER_CLEARED"),"Una partida anterior conserva su recompensa")

func test_objective_tracks_real_port_and_trial_progress_without_writing_save() -> void:
	assert_true(game.journey_hint().contains("Centinela"))
	assert_true(game.progress.collect("H3_ANCHOR"))
	assert_true(game.journey_hint().contains("S12"))
	var candidate: Dictionary=game.progress.data.duplicate(true)
	candidate.missions["S12_PORT_OPEN"]=true
	assert_true(game.progress.commit(candidate))
	assert_true(game.journey_hint().contains("N-0"))
	candidate.missions["N0_ORIGEN"]=true
	assert_true(game.progress.commit(candidate))
	var before:=FileAccess.get_file_as_string(game.save_path)
	assert_true(game.journey_hint().contains("ensaya"))
	assert_eq(FileAccess.get_file_as_string(game.save_path),before)

func test_opening_explains_first_goal_and_closes_with_interact() -> void:
	game.show_opening()
	await wait_physics_frames(2)
	assert_true(get_tree().paused)
	assert_true(game.finale_ui.body.text.contains("Centinela"))
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_F))
	await wait_physics_frames(3)
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_F,false))
	assert_false(get_tree().paused)
	assert_eq(game.finale_ui.mode,"")

func test_s12_opens_with_normal_held_echo_input_after_platform_is_solid() -> void:
	assert_true(game.progress.collect("H3_ANCHOR"))
	game.change_room("S12",Vector2(550,144))
	var manager=game.room.echoes
	assert_null(manager.anchor.platform)
	assert_eq(manager.platforms[0].state,manager.platforms[0].State.DORMANT)
	Input.action_press("echo")
	await wait_physics_frames(30)
	assert_not_null(manager.anchor.platform,"Mantener E conecta Ancla a un Eco ya materializado")
	assert_true(game.connected())
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_F))
	await wait_physics_frames(2)
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_F,false))
	assert_true(game.progress.data.missions.get("S12_PORT_OPEN",false))
	Input.action_release("echo")
