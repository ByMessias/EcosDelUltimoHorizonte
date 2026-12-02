extends GutTest

var map

func before_each() -> void:
	map = load("res://scenes/map_v8.tscn").instantiate()
	map.save_path = "user://tests/e06_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	add_child_autofree(map)
	map.player.controlled = false
	map.combat.controls_enabled = false
	await wait_physics_frames(3)

func after_each() -> void:
	get_tree().paused = false
	await wait_physics_frames(2)

func enter(id: String, at: Vector2) -> void:
	map.change_room(id,at)
	map.player.controlled = false
	for enemy in map.room.enemies:
		enemy.set_physics_process(false)
	await wait_physics_frames(2)

func test_registry_ids_reverse_links_and_safe_arrivals() -> void:
	assert_eq(map.rooms.size(),18)
	var ids := {}
	var checkpoints := []
	for number in range(1,19):
		var id := "S%02d" % number
		assert_true(map.rooms.has(id))
		assert_true(ResourceLoader.exists("res://scenes/map_v8/%s.tscn" % id))
		for collection in ["points","echoes","gates"]:
			for node in map.rooms[id][collection]:
				assert_false(ids.has(node.id),str(node.id))
				ids[node.id] = true
		for target in map.rooms[id].points:
			if target.kind == "checkpoint":
				checkpoints.append(target.id)
			if not target.has("to"):
				continue
			var reverse := false
			for back in map.rooms[target.to].points:
				reverse = reverse or back.get("to","") == id
			assert_true(reverse,"%s tiene retorno desde %s" % [id,target.to])
			await enter(target.to,Vector2(target.spawn[0],target.spawn[1]))
			var shape := RectangleShape2D.new()
			shape.size = Vector2(10,22)
			var query := PhysicsShapeQueryParameters2D.new()
			query.shape = shape
			query.transform = Transform2D(0,map.player.position + Vector2(0,-12))
			query.collision_mask = 1
			assert_true(map.get_world_2d().direct_space_state.intersect_shape(query).is_empty(),"Llegada libre: " + target.id)
	checkpoints.sort()
	assert_eq(checkpoints,["S01_CP","S06_CP","S07_CP","S12_CP","S16_CP","S18_CP"])

func test_h1_h3_and_debug_boss_gates() -> void:
	await enter("S06",Vector2(595,144))
	assert_false(map.interact(),"H1 requerido")
	map.defeat_centinel()
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S07")
	await enter("S09",Vector2(600,144))
	assert_false(map.interact(),"H3 simulada aún ausente")
	map.player.position = Vector2(260,144)
	assert_true(map.interact())
	assert_true(map.permitted("H3_DEBUG"))
	map.player.position = Vector2(600,144)
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S10")
	await enter("S14",Vector2(600,144))
	assert_false(map.interact())
	map.player.position = Vector2(260,144)
	assert_true(map.interact())
	assert_false("MARA" in map.progress.data.bosses,"Sustituto no acredita jefe real")
	map.player.position = Vector2(600,144)
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S15")

func test_three_shortcuts_persist_both_directions_after_load() -> void:
	for pair in [["S06","S01",480,360,"S06_TO_S01"],["S12","S06",470,520,"S12_TO_S06"],["S16","S12",470,520,"S16_TO_S12"]]:
		await enter(pair[0],Vector2(pair[2],144))
		assert_true(map.interact())
		await wait_physics_frames(3)
		assert_eq(map.current_room,pair[1])
		assert_true(map.interact())
		await wait_physics_frames(3)
		assert_eq(map.current_room,pair[0])
		assert_true(pair[4] in map.progress.store.load_game().shortcuts)
	assert_true(map.progress.rest("S16_CP"))
	assert_true(map.continue_game())
	assert_eq(map.current_room,"S16")
	assert_true("S16_TO_S12" in map.progress.data.shortcuts)

func test_closed_shortcut_and_s18_technical_recovery() -> void:
	await enter("S12",Vector2(520,144))
	assert_false(map.interact(),"No abre el atajo desde su retorno")
	await enter("S18",Vector2(380,144))
	assert_false(map.interact(),"S18 no guarda sin paso de Horizonte")
	map.progress.rest("S18_CP")
	map.restore_checkpoint()
	assert_eq(map.current_room,"S16","No salta encuentro sin paso")
	await enter("S17",Vector2(260,144))
	assert_true(map.interact())
	map.player.position = Vector2(600,144)
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S18")
	map.player.position = Vector2(380,144)
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_true(map.continue_game())
	assert_eq(map.current_room,"S18","Recuperación técnica simulada")
	assert_false("HORIZON" in map.progress.data.bosses)

func test_full_main_route_can_be_walked_through_doors() -> void:
	map.defeat_centinel()
	var candidate: Dictionary = map.progress.data.duplicate(true)
	for flag in ["E06_DEBUG_H3","E06_DEBUG_MARA","E06_DEBUG_HORIZON"]:
		candidate.missions[str(flag)] = true
	map.progress.commit(candidate)
	var route := ["S01","S02","S03","S04","S06","S07","S08","S09","S10","S12","S13","S14","S15","S16","S17","S18"]
	for i in range(route.size()-1):
		var door: Dictionary = {}
		for target in map.rooms[route[i]].points:
			if target.get("to","") == route[i+1] and target.kind == "door" or target.get("to","") == route[i+1] and target.kind == "arena_door":
				door = target
		assert_false(door.is_empty())
		await enter(route[i],Vector2(door.at[0],door.at[1]))
		assert_true(map.interact())
		await wait_physics_frames(3)
		assert_eq(map.current_room,route[i+1])
