extends RefCounted
const DEFAULTS := {"master":0.8,"music":0.65,"sfx":0.8,"voice":true,"voice_volume":0.8,"fullscreen":false,"reduced_motion":false,"reduced_flashes":false,"assist":false}
var path: String
var anchor_path: String
var values: Dictionary = DEFAULTS.duplicate()
var error: String = ""

func _init(filename: String = "user://menu_settings.cfg", anchor_filename: String = "user://anchor_options.cfg") -> void:
	path=filename
	anchor_path=anchor_filename
	var config := ConfigFile.new()
	if config.load(path)==OK:
		for key in DEFAULTS:
			var value = config.get_value("preferences",key,DEFAULTS[key])
			if key in ["master","music","sfx","voice_volume"]:
				if value is float or value is int: values[key]=clampf(float(value),0,1)
			elif value is bool: values[key]=value

func save_config(config: ConfigFile, filename: String) -> bool:
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(filename.get_base_dir()))!=OK: return false
	if config.save(filename+".tmp")!=OK: return false
	var check := ConfigFile.new()
	if check.load(filename+".tmp")!=OK: return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(filename+".tmp"),ProjectSettings.globalize_path(filename))==OK

func change(key: String, value: Variant) -> bool:
	if not DEFAULTS.has(key): return false
	var next := values.duplicate()
	if key in ["master","music","sfx","voice_volume"]: next[key]=clampf(float(value),0,1)
	else: next[key]=bool(value)
	var config := ConfigFile.new()
	for field in next: config.set_value("preferences",field,next[field])
	if not save_config(config,path):
		error="No se pudieron guardar las opciones."
		return false
	values=next
	error=""
	if key in ["voice","voice_volume","master"]: preload("res://scripts/living/voice.gd").stop()
	apply()
	return true

func anchor_toggle() -> bool:
	var config := ConfigFile.new()
	return bool(config.get_value("controls","anchor_toggle",false)) if config.load(anchor_path)==OK else false

func set_anchor_toggle(toggle: bool) -> bool:
	var config := ConfigFile.new()
	if FileAccess.file_exists(anchor_path) and config.load(anchor_path)!=OK: return false
	config.set_value("controls","anchor_toggle",toggle)
	return save_config(config,anchor_path)

func apply(combat: Node = null) -> void:
	for bus in ["Music","SFX"]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	for pair in [["Master","master"],["Music","music"],["SFX","sfx"]]:
		var index := AudioServer.get_bus_index(pair[0])
		var volume: float=values[pair[1]]
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(0.0001,volume)))
		AudioServer.set_bus_mute(index,volume<=0)
	var motion=preload("res://resources/motion_settings.tres")
	motion.reduced_motion=values.reduced_motion
	motion.reduced_flashes=values.reduced_flashes
	if DisplayServer.get_name()!="headless":
		var window_mode:=DisplayServer.window_get_mode()
		if values.fullscreen and window_mode not in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not values.fullscreen and window_mode in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if combat!=null: combat.incoming_damage_scale=0.5 if values.assist else 1.0
