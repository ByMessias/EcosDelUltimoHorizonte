extends "res://scripts/campaign_progress.gd"
const RULES = preload("res://scripts/ending_rules.gd")

static func empty_closure() -> Dictionary:
	return {"status":"playing","selected":"","seen":[],"snapshot":{}}

static func base_snapshot(source: Dictionary) -> Dictionary:
	var result := source.duplicate(true)
	result.erase("closure")
	return result

func _init(save_path: String) -> void:
	super(save_path)
	data.closure = empty_closure()

func load_or_start() -> bool:
	var loaded := super.load_or_start()
	if loaded and not data.has("closure"):
		var original: Dictionary = store.read_file(store.path)
		var original_path: String = store.path if not original.is_empty() else store.path+".bak"
		if not FileAccess.file_exists(store.path+".schema1"):
			if DirAccess.copy_absolute(ProjectSettings.globalize_path(original_path),ProjectSettings.globalize_path(store.path+".schema1"))!=OK:
				blocked=true
				return false
		var candidate := data.duplicate(true)
		candidate.closure = empty_closure()
		for flag in candidate.missions.keys():
			if str(flag).begins_with("E06_DEBUG_"): candidate.missions.erase(flag)
		if candidate.checkpoint=="S18_CP": candidate.checkpoint="S16_CP"
		if not commit(candidate): blocked=true; return false
	return loaded

func prepare_attempt() -> bool:
	if "MARA" not in data.bosses or not data.missions.get("DESCARGA_PROBADA",false): return false
	var candidate := data.duplicate(true)
	candidate.checkpoint="S16_CP"
	candidate.closure.status="playing"
	candidate.closure.selected=""
	candidate.closure.snapshot=base_snapshot(candidate)
	return commit(candidate)

func win_boss(id: String) -> bool:
	if id in data.bosses: return true
	var candidate := data.duplicate(true)
	if id=="MARA":
		candidate.missions["MARA_AUTORIZA"]=true
		candidate.missions["MARA_VIVA"]=true
	elif id=="HORIZONTE":
		if candidate.closure.snapshot.is_empty() or "MARA" not in candidate.bosses: return false
		candidate.missions["DEFENSAS_DESACTIVADAS"]=true
		candidate.closure.status="decision"
		candidate.checkpoint="S18_CP"
	else: return false
	candidate.bosses.append(id)
	return commit(candidate)

func choose(id: String) -> bool:
	if data.closure.status!="decision" or "HORIZONTE" not in data.bosses or id not in RULES.available(data): return false
	var candidate := data.duplicate(true)
	candidate.closure.status="epilogue"
	candidate.closure.selected=id
	if id not in candidate.closure.seen: candidate.closure.seen.append(id)
	return commit(candidate)

func return_to_s16() -> bool:
	if data.closure.snapshot.is_empty(): return false
	var candidate: Dictionary = data.closure.snapshot.duplicate(true)
	preload("res://scripts/living/economy.gd").preserve(data,candidate)
	candidate.closure=empty_closure()
	candidate.closure.seen=data.closure.seen.duplicate()
	candidate.closure.snapshot=data.closure.snapshot.duplicate(true)
	return commit(candidate)
