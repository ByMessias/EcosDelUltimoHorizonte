extends "res://scripts/stalker.gd"
## Silueta de prueba: placas óseas, cuatro apoyos y ojo de ataque.
func _draw() -> void:
	if has_node("Presentation"):
		return
	var crouch := 4 if state == State.TELEGRAPH else 0
	var shell := Color("#91a29a")
	var shadow := Color("#29434a")
	draw_set_transform(Vector2(0, crouch), 0.0, Vector2(facing, 1))
	draw_colored_polygon(PackedVector2Array([Vector2(-11,-8),Vector2(-8,-16),Vector2(-3,-20),Vector2(4,-18),Vector2(10,-12),Vector2(12,-7),Vector2(5,-5),Vector2(-7,-5)]), Color("#101923"))
	for i in range(4):
		draw_rect(Rect2(-9 + i * 4, -14 - (2 if i in [1,2] else 0), 4, 7), shell)
		draw_rect(Rect2(-8 + i * 4, -11, 2, 5), shadow)
	for x in [-8, -3, 3, 8]:
		draw_rect(Rect2(x,-7,2,6 - crouch), Color("#527071"))
		draw_rect(Rect2(x - 1,-2 - crouch,4,2), Color("#91a29a"))
	draw_rect(Rect2(6,-11,6,4), shadow)
	draw_rect(Rect2(9,-10,2,2), Color("#df846f"))
	if state == State.TELEGRAPH:
		draw_rect(Rect2(-10,-26,20,2), Color("#d9a45c"))
		draw_rect(Rect2(-1,-31,2,4), Color("#d9a45c"))
	draw_set_transform(Vector2.ZERO)
