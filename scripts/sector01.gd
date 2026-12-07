extends Node2D

const PROGRESS = preload("res://scripts/campaign_progress.gd")
var progress_factory: Script = PROGRESS
const CHECKPOINTS = {"S01_CP": "S01", "S06_CP": "S06"}
@export var room_data_path: String = "res://resources/sector01.json"
@export var room_scene_dir: String = "res://scenes/sector01"
var checkpoint_rooms: Dictionary = CHECKPOINTS.duplicate()
var version_label: String = "v0.1 · arte provisional"
@export var save_path: String = "user://campaign_v01.json"
var rooms: Dictionary
var progress
var player
var combat
var room
var overlay
var current_room: String = ""
var dialogue_open: bool = false
var transitioning: bool = false
var respawning: bool = false
var message: String = ""
var poll_world_actions: bool = true

func _ready() -> void:
	rooms = JSON.parse_string(FileAccess.get_file_as_string(room_data_path))
	var args := OS.get_cmdline_user_args()
	if "--e05-smoke" in args or "--e05-capture" in args:
		save_path = "user://tests/e05_export_%s/campaign.json" % Time.get_ticks_usec()
	progress = progress_factory.new(save_path)
	progress.data.checkpoint = "S01_CP"
	progress.load_or_start()
	if not progress.blocked and not FileAccess.file_exists(save_path) and not FileAccess.file_exists(save_path + ".bak"):
		if not progress.commit(progress.data):
			progress.blocked = true
	if not progress.data.checkpoint in checkpoint_rooms:
		progress.blocked = true
		progress.data.checkpoint = "S01_CP"
	player = preload("res://scenes/nero.tscn").instantiate()
	player.collision_layer = 2
	player.z_index = 5
	add_child(player)
	combat = preload("res://scripts/nero_combat.gd").new()
	combat.name = "Combat"
	combat.settings = combat.settings.duplicate()
	player.add_child(combat)
	combat.died.connect(on_death)
	overlay = preload("res://scripts/sector_overlay.gd").new()
	overlay.sector = self
	add_child(overlay)
	restore_checkpoint()
	message = progress.store.message
	if progress.blocked:
		block_save()
	print("SECTOR_READY: ", rooms.size(), " salas · ", version_label)
	if "--e05-smoke" in args:
		await run_export_check()
	if "--e05-capture" in args:
		player.controlled = false
		combat.controls_enabled = false
		for id in ["S01", "S02", "S04", "S06"]:
			change_room(id, Vector2(64, 144) if id != "S04" else Vector2(250, 144))
			for enemy in room.enemies:
				enemy.set_physics_process(false)
			await get_tree().process_frame
			player.get_node("Camera2D").force_update_scroll()
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://docs/evidencias/E05_%s.png" % id)
		get_tree().quit()

func change_room(id: String, at: Vector2) -> void:
	if not rooms.has(id):
		transitioning = false
		return
	if is_instance_valid(room):
		room.echoes.clear_room()
		remove_child(room)
		room.queue_free()
	current_room = id
	room = load("%s/%s.tscn" % [room_scene_dir, id]).instantiate()
	room.sector = self
	add_child(room)
	player.get_node("Camera2D").limit_right = int(room.data.width)
	player.reset_to(at)
	combat.charging = false
	combat.attack_left = 0
	combat.heal_left = 0
	player.get_node("Camera2D").reset_smoothing()
	transitioning = false

func has_h1() -> bool:
	return "H1_RUPTURE" in progress.data.items

func centinel_defeated() -> bool:
	return "CENTINEL" in progress.data.bosses

func defeat_centinel() -> bool:
	if centinel_defeated():
		return true
	var candidate: Dictionary = progress.data.duplicate(true)
	candidate.bosses.append("CENTINEL")
	if not "H1_RUPTURE" in candidate.items:
		candidate.items.append("H1_RUPTURE")
	candidate.missions["S04_NODE"] = true
	if not progress.commit(candidate):
		message = progress.store.message
		return false
	message = "H1 · Ruptura obtenida. El cargado rompe las marcas violetas."
	return true

func open_gate(id: String) -> bool:
	if not has_h1():
		return false
	if id in progress.data.shortcuts:
		return true
	var candidate: Dictionary = progress.data.duplicate(true)
	candidate.shortcuts.append(id)
	if not progress.commit(candidate):
		message = progress.store.message
		return false
	message = "Barrera abierta permanentemente."
	return true

func nearest_point() -> Dictionary:
	if not is_instance_valid(room):
		return {}
	var result: Dictionary = {}
	var distance := 28.0
	for target in room.data.points:
		var at := Vector2(target.at[0], target.at[1])
		var candidate: float = player.position.distance_to(at)
		if target.has("interaction_reach"):
			var reach: Array=target.interaction_reach
			var offset: Vector2=(player.position-at).abs()
			candidate=maxf(offset.x/float(reach[0]),offset.y/float(reach[1]))*28.0
		if candidate < distance:
			distance = candidate
			result = target
	return result

func interact() -> bool:
	var target := nearest_point()
	if target.is_empty() or combat.dead or progress.blocked:
		return false
	match target.kind:
		"door", "branch", "arena_door":
			if target.kind == "arena_door" and not centinel_defeated():
				message = "La arena está activa. Observa el barrido del Centinela."
				return false
			if target.kind == "branch" and not target.gate in progress.data.shortcuts:
				message = "La marca violeta requiere Ruptura."
				return false
			transitioning = true
			change_room.call_deferred(target.to, Vector2(target.spawn[0], target.spawn[1]))
		"checkpoint":
			if not progress.rest(target.id):
				message = progress.store.message
				return false
			restore_checkpoint.call_deferred()
			message = "Descanso guardado. Vida y Resonancia restauradas."
		"talk":
			var candidate: Dictionary = progress.data.duplicate(true)
			candidate.missions["S01_%s_MET" % target.id] = true
			if not progress.commit(candidate):
				message = progress.store.message
				return false
			if target.id == "LYRA":
				overlay.show_text("Lyra: Los terminales del Canal están alimentados. Activa el contorno blanco; cuando se torne ámbar, el Eco está por desaparecer.")
			elif "S05_ORUN_RECORD" in progress.data.items:
				overlay.show_text("Orun: Este registro conserva una voz que creíamos perdida. Gracias por traerlo. Aún quedan recuerdos que debemos comprender.")
			else:
				overlay.show_text("Orun: Busca el registro del Taller. Su sello no cederá a un golpe común. El Centinela custodia el regulador; empieza por él.")
		"archive":
			if progress.collect("S02_FIRST_ARCHIVE"):
				overlay.show_text("Archivo del Canal: «Las estructuras recordadas duran un instante. La corriente de los terminales mantiene el camino, incluso cuando tu Resonancia se agota».")
		"record":
			if "S05_ORUN_RECORD" in progress.data.items:
				message = "El registro y la mejora ya fueron recogidos."
				return false
			var candidate: Dictionary = progress.data.duplicate(true)
			candidate.items.append("S05_ORUN_RECORD")
			candidate.items.append("S05_VITALITY")
			if not progress.commit(candidate):
				message = progress.store.message
				return false
			apply_upgrades()
			combat.health = minf(combat.settings.max_health, combat.health + 20)
			overlay.show_text("Registro recuperado para Orun. Vitalidad +20: máximo de vida 120. El registro y la mejora quedan guardados y no se duplican.")
		"shortcut":
			if not "S06_TO_S01" in progress.data.shortcuts:
				var candidate: Dictionary = progress.data.duplicate(true)
				candidate.shortcuts.append("S06_TO_S01")
				if not progress.commit(candidate):
					message = progress.store.message
					return false
			transitioning = true
			change_room.call_deferred("S01", Vector2(360, 144))
			message = "Atajo al Refugio abierto. Se conserva al cargar."
		"shortcut_return":
			if not "S06_TO_S01" in progress.data.shortcuts:
				message = "Atajo cerrado desde la Compuerta."
				return false
			transitioning = true
			change_room.call_deferred("S06", Vector2(480, 144))
		"end":
			overlay.show_text("Fin del primer sector · v0.1. Puedes regresar por el atajo y explorar el Registro cerrado. El Barrio continúa en una etapa posterior.")
	return true

func apply_upgrades() -> void:
	combat.settings.max_health = 120.0 if "S05_VITALITY" in progress.data.items else 100.0

func restore_checkpoint() -> void:
	apply_upgrades()
	combat.restore()
	player.controlled = true
	combat.controls_enabled = true
	respawning = false
	var id: String = checkpoint_rooms[progress.data.checkpoint]
	var at := Vector2(64, 144) if id == "S01" else Vector2(380, 144)
	change_room(id, at)

func continue_game() -> bool:
	if not progress.load_or_start() or not progress.data.checkpoint in checkpoint_rooms:
		progress.blocked = true
		block_save()
		return false
	restore_checkpoint()
	message = progress.store.message
	return true

func block_save() -> void:
	player.controlled = false
	combat.controls_enabled = false
	combat.set_physics_process(false)
	room.process_mode = Node.PROCESS_MODE_DISABLED
	message = "Guardado inválido: archivos conservados; cierra y revisa la copia anterior."
	overlay.show_text(message)

func on_death() -> void:
	if respawning:
		return
	respawning = true
	room.echoes.controls_enabled = false
	room.echoes.clear_room()
	message = "Nero ha caído. Regreso al checkpoint."
	await get_tree().create_timer(0.5, false).timeout
	if is_inside_tree():
		restore_checkpoint()

func _physics_process(_delta: float) -> void:
	if progress.blocked or respawning or transitioning:
		return
	combat.in_combat = false
	for enemy in room.enemies:
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and enemy.position.distance_to(player.position) < 140:
			combat.in_combat = true
	if player.position.y > 260:
		combat.receive_damage(10)
		if not combat.dead:
			player.reset_to(Vector2(room.data.spawn[0], room.data.spawn[1]))
	if poll_world_actions and Input.is_action_just_pressed("interact"):
		interact()
	if poll_world_actions and Input.is_action_just_pressed("continue_game"):
		continue_game.call_deferred()
	room.queue_redraw()

func run_export_check() -> void:
	player.controlled = false
	combat.controls_enabled = false
	var valid: bool = rooms.size() == 6 and not has_h1()
	change_room("S04", Vector2(280, 144))
	var boss = room.enemies[0]
	boss.set_physics_process(false)
	for i in 14:
		valid = valid and boss.receive_hit(10, false)
	valid = valid and has_h1() and centinel_defeated()
	change_room("S06", Vector2(160, 144))
	valid = valid and open_gate("S06_GATE_EXIT")
	valid = valid and progress.rest("S06_CP")
	player.position = Vector2(480, 144)
	valid = valid and interact()
	await get_tree().process_frame
	await get_tree().process_frame
	valid = valid and current_room == "S01" and "S06_TO_S01" in progress.data.shortcuts
	valid = valid and continue_game() and current_room == "S06"
	change_room("S04", Vector2(40, 144))
	valid = valid and room.enemies.is_empty()
	print("E05_EXPORT_SECTOR: ", "PASS" if valid else "FAIL")
	get_tree().quit(0 if valid else 1)
