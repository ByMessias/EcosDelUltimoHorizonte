extends Control
## Plano esquemático; las conexiones se leen de las puertas del juego.
var campaign
var model: Dictionary
const POSITIONS := {"S01":Vector2(30,34),"S02":Vector2(102,34),"S03":Vector2(174,34),"S04":Vector2(246,34),"S05":Vector2(174,72),"S06":Vector2(390,34),"S07":Vector2(390,108),"S08":Vector2(318,108),"S09":Vector2(246,108),"S10":Vector2(174,108),"S11":Vector2(174,146),"S12":Vector2(30,108),"S13":Vector2(30,183),"S14":Vector2(102,183),"S15":Vector2(174,183),"S16":Vector2(246,183),"S17":Vector2(318,183),"S18":Vector2(390,183)}

static func snapshot(game) -> Dictionary:
	var visited: Dictionary={game.current_room:true,game.progress.data.checkpoint.trim_suffix("_CP"):true}
	for id in game.rooms:
		if game.progress.data.missions.get("VISITED_"+id,false): visited[id]=true
	var edges: Array=[]
	var seen: Dictionary={}
	for id in game.rooms:
		for point in game.rooms[id].points:
			var to: String=point.get("to","")
			if not game.rooms.has(to) or (not visited.has(id) and not visited.has(to)): continue
			var names: Array=[id,to]; names.sort()
			var key: String="-".join(names)
			if seen.has(key): continue
			seen[key]=true
			var open: bool=true
			var shortcut: bool=point.kind in ["map_shortcut","map_shortcut_return","shortcut","shortcut_return"]
			if shortcut: open=point.get("link_id","S06_TO_S01") in game.progress.data.shortcuts
			if point.has("requires"): open=open and game.permitted(point.requires)
			if point.kind=="branch": open=open and point.get("gate","") in game.progress.data.shortcuts
			if point.kind=="arena_door": open=open and game.centinel_defeated()
			edges.append({"from":id,"to":to,"open":open,"shortcut":shortcut})
	return {"visited":visited,"edges":edges,"current":game.current_room,"checkpoint":game.progress.data.checkpoint.trim_suffix("_CP")}

func _ready() -> void:
	custom_minimum_size=Vector2(440,215)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	model=snapshot(campaign)

func _draw() -> void:
	var font:=ThemeDB.fallback_font
	for edge in model.edges:
		var a: Vector2=POSITIONS[edge.from]+Vector2(18,0)
		var b: Vector2=POSITIONS[edge.to]+Vector2(18,0)
		var color:=Color("#487d7a") if edge.open else Color("#a18364")
		if edge.shortcut: draw_dashed_line(a+Vector2(0,-14),b+Vector2(0,-14),color,1,4)
		else: draw_line(a,b,color,2)
		if not edge.open: draw_string(font,(a+b)/2+Vector2(-3,-2),"×",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f2cc88"))
	var visible_rooms: Dictionary=model.visited.duplicate()
	for edge in model.edges: visible_rooms[edge.from]=true; visible_rooms[edge.to]=true
	for id in visible_rooms:
		var at: Vector2=POSITIONS[id]
		var known: bool=model.visited.has(id)
		draw_style_box(make_box(Color("#163b40") if known else Color("#17212b")),Rect2(at-Vector2(4,12),Vector2(47,25)))
		draw_string(font,at+Vector2(0,4),id if known else "???",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#def5ed") if known else Color("#789097"))
		if id==model.current: draw_rect(Rect2(at-Vector2(5,13),Vector2(49,27)),Color("#8af0da"),false,2)
		if id==model.checkpoint: draw_string(font,at+Vector2(9,25),"◆",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#e4c484"))

func make_box(color: Color) -> StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=color
	box.border_color=Color("#3a5d67")
	box.set_border_width_all(1)
	return box
