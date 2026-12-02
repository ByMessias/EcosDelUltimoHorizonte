extends GutTest
const P = preload("res://scripts/finale_progress.gd")
const STORE = preload("res://scripts/save_store.gd")
const RULES = preload("res://scripts/ending_rules.gd")
class FailedStore:
	extends RefCounted
	var message: String = "Fallo de escritura simulado"
	func save_game(_payload: Dictionary) -> bool: return false

func path() -> String:
	return "user://tests/e09_e10_progress_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]

func decision_fixture():
	var p=P.new(path())
	p.data.checkpoint="S16_CP"
	p.data.items.append("S05_ORUN_RECORD")
	p.data.bosses.append("MARA")
	p.data.missions["DESCARGA_PROBADA"]=true
	assert_true(p.commit(p.data))
	assert_true(p.prepare_attempt())
	assert_true(p.win_boss("HORIZONTE"))
	return p

func test_all_sixteen_flag_combinations_have_exact_availability() -> void:
	for mask in range(16):
		var p=decision_fixture()
		var candidate: Dictionary=p.data.duplicate(true)
		for i in range(4): candidate.missions[RULES.FLAGS[i]]=(mask & (1<<i))!=0
		assert_true(p.commit(candidate))
		var endings: Array[String]=RULES.available(p.data)
		assert_true("ARCHIVO" in endings)
		assert_true("OLVIDO" in endings)
		assert_eq("TRANSFORMACION" in endings,mask==15,"Combinación %d" % mask)
		if mask!=15:
			assert_false(p.choose("TRANSFORMACION"))
			assert_eq(p.data.closure.status,"decision")
		else: assert_true(p.choose("TRANSFORMACION"))

func test_restart_after_victory_choice_epilogue_and_continue() -> void:
	for ending in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		var p=decision_fixture()
		var candidate: Dictionary=p.data.duplicate(true)
		for flag in RULES.FLAGS: candidate.missions[flag]=true
		assert_true(p.commit(candidate))
		var after_victory=P.new(p.store.path)
		assert_true(after_victory.load_or_start())
		assert_eq(after_victory.data.checkpoint,"S18_CP")
		assert_eq(after_victory.data.closure.status,"decision")
		assert_true(after_victory.choose(ending))
		var after_choice=P.new(p.store.path)
		assert_true(after_choice.load_or_start())
		assert_eq(after_choice.data.closure.status,"epilogue")
		assert_eq(after_choice.data.closure.selected,ending)
		assert_true(after_choice.return_to_s16())
		assert_eq(after_choice.data.checkpoint,"S16_CP")
		assert_eq(after_choice.data.closure.seen,[ending])
		assert_true("HORIZONTE" not in after_choice.data.bosses)
		assert_true("MARA" in after_choice.data.bosses)
		assert_eq(after_choice.data.items,["S05_ORUN_RECORD"])
		assert_eq(after_choice.data.missions,after_choice.data.closure.snapshot.missions)
		assert_true(after_choice.prepare_attempt())
		assert_true(after_choice.win_boss("HORIZONTE"))
		assert_true(after_choice.choose("OLVIDO"))
		assert_eq(after_choice.data.closure.seen.count("OLVIDO"),1)
		assert_true(ending in after_choice.data.closure.seen)

func test_failed_save_never_commits_a_victory_choice_or_continuation() -> void:
	var p=decision_fixture()
	var before: Dictionary=p.data.duplicate(true)
	p.store=FailedStore.new()
	assert_false(p.choose("ARCHIVO"))
	assert_eq(p.data,before)
	assert_false(p.return_to_s16())
	assert_eq(p.data,before)
	var other=P.new(path())
	other.store=FailedStore.new()
	assert_false(other.win_boss("MARA"))
	assert_true(other.data.bosses.is_empty())
	assert_false(other.win_boss("HORIZONTE"))

func test_legacy_schema_migrates_once_and_preserves_original_and_unique_items() -> void:
	var file_path=path()
	var old=STORE.new(file_path)
	var base=STORE.initial()
	base.checkpoint="S18_CP"
	base.items=["H3_ANCHOR","S11_TESTIMONY"]
	base.missions["E06_DEBUG_HORIZON"]=true
	assert_true(old.save_game(base))
	var original=FileAccess.get_file_as_string(file_path)
	var p=P.new(file_path)
	assert_true(p.load_or_start())
	assert_eq(p.data.checkpoint,"S16_CP")
	assert_false(p.data.missions.has("E06_DEBUG_HORIZON"))
	assert_eq(p.data.items,base.items)
	assert_eq(FileAccess.get_file_as_string(file_path+".schema1"),original)
	assert_eq(p.data.closure.status,"playing")
	assert_true(p.rest("S12_CP"))
	assert_true(p.load_or_start())
	assert_eq(FileAccess.get_file_as_string(file_path+".schema1"),original)
	assert_eq(JSON.parse_string(FileAccess.get_file_as_string(file_path)).schema,2.0)

func test_invalid_closure_and_corrupt_primary_recover_previous_choice_state() -> void:
	var p=decision_fixture()
	assert_true(p.choose("ARCHIVO"))
	var f=FileAccess.open(p.store.path,FileAccess.WRITE)
	f.store_string("{truncado")
	f.close()
	var restored=P.new(p.store.path)
	assert_true(restored.load_or_start())
	assert_true(restored.store.recovered)
	assert_eq(restored.data.closure.status,"decision")
	assert_true(restored.choose("OLVIDO"))
	var before=FileAccess.get_file_as_string(restored.store.path)
	var bad: Dictionary=restored.data.duplicate(true)
	bad.closure.snapshot.closure=P.empty_closure()
	assert_false(restored.commit(bad),"No permite instantáneas recursivas")
	bad=restored.data.duplicate(true)
	bad.bosses.erase("HORIZONTE")
	assert_false(restored.commit(bad),"S18 no salta una victoria")
	assert_eq(FileAccess.get_file_as_string(restored.store.path),before)

func test_difficulty_or_tone_flags_do_not_change_ending_requirements() -> void:
	var p=decision_fixture()
	for flag in RULES.FLAGS: p.data.missions[flag]=true
	var before: Array[String]=RULES.available(p.data)
	p.data.missions["ASSIST_DAMAGE_50"]=true
	p.data.missions["DIALOGUE_ANGRY"]=true
	assert_eq(RULES.available(p.data),before)
	p.data.missions["VEYA_LISTA"]=false
	assert_false("TRANSFORMACION" in RULES.available(p.data))
	assert_true("VEYA" in RULES.journal(p.data).to_upper())
