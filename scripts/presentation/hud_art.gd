extends Node2D
var sector

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(sector.combat):
		return
	for box in [Rect2(4,3,312,25),Rect2(4,151,312,26)]:
		draw_rect(box,Color(0.04,0.07,0.09,0.94))
		draw_rect(box,Color("#776a51"),false,0.5)
	if sector.has_method("journey_hint"):
		draw_rect(Rect2(4,42,312,27),Color(0.04,0.07,0.09,0.90))
		draw_rect(Rect2(4,42,312,27),Color("#776a51"),false,0.5)
	var combat = sector.combat
	for item in [[Vector2(12,22),88.0,combat.health/combat.settings.max_health,Color("#dcaa7e")], [Vector2(108,22),76.0,combat.energy/combat.settings.max_energy,Color("#7acdc8")]]:
		draw_rect(Rect2(item[0],Vector2(item[1],3)),Color("#293d45"))
		draw_rect(Rect2(item[0],Vector2(item[1]*item[2],3)),item[3])
	draw_string(ThemeDB.fallback_font,Vector2(196,25),"%d PV  /  %d RES" % [combat.health,combat.energy],HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#d9d4c3"))
