extends GutTest

const STORE = preload("res://scripts/save_store.gd")
var path: String
var store

func before_each() -> void:
	# Carpeta nueva por caso. No borra ningún archivo, ni siquiera de prueba.
	path = "user://tests/e04_%s_%s/campaign.json" % [Time.get_ticks_usec(), randi()]
	store = STORE.new(path)

func corrupt(filename: String, text: String) -> void:
	var file := FileAccess.open(filename, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func test_roundtrip_and_previous_snapshot() -> void:
	var data := STORE.initial()
	assert_true(store.save_game(data))
	data.items.append("E04_ARCHIVE")
	data.checkpoint = "E04_CP_MIDDLE"
	assert_true(store.save_game(data))
	assert_eq(STORE.new(path).load_game(), data)
	assert_eq(store.read_file(path + ".bak").items, [], "Copia conserva estado anterior")

func test_corruption_recovers_without_destroying_backup() -> void:
	var data := STORE.initial()
	data.items.append("E04_ARCHIVE")
	store.save_game(data)
	data.checkpoint = "E04_CP_MIDDLE"
	store.save_game(data)
	corrupt(path, "{truncated")
	var loaded: Dictionary = store.load_game()
	assert_true(store.recovered)
	assert_eq(loaded.items, ["E04_ARCHIVE"])
	var backup_bytes := FileAccess.get_file_as_string(path + ".bak")
	assert_true(store.save_game(loaded))
	assert_eq(FileAccess.get_file_as_string(path + ".bak"), backup_bytes)
	assert_eq(store.load_game().items, ["E04_ARCHIVE"])

func test_invalid_payload_rejected_and_temporary_ignored() -> void:
	var data := STORE.initial()
	store.save_game(data)
	var original := FileAccess.get_file_as_string(path)
	var bad := data.duplicate(true)
	bad.items = ["duplicate", "duplicate"]
	assert_false(store.save_game(bad))
	bad = data.duplicate(true)
	bad.checkpoint = "inventado"
	assert_false(store.save_game(bad))
	assert_eq(FileAccess.get_file_as_string(path), original)
	corrupt(path + ".tmp", "{interrumpido")
	assert_eq(store.load_game(), data, "Temporal sin confirmar no sustituye principal")

func test_both_corrupt_preserved_and_checksum_detects_tamper() -> void:
	store.save_game(STORE.initial())
	var valid_text := FileAccess.get_file_as_string(path)
	corrupt(path, valid_text.replace("E04_CP_START", "E04_CP_MIDDLE"))
	assert_true(store.read_file(path).is_empty(), "Checksum detecta cambio válido sintácticamente")
	corrupt(path + ".bak", "invalid")
	assert_true(store.load_game().is_empty())
	assert_false(store.save_game(STORE.initial()))
	assert_eq(FileAccess.get_file_as_string(path + ".bak"), "invalid")

func test_unique_object_transaction_and_reload() -> void:
	var progress = load("res://scripts/campaign_progress.gd").new(path)
	assert_false(progress.load_or_start())
	assert_true(progress.collect("E04_ARCHIVE"))
	assert_false(progress.collect("E04_ARCHIVE"))
	var reloaded = load("res://scripts/campaign_progress.gd").new(path)
	assert_true(reloaded.load_or_start())
	assert_eq(reloaded.data.items, ["E04_ARCHIVE"])
	assert_true(reloaded.rest("E04_CP_MIDDLE"))
	assert_false(reloaded.collect("E04_ARCHIVE"))
	assert_eq(reloaded.store.load_game().checkpoint, "E04_CP_MIDDLE")

func test_named_story_flag_roundtrip() -> void:
	var data := STORE.initial()
	data.missions["S04_NODE"] = true
	assert_true(store.save_game(data))
	assert_true(store.load_game().missions.get("S04_NODE", false))
