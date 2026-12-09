extends SceneTree
var game
var report: Dictionary={}

func _initialize() -> void: run.call_deferred()

func shot(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String="res://docs/evidencias/VIVO_V1_%s.png" % tag
	assert(root.get_texture().get_image().save_png(path)==OK)
	print("VIVO_CAPTURE: ",tag)

func freeze() -> void:
	game.player.controlled=false; game.combat.controls_enabled=false
	for enemy in game.room.enemies: enemy.set_physics_process(false)

func run() -> void:
	game=load("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path="user://tests/living_capture_%s/campaign.json" % Time.get_ticks_usec()
	game.options_path=game.save_path+".anchor"; game.ui_settings_path=game.save_path+".menu"
	game.opening_requested=true
	root.add_child(game); current_scene=game
	await process_frame; await process_frame
	freeze()
	await create_timer(1.5,true).timeout
	await shot("Prologo")
	game.opening_sequence.index=3; game.opening_sequence.show_line()
	await create_timer(1.0,true).timeout
	await shot("Despertar")
	report.intro_started=game.opening_sequence.active
	assert(game.opening_sequence.complete())
	game.finale_ui.close()
	game.player.position=Vector2(150,144)
	assert(game.interact())
	await create_timer(1.2,true).timeout
	await shot("Conversacion")
	game.finale_ui.close()
	# Se preparan los saldos únicamente para revisar el taller, no es una partida.
	var economy=load("res://scripts/living/economy.gd")
	for id in economy.catalog().sources: assert(economy.claim(game.progress,id))
	game.finale_ui.show_shop()
	await process_frame; await process_frame
	await shot("Taller")
	game.finale_ui.buy_upgrade("edge")
	report.shop_balance=economy.balance(game.progress.data)
	report.shop_level=economy.level(game.progress.data,"edge")
	game.finale_ui.close()
	game.change_room("S01",Vector2(460,144)); freeze()
	await create_timer(.25).timeout
	await shot("Puerta")
	for location in [100,420]:
		game.change_room("S03",Vector2(location,144)); freeze()
		game.player.get_node("Camera2D").force_update_scroll()
		await create_timer(.2).timeout
		await shot("Parallax_%s" % location)
	game.change_room("S08",Vector2(420,144)); freeze()
	var enemy=game.room.enemies[0]
	enemy.state=enemy.State.TELEGRAPH; enemy.remaining=enemy.settings.windup*.5
	await create_timer(.15).timeout
	await shot("Guardian_anticipacion")
	enemy.state=enemy.State.ATTACK; enemy.remaining=enemy.attack_duration()*.4
	await create_timer(.15).timeout
	await shot("Guardian_ataque")
	game.change_room("S10",Vector2(400,144)); freeze()
	await create_timer(.15).timeout
	await shot("Devorador")
	var spanish:=DisplayServer.tts_get_voices_for_language("es")
	report.spanish_voice_count=spanish.size()
	report.voice_names=[]
	for voice in DisplayServer.tts_get_voices():
		if str(voice.language).begins_with("es"): report.voice_names.append(voice.name)
	report.notes="Escenas y saldos preparados, enemigos inmovilizados para capturas; no recorrido humano ni prueba de dificultad."
	var file:=FileAccess.open("res://docs/evidencias/VIVO_V1_render.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")); file.close()
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree(); load("res://scripts/living/voice.gd").stop()
	print("VIVO_RENDER: PASS")
	quit()
