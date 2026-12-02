extends Node2D
## Presentación preparada para E09. La IA futura suministra fase y aviso.
@export_enum("mara", "horizonte") var identity: String = "mara"
@export_range(1,2) var phase: int = 1
@export_range(0.0,1.0) var warning: float = 0.0
@export_range(0.0,1.0) var hurt: float = 0.0
@export_range(0.0,1.0) var death_progress: float = 0.0
@export var moving: bool = false
var clock: float = 0.0
var figure: Texture2D = preload("res://assets/game/mara.png")
var machine: Texture2D = preload("res://assets/game/mecanismo_recordado.png")
var motion = preload("res://resources/motion_settings.tres")

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	var color := Color("#83d6d5") if phase==1 else Color("#e4b57e")
	if identity == "mara":
		var width := 35.0*figure.get_width()/figure.get_height()
		var strength: float = 0 if motion.reduced_motion else motion.intensity
		draw_set_transform(Vector2(0,-absf(sin(clock*8))*0.8*strength if moving else 0.0),
			(sin(clock*6)*0.035 if moving else -warning*0.04)*strength,
			Vector2(1,1+sin(clock*2)*0.012*strength))
		draw_texture_rect(figure,Rect2(-width/2,-35,width,35),false,Color(1.0,1.0-hurt*0.5,1.0-hurt*0.5,1.0-death_progress))
		draw_set_transform(Vector2.ZERO)
		for i in range(2 if phase==1 else 3):
			var at := Vector2((i-1)*24,-44+sin(clock*2+i)*3*strength)
			draw_texture_rect(machine,Rect2(at-Vector2(5,6),Vector2(10,12)),false,Color(1,1,1,1-death_progress))
			draw_circle(at,1.5,Color(color,1-death_progress))
			if warning > 0 and not motion.reduced_motion:
				draw_arc(at, 4+warning*4, clock, clock+TAU*0.75, 20, Color(color, warning*0.7), 1)
			if warning>0:
				draw_line(at,at+Vector2(0,40),Color(color,warning),1)
	else:
		draw_texture_rect(machine,Rect2(-22,-44,44,44),false,Color(1,1,1,1-death_progress))
		for i in range(3):
			var angle := (0.0 if motion.reduced_motion else clock)*(0.25+i*0.15)*(1 if i%2==0 else -1)
			draw_arc(Vector2(0,-23),13+i*7,angle,angle+PI*1.6,48,Color(color,(0.8-i*0.15)*(1-death_progress)),1)
		draw_circle(Vector2(0,-23),4+(0.0 if motion.reduced_motion else sin(clock*2)),Color(color,0.9*(1-death_progress)))
		if warning>0:
			draw_line(Vector2(-42,-23),Vector2(42,-23),Color(color,warning),1)
