extends GutTest

var room
var player
var combat

func before_each() -> void:
	room = load("res://scenes/e02_movement.tscn").instantiate()
	add_child_autofree(room)
	player = room.player
	player.controlled = false
	for i in 10:
		await get_tree().physics_frame
		player.step(1.0 / 60.0, 0, false, false, false)
	combat = load("res://scripts/nero_combat.gd").new()
	player.add_child(combat)
	combat.controls_enabled = false
	combat.set_physics_process(false)

func test_damage_grace_dodge_and_death() -> void:
	assert_true(combat.receive_damage(10))
	assert_false(combat.receive_damage(10))
	assert_eq(combat.health, 90.0)
	combat.tick(0.81)
	player.invulnerable_left = 0.1
	assert_false(combat.receive_damage(10), "Esquiva inicial protege")
	player.invulnerable_left = 0
	watch_signals(combat)
	assert_true(combat.receive_damage(100))
	assert_signal_emitted(combat, "died")
	assert_true(combat.dead)
	assert_false(combat.receive_damage(100), "Muerte única")

func test_heal_cost_completion_and_interruption() -> void:
	combat.health = 40.0
	combat.energy = 80.0
	assert_true(combat.begin_heal())
	combat.tick(0.5)
	assert_eq(combat.energy, 80.0)
	combat.receive_damage(10)
	combat.tick(1.0)
	assert_eq(combat.health, 30.0)
	assert_eq(combat.energy, 80.0, "Interrumpir no cobra")
	assert_true(combat.begin_heal())
	combat.tick(0.91)
	assert_eq(combat.health, 60.0)
	assert_eq(combat.energy, 40.0)
	combat.energy = 39.0
	assert_false(combat.begin_heal())

func test_combo_charge_and_air_no_bounce() -> void:
	assert_true(combat.begin_attack())
	combat.release_attack()
	assert_eq(combat.attack_damage, 10.0)
	combat.tick(0.27)
	assert_true(combat.begin_attack())
	combat.release_attack()
	assert_eq(combat.attack_damage, 15.0)
	combat.tick(0.6)
	assert_true(combat.begin_attack())
	combat.tick(0.61)
	combat.release_attack()
	assert_eq(combat.attack_damage, 25.0)
	player.velocity.y = -123
	combat.strike()
	assert_eq(player.velocity.y, -123.0, "Ataque no rebota")

func test_regeneration_delay_and_cap() -> void:
	combat.energy = 0.0
	combat.tick(4.0)
	assert_eq(combat.energy, 0.0)

	combat.tick(2.0)
	assert_eq(combat.energy, 6.0)
	combat.tick(100.0)
	assert_eq(combat.energy, 30.0)
	combat.energy = 70.0
	combat.tick(1.0)
	assert_eq(combat.energy, 70.0, "No reduce energía por encima del límite")
	combat.energy = 0.0
	combat.in_combat = true
	combat.tick(10.0)
	assert_eq(combat.energy, 0.0)

func test_movement_interrupts_heal_and_dodge_cancels_charge() -> void:
	combat.health = 50
	assert_true(combat.begin_heal())
	combat.controls_enabled = true
	player.velocity.x = 20
	combat._physics_process(0.1)
	assert_eq(combat.heal_left, 0.0)
	assert_eq(combat.energy, 100.0)
	assert_true(combat.begin_attack())
	player.dodge_left = 0.2
	combat.tick(0.1)
	assert_false(combat.charging)
