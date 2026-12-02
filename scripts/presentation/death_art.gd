extends Node2D
## Residuo visual sin colisión: la muerte lógica sigue siendo inmediata.
var texture: Texture2D
var definition: Dictionary
var visual_height: float
var facing: float
var elapsed: float = 0.0
var role: String = ""
var armored: bool = false
var fx = preload("res://scripts/presentation/motion_fx.gd").new()

func _ready() -> void:
	fx.burst(global_position + Vector2(0, -visual_height * 0.5), Color("#e29c79"), role == "centinel")

func _process(delta: float) -> void:
	elapsed += delta
	fx.tick(delta)
	modulate.a = clampf((0.5-elapsed)*6,0,1)
	if elapsed >= 0.5:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var cell: int = definition.cell
	var ratio := visual_height/72.0
	draw_set_transform(Vector2.ZERO,0,Vector2(facing*ratio,ratio))
	draw_texture_rect_region(texture,Rect2(-cell/2.0,-float(definition.baseline),cell,cell),Rect2(mini(7,int(elapsed*16))*cell,int(definition.rows.die)*cell,cell,cell))
	draw_set_transform(Vector2.ZERO)
	if role!="guardian" or armored:
		preload("res://scripts/presentation/enemy_accents.gd").draw(self,role,Vector2.ZERO,facing)
	fx.draw(self)
