extends Node2D
var clock: float = 0
var intro: bool = false
var motion = preload("res://resources/motion_settings.tres")

func _process(delta: float) -> void:
	clock+=delta
	queue_redraw()

func _draw() -> void:
	var center := Vector2(320,176) if intro else Vector2(512,196)
	var strength := 0.0 if motion.reduced_motion else 1.0
	for i in range(3):
		var angle := clock*(0.14+i*0.05)*(1 if i%2==0 else -1)*strength
		draw_arc(center,50+i*15,angle,angle+TAU*0.72,56,Color(0.48,0.83,0.81,(0.26 if intro else 0.16)-i*0.035),1)
	if intro and not motion.reduced_motion:
		var burst:=exp(-pow((clock-1.65)*3,2))
		draw_line(center-Vector2(120,0),center+Vector2(120,0),Color(0.82,0.75,0.53,burst*0.28),1)
	if motion.reduced_motion: return
	for i in range(18):
		var x := fmod(i*101.7+clock*(2+i%3),640)
		var y := 360-fmod(i*71.3+clock*(3+i%4),360)
		var alpha := 0.12+0.11*sin(clock+i)
		draw_rect(Rect2(x,y,1,2),Color(0.69,0.83,0.79,alpha))
