extends GutTest

var room
var combat
var player

func before_each() -> void:
	room = load("res://scenes/e02_movement.tscn").instantiate()
	add_child_autofree(room)
	player = room.player
	player.controlled = false
	player.collision_layer = 2
	combat = load("res://scripts/nero_combat.gd").new()
	combat.name = "Combat"
	player.add_child(combat)
	combat.set_physics_process(false)
	for i in 10:
		await get_tree().physics_frame
		player.step(1.0 / 60.0, 0, false, false, false)

func enemy_at(point: Vector2):
	var enemy = load("res://scripts/stalker.gd").new()
	enemy.position = point
	enemy.player = player
	room.add_child(enemy)
	enemy.set_physics_process(false)
	return enemy

func test_attack_multi_target_rewards_once_and_no_repeat_hit() -> void:
	var first = enemy_at(Vector2(68, 144))
	var second = enemy_at(Vector2(77, 144))
	await wait_physics_frames(3)
	combat.energy = 0
	combat.begin_attack()
	combat.release_attack()
	combat.strike()
	combat.strike()
	assert_eq(first.health, 20.0)
	assert_eq(second.health, 20.0)
	assert_eq(combat.energy, 8.0, "Una recompensa por acción, no por objetivo")
	combat.tick(0.27)
	combat.begin_attack()
	combat.release_attack()
	combat.strike()
	assert_eq(first.health, 5.0)
	assert_eq(second.health, 5.0)

func test_telegraph_before_jump_and_charged_interrupts() -> void:
	var enemy = enemy_at(Vector2(90, 144))
	for i in 4:
		await get_tree().physics_frame
		enemy.tick(1.0 / 60.0)
	assert_eq(enemy.state, enemy.State.TELEGRAPH)
	enemy.tick(0.4)
	assert_eq(enemy.state, enemy.State.TELEGRAPH, "No salta antes de la anticipación")
	enemy.tick(0.06)
	assert_eq(enemy.state, enemy.State.LEAP)
	assert_lt(enemy.velocity.y, 0.0)
	enemy.receive_hit(25, true)
	assert_eq(enemy.health, 5.0)
	assert_eq(enemy.state, enemy.State.RECOVER, "Cargado interrumpe")

func test_contact_only_once_during_leap() -> void:
	var enemy = enemy_at(Vector2(48, 144))
	await wait_physics_frames(3)
	enemy.state = enemy.State.LEAP
	enemy.contact_hit()
	combat.tick(1.0)
	enemy.contact_hit()
	assert_eq(combat.health, 90.0)

func test_charged_strike_and_wall_block() -> void:
	var enemy = enemy_at(Vector2(70, 144))
	await wait_physics_frames(3)
	enemy.state = enemy.State.TELEGRAPH
	combat.energy = 0
	combat.begin_attack()
	combat.tick(0.61)
	combat.release_attack()
	combat.strike()
	assert_eq(enemy.health, 5.0, "Cargado causa daño real")
	assert_eq(enemy.state, enemy.State.RECOVER)
	assert_eq(combat.energy, 8.0)
	var wall := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(4, 80)
	collider.shape = shape
	wall.position = Vector2(60, 120)
	wall.add_child(collider)
	room.add_child(wall)
	await wait_physics_frames(2)
	combat.tick(0.3)
	combat.begin_attack()
	combat.release_attack()
	combat.strike()
	assert_eq(enemy.health, 5.0, "Pared impide impacto")
	assert_eq(combat.energy, 8.0, "Sin impacto no recompensa")
