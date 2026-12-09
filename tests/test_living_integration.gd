extends GutTest
const ECONOMY=preload("res://scripts/living/economy.gd")
var game
var path: String

func before_each() -> void:
	path="user://tests/living_%s/campaign.json" % Time.get_ticks_usec()
	game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path=path; game.options_path=path+".anchor"; game.ui_settings_path=path+".menu"
	add_child_autofree(game)
	await wait_physics_frames(3)
	game.player.controlled=false; game.combat.controls_enabled=false

func after_each() -> void:
	get_tree().paused=false
	if is_instance_valid(game): game.game_menu.stop_audio(); game.campaign_audio._exit_tree()

func fund() -> void:
	for id in ECONOMY.catalog().sources: assert_true(ECONOMY.claim(game.progress,id))

func test_unique_fragments_survive_loading_and_cannot_be_farmed() -> void:
	assert_true(ECONOMY.claim(game.progress,"S02_CACHE"))
	assert_false(ECONOMY.claim(game.progress,"S02_CACHE"))
	assert_eq(ECONOMY.balance(game.progress.data),4)
	var loaded=preload("res://scripts/finale_progress.gd").new(path)
	assert_true(loaded.load_or_start())
	assert_eq(ECONOMY.balance(loaded.data),4)
	assert_false(ECONOMY.claim(loaded,"S02_CACHE"))
	assert_false(ECONOMY.claim(loaded,"INEXISTENTE"))

func test_cache_is_collected_by_approaching_without_injecting_currency() -> void:
	game.change_room("S02",Vector2(430,144))
	await wait_physics_frames(50)
	assert_true(game.progress.data.missions.get("FRAGMENT_S02_CACHE",false))
	assert_eq(ECONOMY.balance(game.progress.data),4)

func test_new_campaign_marks_prologue_before_transition_begins() -> void:
	var service=preload("res://scripts/ui/menu_campaign.gd").new(path+".new")
	assert_true(service.start_new())
	assert_true(service.inspect().data.missions.get("INTRO_PENDING",false))
	assert_false(service.inspect().data.missions.get("INTRO_DONE",false))

func test_purchase_commits_once_and_failure_preserves_balance_and_stats() -> void:
	fund()
	assert_true(ECONOMY.buy(game.progress,"plate"))
	game.apply_upgrades(); game.apply_upgrades()
	assert_eq(game.combat.settings.max_health,110.0)
	var balance: int=ECONOMY.balance(game.progress.data)
	game.progress.blocked=true
	assert_false(ECONOMY.buy(game.progress,"plate"))
	assert_eq(ECONOMY.balance(game.progress.data),balance)
	assert_eq(ECONOMY.level(game.progress.data,"plate"),1)
	game.progress.blocked=false
	assert_true(ECONOMY.buy(game.progress,"plate"))
	assert_false(ECONOMY.buy(game.progress,"plate"))
	game.restore_checkpoint()
	assert_eq(game.combat.settings.max_health,120.0)
	assert_true(game.continue_game())
	assert_eq(game.combat.settings.max_health,120.0)

func test_legacy_campaign_without_fragments_loads_and_cannot_buy_without_currency() -> void:
	assert_true(game.continue_game())
	assert_null(game.opening_sequence,"Continuar una partida anterior no añade un prólogo retroactivo")
	assert_eq(ECONOMY.balance(game.progress.data),0)
	var before: Dictionary=game.progress.data.duplicate(true)
	assert_false(ECONOMY.buy(game.progress,"edge"))
	assert_eq(game.progress.data,before)
	assert_eq(game.combat.settings.first_damage,10.0)

func test_final_snapshot_preserves_new_rewards_and_purchases() -> void:
	var candidate: Dictionary=game.progress.data.duplicate(true)
	candidate.bosses.append("MARA"); candidate.missions["DESCARGA_PROBADA"]=true
	assert_true(game.progress.commit(candidate))
	assert_true(game.progress.prepare_attempt())
	fund()
	assert_true(ECONOMY.buy(game.progress,"edge"))
	var balance: int=ECONOMY.balance(game.progress.data)
	assert_true(game.progress.win_boss("HORIZONTE"))
	assert_true(game.progress.choose("ARCHIVO"))
	assert_true(game.progress.return_to_s16())
	assert_eq(ECONOMY.balance(game.progress.data),balance)
	assert_eq(ECONOMY.level(game.progress.data,"edge"),1)
	assert_false(ECONOMY.claim(game.progress,"S02_CACHE"))
	assert_true(game.progress.load_or_start())
	assert_eq(ECONOMY.balance(game.progress.data),balance)

func test_prologue_skip_is_saved_and_continue_does_not_replay() -> void:
	game.start_prologue()
	assert_true(game.opening_sequence.active)
	var probe=preload("res://scripts/finale_progress.gd").new(path)
	assert_true(probe.load_or_start())
	assert_true(probe.data.missions.get("INTRO_PENDING",false))
	assert_true(game.opening_sequence.complete())
	game.finale_ui.close()
	assert_true(game.continue_game())
	assert_false(game.progress.data.missions.get("INTRO_PENDING",true))
	assert_true(game.progress.data.missions.get("INTRO_DONE",false))
	game.start_prologue()
	assert_false(game.opening_sequence.active)

func test_dialogue_reveal_then_advance_and_no_same_press_reopen() -> void:
	game.player.position=Vector2(150,144)
	assert_true(game.interact())
	assert_eq(game.finale_ui.mode,"message")
	assert_eq(game.finale_ui.body.visible_characters,0)
	var count: int=game.finale_ui.dialogue_lines.size()
	game.finale_ui.advance_line()
	assert_eq(game.finale_ui.line_index,0)
	assert_eq(game.finale_ui.body.visible_characters,-1)
	for i in range(count*2):
		if game.finale_ui.mode.is_empty(): break
		game.finale_ui.advance_line()
	assert_eq(game.finale_ui.mode,"")
	assert_false(get_tree().paused)

func test_pending_prologue_resumes_after_recreating_the_campaign() -> void:
	game.start_prologue()
	assert_true(game.opening_sequence.active)
	game.queue_free()
	await wait_physics_frames(2)
	get_tree().paused=false
	game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path=path; game.options_path=path+".anchor"; game.ui_settings_path=path+".menu"
	add_child_autofree(game)
	await wait_physics_frames(3)
	assert_not_null(game.opening_sequence)
	assert_true(game.opening_sequence.active)
	assert_true(game.opening_sequence.complete())
	game.finale_ui.close()
	assert_true(game.progress.data.missions.get("INTRO_DONE",false))

func test_enemy_kill_spawns_one_fragment_and_collection_is_persistent() -> void:
	game.change_room("S03",Vector2(100,144))
	var enemy=game.room.enemies[0]
	var id: String=enemy.get_meta("encounter_id")
	assert_true(enemy.receive_hit(1000,true))
	await wait_physics_frames(2)
	assert_true(game.fragment_nodes.has(id))
	var drop=game.fragment_nodes[id]
	drop.collect(game.player)
	await wait_physics_frames(2)
	assert_true(game.progress.data.missions.get("FRAGMENT_"+id,false))
	var balance: int=ECONOMY.balance(game.progress.data)
	game.change_room("S03",Vector2(100,144))
	game.room.enemies[0].receive_hit(1000,true)
	await wait_physics_frames(2)
	assert_false(game.fragment_nodes.has(id))
	assert_eq(ECONOMY.balance(game.progress.data),balance)

func test_parallax_depth_moves_at_different_speeds_and_reduced_motion_stops_it() -> void:
	var model=preload("res://scripts/living/parallax_backdrop.gd")
	assert_ne(model.offset(300,200,0,false),model.offset(300,200,3,false))
	assert_eq(model.offset(300,200,3,true),0.0)

func test_minimal_hud_hides_idle_instructions_and_room_title_fades() -> void:
	game.change_room("S03",Vector2(180,144))
	game.message="Las instrucciones extensas no deben ocupar la pantalla en reposo."
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(game.overlay.prompt.visible)
	assert_lt(game.overlay.goal_hint.text.length(),32)
	game.overlay.room_clock=0
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(game.overlay.hud.visible)

func test_compact_dialogue_keeps_world_visible_and_all_pages_fit() -> void:
	game.player.position=Vector2(150,144)
	assert_true(game.interact())
	assert_true(game.finale_ui.compact_box.visible)
	assert_false(game.finale_ui.panel.visible)
	assert_false(game.finale_ui.backdrop.visible)
	assert_lte(game.finale_ui.compact_box.size.x*game.finale_ui.compact_box.size.y,320.0*180*.27)
	var count: int=game.finale_ui.dialogue_lines.size()
	for i in range(count):
		game.finale_ui.advance_line()
		await wait_physics_frames(1)
		assert_lte(game.finale_ui.body.get_line_count(),3)
		game.finale_ui.advance_line()
	assert_false(game.finale_ui.compact_box.visible)
	assert_true(game.overlay.visible)
