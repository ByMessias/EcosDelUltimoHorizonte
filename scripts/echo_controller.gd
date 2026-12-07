extends Node2D
signal activated
var suppression_zones: Array[Rect2] = []

@export var settings: EchoSettings = preload("res://resources/echo_settings.tres")
var player: CharacterBody2D
var energy_source: Node = null
var local_energy: float = 0.0
var energy: float:
	get:
		return energy_source.energy if is_instance_valid(energy_source) else local_energy
	set(value):
		if is_instance_valid(energy_source):
			energy_source.energy = clampf(value, 0.0, energy_source.settings.max_energy)
		else:
			local_energy = value
var platforms: Array = []
var personal_order: Array = []
var target = null
var waiting = null
var message: String = ""
var controls_enabled: bool = true
var anchor_unlocked: bool = false
var anchor_toggle: bool = false
var anchor

func _ready() -> void:
	anchor = preload("res://scripts/anchor_controller.gd").new(self)
	if is_instance_valid(energy_source) and energy_source.has_signal("hurt"):
		energy_source.hurt.connect(anchor.on_damage)

func _physics_process(delta: float) -> void:
	select_target()
	if controls_enabled and anchor_unlocked:
		anchor.input_step(delta,Input.is_action_just_pressed("echo"),Input.is_action_pressed("echo"))
	anchor.advance(delta)
	for platform in platforms:
		platform.tick(delta, settings.warning)
	anchor.after_tick()
	personal_order = personal_order.filter(func(p): return p.state >= p.State.ACTIVE)
	select_target()
	if waiting != null:
		if not eligible(waiting):
			waiting.clear()
			waiting = null
		elif not waiting.occupied():
			var pending = waiting
			waiting = null
			activate(pending)
	if controls_enabled and not anchor_unlocked and Input.is_action_just_pressed("echo"):
		request(target)
	queue_redraw()

func eligible(platform) -> bool:
	if not is_instance_valid(player) or platform == null:
		return false
	for zone in suppression_zones:
		if zone.has_point(platform.position): return false
	var origin := player.global_position + Vector2(0, -12)
	if origin.distance_to(platform.global_position) > settings.reach:
		return false
	var ray := PhysicsRayQueryParameters2D.create(origin, platform.global_position, 1, [platform.get_rid()])
	ray.hit_from_inside = true
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func select_target() -> void:
	target = null
	var distance := INF
	for platform in platforms:
		platform.selected = false
		if eligible(platform):
			var candidate: float = (player.global_position + Vector2(0, -12)).distance_to(platform.global_position)
			if candidate < distance:
				distance = candidate
				target = platform
	if target != null:
		target.selected = true

func request(platform) -> bool:
	if not eligible(platform) or platform.state >= platform.State.ACTIVE:
		return false
	if waiting != null and waiting != platform:
		waiting.clear()
		waiting = null
	if not platform.powered and energy < settings.personal_cost:
		message = "Sin energía personal; busca un terminal alimentado."
		return false
	if platform.occupied():
		platform.state = platform.State.WAITING
		waiting = platform
		message = "Volumen ocupado: espera sin cobro."
		return false
	return activate(platform)

func activate(platform) -> bool:
	if not platform.powered:
		if energy < settings.personal_cost:
			platform.clear()
			return false
		energy -= settings.personal_cost
		if personal_order.size() >= settings.personal_limit:
			personal_order.pop_front().clear()
		personal_order.append(platform)
	platform.activate(settings.duration)
	activated.emit()
	var art = player.get_node_or_null("Presentation")
	if art != null:
		art.pulse()
	message = "Eco activo: aviso ámbar antes de desaparecer."
	return true

func replacement_id() -> String:
	if personal_order.size() >= settings.personal_limit:
		return str(personal_order[0].echo_id)
	return "ninguno"

func clear_room() -> void:
	if anchor != null:
		anchor.clear()
	for platform in platforms:
		platform.clear()
	personal_order.clear()
	waiting = null
	target = null

func _exit_tree() -> void:
	clear_room()
	if anchor != null and is_instance_valid(energy_source) and energy_source.has_signal("hurt") and energy_source.hurt.is_connected(anchor.on_damage):
		energy_source.hurt.disconnect(anchor.on_damage)

func _draw() -> void:
	if anchor != null and is_instance_valid(anchor.platform) and is_instance_valid(player):
		draw_line(to_local(player.global_position+Vector2(0,-12)),to_local(anchor.platform.global_position),Color("#91e5e0"),1)
