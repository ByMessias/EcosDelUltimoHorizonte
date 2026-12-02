extends GutTest

var room: Node2D
var nero: CharacterBody2D

func before_each() -> void:
	room = load("res://scenes/e02_movement.tscn").instantiate()
	add_child_autofree(room)
	nero = room.player
	nero.controlled = false
	await ticks(8)

func ticks(count: int, axis: float = 0.0, held: bool = false) -> void:
	for i in count:
		await get_tree().physics_frame
		nero.step(1.0 / 60.0, axis, false, held, false)

func test_walk_wall_and_recovery() -> void:
	await ticks(80, -1)
	assert_gt(nero.position.x, 4.0, "Pared impide salir")
	await ticks(20, 1)
	assert_gt(nero.position.x, 40.0, "Puede separarse de la esquina")
	nero.reset_to(Vector2(300, 270))
	await ticks(3)
	assert_lt(nero.position.y, 160.0, "Caída recupera inicio")

func test_jump_height_and_no_double_jump() -> void:
	nero.step(1.0 / 60.0, 0, true, true, false)
	await ticks(8, 0, true)
	var rising_speed := nero.velocity.y
	nero.step(1.0 / 60.0, 0, true, true, false)
	assert_gt(nero.velocity.y, rising_speed, "Segundo salto no reinicia impulso")
	nero.step(1.0 / 60.0, 0, false, false, false)
	assert_gt(nero.velocity.y, -200.0, "Soltar recorta ascenso")
	await ticks(60)
	assert_true(nero.is_on_floor(), "Vuelve al suelo")

func test_coyote_window_and_expiry() -> void:
	nero.reset_to(Vector2(276, 144))
	await ticks(8)
	await ticks(5, 1, true)
	assert_false(nero.is_on_floor())
	nero.step(1.0 / 60.0, 1, true, true, false)
	assert_lt(nero.velocity.y, -300.0, "Salta poco después del borde")
	nero.reset_to(Vector2(300, 180))
	await ticks(10)
	nero.step(1.0 / 60.0, 0, true, true, false)
	assert_gt(nero.velocity.y, 0.0, "Fuera de margen no hay salto aéreo")

func test_jump_buffer_before_landing() -> void:
	nero.reset_to(Vector2(48, 124))
	nero.velocity.y = 180
	nero.step(1.0 / 60.0, 0, true, true, false)
	await ticks(7, 0, true)
	assert_lt(nero.velocity.y, 0.0, "Pulsación anticipada salta al aterrizar")

func test_ground_dodge_cooldown_and_air_rejection() -> void:
	nero.step(1.0 / 60.0, 0, false, false, true)
	assert_gt(nero.dodge_left, 0.0)
	await ticks(20)
	nero.step(1.0 / 60.0, 0, false, false, true)
	assert_eq(nero.dodge_left, 0.0, "Recarga impide repetir")
	await ticks(40)
	nero.step(1.0 / 60.0, 0, true, true, false)
	await ticks(2, 0, true)
	nero.step(1.0 / 60.0, 0, false, true, true)
	assert_eq(nero.dodge_left, 0.0, "No hay esquiva aérea")

func test_keyboard_and_gamepad_bindings() -> void:
	for action in ["move_left", "move_right", "jump", "dodge"]:
		var keyboard := false
		var gamepad := false
		for event in InputMap.action_get_events(action):
			keyboard = keyboard or event is InputEventKey
			gamepad = gamepad or event is InputEventJoypadButton or event is InputEventJoypadMotion
		assert_true(keyboard and gamepad, action + " tiene ambas entradas")

func test_keyboard_and_synthetic_pad_move_same_distance() -> void:
	nero.controlled = true
	var key := InputEventKey.new()
	key.physical_keycode = KEY_D
	key.pressed = true
	Input.parse_input_event(key)
	await wait_physics_frames(10)
	var keyboard_distance := nero.position.x - 48.0
	key.pressed = false
	Input.parse_input_event(key)
	await wait_physics_frames(1)
	nero.reset_to(Vector2(48, 144))
	var pad := InputEventJoypadMotion.new()
	pad.axis = JOY_AXIS_LEFT_X
	pad.axis_value = 1.0
	Input.parse_input_event(pad)
	await wait_physics_frames(10)
	var pad_distance := nero.position.x - 48.0
	pad.axis_value = 0.0
	Input.parse_input_event(pad)
	await wait_physics_frames(1)
	assert_almost_eq(keyboard_distance, pad_distance, 4.0, "Mismo movimiento con eventos sintéticos")
	assert_gt(pad_distance, 20.0)

func test_buffer_expires_and_invulnerability_ends() -> void:
	nero.reset_to(Vector2(48, -10))
	nero.step(1.0 / 60.0, 0, true, true, false)
	await ticks(55, 0, true)
	assert_true(nero.is_on_floor(), "Pulsación antigua no salta al llegar")
	nero.step(1.0 / 60.0, 0, false, false, true)
	assert_gt(nero.invulnerable_left, 0.0)
	await ticks(7)
	assert_eq(nero.invulnerable_left, 0.0, "Ventana inicial termina antes de la esquiva")

func test_camera_tracks_and_ceiling_does_not_trap() -> void:
	nero.reset_to(Vector2(1180, 144))
	await ticks(8)
	nero.step(1.0 / 60.0, 0, true, true, false)
	await ticks(15, 1, true)
	assert_gt(nero.position.x, 1200.0, "Se mueve bajo techo")
	await ticks(40, 1)
	var camera: Camera2D = nero.get_node("Camera2D")
	camera.force_update_scroll()
	assert_gt(camera.get_screen_center_position().x, 1000.0, "Cámara sigue el tramo lejano")
