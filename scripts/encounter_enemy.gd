extends CharacterBody2D
signal defeated(at: Vector2)
## Movimiento seguro, visibilidad y daño comunes; el arquetipo elige el ataque.
enum State { APPROACH, TELEGRAPH, ATTACK, RECOVER, DEAD }
@export var settings: Resource
var player: CharacterBody2D
var sector
var state: State = State.APPROACH
var health: float
var facing: float = -1
var remaining: float = 0
var struck: bool = false
var role: String

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	health = settings.health
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(settings.width,settings.height)
	collider.shape = shape
	collider.position.y = -settings.height/2
	add_child(collider)
	var art = preload("res://scripts/presentation/actor_art.gd").new()
	art.role = role
	add_child(art)

func _physics_process(delta: float) -> void:
	tick(delta)

func origin() -> Vector2:
	return global_position+Vector2(0,-settings.height*0.6)

func sees_player(reach: float) -> bool:
	if not is_instance_valid(player):
		return false
	var end := player.global_position+Vector2(0,-12)
	if origin().distance_to(end)>reach:
		return false
	var ray := PhysicsRayQueryParameters2D.create(origin(),end,1)
	ray.hit_from_inside = true
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func safe_to_walk(direction: float) -> bool:
	var foot := global_position+Vector2(direction*(settings.width/2+8),-4)
	var floor_ray := PhysicsRayQueryParameters2D.create(foot,foot+Vector2(0,22),1)
	return not get_world_2d().direct_space_state.intersect_ray(floor_ray).is_empty()

func gap_to_player() -> float:
	return maxf(0,absf(player.global_position.x-global_position.x)-settings.width/2-6)

func tick(delta: float) -> void:
	if state == State.DEAD:
		return
	velocity.y += settings.gravity*delta
	velocity.x = 0
	match state:
		State.APPROACH:
			if sees_player(settings.detection):
				facing = -1 if player.global_position.x<global_position.x else 1
				if ready_to_attack():
					begin_attack()
				elif safe_to_walk(facing):
					velocity.x = facing*settings.speed
		State.TELEGRAPH:
			remaining -= delta
			if remaining<=0:
				state = State.ATTACK
				remaining = attack_duration()
				struck = false
		State.ATTACK:
			attack_step(delta)
			if state == State.ATTACK:
				remaining -= delta
				if remaining<=0:
					recover()
		State.RECOVER:
			remaining -= delta
			if remaining<=0:
				state = State.APPROACH
	move_and_slide()
	if position.y>320:
		collision_layer = 0
		queue_free()
	queue_redraw()

func ready_to_attack() -> bool:
	return gap_to_player()<=settings.melee_range and absf(player.global_position.y-global_position.y)<28

func begin_attack() -> void:
	state = State.TELEGRAPH
	remaining = settings.windup

func attack_duration() -> float:
	return settings.active_time

func attack_step(_delta: float) -> void:
	melee_hit()

func melee_hit() -> void:
	if struck or not sees_player(settings.melee_range+settings.width/2+8) or gap_to_player()>settings.melee_range or absf(player.global_position.y-global_position.y)>28:
		return
	if (player.global_position.x-global_position.x)*facing<0:
		return
	var combat = player.get_node_or_null("Combat")
	if combat != null and combat.receive_damage(settings.damage):
		struck = true

func recover() -> void:
	state = State.RECOVER
	remaining = settings.recovery
	velocity.x = 0
	queue_redraw()

func receive_attack(amount: float, charged: bool, _attacker: Node2D) -> bool:
	return receive_hit(amount,charged)

func receive_hit(amount: float, interrupt: bool) -> bool:
	if state == State.DEAD or amount<=0:
		return false
	health = maxf(0,health-amount)
	queue_redraw()
	if health<=0:
		state = State.DEAD
		collision_layer = 0
		$Presentation.spawn_death()
		defeated.emit(global_position)
		queue_free()
	elif interrupt:
		recover()
	return true

func get_art_state() -> String:
	match state:
		State.TELEGRAPH: return "telegraph"
		State.ATTACK: return "attack"
		State.RECOVER: return "recover"
		State.DEAD: return "die"
	return "walk" if absf(velocity.x)>1 else "idle"
