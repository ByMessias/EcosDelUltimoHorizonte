extends Node2D
## Banco visual: ejecuta las acciones existentes en una campaña desechable.
const TITLES := ["Reposo y personajes", "Carrera y apoyos", "Salto y aterrizaje",
	"Esquiva y estela", "Combo de dos golpes", "Carga y ruptura H1", "Reacción al daño",
	"Curación", "Pulso de Eco", "Acechador: salto", "Centinela: barrido",
	"Guardián: aviso y estocada", "Devorador: vínculo", "Derrota del enemigo",
	"Encuentro combinado", "Mara y Horizonte: vistas previas", "Derrota de Nero"]
var map
var page: int = 0
var demo_time: float = 0
var fired: Dictionary = {}
var auto_play: bool = true
var title: Label
var controls: Label
var future: Array[Node2D] = []

func _ready() -> void:
	map = preload("res://scenes/e08_enemies.tscn").instantiate()
	map.animation_embedded = true
	map.save_path = "user://tests/animation_review_%s/campaign.json" % Time.get_ticks_usec()
	map.options_path = map.save_path.get_base_dir().path_join("anchor_options.cfg")
	add_child(map)
	map.set_physics_process(false)
	map.player.controlled = false
	map.combat.controls_enabled = false
	map.combat.set_physics_process(false)
	map.combat.died.disconnect(map.on_death)
	map.overlay.set_process_unhandled_input(false)
	map.overlay.prompt.hide()
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var panel := ColorRect.new()
	panel.position = Vector2(4, 151)
	panel.size = Vector2(312, 27)
	panel.color = Color("#101b23")
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	title = Label.new()
	title.position = Vector2(5, 0)
	title.add_theme_font_size_override("font_size", 8)
	panel.add_child(title)
	controls = Label.new()
	controls.position = Vector2(5, 13)
	controls.add_theme_font_size_override("font_size", 7)
	panel.add_child(controls)
	enter_page(0)
	print("ANIM_V01_REVIEW_READY: 17 muestras, guardado aislado, Tab/Shift+Tab, R, F8")

func enter_page(index: int) -> void:
	page = posmod(index, TITLES.size())
	demo_time = 0
	fired.clear()
	future.clear()
	var room_id := "S01"
	var at := Vector2(100, 144)
	match page:
		0: room_id = "S01"; at.x = 190
		4: room_id = "S03"; at.x = 100
		5, 11: room_id = "S08"; at.x = 390
		9, 13: room_id = "S03"; at.x = 100
		10: room_id = "S04"; at.x = 300
		12: room_id = "S09"; at.x = 350
		8: room_id = "S02"; at.x = 160
		14: room_id = "S11"; at.x = 460
		15: room_id = "S01"; at.x = 300
	map.change_room(room_id, at)
	map.combat.restore()
	map.player.controlled = false
	map.player.facing = 1
	map.player.visible = page != 15
	map.room.echoes.controls_enabled = false
	# H1 como fixture de presentación en memoria; no se guarda ni derrota al Centinela.
	if not map.has_h1():
		map.progress.data.items.append("H1_RUPTURE")
	var art = map.player.get_node("Presentation")
	art.fx.clear()
	art.trails.clear()
	art.hurt_left = 0
	art.last_health = INF
	art.pulse_left = 0
	art.observed = false
	for index_enemy in range(map.room.enemies.size()):
		var enemy = map.room.enemies[index_enemy]
		enemy.set_physics_process(false)
		enemy.facing = -1
		if page in [4, 13] and index_enemy == 0:
			enemy.position.x = 129
		if page == 9 and index_enemy == 0:
			enemy.position.x = 190
	if page == 7:
		map.combat.health = 45
	if page == 15:
		for i in range(3):
			var boss = preload("res://scripts/presentation/boss_art.gd").new()
			boss.position = Vector2(260 + i * 65, 144)
			boss.identity = "horizonte" if i == 2 else "mara"
			boss.phase = 2 if i == 1 else 1
			map.room.add_child(boss)
			future.append(boss)
	map.player.get_node("Camera2D").reset_smoothing()
	map.player.get_node("Camera2D").force_update_scroll()
	update_labels()

func once(id: String, at: float) -> bool:
	if demo_time < at or fired.has(id):
		return false
	fired[id] = true
	return true

func _physics_process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	demo_time += delta
	var axis := 0.0
	var jump := false
	var dodge := false
	if page == 1 and demo_time > 0.3 and demo_time < 1.7:
		axis = 1
	if page == 2:
		jump = once("jump", 0.5)
	if page == 3:
		dodge = once("dodge", 0.5)
	map.player.step(delta, axis, jump, page == 2 and demo_time < 0.85, dodge)
	match page:
		4:
			if once("first", 0.5) or once("second", 0.8):
				map.combat.begin_attack()
				map.combat.release_attack()
		5:
			if once("charge", 0.3): map.combat.begin_attack()
			if once("release", 1.0): map.combat.release_attack()
		6:
			if once("hurt", 0.5): map.combat.receive_damage(20)
		7:
			if once("heal", 0.3): map.combat.begin_heal()
		8:
			if once("pulse", 0.5):
				map.room.echoes.request(map.room.echoes.platforms[0])
		9, 11, 12, 14:
			for enemy in map.room.enemies:
				enemy.tick(delta)
		10:
			for enemy in map.room.enemies:
				enemy._physics_process(delta)
		13:
			if once("death", 0.6):
				map.room.enemies[0].receive_hit(100, true)
		15:
			for boss in future:
				boss.warning = maxf(0, sin(demo_time * 2))
				boss.moving = true
		16:
			if once("death", 0.6): map.combat.receive_damage(1000)
	map.combat.tick(delta)
	if auto_play and demo_time >= 2.7:
		enter_page(page + 1)
	update_labels()

func update_labels() -> void:
	title.text = "%02d/17 · %s" % [page + 1, TITLES[page]]
	controls.text = "Tab: siguiente · Shift+Tab: anterior · R: repetir · F8: efectos %s" % ("reducidos" if preload("res://resources/motion_settings.tres").reduced_motion else "completos")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_TAB:
		auto_play = false
		enter_page(page - 1 if event.shift_pressed else page + 1)
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_R:
		enter_page(page)
		get_viewport().set_input_as_handled()
