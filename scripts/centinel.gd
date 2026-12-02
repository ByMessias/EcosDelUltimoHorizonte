extends CharacterBody2D

enum State { APPROACH, WINDUP, SWEEP, RECOVER, DEAD }
@export var max_health: float = 140.0
@export var damage: float = 10.0
@export var windup: float = 0.7
@export var recovery_time: float = 1.0
@export var walk_speed: float = 32.0
var health: float = 140.0
var state: State = State.APPROACH
var remaining: float = 0.0
var facing: float = -1.0
var player: CharacterBody2D
var sector
var struck: bool = false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	health = max_health
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 34)
	collider.position.y = -17
	collider.shape = shape
	add_child(collider)
	var art = preload("res://scripts/presentation/actor_art.gd").new()
	art.role = "centinel"
	add_child(art)

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	velocity.y += 1200 * delta
	velocity.x = 0
	match state:
		State.APPROACH:
			facing = -1.0 if player.position.x < position.x else 1.0
			if absf(player.position.x - position.x) > 54:
				velocity.x = facing * walk_speed
			else:
				state = State.WINDUP
				remaining = windup
		State.WINDUP:
			remaining -= delta
			if remaining <= 0:
				state = State.SWEEP
				remaining = 0.16
				struck = false
		State.SWEEP:
			remaining -= delta
			sweep()
			if remaining <= 0:
				state = State.RECOVER
				remaining = recovery_time
		State.RECOVER:
			remaining -= delta
			if remaining <= 0:
				state = State.APPROACH
	move_and_slide()
	queue_redraw()

func sweep() -> void:
	if struck:
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(60, 24)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, global_position + Vector2(facing * 32, -12))
	query.collision_mask = 2
	for result in get_world_2d().direct_space_state.intersect_shape(query):
		var combat = result.collider.get_node_or_null("Combat")
		if combat != null and combat.receive_damage(damage):
			struck = true

func receive_hit(amount: float, charged: bool) -> bool:
	if state == State.DEAD:
		return false
	if amount >= health:
		if not sector.defeat_centinel():
			return false
		health = 0
		state = State.DEAD
		collision_layer = 0
		if has_node("Presentation"):
			$Presentation.spawn_death()
		queue_free()
	else:
		health -= amount
		if charged:
			state = State.RECOVER
			remaining = recovery_time
	return true

func _draw() -> void:
	if not has_node("Presentation"):
		draw_rect(Rect2(-15, -34, 30, 34), Color("#8b9bb0"))
	draw_line(Vector2(-12, -40), Vector2(-12 + 24 * health / max_health, -40), Color("#dc8d78"), 3)
	if state == State.WINDUP:
		draw_line(Vector2(0, -16), Vector2(facing * 60, -16), Color("#f5ca75"), 2)
	if state == State.SWEEP:
		var angle: float = 0.0 if facing>0 else PI
		var sweep_angle := angle + lerpf(-PI/4, PI/4, clampf(1 - remaining/0.16, 0, 1))
		draw_arc(Vector2(0,-12),54,sweep_angle-0.3,sweep_angle+0.12,20,Color(0.96,0.79,0.46,0.25),5)
		draw_arc(Vector2(0,-12),54,sweep_angle-0.3,sweep_angle+0.12,20,Color("#f5ca75"),1)
