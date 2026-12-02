extends Node2D
## Visor de recursos: sin campaña ni acciones de combate.
var page: int = 0
var clock: float = 0.0
var textures: Dictionary = {}
var definitions: Dictionary
var future_bosses: Node2D

func _ready() -> void:
	definitions = JSON.parse_string(FileAccess.get_file_as_string("res://resources/team_art_manifest.json"))
	for id in ["nero","vigia","ladron","orun","lyra","veya","mara","refugio_background","galerias_background","asteria_background","ending_archivo","ending_olvido","ending_transformacion"]:
		textures[id] = load("res://assets/game/%s.png" % id)
	future_bosses = preload("res://scenes/art_review/jefes_visuales.tscn").instantiate()
	add_child(future_bosses)
	future_bosses.visible = false
	if "--gallery-capture" in OS.get_cmdline_user_args():
		for i in range(7):
			page = i
			future_bosses.visible = page==3
			queue_redraw()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://docs/evidencias/ARTE_V02_galeria_%s.png" % i)
		get_tree().quit()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_TAB:
		page = (page+1)%7

func _process(delta: float) -> void:
	clock += delta
	future_bosses.visible = page==3
	queue_redraw()

func text(at: Vector2, value: String, color := Color("#d9d4c3"), size: int = 8) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func sprite(id: String, state: String, at: Vector2, height: float) -> void:
	var definition: Dictionary = definitions.actors[id]
	var cell: int = definition.cell
	var ratio := height/(96.0 if id=="nero" else 72.0)
	draw_set_transform(at,0,Vector2(ratio,ratio))
	var row: int = definition.rows[state]
	var frame := int(clock*8)%8
	draw_texture_rect_region(textures[id],Rect2(-cell/2.0,-float(definition.baseline),cell,cell),Rect2(frame*cell,row*cell,cell,cell))
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	draw_rect(Rect2(0,0,320,180),Color("#101b23"))
	text(Vector2(8,13),["NERO / FILAS DEL ATLAS","REPARTO / FIGURAS ESTÁTICAS","FAMILIAS Y ENEMIGOS","JEFES / PRESENTACIÓN PARA E09","EPÍLOGOS / COMPOSICIONES PARA E10","INTERFAZ / TEMA PARA E11","ENEMIGOS / VARIANTES PARA E08"][page],Color("#d6b783"),9)
	draw_line(Vector2(8,18),Vector2(312,18),Color("#776a51"),1)
	if page == 0:
		var names := ["idle","walk","run","jump","dash","crouch","attack","hurt","die"]
		for i in range(9):
			var at := Vector2(53+(i%3)*106,55+(i/3)*47)
			draw_line(at+Vector2(-30,0),at+Vector2(30,0),Color("#29434a"),1)
			sprite("nero",names[i],at,30)
			text(at+Vector2(-25,10),names[i]+(" *" if names[i] in ["walk","crouch"] else ""))
		text(Vector2(8,168),"* Filas conservadas; no añaden acciones a V8.",Color("#91a29a"),7)
	elif page == 1:
		var names := ["orun","lyra","veya","mara"]
		for i in range(4):
			var texture: Texture2D = textures[names[i]]
			var width := 78.0*texture.get_width()/texture.get_height()
			draw_texture_rect(texture,Rect2(40+i*80-width/2,42,width,78),false)
			text(Vector2(18+i*80,134),names[i].to_upper())
		text(Vector2(8,153),"Veya y Mara: animación e interacción futuras.",Color("#91a29a"),7)
	elif page == 2:
		var names := ["refugio","galerias","asteria"]
		for i in range(3):
			draw_texture_rect(textures[names[i]+"_background"],Rect2(8+i*104,27,96,54),false)
			text(Vector2(8+i*104,91),names[i])
		sprite("ladron","attack",Vector2(70,140),30)
		sprite("vigia","attack",Vector2(235,140),38)
		text(Vector2(26,153),"Acechador / atlas Ladrón",Color("#91a29a"),7)
		text(Vector2(181,153),"Centinela / atlas Vigía",Color("#91a29a"),7)
	elif page == 3:
		text(Vector2(24,145),"Mara / fase 1",Color("#91a29a"),7)
		text(Vector2(107,145),"fase 2",Color("#91a29a"),7)
		text(Vector2(219,145),"Horizonte",Color("#91a29a"),7)
		text(Vector2(8,160),"Sondas, núcleo y avisos; sin combate implementado.",Color("#91a29a"),7)
	elif page == 4:
		var endings := ["archivo","olvido","transformacion"]
		for i in range(3):
			draw_texture_rect(textures["ending_"+endings[i]],Rect2(8+i*104,40,96,54),false)
			text(Vector2(8+i*104,109),endings[i])
		text(Vector2(8,141),"Composiciones sin texto ni lógica de elección.",Color("#91a29a"),7)
		text(Vector2(8,155),"E10 leerá el progreso y seleccionará una imagen.",Color("#91a29a"),7)
	elif page == 5:
		var theme: Theme = preload("res://resources/game_theme.tres")
		draw_style_box(theme.get_stylebox("panel","Panel"),Rect2(68,30,184,128))
		for i in range(3):
			var box := Rect2(88,46+i*31,144,24)
			draw_style_box(theme.get_stylebox("hover" if i==1 else "normal","Button"),box)
			if i==1:
				draw_style_box(theme.get_stylebox("focus","Button"),box)
			text(box.position+Vector2(15,15),["Continuar","Nueva partida","Opciones"][i])
		text(Vector2(8,167),"Vista de estilo; los botones aquí no ejecutan acciones.",Color("#91a29a"),7)
	elif page == 6:
		sprite("vigia","walk",Vector2(86,119),36)
		sprite("ladron","walk",Vector2(235,119),32)
		preload("res://scripts/presentation/enemy_accents.gd").draw(self,"guardian",Vector2(86,119),1)
		preload("res://scripts/presentation/enemy_accents.gd").draw(self,"devorador",Vector2(235,119),1)
		draw_line(Vector2(240,102),Vector2(283,113),Color("#83d6d5"),1)
		text(Vector2(49,140),"Guardián")
		text(Vector2(207,140),"Devorador")
		text(Vector2(8,158),"Guardián y Devorador integrados en E08.",Color("#91a29a"),7)
	text(Vector2(8,178),"TAB: siguiente página · Galería sin guardado",Color("#7acdc8"),7)
