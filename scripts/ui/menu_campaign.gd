extends RefCounted
## El menú solo lee al inspeccionar; sustituye una campaña únicamente tras confirmar.
const STORE = preload("res://scripts/save_store.gd")
const PROGRESS = preload("res://scripts/finale_progress.gd")
var path: String
var error: String = ""
var archive_path: String = ""

func _init(filename: String = "user://campaign_e06_debug.json") -> void:
	path=filename

func has_files() -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak")

func inspect() -> Dictionary:
	var store=STORE.new(path)
	var data: Dictionary=store.load_game()
	return {"valid":not data.is_empty(),"exists":has_files(),"recovered":store.recovered,"data":data}

func prepare_continue() -> bool:
	var progress=PROGRESS.new(path)
	if not progress.load_or_start():
		error="No hay una partida válida. Los archivos existentes se conservan."
		return false
	if progress.data.closure.status=="epilogue" and not progress.return_to_s16():
		error="No se pudo restaurar la partida anterior al cierre."
		return false
	return true

func start_new(confirmed: bool = false) -> bool:
	if has_files() and not confirmed:
		error="Confirma antes de reemplazar la partida actual."
		return false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))!=OK: return false
	var files: Array[String]=[]
	for suffix in ["",".bak",".schema1"]:
		if FileAccess.file_exists(path+suffix): files.append(path+suffix)
	if not files.is_empty():
		archive_path=path.get_base_dir().path_join("campaign_backups/new_game_%s_%s" % [int(Time.get_unix_time_from_system()),Time.get_ticks_usec()])
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(archive_path))!=OK: return false
		for file in files:
			var target:=archive_path.path_join(file.get_file())
			if DirAccess.copy_absolute(ProjectSettings.globalize_path(file),ProjectSettings.globalize_path(target))!=OK or FileAccess.get_sha256(file)!=FileAccess.get_sha256(target):
				error="No se pudo conservar la copia anterior. No se reemplazó la campaña."
				return false
	var fresh: Dictionary=STORE.initial()
	fresh.checkpoint="S01_CP"
	fresh.missions["INTRO_PENDING"]=true
	fresh.closure=PROGRESS.empty_closure()
	var store=STORE.new(path)
	if not store.write_validated(path+".new.tmp",fresh) or not store.write_validated(path+".new.bak.tmp",fresh):
		error="No se pudo preparar la nueva partida."
		return false
	for pair in [[path+".new.bak.tmp",path+".bak"],[path+".new.tmp",path]]:
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(pair[0]),ProjectSettings.globalize_path(pair[1]))!=OK:
			error="No se pudo confirmar la nueva partida; se conserva una copia anterior."
			return false
	error=""
	return store.read_file(path)==fresh
