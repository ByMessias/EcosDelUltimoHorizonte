extends GutTest

func test_main_scene_can_start() -> void:
	var scene = load("res://scenes/e01_smoke.tscn").instantiate()
	add_child_autofree(scene)
	await get_tree().process_frame
	assert_not_null(scene.get_node_or_null("Status"), "La escena contiene el mensaje visible")
	assert_true(scene.is_inside_tree(), "La escena entra en el árbol")

func test_failure_detector() -> void:
	if OS.get_environment("E01_EXPECT_FAILURE") == "1":
		assert_true(false, "FALLO INTENCIONAL E01")
	else:
		assert_true(true, "Detector desactivado en ejecución normal")
