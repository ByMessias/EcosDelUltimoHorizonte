extends "res://scripts/sector02.gd"
@export var review_mode: bool = false
var animation_embedded: bool = false

func _ready() -> void:
	if not animation_embedded and "--animation-review" in OS.get_cmdline_user_args():
		set_physics_process(false)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/art_review/animaciones.tscn")
		print("ANIM_V01_ROUTE: visor de animaciones con partida aislada")
		return
	if room_data_path == "res://resources/sector01.json":
		room_data_path = "res://resources/sector03.json"
		version_label = "E08 · Tres arquetipos enemigos"
	var args := OS.get_cmdline_user_args()
	if review_mode or "--e08-review" in args or "--e08-smoke" in args:
		save_path = "user://tests/e08_%s/campaign.json" % Time.get_ticks_usec()
		options_path = save_path.get_base_dir().path_join("anchor_options.cfg")
	await super._ready()
	if "--art-gallery" in args:
		return
	if room_data_path == "res://resources/sector03.json":
		print("E08_READY: Acechador, Guardián y Devorador; jefes finales pendientes")
	if review_mode or "--e08-review" in args:
		if not prepare_review():
			return
		change_room("S08",Vector2(120,144))
		message = "REVISIÓN E08 · partida aislada. H1 y H3 preparadas. Escudo frontal: rodea o carga."
		print("E08_REVIEW_READY: S08 · H1/H3 preparadas, guardado aislado")
	if "--e08-smoke" in args:
		await export_check_enemies()

func change_room(id: String, at: Vector2) -> void:
	super.change_room(id,at)
	if id in ["S08","S09","S11"]:
		message = room.data.hint

func prepare_review() -> bool:
	if not defeat_centinel():
		return false
	change_room("S09",Vector2(500,144))
	if not interact():
		return false
	get_tree().paused = false
	dialogue_open = false
	overlay.panel.hide()
	return progress.rest("S07_CP")

func export_check_enemies() -> void:
	player.controlled = false
	combat.controls_enabled = false
	combat.set_physics_process(false)
	var valid := prepare_review()
	change_room("S08",Vector2(390,144))
	var guard = room.enemies[0]
	guard.set_physics_process(false)
	guard.facing = -1
	valid = valid and not guard.receive_attack(10,false,player)
	valid = valid and guard.receive_attack(25,true,player) and not guard.armored
	change_room("S10",Vector2(400,144))
	var eater = room.enemies[0]
	eater.set_physics_process(false)
	eater.state = eater.State.ATTACK
	eater.attack_kind = "drain"
	eater.remaining = 1
	combat.energy = 20
	eater.attack_step(0.5)
	valid = valid and is_equal_approx(combat.energy,12.5)
	eater.receive_attack(10,false,player)
	valid = valid and not eater.draining and eater.state==eater.State.RECOVER
	combat.energy = 0
	player.position = Vector2(380,144)
	valid = valid and room.echoes.request(room.echoes.platforms[2])
	valid = valid and room.echoes.anchor.begin(room.echoes.platforms[2])
	for id in ["S08","S09","S10","S11"]:
		change_room(id,Vector2(48,144))
		for enemy in room.enemies:
			enemy.set_physics_process(false)
		await get_tree().process_frame
	print("E08_EXPORT_ENEMIES: ","PASS" if valid else "FAIL")
	get_tree().quit(0 if valid else 1)
