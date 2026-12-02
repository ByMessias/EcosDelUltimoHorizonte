extends StaticBody2D

enum State { DORMANT, WAITING, ACTIVE, WARNING }
@export var echo_id: StringName
@export var powered: bool = false
@export var size := Vector2(56, 10)
var state: State = State.DORMANT
var remaining: float = 0.0
var total_duration: float = 5.0
var selected: bool = false
var anchored: bool = false
var anchor_extension: float = 0.0
var anchor_exiting: bool = false
var collider: CollisionShape2D
var surface_art: Texture2D = preload("res://assets/game/plataforma_recordada.png")

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	collider = CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	collider.disabled = true
	add_child(collider)

func occupied() -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = collider.shape
	query.transform = global_transform
	query.collision_mask = 7
	query.exclude = [get_rid()]
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func activate(duration: float) -> void:
	state = State.ACTIVE
	anchor_extension = 0
	anchor_exiting = false
	remaining = duration
	total_duration = duration
	collider.set_deferred("disabled", false)
	queue_redraw()

func tick(delta: float, warning_time: float) -> void:
	if state == State.ACTIVE or state == State.WARNING:
		remaining = maxf(0.0, remaining - delta)
		if remaining <= 0.0:
			clear()
		elif remaining <= warning_time:
			state = State.WARNING
	queue_redraw()

func clear() -> void:
	state = State.DORMANT
	anchored = false
	anchor_exiting = false
	remaining = 0.0
	if is_instance_valid(collider):
		collider.set_deferred("disabled", true)
	queue_redraw()

func _draw() -> void:
	var box := Rect2(-size / 2, size)
	var color := Color("#76e3dc") if powered else Color("#baa3ed")
	if state == State.WARNING:
		color = Color("#f5b963")
	if state == State.WAITING:
		color = Color("#e78678")
	if state >= State.ACTIVE:
		draw_texture_rect(surface_art,box.grow_individual(2,0,2,7),false,color)
	else:
		draw_rect(box, Color(color,0.12))
	draw_rect(box, color, false, 1.0)
	if state == State.WARNING:
		draw_line(box.position,Vector2(box.end.x,box.position.y),color,2)
	# Marcas discontinuas indican ausencia de apoyo aun sin distinguir el color.
	if state < State.ACTIVE:
		for x in range(-int(size.x/2),int(size.x/2),8):
			draw_line(Vector2(x,0),Vector2(x+3,0),color,1)
	if selected:
		draw_rect(box.grow(3), Color.WHITE, false, 1.0)
	if anchored:
		draw_arc(Vector2.ZERO,9,0,TAU,16,Color.WHITE,1)
	if state >= State.ACTIVE:
		draw_line(Vector2(-size.x / 2, -9), Vector2(-size.x / 2 + size.x * remaining / total_duration, -9), color, 2)
