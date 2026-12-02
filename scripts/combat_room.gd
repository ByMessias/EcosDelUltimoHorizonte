extends Node2D

const PROGRESS = preload("res://scripts/campaign_progress.gd")
const CHECKPOINTS = {"E04_CP_START": Vector2(48, 144), "E04_CP_MIDDLE": Vector2(380, 144)}
@export var save_path: String = "user://campaign.json"
var progress
var player
var combat
var echoes
var enemies: Array = []
var hud: Label
var message: String = ""
var respawning: bool = false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--e04-smoke" in args or "--e04-capture" in args:
		save_path = "user://tests/e04_export_%s/campaign.json" % Time.get_ticks_usec()
	progress = PROGRESS.new(save_path)
	progress.load_or_start()
	if not progress.blocked and not FileAccess.file_exists(save_path) and not FileAccess.file_exists(save_path + ".bak"):
		progress.commit(progress.data)
	for box in [Rect2(0, 144, 800, 100), Rect2(-16, -100, 16, 400), Rect2(800, -100, 16, 400)]:
		var body := StaticBody2D.new()
		var shape := RectangleShape2D.new()
		shape.size = box.size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		body.position = box.get_center()
		body.add_child(collider)
		add_child(body)
	player = preload("res://scenes/nero.tscn").instantiate()
	player.collision_layer = 2
	player.position = CHECKPOINTS[progress.data.checkpoint]
	player.get_node("Camera2D").limit_right = 800
	add_child(player)
	combat = preload("res://scripts/nero_combat.gd").new()
	combat.name = "Combat"
	player.add_child(combat)
	combat.died.connect(on_death)
	echoes = preload("res://scripts/echo_controller.gd").new()
	echoes.player = player
	echoes.energy_source = combat
	add_child(echoes)
	var platform = preload("res://scripts/echo_platform.gd").new()
	platform.echo_id = "E04_ECHO_PERSONAL"
	platform.position = Vector2(450, 100)
	echoes.add_child(platform)
	echoes.platforms.append(platform)
	spawn_enemies()
	var layer := CanvasLayer.new()
	hud = Label.new()
	hud.position = Vector2(6, 4)
	hud.size.x = 308
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_theme_font_size_override("font_size", 9)
	layer.add_child(hud)
	add_child(layer)
	add_child(preload("res://scripts/echo_pause.gd").new())
	message = progress.store.message
	if progress.blocked:
		block_invalid_save()
	print("E04_READY: combate y persistencia")
	if "--e04-smoke" in args:
		player.controlled = false
		combat.controls_enabled = false
		for i in 10:
			await get_tree().physics_frame
			player.step(1.0 / 60.0, 0, false, false, false)
		var valid: bool = combat.receive_damage(10) and not combat.receive_damage(10)
		valid = valid and progress.collect("E04_ARCHIVE") and progress.rest("E04_CP_MIDDLE")
		combat.invulnerability = 0
		combat.receive_damage(1000)
		await get_tree().create_timer(0.7, false).timeout
		valid = valid and combat.health == 100.0 and player.position.x == 380.0 and "E04_ARCHIVE" in progress.data.items
		valid = valid and continue_game() and not progress.collect("E04_ARCHIVE")
		print("E04_EXPORT_LOOP: ", "PASS" if valid else "FAIL")
		get_tree().quit(0 if valid else 1)
	if "--e04-capture" in args:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/evidencias/E04_sala.png")
		get_tree().quit()

func spawn_enemies() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	for point in [Vector2(230, 144), Vector2(560, 144)]:
		var enemy = preload("res://scripts/stalker.gd").new()
		enemy.position = point
		enemy.player = player
		add_child(enemy)
		enemies.append(enemy)

func _physics_process(_delta: float) -> void:
	if progress.blocked:
		return
	combat.in_combat = false
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.state != enemy.State.DEAD and enemy.position.distance_to(player.position) < enemy.settings.detection:
			combat.in_combat = true
	if player.position.x > 650 and player.position.x < 690 and player.is_on_floor():
		combat.receive_damage(10)
	if player.position.y > 260:
		combat.receive_damage(10)
		player.reset_to(CHECKPOINTS[progress.data.checkpoint])
	if Input.is_action_just_pressed("interact") and not combat.dead:
		interact()
	if Input.is_action_just_pressed("continue_game") and not respawning:
		continue_game()
	hud.text = "E04 · clic/X: atacar (mantén: carga) · Q/RB: curar\nF/Y: descansar o recoger · C/Vista: continuar\nE/LT: Eco · Esc/Menú: pausa · A/D, Espacio, Mayús\nVida %d/%d · Resonancia %d/%d · archivo: %s\n%s" % [combat.health, combat.settings.max_health, combat.energy, combat.settings.max_energy, "sí" if "E04_ARCHIVE" in progress.data.items else "no", message]
	queue_redraw()

func interact() -> void:
	for id in CHECKPOINTS:
		if player.position.distance_to(CHECKPOINTS[id]) < 32:
			if progress.rest(id):
				reset_loop()
			message = progress.store.message
			return
	if player.position.distance_to(Vector2(300, 144)) < 32:
		if progress.collect("E04_ARCHIVE"):
			message = "Archivo único recogido y guardado."
		else:
			message = "Archivo ya recogido." if "E04_ARCHIVE" in progress.data.items else progress.store.message

func reset_loop() -> void:
	echoes.clear_room()
	echoes.controls_enabled = true
	player.reset_to(CHECKPOINTS[progress.data.checkpoint])
	combat.restore()
	player.controlled = true
	spawn_enemies()

func continue_game() -> bool:
	if not progress.load_or_start():
		message = progress.store.message
		if progress.blocked:
			block_invalid_save()
		return false
	reset_loop()
	message = progress.store.message
	return true

func block_invalid_save() -> void:
	player.controlled = false
	combat.controls_enabled = false
	combat.set_physics_process(false)
	echoes.controls_enabled = false
	echoes.clear_room()
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.set_physics_process(false)
	hud.text = "Guardados inválidos: archivos conservados.\nCierra el juego y revisa campaign.json y su .bak.\nNo se ha creado ni sobrescrito ninguna partida."

func on_death() -> void:
	if respawning:
		return
	respawning = true
	echoes.controls_enabled = false
	echoes.clear_room()
	message = "Nero ha caído. Regreso al checkpoint."
	await get_tree().create_timer(0.5, false).timeout
	if not is_inside_tree():
		return
	reset_loop()
	respawning = false
	message = "Checkpoint restaurado; progreso único conservado."

func _draw() -> void:
	draw_rect(Rect2(0, -100, 800, 400), Color("#17232f"))
	draw_rect(Rect2(0, 144, 800, 100), Color("#657782"))
	var font := ThemeDB.fallback_font
	for id in CHECKPOINTS:
		var point: Vector2 = CHECKPOINTS[id]
		draw_rect(Rect2(point + Vector2(-6, -25), Vector2(12, 25)), Color("#82ded4"))
		draw_string(font, point + Vector2(-16, -30), "CP · F/Y", HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
	if progress != null and not "E04_ARCHIVE" in progress.data.items:
		draw_circle(Vector2(300, 130), 5, Color("#f6cc72"))
		draw_string(font, Vector2(274, 110), "Archivo · F/Y", HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
	draw_rect(Rect2(650, 139, 40, 5), Color("#ed927a"))
