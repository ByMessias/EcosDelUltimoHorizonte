extends CharacterBody2D

@export var settings: MovementSettings
var facing: float = 1.0
var coyote_left: float = 0.0
var buffered_jump: float = 0.0
var dodge_left: float = 0.0
var cooldown_left: float = 0.0
var invulnerable_left: float = 0.0
var controlled: bool = true
var reset_pending: bool = false

func _ready() -> void:
	var art = preload("res://scripts/presentation/actor_art.gd").new()
	add_child(art)

func _physics_process(delta: float) -> void:
	if controlled:
		step(delta, Input.get_axis("move_left", "move_right"),
			Input.is_action_just_pressed("jump"), Input.is_action_pressed("jump"),
			Input.is_action_just_pressed("dodge"))

func step(delta: float, axis: float, jump_pressed: bool, jump_held: bool, dodge_pressed: bool) -> void:
	cooldown_left = maxf(0.0, cooldown_left - delta)
	invulnerable_left = maxf(0.0, invulnerable_left - delta)
	var grounded := is_on_floor() and not reset_pending
	reset_pending = false
	coyote_left = settings.coyote_time if grounded else maxf(0.0, coyote_left - delta)
	buffered_jump = settings.jump_buffer if jump_pressed else maxf(0.0, buffered_jump - delta)
	if axis != 0.0 and dodge_left <= 0.0:
		facing = signf(axis)
	if dodge_pressed and grounded and cooldown_left <= 0.0 and dodge_left <= 0.0:
		dodge_left = settings.dodge_duration
		invulnerable_left = settings.dodge_invulnerability
		# Recarga medida desde el fin de la esquiva.
		cooldown_left = settings.dodge_duration + settings.dodge_cooldown
		buffered_jump = 0.0
	velocity.y += settings.gravity * delta
	if dodge_left > 0.0:
		velocity.x = facing * settings.dodge_speed
		dodge_left = maxf(0.0, dodge_left - delta)
		buffered_jump = 0.0
		coyote_left = 0.0
	else:
		velocity.x = clampf(axis, -1.0, 1.0) * settings.speed
		if buffered_jump > 0.0 and coyote_left > 0.0:
			velocity.y = -settings.jump_speed
			buffered_jump = 0.0
			coyote_left = 0.0
		if not jump_held and velocity.y < 0.0:
			velocity.y = maxf(velocity.y, -settings.jump_speed * settings.jump_cut)
	move_and_slide()
	queue_redraw()

func reset_to(point: Vector2) -> void:
	position = point
	velocity = Vector2.ZERO
	coyote_left = 0.0
	buffered_jump = 0.0
	dodge_left = 0.0
	cooldown_left = 0.0
	invulnerable_left = 0.0
	reset_pending = true
	$Camera2D.reset_smoothing()

func _draw() -> void:
	if has_node("Presentation"):
		return
	var color := Color("#82ded4") if dodge_left <= 0.0 else Color("#f6cc72")
	draw_rect(Rect2(-6, -24, 12, 24), color)
	draw_rect(Rect2(-8, -17, 16, 4), Color("#314d65"))
	draw_rect(Rect2(2 * facing - 1, -21, 2, 2), Color("#101820"))
