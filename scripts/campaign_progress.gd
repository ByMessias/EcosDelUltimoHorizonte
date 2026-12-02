extends RefCounted

const STORE = preload("res://scripts/save_store.gd")
var store
var data: Dictionary = STORE.initial()
var blocked: bool = false

func _init(save_path: String) -> void:
	store = STORE.new(save_path)

func load_or_start() -> bool:
	var loaded: Dictionary = store.load_game()
	if not loaded.is_empty():
		data = loaded
		blocked = false
		return true
	blocked = FileAccess.file_exists(store.path) or FileAccess.file_exists(store.path + ".bak")
	return false

func commit(candidate: Dictionary) -> bool:
	if blocked or not store.save_game(candidate):
		return false
	data = candidate.duplicate(true)
	return true

func collect(id: String) -> bool:
	if id in data.items:
		return false
	var candidate := data.duplicate(true)
	candidate.items.append(id)
	return commit(candidate)

func rest(checkpoint: String) -> bool:
	var candidate := data.duplicate(true)
	candidate.checkpoint = checkpoint
	return commit(candidate)
