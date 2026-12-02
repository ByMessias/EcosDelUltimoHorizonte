extends GutTest

var room
var manager
var player

func before_each() -> void:
	room = load("res://scenes/e03_echo.tscn").instantiate()
	add_child_autofree(room)
	manager = room.echoes
	manager.controls_enabled = false
	player = room.player
	player.controlled = false
	await wait_physics_frames(3)

func after_each() -> void:
	get_tree().paused = false

func place(point: Vector2) -> void:
	player.reset_to(point)
	await wait_physics_frames(3)

func test_powered_zero_energy_and_range() -> void:
	var platform = manager.platforms[0]
	assert_false(manager.request(platform), "Fuera de alcance")
	await place(Vector2(164, 144))
	assert_true(manager.request(platform), "Terminal sin coste")
	await wait_physics_frames(2)
	assert_eq(manager.energy, 0.0)
	assert_false(platform.collider.disabled, "Colisión materializada")
	assert_false(manager.request(platform), "No reinicia tiempo activo")

func test_waiting_no_charge_and_materialize_after_exit() -> void:
	var platform = manager.platforms[6]
	platform.powered = false
	manager.energy = 20.0
	await place(Vector2(760, 144))
	assert_false(manager.request(platform))
	assert_eq(platform.state, platform.State.WAITING)
	assert_eq(manager.energy, 20.0)
	assert_true(platform.collider.disabled)
	await place(Vector2(715, 144))
	assert_eq(platform.state, platform.State.ACTIVE)
	assert_eq(manager.energy, 10.0, "Cobro único al materializar")
	await wait_physics_frames(3)
	assert_eq(manager.energy, 10.0)

func test_wait_cancels_when_leaving_range() -> void:
	var platform = manager.platforms[6]
	await place(Vector2(760, 144))
	manager.request(platform)
	await place(Vector2(600, 144))
	assert_eq(platform.state, platform.State.DORMANT)
	assert_null(manager.waiting)

func test_personal_energy_limit_and_preview() -> void:
	manager.energy = 40.0
	for i in range(2, 6):
		var platform = manager.platforms[i]
		await place(platform.position + Vector2(0, 46))
		assert_true(manager.request(platform))
		if i == 4:
			assert_eq(manager.replacement_id(), "personal_01")
	assert_eq(manager.personal_order.size(), 3)
	assert_eq(manager.platforms[2].state, manager.platforms[2].State.DORMANT)
	assert_eq(manager.energy, 0.0)
	manager.clear_room()
	await place(Vector2(440, 144))
	assert_false(manager.request(manager.platforms[2]), "Sin energía no cobra ni activa")

func test_warning_expiry_and_fall_recovery() -> void:
	var platform = manager.platforms[0]
	await place(Vector2(164, 144))
	manager.request(platform)
	platform.tick(4.1, manager.settings.warning)
	assert_eq(platform.state, platform.State.WARNING)
	await place(Vector2(220, 129))
	for i in 8:
		await get_tree().physics_frame
		player.step(1.0 / 60.0, 0, false, false, false)
	assert_true(player.is_on_floor(), "Se puede pisar Eco")
	platform.tick(1.0, manager.settings.warning)
	await wait_physics_frames(2)
	assert_true(platform.collider.disabled)
	for i in 50:
		await get_tree().physics_frame
		player.step(1.0 / 60.0, 0, false, false, false)
	assert_lt(player.position.x, 180.0, "Caída devuelve al inicio")

func test_pause_freezes_and_exit_clears() -> void:
	var platform = manager.platforms[0]
	await place(Vector2(164, 144))
	manager.request(platform)
	await wait_physics_frames(2)
	var remaining: float = platform.remaining
	get_tree().paused = true
	await get_tree().create_timer(0.15, true).timeout
	assert_eq(platform.remaining, remaining, "Pausa conserva tiempo restante")
	get_tree().paused = false
	await wait_physics_frames(3)
	assert_lt(platform.remaining, remaining, "Reanuda sin reiniciar")
	room.remove_child(manager)
	assert_eq(platform.state, platform.State.DORMANT)
	assert_true(manager.personal_order.is_empty())
	assert_null(manager.waiting)
	manager.free()

func test_wall_blocks_target() -> void:
	var platform = manager.platforms[0]
	await place(Vector2(164, 144))
	var wall := StaticBody2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(4, 80)
	var collider := CollisionShape2D.new()
	collider.shape = shape
	wall.position = Vector2(190, 120)
	wall.add_child(collider)
	room.add_child(wall)
	await wait_physics_frames(2)
	assert_false(manager.request(platform), "No activa a través de pared")

func test_cross_powered_gap_with_zero_energy() -> void:
	await place(Vector2(160, 144))
	assert_true(manager.request(manager.platforms[0]))
	var second_active := false
	for i in 70:
		await get_tree().physics_frame
		if not second_active and manager.eligible(manager.platforms[1]):
			second_active = manager.request(manager.platforms[1])
		player.step(1.0 / 60.0, 1.0, i == 0, true, false)
	assert_true(second_active, "Segundo terminal alcanzable en el cruce")
	assert_gt(player.position.x, 340.0, "Llega al suelo del otro lado")
	assert_eq(manager.energy, 0.0, "Ruta obligatoria gratuita")
