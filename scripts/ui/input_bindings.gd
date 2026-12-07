extends RefCounted
## Solo cambia acciones jugables. La navegación de interfaz conserva una salida segura.
const ACTIONS := {"move_left":"Izquierda","move_right":"Derecha","jump":"Saltar","dodge":"Esquivar","attack":"Atacar","interact":"Interactuar","heal":"Curar","echo":"Eco / Ancla","anchor_mode":"Modo Ancla","journal":"Diario","world_map":"Mapa","pause_echo":"Pausa","continue_game":"Cargar checkpoint"}
var path: String
var error: String = ""
var overrides: Dictionary = {}
var repair_notice: String = ""

func _init(filename: String) -> void:
	path=filename
	var config:=ConfigFile.new()
	if config.load(path)==OK:
		for action in ACTIONS:
			for group in ["key","pad"]:
				var value=config.get_value(action,group,{})
				if value is Dictionary and decode(value)!=null and group_of(decode(value))==group and not encode(decode(value)).is_empty():
					overrides[action+"/"+group]=value
	apply()
	repair_conflicts()

func repair_conflicts() -> void:
	# También protege perfiles guardados por versiones anteriores que no incluían C.
	var repaired: bool=false
	while true:
		var conflict: String=""
		for id in overrides:
			var pair: PackedStringArray=str(id).split("/")
			for action in ACTIONS:
				if action==pair[0]: continue
				for event in InputMap.action_get_events(action):
					if group_of(event)==pair[1] and encode(event)==overrides[id]: conflict=id; break
				if not conflict.is_empty(): break
			if not conflict.is_empty(): break
		if conflict.is_empty(): break
		overrides.erase(conflict)
		repaired=true
		apply()
	if repaired: repair_notice="Había asignaciones duplicadas. Se restauraron las acciones afectadas; revisa los controles antes de jugar."

static func group_of(event: InputEvent) -> String:
	return "pad" if event is InputEventJoypadButton or event is InputEventJoypadMotion else "key"

static func encode(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		var code: int=event.physical_keycode if event.physical_keycode else event.keycode
		if code in [0,KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_F8] or event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return {}
		return {"kind":"key","code":code}
	if event is InputEventMouseButton and event.button_index in [1,2,3]: return {"kind":"mouse","code":event.button_index}
	if event is InputEventJoypadButton: return {"kind":"button","code":event.button_index}
	if event is InputEventJoypadMotion and absf(event.axis_value)>=0.75: return {"kind":"axis","code":event.axis,"sign":int(signf(event.axis_value))}
	return {}

static func decode(value: Dictionary) -> InputEvent:
	if not value.get("code") is int: return null
	var code: int=value.code
	var event: InputEvent
	match value.get("kind",""):
		"key":
			if code<=0: return null
			event=InputEventKey.new(); event.physical_keycode=code
		"mouse":
			if code not in [1,2,3]: return null
			event=InputEventMouseButton.new(); event.button_index=code
		"button":
			if code<0 or code>=JOY_BUTTON_MAX: return null
			event=InputEventJoypadButton.new(); event.button_index=code
		"axis":
			if code<0 or code>=JOY_AXIS_MAX or value.get("sign",0) not in [-1,1]: return null
			event=InputEventJoypadMotion.new(); event.axis=code; event.axis_value=value.sign
		_: return null
	event.device=-1
	return event

func apply() -> void:
	for action in ACTIONS:
		if not InputMap.has_action(action): InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var defaults: Dictionary=ProjectSettings.get_setting("input/"+action,{"events":[]})
		for group in ["key","pad"]:
			var custom: Dictionary=overrides.get(action+"/"+group,{})
			if not custom.is_empty(): InputMap.action_add_event(action,decode(custom))
			else:
				for event in defaults.events:
					if group_of(event)==group: InputMap.action_add_event(action,event)

func persist(next: Dictionary) -> bool:
	var config:=ConfigFile.new()
	for id in next:
		var pair: PackedStringArray=id.split("/")
		config.set_value(pair[0],pair[1],next[id])
	if not preload("res://scripts/ui/menu_preferences.gd").new(path).save_config(config,path):
		error="No se pudieron guardar los controles. Se conserva la asignación anterior."
		return false
	overrides=next
	apply()
	error=""
	repair_notice=""
	return true

func rebind(action: String, event: InputEvent) -> bool:
	if not ACTIONS.has(action): return false
	var value:=encode(event)
	if value.is_empty(): error="Entrada reservada o no compatible. Esc cancela."; return false
	var group:=group_of(event)
	for other in ACTIONS:
		if other==action: continue
		for assigned in InputMap.action_get_events(other):
			if group_of(assigned)==group and encode(assigned)==value:
				error="Ya se usa en «%s». Elige otra entrada." % ACTIONS[other]
				return false
	var next:=overrides.duplicate(true)
	next[action+"/"+group]=value
	return persist(next)

func reset() -> bool:
	return persist({})

static func label(action: String, group: String = "key") -> String:
	for event in InputMap.action_get_events(action):
		if group_of(event)!=group: continue
		if event is InputEventKey:
			var text:=OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
			return {"Space":"Espacio","Shift":"Mayús","Escape":"Esc"}.get(text,text)
		if event is InputEventMouseButton: return ["","Clic izquierdo","Clic derecho","Clic central"][event.button_index]
		if event is InputEventJoypadButton: return {0:"A",1:"B",2:"X",3:"Y",4:"Vista",6:"Menú",9:"LB",10:"RB",11:"↑",12:"↓"}.get(event.button_index,"Botón %d" % event.button_index)
		if event is InputEventJoypadMotion:
			if event.axis==JOY_AXIS_TRIGGER_LEFT: return "LT"
			if event.axis==JOY_AXIS_TRIGGER_RIGHT: return "RT"
			return "Palanca "+str(event.axis)+(" −" if event.axis_value<0 else " +")
	return "—"

static func hint(text: String) -> String:
	for pair in [["Tab/Vista","world_map",""],["A/D","move_left","move_right"],["Espacio/A","jump",""],["F/Y","interact",""],["E/LT","echo",""],["G/↑","anchor_mode",""],["J/↓","journal",""]]:
		var replacement:=label(pair[1])+"/"+label(pair[1],"pad") if pair[2]=="" else label(pair[1])+"/"+label(pair[2])
		text=text.replace(pair[0],replacement)
	return text
