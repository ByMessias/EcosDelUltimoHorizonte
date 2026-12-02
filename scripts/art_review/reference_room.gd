extends Node2D
## Laboratorio visual independiente: sin campañas, progreso ni guardado.
const BACKDROP = preload("res://assets/art_review/ruinas_fondo_v01.png")
var player
var combat
var echoes
var enemy
var hud: Label
var show_hud: bool = true
var background_on: bool = true
var palette: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/art_review_palette.json"))

func _ready() -> void:
	# Render a resolución lógica antes de ampliar: los píxeles conservan tamaño.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	player = preload("res://scenes/art_review/nero_visual.tscn").instantiate()
	player.position = Vector2(54, 144)
	player.collision_layer = 2
	player.collision_mask = 1
	add_child(player)
	combat = preload("res://scripts/nero_combat.gd").new()
	combat.name = "Combat"
	player.add_child(combat)
	add_solid(Rect2(0, 144, 320, 36))
	add_solid(Rect2(-8, -80, 8, 260))
	add_solid(Rect2(320, -80, 8, 260))
	add_solid(Rect2(220, 111, 64, 8))
	echoes = preload("res://scripts/echo_controller.gd").new()
	echoes.player = player
	echoes.energy_source = combat
	add_child(echoes)
	var platform = preload("res://scripts/echo_platform.gd").new()
	platform.echo_id = "ART_REVIEW_POWERED"
	platform.position = Vector2(139, 103)
	platform.powered = true
	echoes.add_child(platform)
	echoes.platforms.append(platform)
	enemy = preload("res://scripts/art_review/stalker_skin.gd").new()
	enemy.position = Vector2(273, 144)
	enemy.player = player
	add_child(enemy)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(9, 158)
	hud.add_theme_font_size_override("font_size", 7)
	hud.add_theme_color_override("font_color", Color("#c5d1cb"))
	layer.add_child(hud)
	if "--art-smoke" in OS.get_cmdline_user_args():
		await smoke()
	if "--art-capture" in OS.get_cmdline_user_args():
		player.controlled = false
		await get_tree().create_timer(0.25).timeout
		await RenderingServer.frame_post_draw
		var error := get_viewport().get_texture().get_image().save_png("res://docs/evidencias/ARTE_V01_sala.png")
		print("ART_CAPTURE: ", error)
		get_tree().quit(0 if error == OK else 1)

func add_solid(box: Rect2) -> void:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = box.size
	collider.shape = shape
	body.position = box.get_center()
	body.add_child(collider)
	add_child(body)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey:
		match event.physical_keycode:
			KEY_V: background_on = not background_on
			KEY_H: show_hud = not show_hud

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart_room"):
		get_tree().reload_current_scene()
	hud.visible = show_hud
	hud.text = "A/D mover · Espacio saltar · E Eco · clic atacar\nShift esquiva · Q curar · R reiniciar · H interfaz · V fondo"
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color(str(palette.ink)))
	if background_on:
		draw_texture_rect(BACKDROP, Rect2(0, 0, 320, 180), false)
	for box in [Rect2(0,144,320,36), Rect2(220,111,64,8)]:
		draw_rect(box, Color(str(palette.deep)))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 2)), Color(str(palette.edge)))
		draw_rect(Rect2(box.position + Vector2(0,2), Vector2(box.size.x, 3)), Color(str(palette.stone)))
		for x in range(int(box.position.x), int(box.end.x), 16):
			draw_line(Vector2(x,box.position.y + 5),Vector2(x,box.end.y),Color(str(palette.ink)))
			draw_rect(Rect2(x+3,box.position.y+7,8,2),Color(str(palette.metal)))
	# Terminal: la luz y la geometría lo distinguen del fondo.
	draw_rect(Rect2(22,122,10,22), Color(str(palette.ink)))
	draw_rect(Rect2(24,124,6,17), Color(str(palette.stone)))
	draw_rect(Rect2(25,126,4,5), Color(str(palette.echo)))
	draw_line(Vector2(30,139),Vector2(54,139),Color(str(palette.metal)))
	if show_hud and is_instance_valid(combat):
		draw_rect(Rect2(6,5,308,24),Color(0.04,0.07,0.10,0.91))
		draw_string(ThemeDB.fallback_font,Vector2(10,14),"RUINAS / MUESTRA VISUAL 01",HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#c5d1cb"))
		draw_string(ThemeDB.fallback_font,Vector2(228,14),"SIN GUARDADO",HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("#d9a45c"))
		draw_rect(Rect2(10,19,94,3),Color(str(palette.metal)))
		draw_rect(Rect2(10,19,94 * combat.health / combat.settings.max_health,3),Color(str(palette.edge)))
		draw_rect(Rect2(110,19,72,3),Color(str(palette.metal)))
		draw_rect(Rect2(110,19,72 * combat.energy / combat.settings.max_energy,3),Color(str(palette.echo)))
		draw_rect(Rect2(6,157,308,23),Color(0.04,0.07,0.10,0.95))

func smoke() -> void:
	player.controlled = false
	combat.controls_enabled = false
	enemy.set_physics_process(false)
	for i in range(5):
		player.step(1.0/60.0,0,false,false,false)
		await get_tree().physics_frame
	if not player.is_on_floor():
		push_error("ART_SMOKE: Nero no encuentra suelo")
		get_tree().quit(1)
		return
	var before: float = player.position.y
	player.step(1.0/60.0,0,true,true,false)
	if player.velocity.y >= 0 or player.position.y >= before:
		push_error("ART_SMOKE: salto fallido")
		get_tree().quit(1)
		return
	player.reset_to(Vector2(102,144))
	await get_tree().physics_frame
	if not echoes.request(echoes.platforms[0]):
		push_error("ART_SMOKE: Eco no activable")
		get_tree().quit(1)
		return
	print("ART_SMOKE_OK: sala carga, suelo, salto y Eco alimentado; sin acceso a partidas")
	get_tree().quit()
