extends Node2D
## Decoración derivada de los datos de sala. No crea colisiones ni progreso.
var room
var family: String
var background: Texture2D
var tiles: Texture2D
var textures: Dictionary = {}
var clock: float = 0.0
var motion = preload("res://resources/motion_settings.tres")
var parallax=preload("res://scripts/living/parallax_backdrop.gd").new()

func _ready() -> void:
	name = "RoomArt"
	room = get_parent()
	var number := int(room.room_id.substr(1))
	family = "refugio" if number<=6 else ("galerias" if number<=12 else "asteria")
	background = load("res://assets/game/%s_background.png" % family)
	parallax.configure(family)
	tiles = load("res://assets/game/%s_tiles.png" % family)
	for id in ["caseta","capsula_abierta","escombros","columna","barril","banco_de_trabajo","puerta_cerrada","arco","tuberia","cajas","mecanismo_presente","puerta_presente","orun","lyra","veya","mara"]:
		textures[id] = load("res://assets/game/%s.png" % id)

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func prop(id: String, at: Vector2, height: float, tint: Color = Color.WHITE) -> void:
	var texture: Texture2D = textures[id]
	var width := height*texture.get_width()/texture.get_height()
	if id in ["orun", "lyra", "veya", "mara"] and not motion.reduced_motion:
		# Una figura recortada permite respiración y balanceo, no un ciclo corporal nuevo.
		var phase := clock * 2 + at.x * 0.03
		draw_set_transform(at, sin(phase * 0.55) * 0.007 * motion.intensity,
			Vector2(1, 1 + sin(phase) * 0.012 * motion.intensity))
		draw_texture_rect(texture, Rect2(-width/2, -height, width, height), false, tint)
		draw_set_transform(Vector2.ZERO)
		return
	draw_texture_rect(texture,Rect2(at-Vector2(width/2,height),Vector2(width,height)),false,tint)

func _draw() -> void:
	if background == null:
		return
	var data: Dictionary = room.data
	draw_rect(Rect2(0,-120,data.width,400),Color("#16212a"))
	var camera = room.sector.player.get_node("Camera2D")
	var cx: float = camera.get_screen_center_position().x
	parallax.draw(self,cx,float(data.width)/2,motion.reduced_motion)
	# Arquitectura de profundidad: piezas sin colisión con contraste reducido.
	for x in range(100,int(data.width)-30,160):
		prop("columna",Vector2(x,144),86,Color(0.45,0.53,0.57,0.65))
		prop("tuberia",Vector2(x+32,153),26,Color(0.65,0.7,0.7,0.7))
	for values in data.solids:
		terrain(Rect2(values[0],values[1],values[2],values[3]))
	for entry in data.get("persistent_solids",[]):
		if room.sector.progress.data.missions.get(entry.flag,false):
			var box: Array = entry.box
			terrain(Rect2(box[0],box[1],box[2],box[3]))
	for target in data.points:
		var at := Vector2(target.at[0],target.at[1])
		match target.kind:
			"checkpoint":
				prop("capsula_abierta",at+Vector2(-13,0),26)
				draw_circle(at+Vector2(-13,-13),2,Color("#8ae0ce"))
			"talk":
				var id: String = str(target.id).to_lower()
				if not textures.has(id):
					id = "veya" if family=="galerias" else "orun"
				if id == "orun":
					prop("banco_de_trabajo",at+Vector2(15,0),16)
				prop(id,at,25 if id=="orun" else 27)
			"archive", "record":
				if (target.kind=="archive" and "S02_FIRST_ARCHIVE" in room.sector.progress.data.items) or (target.kind=="record" and "S05_ORUN_RECORD" in room.sector.progress.data.items):
					continue
				prop("mecanismo_presente",at,15)
				draw_rect(Rect2(at+Vector2(-2,-16),Vector2(4,3)),Color("#e6c98a"))
			"anchor_pickup", "bridge_console", "anchor_port", "testimony":
				if target.kind=="testimony" and "S11_TESTIMONY" in room.sector.progress.data.items:
					continue
				prop("mecanismo_presente",at,24)
				draw_circle(at+Vector2(0,-17),2,Color("#91e5e0"))
			"origin", "recap":
				prop("banco_de_trabajo",at,19)
				prop("mecanismo_presente",at+Vector2(0,-15),15)
				draw_rect(Rect2(at+Vector2(-7,-28),Vector2(14,8)),Color("#142a33"))
				for line in range(3): draw_line(at+Vector2(-5,-26+line*2),at+Vector2(4-line,-26+line*2),Color("#b7e9e2"),1)
			"discharge":
				prop("mecanismo_presente",at,32)
				var complete: bool=room.sector.progress.data.missions.get("DESCARGA_PROBADA",false)
				var color:=Color("#8ae0ce") if complete else Color("#e6bd7c")
				draw_line(at+Vector2(-15,-8),at+Vector2(15,-8),color,2)
				draw_arc(at+Vector2(0,-22),9,0,TAU,24,color,1)
				draw_string(ThemeDB.fallback_font,at+Vector2(-12,-36),"LISTO" if complete else "ENSAYO",HORIZONTAL_ALIGNMENT_LEFT,-1,6,color)
			"mara_after":
				# La figura pertenece al jefe real, que permanece en la arena al rendirse.
				if "MARA" in room.sector.progress.data.bosses:
					draw_string(ThemeDB.fallback_font,at+Vector2(-14,-43),"Mara",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#c6ded6"))
			"closure":
				prop("mecanismo_presente",at,45)
				draw_arc(at+Vector2(0,-28),23,0,TAU,48,Color("#8ae0ce"),1)
				draw_line(at+Vector2(-38,-2),at+Vector2(38,-2),Color("#c0ac7e"),2)
				for x in [-28,0,28]: draw_rect(Rect2(at+Vector2(x-2,-6),Vector2(4,4)),Color("#c0ac7e"))
			"debug_marker":
				if target.id == "E06_DEBUG_VEYA":
					prop("veya",at,27)
				elif target.id == "E06_DEBUG_MARA":
					prop("mara",at,30)
				else:
					prop("mecanismo_presente",at,24,Color(0.8,0.65,0.85))
				draw_string(ThemeDB.fallback_font,at+Vector2(-17,-29),"PRUEBA",HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#edc9ef"))
			_:
				if target.kind in ["door","map_shortcut_return","shortcut_return"]:
					draw_door(target,at)
				else:
					prop("puerta_presente" if family!="refugio" else "puerta_cerrada",at,34)
					draw_rect(Rect2(at+Vector2(-2,-29),Vector2(4,2)),Color("#c6c7b4"))
		# El nombre del NPC y la dirección se muestran solo cerca del actor.
		if room.sector.nearest_point().get("id","")==target.id and target.kind not in ["door","map_shortcut_return","shortcut_return"]:
			draw_string(ThemeDB.fallback_font,at+Vector2(-14,-39),target.get("world_label",target.label),HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#e2ded0"))

func draw_door(target: Dictionary, at: Vector2) -> void:
	var unlocked: bool=not target.has("requires") or room.sector.permitted(target.requires)
	if target.has("link_id"): unlocked=target.link_id in room.sector.progress.data.shortcuts
	var color:=Color("#8ae0ce") if unlocked else Color("#d6a071")
	prop("arco",at,49,Color(.8,.85,.9))
	prop("puerta_presente" if unlocked else "puerta_cerrada",at,37)
	var near: bool=room.sector.player.position.distance_to(at)<42
	var glow: float=.35 if motion.reduced_motion else .32+.1*sin(clock*2)
	draw_rect(Rect2(at+Vector2(-9,-33),Vector2(18,32)),Color(color.r,color.g,color.b,glow if near else .12))
	draw_line(at+Vector2(-10,-1),at+Vector2(10,-1),color,2)
	if near:
		var name: String=room.sector.rooms.get(target.get("to",""),{}).get("name",target.label)
		draw_string(ThemeDB.fallback_font,at+Vector2(-23,-52),name,HORIZONTAL_ALIGNMENT_LEFT,-1,7,color)

func terrain(box: Rect2) -> void:
	draw_rect(box,Color("#302a27"))
	for y in range(int(box.position.y),int(box.end.y),16):
		for x in range(int(box.position.x),int(box.end.x),16):
			var size := Vector2(minf(16,box.end.x-x),minf(16,box.end.y-y))
			var row := 0 if y==int(box.position.y) else 1
			var column := 1+(int(x/16.0)%2)
			var source := Rect2(column*128,row*128,size.x*8,size.y*8)
			draw_texture_rect_region(tiles,Rect2(Vector2(x,y),size),source)
	draw_line(box.position,Vector2(box.end.x,box.position.y),Color("#b6b6a3"),1)
