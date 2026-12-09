extends CanvasLayer
signal finished
var sector
var lines: Array=[]
var index: int=0
var elapsed: float=0
var active: bool=false
var veil: ColorRect
var title: Label
var text: Label
var hint: Label
var sound: AudioStreamPlayer

func _ready() -> void:
	layer=45; process_mode=Node.PROCESS_MODE_ALWAYS
	veil=ColorRect.new(); veil.size=Vector2(320,180); veil.color=Color("#100d13"); add_child(veil)
	title=Label.new(); title.position=Vector2(15,26); title.size=Vector2(290,24); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; title.add_theme_font_size_override("font_size",14); add_child(title)
	text=Label.new(); text.position=Vector2(20,62); text.size=Vector2(280,85); text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; text.add_theme_font_size_override("font_size",11); add_child(text)
	hint=Label.new(); hint.position=Vector2(15,155); hint.size=Vector2(290,20); hint.add_theme_font_size_override("font_size",8); add_child(hint)
	sound=AudioStreamPlayer.new(); sound.bus="SFX"; add_child(sound)
	sound.stream=preload("res://assets/audio/living/prologo.wav")
	visible=false

func start() -> bool:
	if active or sector.progress.blocked: return false
	var candidate: Dictionary=sector.progress.data.duplicate(true)
	candidate.missions["INTRO_PENDING"]=true
	if not sector.progress.commit(candidate): return false
	lines=JSON.parse_string(FileAccess.get_file_as_string("res://resources/living/story.json")).prologue
	index=0; active=true; visible=true; sector.dialogue_open=true; get_tree().paused=true
	sector.overlay.hide(); sound.play(); show_line()
	return true

func show_line() -> void:
	elapsed=0
	var line: Dictionary=lines[index]
	title.text=line.speaker
	text.text=line.text; text.visible_characters=0
	hint.text=preload("res://scripts/ui/input_bindings.gd").hint("F/Y: completar o avanzar · Esc/Menú: omitir")
	veil.color=Color("#1b1016") if index<2 else Color("#101b23")
	if index in [3,4]:
		veil.color=Color(.04,.08,.1,.4); sector.overlay.show()
	else: sector.overlay.hide()
	preload("res://scripts/living/voice.gd").speak(sector,line.speaker,line.text)

func _process(delta: float) -> void:
	if not active: return
	elapsed+=delta
	text.visible_characters=mini(text.text.length(),int(elapsed*32))
	var motion=preload("res://resources/motion_settings.tres")
	title.modulate.a=1 if motion.reduced_motion else minf(1,elapsed*2)
	if not motion.reduced_flashes and index<2: veil.color.r=.09+.025*sin(elapsed*1.4)
	if lines[index].get("hold",0)>0 and elapsed>float(lines[index].hold): advance()

func advance() -> void:
	if text.visible_characters<text.text.length(): elapsed=float(text.text.length())/32; text.visible_characters=-1; return
	index+=1
	if index>=lines.size(): complete()
	else: show_line()

func complete() -> bool:
	var candidate: Dictionary=sector.progress.data.duplicate(true)
	candidate.missions["INTRO_DONE"]=true; candidate.missions["INTRO_PENDING"]=false
	if not sector.progress.commit(candidate):
		index=mini(index,lines.size()-1)
		hint.text="No se guardó el prólogo. F o Esc: reintentar."
		return false
	active=false; visible=false; sound.stop(); sector.overlay.show(); sector.dialogue_open=false
	preload("res://scripts/living/voice.gd").stop()
	get_tree().paused=false; finished.emit()
	return true

func _input(event: InputEvent) -> void:
	if not active or event.is_echo(): return
	if event.is_action_pressed("pause_echo") or event.is_action_pressed("ui_cancel"): complete()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"): advance()
	else: return
	get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if active: preload("res://scripts/living/voice.gd").stop()
