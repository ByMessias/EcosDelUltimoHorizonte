extends SceneTree
## Preparación determinista de atlas: no modifica las fuentes del equipo.
var source: String = "C:/Users/ByMessias/Downloads/ecos-prueba-1"
var manifest := {"version":"arte-v02", "sources":[], "actors":{}, "families":{}}
const OUT := "res://assets/game/"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		source = args[0]
	DirAccess.make_dir_recursive_absolute(OUT)
	actor("nero", "Assets/Player/Nero/Nero_Animaciones_8x9_8frames_Corregido.png",768,9,192,96,160,
		{"idle":0,"walk":1,"run":2,"jump":3,"dash":4,"crouch":5,"attack":6,"hurt":7,"die":8})
	actor("vigia", "Assets/Enemigos/Vigia_de_Ceniza_8x5.png",192,5,128,72,112,
		{"idle":0,"walk":1,"attack":2,"hurt":3,"die":4})
	actor("ladron", "Assets/Enemigos/Ladron_de_Resonancia_8x5.png",192,5,128,72,112,
		{"idle":0,"walk":1,"attack":2,"hurt":3,"die":4})
	var families := [
		["refugio","Mundo_01_Refugio_de_Ceniza","Mundo_1_Refugio_de_Ceniza","Refugio_Tileset_128.png"],
		["galerias","Mundo_02_Galerias_Hundidas","Mundo_2_Galerias_Hundidas","Galerias_Hundidas_Tileset_128.png"],
		["asteria","Mundo_07_Ciudad_Original","Mundo_7_Ciudad_Original","Ciudad_Original_Tileset_128.png"]]
	for family in families:
		prepare("Assets/Fondos_Mundos_Asteria/%s/Fondo_Lejano.png" % family[1],family[0]+"_background",Vector2i(1280,720))
		prepare("Assets/World/%s/Terreno/%s" % [family[2],family[3]],family[0]+"_tiles",Vector2i.ZERO)
		manifest.families[family[0]] = {"background":family[0]+"_background.png","tiles":family[0]+"_tiles.png"}
	for name in ["Caseta","Capsula_Abierta","Escombros","Columna","Barril","Banco_de_Trabajo","Puerta_Cerrada","Arco","Tuberia","Cajas"]:
		prop("Assets/World/Mundo_1_Refugio_de_Ceniza/Objetos/%s.png" % name,name.to_lower())
	for name in ["Plataforma_Presente","Plataforma_Recordada","Mecanismo_Presente","Mecanismo_Recordado","Puerta_Presente","Puerta_Recordada"]:
		prop("Assets/World/Mundo_2_Galerias_Hundidas/Objetos/%s.png" % name,name.to_lower())
	var npc := Image.load_from_file(ProjectSettings.globalize_path(OUT+"npc_source_v01.png"))
	for i in range(4):
		var column := npc.get_region(Rect2i(i*npc.get_width()/4,0,npc.get_width()/4,npc.get_height()))
		var cropped := column.get_region(column.get_used_rect())
		cropped.resize(maxi(1,roundi(cropped.get_width()*128.0/cropped.get_height())),128,Image.INTERPOLATE_LANCZOS)
		cropped.save_png(OUT + ["orun","lyra","veya","mara"][i]+".png")
	var equipment := Image.load_from_file(ProjectSettings.globalize_path(OUT+"equipment_source_v01.png"))
	for i in range(2):
		var column := equipment.get_region(Rect2i(i*equipment.get_width()/2,0,equipment.get_width()/2,equipment.get_height()))
		var cropped := column.get_region(column.get_used_rect())
		cropped.resize(maxi(1,roundi(cropped.get_width()*128.0/cropped.get_height())),128,Image.INTERPOLATE_LANCZOS)
		cropped.save_png(OUT + ["guardian_shield","devorador_tank"][i]+".png")
	manifest.generated = {"method":"built-in imagegen","prompts":"assets/game/PROCEDENCIA.md","npc_source_sha256":FileAccess.get_sha256(OUT+"npc_source_v01.png"),"equipment_source_sha256":FileAccess.get_sha256(OUT+"equipment_source_v01.png")}
	var file := FileAccess.open("res://resources/team_art_manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest,"\t"))
	print("TEAM_ART_BUILD_OK: ",manifest.sources.size()," fuentes; atlas normalizados y tres familias")
	quit()

func read_source(relative: String) -> Image:
	var path := source.path_join(relative)
	var image := Image.load_from_file(path)
	assert(not image.is_empty(),"Fuente ilegible: "+relative)
	manifest.sources.append({"path":relative,"sha256":FileAccess.get_sha256(path),"size":[image.get_width(),image.get_height()]})
	image.convert(Image.FORMAT_RGBA8)
	return image

func actor(id: String, relative: String, cell: int, rows: int, target: int, body_height: int, baseline: int, names: Dictionary) -> void:
	var source_image := read_source(relative)
	var atlas := Image.create(target*8,target*rows,false,Image.FORMAT_RGBA8)
	atlas.fill(Color.TRANSPARENT)
	var idle_box := source_image.get_region(Rect2i(0,0,cell,cell)).get_used_rect()
	var ratio := float(body_height)/idle_box.size.y
	var frame_boxes: Array = []
	for row in range(rows):
		for frame in range(8):
			var frame_image := source_image.get_region(Rect2i(frame*cell,row*cell,cell,cell))
			var box := frame_image.get_used_rect()
			var cut := frame_image.get_region(box)
			cut.resize(maxi(1,roundi(box.size.x*ratio)),maxi(1,roundi(box.size.y*ratio)),Image.INTERPOLATE_LANCZOS)
			var at := Vector2i(target/2+roundi((box.position.x-cell/2.0)*ratio),baseline-cut.get_height())
			assert(at.x>=0 and at.y>=0 and at.x+cut.get_width()<=target and baseline<=target,"Frame fuera de lienzo: "+id)
			atlas.blit_rect(cut,Rect2i(Vector2i.ZERO,cut.get_size()),Vector2i(frame*target,row*target)+at)
			frame_boxes.append([at.x,at.y,cut.get_width(),cut.get_height()])
	atlas.save_png(OUT+id+".png")
	manifest.actors[id]={"cell":target,"baseline":baseline,"frames":8,"rows":names,"bounds":frame_boxes}

func prepare(relative: String, id: String, size: Vector2i) -> void:
	var image := read_source(relative)
	if size != Vector2i.ZERO:
		image.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
	image.save_png(OUT+id+".png")

func prop(relative: String, id: String) -> void:
	var image := read_source(relative)
	image = image.get_region(image.get_used_rect())
	var ratio := minf(1.0,256.0/maxi(image.get_width(),image.get_height()))
	image.resize(maxi(1,roundi(image.get_width()*ratio)),maxi(1,roundi(image.get_height()*ratio)),Image.INTERPOLATE_LANCZOS)
	image.save_png(OUT+id+".png")
