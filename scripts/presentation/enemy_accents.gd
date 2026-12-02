extends RefCounted
const SHIELD: Texture2D = preload("res://assets/game/guardian_shield.png")
const TANK: Texture2D = preload("res://assets/game/devorador_tank.png")
## Piezas de silueta reutilizables; no contienen defensa ni drenaje lógico.
static func draw(canvas: Node2D, role: String, at: Vector2, facing: float, tilt: float = 0.0, stretch: Vector2 = Vector2.ONE) -> void:
	if role == "guardian":
		var texture: Texture2D = SHIELD
		var width := 24.0*texture.get_width()/texture.get_height()
		canvas.draw_set_transform(at,tilt*facing,Vector2(facing,1)*stretch)
		canvas.draw_texture_rect(texture,Rect2(10-width/2,-29,width,24),false)
		canvas.draw_set_transform(Vector2.ZERO)
	elif role == "devorador":
		var texture: Texture2D = TANK
		var width := 16.0*texture.get_width()/texture.get_height()
		canvas.draw_set_transform(at,tilt*facing,Vector2(facing,1)*stretch)
		canvas.draw_texture_rect(texture,Rect2(-9-width/2,-27,width,16),false)
		canvas.draw_set_transform(Vector2.ZERO)
