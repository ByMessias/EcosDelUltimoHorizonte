extends RefCounted
var textures: Array[Texture2D]=[]
const SPEEDS=[.05,.18,.45,.8]

func configure(family: String) -> void:
	for index in range(4): textures.append(load("res://assets/game/parallax/%s_%s.png" % [family,index]))

static func offset(camera_x: float, center: float, layer: int, reduced: bool) -> float:
	return 0 if reduced else clampf(-(camera_x-center)*float(SPEEDS[layer]),-280,280)

func draw(canvas: Node2D, camera_x: float, center: float, reduced: bool) -> void:
	for index in range(textures.size()):
		var texture: Texture2D=textures[index]
		var x: float=camera_x-480+offset(camera_x,center,index,reduced)
		var size:=Vector2(960,960.0*texture.get_height()/texture.get_width())
		canvas.draw_texture_rect(texture,Rect2(Vector2(x,-125),size),false,Color(.76,.80,.84))
