extends Node2D
signal died
signal hurt
signal presentation_event(event: String)

@export var settings: CombatSettings = preload("res://resources/combat_settings.tres")
var health: float = 100.0
var energy: float = 100.0
var invulnerability: float = 0.0
var heal_left: float = 0.0
var charge_elapsed: float = 0.0
var charging: bool = false
var dead: bool = false
var in_combat: bool = false
var quiet_time: float = 0.0
var attack_left: float = 0.0
var recovery: float = 0.0
var combo_left: float = 0.0
var combo_step: int = 0
var attack_damage: float = 0.0
var charged: bool = false
var hit_ids: Array[int] = []
var rewarded: bool = false
var controls_enabled: bool = true
var actor: CharacterBody2D
var incoming_damage_scale: float = 1.0

func _ready() -> void:
	actor = get_parent()
	restore()

func restore() -> void:
	health = settings.max_health
	energy = settings.max_energy
	dead = false
	invulnerability = 0.0
	heal_left = 0.0
	charging = false
	charge_elapsed = 0.0
	attack_left = 0.0
	recovery = 0.0
	combo_left = 0.0
	combo_step = 0
	quiet_time = 0.0

func _physics_process(delta: float) -> void:
	if dead:
		return
	if controls_enabled:
		if Input.is_action_just_pressed("heal"):
			begin_heal()
		if Input.is_action_just_pressed("attack"):
			begin_attack()
		if charging and not Input.is_action_pressed("attack"):
			release_attack()
		if heal_left > 0.0 and (absf(actor.velocity.x) > 0.1 or not actor.is_on_floor()):
			heal_left = 0.0
	tick(delta)
	queue_redraw()

func tick(delta: float) -> void:
	if dead:
		return
	invulnerability = maxf(0.0, invulnerability - delta)
	recovery = maxf(0.0, recovery - delta)
	combo_left = maxf(0.0, combo_left - delta)
	if in_combat:
		quiet_time = 0.0
	else:
		quiet_time += delta
		if quiet_time > settings.regen_delay and energy < settings.regen_cap:
			var eligible_delta := minf(delta, quiet_time - settings.regen_delay)
			energy = minf(settings.regen_cap, energy + settings.regen_speed * eligible_delta)
	if charging:
		if actor.dodge_left > 0.0:
			charging = false
		else:
			charge_elapsed += delta
	if heal_left > 0.0:
		heal_left = maxf(0.0, heal_left - delta)
		if heal_left == 0.0 and energy >= settings.heal_cost:
			energy -= settings.heal_cost
			health = minf(settings.max_health, health + settings.heal_amount)
			visual_feedback("healed")
	if attack_left > 0.0:
		strike()
		attack_left = maxf(0.0, attack_left - delta)

func begin_heal() -> bool:
	if dead or health >= settings.max_health or energy < settings.heal_cost or heal_left > 0.0 or charging or attack_left > 0.0 or actor.dodge_left > 0.0 or not actor.is_on_floor():
		return false
	heal_left = settings.heal_time
	return true

func begin_attack() -> bool:
	if dead or recovery > 0.0 or charging or actor.dodge_left > 0.0:
		return false
	heal_left = 0.0
	charging = true
	charge_elapsed = 0.0
	quiet_time = 0.0
	return true

func release_attack() -> void:
	if not charging or dead:
		return
	charging = false
	charged = charge_elapsed >= settings.charge_time
	if charged:
		attack_damage = settings.charged_damage
		combo_step = 0
	else:
		combo_step = 2 if combo_step == 1 and combo_left > 0.0 else 1
		attack_damage = settings.second_damage if combo_step == 2 else settings.first_damage
	combo_left = settings.combo_window
	attack_left = 0.12
	recovery = settings.attack_recovery
	hit_ids.clear()
	rewarded = false
	quiet_time = 0.0
	visual_feedback("heavy_release" if charged else "release")

func visual_feedback(event: String, at: Vector2 = Vector2.INF) -> void:
	presentation_event.emit(event)
	var art = actor.get_node_or_null("Presentation")
	if art != null:
		art.feedback(event, at)

func strike() -> void:
	var shape := RectangleShape2D.new()
	shape.size = settings.attack_size
	var center := actor.global_position + Vector2(actor.facing * 20, -12)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, center)
	query.collision_mask = 4
	for result in get_world_2d().direct_space_state.intersect_shape(query):
		var enemy = result.collider
		if not enemy.has_method("receive_hit") or enemy.get_instance_id() in hit_ids:
			continue
		var ray := PhysicsRayQueryParameters2D.create(actor.global_position + Vector2(0, -12), enemy.global_position + Vector2(0, -10), 1, [enemy.get_rid()])
		if not get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		var accepted: bool = enemy.receive_attack(attack_damage,charged,actor) if enemy.has_method("receive_attack") else enemy.receive_hit(attack_damage,charged)
		if accepted:
			visual_feedback("heavy_hit" if charged else "hit", enemy.global_position + Vector2(0, -12))
			hit_ids.append(enemy.get_instance_id())
			if not rewarded:
				energy = minf(settings.max_energy, energy + settings.hit_energy)
				rewarded = true
			quiet_time = 0.0

func receive_damage(amount: float) -> bool:
	if dead or amount <= 0.0 or invulnerability > 0.0 or actor.invulnerable_left > 0.0:
		return false
	health = maxf(0.0, health - amount * incoming_damage_scale)
	invulnerability = settings.damage_grace
	heal_left = 0.0
	charging = false
	attack_left = 0.0
	quiet_time = 0.0
	hurt.emit()
	if health == 0.0:
		dead = true
		actor.controlled = false
		died.emit()
	return true

func _draw() -> void:
	if actor != null and actor.has_node("Presentation"):
		return
	if invulnerability > 0.0:
		draw_arc(Vector2(0,-12),15,0,TAU,24,Color(0.93,0.57,0.48,0.65),1)
	if heal_left > 0.0:
		draw_arc(Vector2(0, -12), 16, 0, TAU * (1.0 - heal_left / settings.heal_time), 20, Color("#82e8a3"), 2)
	if charging:
		draw_circle(Vector2(actor.facing * 12, -20), 3, Color("#f6cc72") if charge_elapsed >= settings.charge_time else Color.WHITE)
	if attack_left > 0.0:
		var angle: float = 0.0 if actor.facing>0 else PI
		draw_arc(Vector2(actor.facing*7,-12),24,angle-PI/3,angle+PI/3,16,Color("#8ae0ce") if not charged else Color("#f6cc72"),2)
