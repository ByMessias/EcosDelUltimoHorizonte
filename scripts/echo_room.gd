extends Node2D

const PLATFORM = preload("res://scripts/echo_platform.gd")
const CONTROLLER = preload("res://scripts/echo_controller.gd")
var player: CharacterBody2D
var echoes
var hud: Label

func _ready() -> void:
	for box in [Rect2(0, 144, 180, 100), Rect2(340, 144, 620, 100),
			Rect2(-16, -100, 16, 400), Rect2(960, -100, 16, 400)]:
		var body := StaticBody2D.new()
		var shape := RectangleShape2D.new()
		shape.size = box.size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		body.position = box.get_center()
		body.add_child(collider)
		add_child(body)
	player = preload("res://scenes/nero.tscn").instantiate()
	player.collision_layer = 2
	player.position = Vector2(120, 144)
	player.get_node("Camera2D").limit_right = 960
	add_child(player)
	echoes = CONTROLLER.new()
	echoes.player = player
	add_child(echoes)
	make_echo("terminal_01", Vector2(220, 134), true)
	make_echo("terminal_02", Vector2(300, 134), true)
	for i in 4:
		make_echo("personal_%02d" % (i + 1), Vector2(440 + i * 60, 98), false)
	make_echo("ocupacion_01", Vector2(760, 132), true)
	var layer := CanvasLayer.new()
	hud = Label.new()
	hud.position = Vector2(6, 4)
	hud.add_theme_font_size_override("font_size", 9)
	hud.size.x = 308
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(hud)
	add_child(layer)
	add_child(preload("res://scripts/echo_pause.gd").new())
	print("E03_READY: tres situaciones de Eco")
	if "--e03-smoke" in OS.get_cmdline_user_args():
		player.controlled = false
		for i in 8:
			await get_tree().physics_frame
			player.step(1.0 / 60.0, 1, false, false, false)
		var valid: bool = echoes.request(echoes.platforms[0])
		await get_tree().physics_frame
		valid = valid and not echoes.platforms[0].collider.disabled and echoes.energy == 0.0
		print("E03_EXPORT_ECHO: ", "PASS" if valid else "FAIL")
		get_tree().quit(0 if valid else 1)
	if "--e03-capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/evidencias/E03_sala.png")
		get_tree().quit()

func make_echo(id: StringName, point: Vector2, powered: bool):
	var platform = PLATFORM.new()
	platform.echo_id = id
	platform.position = point
	platform.powered = powered
	echoes.add_child(platform)
	echoes.platforms.append(platform)
	return platform

func reset_demo() -> void:
	echoes.clear_room()
	echoes.energy = 0.0
	player.reset_to(Vector2(120, 144))

func _physics_process(_delta: float) -> void:
	if player.position.y > 260 or Input.is_action_just_pressed("restart_room"):
		reset_demo()
	if Input.is_action_just_pressed("demo_energy"):
		echoes.energy = 40.0 if echoes.energy == 0.0 else 0.0
	if Input.is_action_just_pressed("demo_reload"):
		echoes.clear_room()
		get_tree().reload_current_scene()
	var id: String = str(echoes.target.echo_id) if echoes.target != null else "acércate"
	hud.text = "E03 · E/LT: Eco · Esc/Menú: pausa\nR/Vista: inicio · T/Y: energía de ensayo · L/X: salir/volver\nEnergía: %d · objetivo: %s\nSiguiente reemplazo personal: %s\n%s" % [echoes.energy, id, echoes.replacement_id(), echoes.message]
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, -100, 960, 400), Color("#17232f"))
	draw_rect(Rect2(0, 144, 180, 100), Color("#657782"))
	draw_rect(Rect2(340, 144, 620, 100), Color("#657782"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(75, 85), "1 · terminales · coste 0", HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
	draw_string(font, Vector2(420, 72), "2 · personales · coste 10", HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
	draw_string(font, Vector2(690, 100), "3 · volumen ocupado", HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
