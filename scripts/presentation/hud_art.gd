extends Node2D
var sector

func _process(_delta: float) -> void: queue_redraw()

func _draw() -> void:
	if not is_instance_valid(sector.combat): return
	var combat=sector.combat
	draw_rect(Rect2(5,5,99,22),Color(.025,.045,.055,.58))
	for entry in [[8.0,"PV",combat.health,combat.settings.max_health,Color("#dcaa7e")],[16.0,"RES",combat.energy,combat.settings.max_energy,Color("#7acdc8")]]:
		var y: float=entry[0]
		draw_string(ThemeDB.fallback_font,Vector2(8,y+4),entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,5,Color(.8,.85,.85))
		draw_rect(Rect2(23,y,54,2.5),Color("#283b40"))
		draw_rect(Rect2(23,y,54*clampf(float(entry[2])/float(entry[3]),0,1),2.5),entry[4])
		draw_string(ThemeDB.fallback_font,Vector2(82,y+4),str(int(entry[2])),HORIZONTAL_ALIGNMENT_LEFT,-1,5,Color(.85,.88,.86))
	var overlay=sector.overlay
	if overlay.prompt.visible:
		var height: float=21 if overlay.notice_left>0 else 12
		draw_rect(Rect2(overlay.prompt.position-Vector2(4,1),Vector2(268,height)),Color(.025,.045,.055,.72))
