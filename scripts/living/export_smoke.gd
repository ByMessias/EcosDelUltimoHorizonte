extends RefCounted
static func frames(tree: SceneTree) -> void:
	for i in range(3): await tree.process_frame

static func run(game) -> void:
	var tree: SceneTree=game.get_tree()
	Input.use_accumulated_input=false
	game.player.controlled=false; game.combat.controls_enabled=false
	game.start_prologue()
	await frames(tree)
	var valid: bool=game.opening_sequence.active
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_ESCAPE))
	await frames(tree)
	Input.parse_input_event(preload("res://scripts/ui/e13_smoke.gd").key(KEY_ESCAPE,false))
	valid=valid and game.progress.data.missions.get("INTRO_DONE",false) and not game.opening_sequence.active
	valid=valid and game.finale_ui.mode=="message"
	game.finale_ui.close()
	var economy=preload("res://scripts/living/economy.gd")
	valid=economy.claim(game.progress,"S02_CACHE") and valid
	valid=economy.claim(game.progress,"S05_CACHE") and valid
	valid=economy.buy(game.progress,"edge") and valid
	game.apply_upgrades()
	valid=valid and game.combat.settings.first_damage==12 and economy.balance(game.progress.data)==3
	valid=game.continue_game() and valid
	valid=valid and game.combat.settings.first_damage==12 and not game.opening_sequence.active
	game.change_room("S03",Vector2(100,144))
	for enemy in game.room.enemies: enemy.set_physics_process(false)
	var source: String=game.room.enemies[0].get_meta("encounter_id")
	valid=game.room.enemies[0].receive_hit(1000,true) and valid
	await frames(tree)
	valid=valid and game.fragment_nodes.has(source)
	if game.fragment_nodes.has(source): game.fragment_nodes[source].collect(game.player)
	await frames(tree)
	valid=valid and game.progress.data.missions.get("FRAGMENT_"+source,false)
	valid=valid and not economy.claim(game.progress,source)
	game.finale_ui.show_shop()
	await frames(tree)
	valid=valid and game.finale_ui.mode=="shop"
	game.finale_ui.close()
	print("VIVO_EXPORT: ","PASS" if valid else "FAIL")
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree()
	preload("res://scripts/living/voice.gd").stop()
	await tree.create_timer(.15,true).timeout
	tree.quit(0 if valid else 1)
