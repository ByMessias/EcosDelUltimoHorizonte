extends Node2D

const NERO = preload("res://scenes/nero.tscn")
# Rectángulos compartidos por dibujo y colisión; sala de ensayo, no sala de campaña.
const BLOCKS = [
	Rect2(0, 144, 280, 100), Rect2(340, 144, 280, 100),
	Rect2(700, 144, 900, 100), Rect2(110, 128, 32, 16),
	Rect2(150, 112, 32, 32), Rect2(190, 96, 40, 48),
	Rect2(450, 92, 96, 12), Rect2(810, 108, 48, 36),
	Rect2(900, 76, 48, 68), Rect2(1010, 48, 80, 12),
	Rect2(1150, 84, 170, 12), Rect2(-16, -120, 16, 400),
	Rect2(1600, -120, 16, 400)
]
var player: CharacterBody2D

func _ready() -> void:
	for box in BLOCKS:
		var body := StaticBody2D.new()
		var collider := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = box.size
		collider.shape = shape
		body.position = box.get_center()
		body.add_child(collider)
		add_child(body)
	player = NERO.instantiate()
	player.position = Vector2(48, 140)
	add_child(player)
	print("E02_READY: recorrido de movimiento")
	if "--e02-smoke" in OS.get_cmdline_user_args():
		player.controlled = false
		for i in 10:
			await get_tree().physics_frame
			player.step(1.0 / 60.0, 0.0, false, false, false)
		var start := player.position
		for i in 10:
			await get_tree().physics_frame
			player.step(1.0 / 60.0, 1.0, i == 0, true, false)
		var valid: bool = player.position.x > start.x + 20 and player.position.y < start.y - 20
		print("E02_EXPORT_MOVEMENT: ", "PASS" if valid else "FAIL")
		get_tree().quit(0 if valid else 1)
	if "--e02-capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://docs/evidencias/E02_sala.png")
		get_tree().quit()

func _physics_process(_delta: float) -> void:
	if player.position.y > 260 or Input.is_action_just_pressed("restart_room"):
		player.reset_to(Vector2(48, 140))

func _draw() -> void:
	draw_rect(Rect2(0, -120, 1600, 400), Color("#17232f"))
	for x in range(0, 1601, 32):
		draw_line(Vector2(x, -120), Vector2(x, 240), Color("#203242"))
	for box in BLOCKS:
		draw_rect(box, Color("#657782"))
		draw_line(box.position, box.position + Vector2(box.size.x, 0), Color("#a9c1cb"), 2)
	draw_line(Vector2(280, 240), Vector2(340, 240), Color("#d57b67"), 4)
	draw_line(Vector2(620, 240), Vector2(700, 240), Color("#d57b67"), 4)
