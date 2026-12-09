extends GutTest
var game
func before_each() -> void:
	game=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path="user://tests/alpha_ui_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	game.options_path=game.save_path.get_base_dir().path_join("anchor.cfg")
	game.ui_settings_path=game.save_path.get_base_dir().path_join("menu.cfg")
	add_child_autofree(game)
	game.player.controlled=false; game.combat.controls_enabled=false
	await wait_physics_frames(2)
func after_each() -> void:
	get_tree().paused=false
	preload("res://scripts/ui/input_bindings.gd").new(game.save_path.get_base_dir().path_join("reset.cfg"))
	await wait_physics_frames(2)

func test_room_hints_fit_inside_hud_and_do_not_repeat_diary() -> void:
	for id in game.rooms:
		game.change_room(id,Vector2(320,144))
		for enemy in game.room.enemies: enemy.set_physics_process(false)
		await get_tree().process_frame
		await get_tree().process_frame
		var prompt: Label=game.overlay.prompt
		assert_lte(prompt.position.y+prompt.size.y,177.0,"Pista dentro del panel: "+id)
		assert_lte(prompt.get_line_count(),2,"Pista completa en dos líneas: "+id)
		assert_lte(prompt.text.to_lower().count("diario"),1,"Una sola ayuda del diario: "+id)

func test_escape_closes_compact_dialogue_and_archives_after_pause_is_rebound() -> void:
	var key:=InputEventKey.new(); key.physical_keycode=KEY_P; key.pressed=true
	assert_true(game.game_menu.bindings.rebind("pause_echo",key))
	var escape:=InputEventKey.new(); escape.physical_keycode=KEY_ESCAPE; escape.keycode=KEY_ESCAPE; escape.pressed=true
	game.overlay.show_text("Ancla obtenida. Texto de prueba.")
	assert_true(game.finale_ui.compact_box.visible)
	game.finale_ui._input(escape)
	assert_false(game.dialogue_open)
	assert_false(get_tree().paused)
	game.finale_ui.message("Archivo N-0","Texto de prueba.")
	game.finale_ui._input(escape)
	assert_eq(game.finale_ui.mode,"")
	assert_false(get_tree().paused)
