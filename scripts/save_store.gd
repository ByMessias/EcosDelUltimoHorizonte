extends RefCounted

const SCHEMA = 1
const CHECKPOINTS = ["E04_CP_START", "E04_CP_MIDDLE", "S01_CP", "S06_CP", "S07_CP", "S12_CP", "S16_CP", "S18_CP"]
var path: String
var message: String = ""
var recovered: bool = false

func _init(save_path: String) -> void:
	path = save_path

static func initial() -> Dictionary:
	return {"checkpoint": "E04_CP_START", "items": [], "shortcuts": [], "bosses": [], "missions": {}}

static func valid_ids(value: Variant) -> bool:
	if not value is Array:
		return false
	var seen := {}
	for id in value:
		if not id is String or id.is_empty() or seen.has(id):
			return false
		seen[id] = true
	return true

static func valid_payload(data: Variant) -> bool:
	if not data is Dictionary or data.size() not in [5,6]:
		return false
	if data.size() == 6:
		if not data.has("closure") or not valid_closure(data.closure):
			return false
		var base: Dictionary = data.duplicate(true)
		base.erase("closure")
		if not valid_payload(base):
			return false
		if data.closure.status != "playing" and (data.checkpoint != "S18_CP" or "HORIZONTE" not in data.bosses):
			return false
		return true
	if not data.has_all(["checkpoint","items","shortcuts","bosses","missions"]):
		return false
	if not data.get("checkpoint") in CHECKPOINTS:
		return false
	for key in ["items", "shortcuts", "bosses"]:
		if not valid_ids(data.get(key)):
			return false
	if not data.get("missions") is Dictionary:
		return false
	for id in data.missions:
		if not id is String or id.is_empty() or not data.missions[id] is bool:
			return false
	return true

static func valid_closure(value: Variant) -> bool:
	if not value is Dictionary or value.size()!=4 or not value.has_all(["status","selected","seen","snapshot"]):
		return false
	if value.status not in ["playing","decision","epilogue"] or not valid_ids(value.seen):
		return false
	for id in value.seen:
		if id not in ["ARCHIVO","OLVIDO","TRANSFORMACION"]: return false
	if not value.snapshot is Dictionary: return false
	if not value.snapshot.is_empty():
		if value.snapshot.size()!=5 or not valid_payload(value.snapshot) or value.snapshot.checkpoint!="S16_CP" or "HORIZONTE" in value.snapshot.bosses:
			return false
	if value.status != "playing" and value.snapshot.is_empty(): return false
	if value.status == "epilogue":
		return value.selected in value.seen and value.selected in ["ARCHIVO","OLVIDO","TRANSFORMACION"]
	return value.selected == ""

func read_file(filename: String) -> Dictionary:
	if not FileAccess.file_exists(filename):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(filename)) != OK:
		return {}
	var envelope = json.data
	if not envelope is Dictionary or (envelope.get("schema") != SCHEMA and envelope.get("schema") != 2) or not valid_payload(envelope.get("payload")):
		return {}
	if (envelope.schema==2) != envelope.payload.has("closure"):
		return {}
	var canonical := JSON.stringify(envelope.payload, "", true)
	if envelope.get("checksum") != canonical.sha256_text():
		return {}
	return envelope.payload

func load_game() -> Dictionary:
	recovered = false
	var primary := read_file(path)
	if not primary.is_empty():
		message = "Partida cargada."
		return primary
	var backup := read_file(path + ".bak")
	if not backup.is_empty():
		recovered = true
		message = "Recuperada la copia anterior; principal inválida o ausente."
		return backup
	message = "Sin guardado." if not FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".bak") else "Guardados inválidos: no se sobrescriben."
	return {}

func write_validated(filename: String, payload: Dictionary) -> bool:
	var canonical := JSON.stringify(payload, "", true)
	var file := FileAccess.open(filename, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"schema": 2 if payload.has("closure") else SCHEMA, "payload": payload, "checksum": canonical.sha256_text()}))
	file.flush()
	file.close()
	return read_file(filename) == payload

func save_game(payload: Dictionary) -> bool:
	if not valid_payload(payload):
		message = "Datos rechazados; guardado anterior intacto."
		return false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir())) != OK:
		message = "No se puede preparar la carpeta de guardado."
		return false
	var previous := read_file(path)
	var backup := read_file(path + ".bak")
	if previous.is_empty() and backup.is_empty() and (FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")):
		message = "Guardados inválidos: se conservan para recuperación manual."
		return false
	if not write_validated(path + ".tmp", payload):
		message = "Fallo de escritura o validación temporal."
		return false
	# Si la principal es inválida, jamás la copiamos sobre una copia válida.
	if not previous.is_empty() or backup.is_empty():
		var backup_data := previous if not previous.is_empty() else payload
		if not write_validated(path + ".bak.tmp", backup_data):
			message = "Fallo al preparar copia de recuperación."
			return false
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".bak.tmp"), ProjectSettings.globalize_path(path + ".bak")) != OK:
			message = "Fallo al sustituir copia de recuperación."
			return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path)) != OK:
		message = "Fallo al sustituir partida; copia anterior conservada."
		return false
	if read_file(path) != payload:
		message = "Principal inválida; recuperar desde copia anterior."
		return false
	message = "Autoguardado confirmado."
	return true
