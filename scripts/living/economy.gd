extends RefCounted
## Libro mayor sobre IDs existentes: no cambia el esquema de las partidas.
static var cached: Dictionary={}
static func catalog() -> Dictionary:
	if cached.is_empty(): cached=JSON.parse_string(FileAccess.get_file_as_string("res://resources/living/economy.json"))
	return cached

static func level(data: Dictionary, id: String) -> int:
	var total:=0
	for rank in range(1,3):
		if "SHOP_%s_%s" % [id,rank] in data.items: total+=1
	return total

static func balance(data: Dictionary) -> int:
	var config:=catalog()
	var total:=0
	for id in config.sources:
		if data.missions.get("FRAGMENT_"+id,false): total+=int(config.sources[id].amount)
	for id in config.upgrades:
		for rank in range(level(data,id)): total-=int(config.upgrades[id].costs[rank])
	return maxi(0,total)

static func claim(progress, id: String) -> bool:
	if not catalog().sources.has(id) or progress.data.missions.get("FRAGMENT_"+id,false): return false
	var candidate: Dictionary=progress.data.duplicate(true)
	candidate.missions["FRAGMENT_"+id]=true
	return progress.commit(candidate)

static func buy(progress, id: String) -> bool:
	var config:=catalog()
	if not config.upgrades.has(id): return false
	var rank:=level(progress.data,id)
	if rank>=2 or balance(progress.data)<int(config.upgrades[id].costs[rank]): return false
	var candidate: Dictionary=progress.data.duplicate(true)
	candidate.items.append("SHOP_%s_%s" % [id,rank+1])
	return progress.commit(candidate)

static func preserve(current: Dictionary, restored: Dictionary) -> void:
	# El regreso tras un final nunca revierte compras ni vuelve a acuñar fragmentos.
	for flag in current.missions:
		if flag.begins_with("FRAGMENT_") or flag.begins_with("INTRO_"): restored.missions[flag]=current.missions[flag]
	for item in current.items:
		if item.begins_with("SHOP_") and item not in restored.items: restored.items.append(item)
