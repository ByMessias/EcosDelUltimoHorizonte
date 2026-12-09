extends CharacterBody2D
signal defeated(at: Vector2)

enum State { IDLE, TELEGRAPH, LEAP, RECOVER, DEAD }
@export var settings: StalkerSettings = preload("res://resources/stalker_settings.tres")
var player: CharacterBody2D
var health: float = 30.0
var state: State = State.IDLE
var time_left: float = 0.0
var facing: float = -1.0
var struck: bool = false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	health = settings.health
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(18, 18)
	collider.shape = shape
	collider.position.y = -9
	add_child(collider)
	var art = preload("res://scripts/presentation/actor_art.gd").new()
	art.role = "acechador"
	add_child(art)

func _physics_process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	if state == State.DEAD:
		return
	velocity.y += settings.gravity * delta
	match state:
		State.IDLE:
			velocity.x = 0
			if is_instance_valid(player) and is_on_floor() and player.position.distance_to(position) < settings.detection:
				var ray := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -9), player.global_position + Vector2(0, -12), 1)
				if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
					facing = -1.0 if player.position.x < position.x else 1.0
					state = State.TELEGRAPH
					time_left = settings.telegraph
		State.TELEGRAPH:
			velocity.x = 0
			time_left -= delta
			if time_left <= 0:
				state = State.LEAP
				struck = false
				velocity = Vector2(facing * settings.leap_speed, -settings.leap_impulse)
		State.LEAP:
			if is_on_floor() and velocity.y > 0:
				state = State.RECOVER
				time_left = settings.recovery
				velocity.x = 0
			contact_hit()
		State.RECOVER:
			velocity.x = 0
			time_left -= delta
			if time_left <= 0:
				state = State.IDLE
	move_and_slide()
	queue_redraw()

func contact_hit() -> void:
	if struck or not is_instance_valid(player):
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(18, 18)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, global_position + Vector2(0, -9))
	query.collision_mask = 2
	for result in get_world_2d().direct_space_state.intersect_shape(query):
		var combat = result.collider.get_node_or_null("Combat")
		if combat != null and combat.receive_damage(settings.damage):
			struck = true

func receive_hit(amount: float, interrupt: bool) -> bool:
	if state == State.DEAD:
		return false
	health = maxf(0.0, health - amount)
	if health <= 0:
		state = State.DEAD
		collision_layer = 0
		defeated.emit(global_position)
		if has_node("Presentation"):
			$Presentation.spawn_death()
		queue_free()
	elif interrupt:
		state = State.RECOVER
		time_left = settings.recovery
		velocity.x = 0
	queue_redraw()
	return true

func _draw() -> void:
	if has_node("Presentation"):
		return
	var color := Color("#dd8d79")
	var height := 12 if state == State.TELEGRAPH else 18
	draw_rect(Rect2(-9, -height, 18, height), color)
	draw_rect(Rect2(facing * 5 - 1, -height + 3, 2, 2), Color("#17232f"))
	if state == State.TELEGRAPH:
		draw_line(Vector2(-12, -24), Vector2(12, -24), Color("#f6cc72"), 2)
