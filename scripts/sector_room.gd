extends Node2D

@export var room_id: String = "S01"
var sector
var data: Dictionary
var echoes
var enemies: Array = []

func point(value: Array) -> Vector2:
	return Vector2(value[0], value[1])

func _ready() -> void:
	data = sector.rooms[room_id]
	add_child(preload("res://scripts/presentation/room_art.gd").new())
	for values in data.solids:
		add_solid(Rect2(values[0], values[1], values[2], values[3]))
	add_solid(Rect2(-16, -120, 16, 400))
	add_solid(Rect2(data.width, -120, 16, 400))
	echoes = preload("res://scripts/echo_controller.gd").new()
	echoes.player = sector.player
	echoes.energy_source = sector.combat
	if sector.has_method("has_h3"):
		echoes.anchor_unlocked = sector.has_h3()
		echoes.anchor_toggle = sector.anchor_toggle_mode
	add_child(echoes)
	for values in data.get("persistent_solids",[]):
		if values.flag in sector.progress.data.missions:
			if sector.progress.data.missions[values.flag]:
				var box: Array = values.box
				add_solid(Rect2(box[0],box[1],box[2],box[3]))
	for values in data.echoes:
		var platform = preload("res://scripts/echo_platform.gd").new()
		platform.echo_id = values.id
		platform.position = point(values.at)
		platform.powered = values.powered
		echoes.add_child(platform)
		echoes.platforms.append(platform)
	for values in data.gates:
		if values.id in sector.progress.data.shortcuts:
			continue
		var gate = preload("res://scripts/rupture_gate.gd").new()
		gate.gate_id = values.id
		gate.position = point(values.at)
		gate.size = point(values.size)
		gate.sector = sector
		add_child(gate)
	for values in data.enemies:
		var enemy
		if values is Dictionary:
			match values.kind:
				"guardian": enemy = preload("res://scripts/guardian.gd").new()
				"devorador": enemy = preload("res://scripts/devorador.gd").new()
				"acechador": enemy = preload("res://scripts/stalker.gd").new()
				_:
					push_error("Arquetipo no reconocido: "+str(values.kind))
					continue
			enemy.position = point(values.at)
			enemy.set_meta("encounter_id",values.get("id",""))
			if values.kind!="acechador":
				enemy.sector = sector
		else:
			enemy = preload("res://scripts/stalker.gd").new()
			enemy.position = point(values)
		enemy.player = sector.player
		if sector.has_method("enemy_fragment") and values is Dictionary and values.has("id"):
			enemy.defeated.connect(sector.enemy_fragment.bind(values.id))
		add_child(enemy)
		enemies.append(enemy)
	if room_id == "S04" and not sector.centinel_defeated():
		var boss = preload("res://scripts/centinel.gd").new()
		boss.player = sector.player
		boss.sector = sector
		boss.position = Vector2(320, 144)
		add_child(boss)
		enemies.append(boss)

func add_solid(box: Rect2) -> void:
	var body := StaticBody2D.new()
	var shape := RectangleShape2D.new()
	shape.size = box.size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	body.position = box.get_center()
	body.add_child(collider)
	add_child(body)

func _draw() -> void:
	if has_node("RoomArt"):
		return
	if data.is_empty():
		return
	var width: int = data.width
	var gray: bool = data.get("gray", false)
	draw_rect(Rect2(0, -120, width, 380), Color("#26292d") if gray else Color("#17252e"))
	for x in range(0, width, 48):
		draw_rect(Rect2(x, 30, 3, 114), Color("#233943"))
		draw_rect(Rect2(x + 8, 76, 25, 30), Color("#20323b"))
		draw_rect(Rect2(x + 10, 78, 21, 2), Color("#3b535c"))
	draw_rect(Rect2(0, 68, width, 3), Color("#46545a"))
	for x in range(16, width, 96):
		draw_rect(Rect2(x, 65, 5, 9), Color("#637078"))
	for values in data.solids:
		var box := Rect2(values[0], values[1], values[2], values[3])
		draw_rect(box, Color("#747b80") if gray else Color("#485963"))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 3)), Color("#a4b5ad"))
		for x in range(int(box.position.x), int(box.end.x), 16):
			draw_line(Vector2(x, box.position.y + 6), Vector2(x, box.position.y + 20), Color("#34464f"))
	for values in data.points:
		var at := point(values.at)
		var color := Color("#a8c9c6")
		match values.kind:
			"checkpoint":
				draw_rect(Rect2(at + Vector2(-7, -25), Vector2(14, 25)), Color("#356767"))
				draw_rect(Rect2(at + Vector2(-4, -23), Vector2(8, 7)), Color("#8ae0ce"))
			"talk":
				draw_rect(Rect2(at + Vector2(-6, -22), Vector2(12, 22)), Color("#a88368"))
				draw_rect(Rect2(at + Vector2(-4, -28), Vector2(8, 7)), Color("#e0bfa0"))
			"archive", "record":
				if values.kind == "archive" and "S02_FIRST_ARCHIVE" in sector.progress.data.items:
					continue
				if values.kind == "record" and "S05_ORUN_RECORD" in sector.progress.data.items:
					continue
				draw_rect(Rect2(at + Vector2(-4, -14), Vector2(8, 10)), Color("#e5c581"))
			_:
				color = Color("#91a8b5")
				draw_rect(Rect2(at + Vector2(-8, -34), Vector2(16, 34)), Color("#334752"))
				draw_rect(Rect2(at + Vector2(-6, -32), Vector2(12, 30)), color, false, 1)
		draw_string(ThemeDB.fallback_font, at + Vector2(-14, -39), values.get("world_label", values.label), HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
