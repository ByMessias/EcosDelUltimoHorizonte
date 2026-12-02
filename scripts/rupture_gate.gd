extends StaticBody2D

var gate_id: String
var size := Vector2(12, 96)
var sector
var surface_art: Texture2D = preload("res://assets/game/puerta_recordada.png")

func _ready() -> void:
	collision_layer = 5
	collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	add_child(collider)

func receive_hit(_amount: float, charged: bool) -> bool:
	if not sector.has_h1():
		sector.message = "Marca de Ruptura: vuelve tras vencer al Centinela."
		return false
	if not charged:
		sector.message = "Ruptura: mantén clic/X para cargar y suelta junto a la marca."
		return false
	if not sector.open_gate(gate_id):
		return false
	collision_layer = 0
	queue_free()
	return true

func _draw() -> void:
	draw_texture_rect(surface_art,Rect2(-size/2,size),false,Color("#b9a4cd"))
	draw_rect(Rect2(-size/2,size),Color("#846a9c"),false,1)
	for y in range(-int(size.y / 2) + 4, int(size.y / 2), 12):
		draw_line(Vector2(-4, y), Vector2(4, y + 6), Color("#e2c8ef"), 2)
