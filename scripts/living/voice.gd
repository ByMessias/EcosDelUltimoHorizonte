extends RefCounted
## Síntesis del sistema, sin servicios externos ni imitación de personas.
static func voices() -> PackedStringArray:
	if DisplayServer.get_name()=="headless": return PackedStringArray()
	return DisplayServer.tts_get_voices_for_language("es")

static func speak(sector, speaker: String, text: String) -> bool:
	if sector.game_menu==null: return false
	var values: Dictionary=sector.game_menu.preferences.values
	if not values.get("voice",true): return false
	var available:=voices()
	if available.is_empty(): return false
	var pitch: float={"Nero":.95,"Orun":.8,"Lyra":1.12,"Veya":1.05,"Mara":.9,"Máquina":.75}.get(speaker,1.0)
	var volume:=int(100*float(values.master)*float(values.get("voice_volume",.8)))
	var selected: int=1 if available.size()>1 and speaker in ["Nero","Orun","Máquina","Terminal"] else 0
	DisplayServer.tts_speak(text,available[selected],volume,pitch,.95,0,true)
	return true

static func stop() -> void:
	if DisplayServer.get_name()!="headless": DisplayServer.tts_stop()
