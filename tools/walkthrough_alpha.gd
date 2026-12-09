extends SceneTree
## Recorrido físico: no otorga objetos, no teletransporta ni altera daño/vida.
## Los métodos de acción son los mismos que usa la entrada normal del jugador.
var game
var failed: bool=false
var trace: Array=[]
var steps: int=0
var started: int

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> bool:
	trace.append({"step":label,"ok":ok,"room":game.current_room,"x":snappedf(game.player.position.x,.1),"y":snappedf(game.player.position.y,.1),"health":game.combat.health})
	print("ALPHA_ROUTE: ",label," · ","OK" if ok else "FAIL"," · ",game.current_room," ",game.player.position)
	if not ok: failed=true
	return ok

func controls_off() -> void:
	game.player.controlled=false
	game.combat.controls_enabled=false
	game.room.echoes.controls_enabled=false

func close_text() -> void:
	if game.dialogue_open:
		game.dialogue_open=false; game.overlay.panel.hide(); paused=false
	if not game.finale_ui.mode.is_empty(): game.finale_ui.close()
	controls_off()

func live_enemies() -> Array:
	return game.room.enemies.filter(func(enemy): return is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and enemy.collision_layer!=0)

func safe_heal() -> void:
	if paused or not live_enemies().is_empty(): return
	while game.combat.health<=game.combat.settings.max_health-30 and game.combat.energy>=game.combat.settings.heal_cost:
		game.player.step(1.0/60.0,0,false,false,false)
		await physics_frame
		if not game.combat.begin_heal(): return
		for frame in range(ceili(game.combat.settings.heal_time*60)+3):
			game.player.step(1.0/60.0,0,false,false,false)
			steps+=1
			await physics_frame

func fight_step() -> void:
	var combat=game.combat
	if combat.charging and combat.charge_elapsed>=combat.settings.charge_time+.02: combat.release_attack()
	elif not combat.charging and combat.heal_left<=0:
		if combat.health<=combat.settings.max_health-35 and combat.energy>=combat.settings.heal_cost and game.player.is_on_floor(): combat.begin_heal()
		elif combat.recovery<=0: combat.begin_attack()

func navigate(goal: Vector2, fighting: bool=false, limit: int=2400, hopping: bool=true) -> bool:
	var stationary: int=0
	var detour: bool=false
	var detour_x: float=goal.x
	for frame in range(limit):
		controls_off()
		if game.combat.dead or game.respawning: return check(false,"Sin muerte durante el recorrido")
		var actor=game.player
		var dx: float=goal.x-actor.position.x
		if not fighting and absf(dx)<4 and absf(goal.y-actor.position.y)<7 and actor.is_on_floor(): return true
		var axis: float=signf(dx) if absf(dx)>2 else 0
		var jump: bool=hopping and not fighting and actor.is_on_floor() and absf(dx)>8
		if actor.is_on_floor() and actor.position.y<goal.y-7 and absf(dx)<8:
			detour=true; detour_x=goal.x+60 if goal.x<float(game.room.data.width)-80 else goal.x-60
		if detour:
			axis=signf(detour_x-actor.position.x); jump=false
			if actor.is_on_floor() and absf(goal.y-actor.position.y)<7: detour=false
		if game.combat.heal_left>0: axis=0; jump=false
		for platform in game.room.echoes.platforms:
			if platform.powered and platform.state<platform.State.ACTIVE: game.room.echoes.request(platform)
		var enemy=null
		for candidate in live_enemies():
			if enemy==null or absf(candidate.position.x-actor.position.x)<absf(enemy.position.x-actor.position.x): enemy=candidate
		if enemy!=null and (fighting or absf(enemy.position.x-actor.position.x)<65):
			var distance: float=enemy.position.x-actor.position.x
			axis=signf(distance) if absf(distance)>24 or absf(enemy.position.y-actor.position.y)>14 else 0
			if actor.is_on_floor() and actor.position.y>enemy.position.y+14: jump=true
			actor.facing=signf(distance) if distance!=0 else actor.facing
			jump=false
			if game.combat.heal_left>0: axis=0
			else: fight_step()
		elif fighting: return true
		# Ruptura se ejecuta con el cargado real y su consulta de colisión.
		for child in game.room.get_children():
			if child is StaticBody2D and child.has_method("receive_hit") and child.collision_layer!=0:
				if absf(child.position.x-actor.position.x)<38 and absf(child.position.y-(actor.position.y-12))<65:
					fight_step()
		if stationary>=4 and actor.is_on_floor() and game.combat.heal_left<=0: jump=true
		var previous_x: float=actor.position.x
		actor.step(1.0/60.0,axis,jump,true,false)
		stationary=stationary+1 if absf(axis)>0.1 and absf(actor.position.x-previous_x)<0.1 else 0
		steps+=1
		await physics_frame
	return check(false,"Navegar a "+str(goal))

func move(x: float, y: float=144) -> bool:
	return await navigate(Vector2(x,y))

func point(id: String) -> Dictionary:
	for entry in game.room.data.points:
		if entry.id==id: return entry
	return {}

func use(id: String) -> bool:
	if failed: return false
	await safe_heal()
	var target:=point(id)
	if not check(not target.is_empty(),"Existe "+id): return false
	if not await navigate(Vector2(target.at[0],target.at[1]),false,2400,absf(float(target.at[0])-game.player.position.x)>80): return false
	if str(target.get("requires","")).ends_with("ENCOUNTER_CLEARED") and not game.permitted(target.requires):
		if not await navigate(Vector2(target.at[0],target.at[1]),true,7200): return false
		if not await navigate(Vector2(target.at[0],target.at[1])): return false
	var next: String=target.get("to","")
	var accepted: bool=game.interact()
	await physics_frame
	await physics_frame
	close_text()
	return check(accepted and (next.is_empty() or game.current_room==next),"Usar "+id)

func cross(id: String, reverse: bool=false) -> bool:
	var paths: Dictionary={"S02":[[150,144],[220,134],[300,134],[360,144]],"S08":[[150,144],[245,126],[350,144]],"S09":[[160,144],[256,126],[352,144]],"S10":[[130,144],[204,132],[260,112],[316,132],[400,144]],"S11":[[180,144],[250,126],[320,144]]}
	if not paths.has(id): return true
	var path: Array=paths[id].duplicate()
	if reverse: path.reverse()
	for at in path:
		if not await navigate(Vector2(at[0],at[1])): return false
	return check(true,"Cruce físico "+id+(" de regreso" if reverse else ""))

func anchor_use(id: String, setup_x: float) -> bool:
	if not await navigate(Vector2(setup_x,144),false,2400,false): return false
	var platform=game.room.echoes.platforms[-1]
	if platform.state<platform.State.ACTIVE: game.room.echoes.request(platform)
	if not check(game.room.echoes.anchor.begin(platform),"Conexión Ancla para "+id): return false
	return await use(id)

func arena() -> bool:
	if not await move(130): return false
	if not await navigate(Vector2(440,144),true,7200): return false
	await physics_frame
	await physics_frame
	await safe_heal()
	return check(true,"Arena superada con ataques reales")

func run() -> void:
	started=Time.get_ticks_msec()
	Engine.physics_ticks_per_second=240
	Engine.time_scale=4.0
	game=load("res://scenes/e09_e10_campaign.tscn").instantiate()
	game.save_path="user://tests/alpha_route_%s/campaign.json" % Time.get_ticks_usec()
	game.options_path=game.save_path.get_base_dir().path_join("anchor.cfg")
	game.ui_settings_path=game.save_path.get_base_dir().path_join("menu.cfg")
	root.add_child(game); current_scene=game
	controls_off()
	await physics_frame
	await itinerary()
	game.game_menu.stop_audio(); game.campaign_audio._exit_tree()
	var result: Dictionary={"ok":not failed,"actions":trace,"physics_steps":steps,"movement_speed":game.player.settings.speed,"physics_ticks_per_second":240,"time_scale":4,"elapsed_ms":Time.get_ticks_msec()-started,"save":game.save_path,"progress":game.progress.data}
	var file:=FileAccess.open("res://docs/evidencias/"+("VIVO_V1" if "--vivo-route" in OS.get_cmdline_user_args() else ("E14" if "--e14-route" in OS.get_cmdline_user_args() else ("E13" if "--e13-route" in OS.get_cmdline_user_args() else "E12")))+"_recorrido.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t")); file.close()
	print(("VIVO_V1" if "--vivo-route" in OS.get_cmdline_user_args() else ("E14" if "--e14-route" in OS.get_cmdline_user_args() else ("E13" if "--e13-route" in OS.get_cmdline_user_args() else "E12")))+"_WALKTHROUGH: ","PASS" if not failed else "FAIL")
	await create_timer(.15,true).timeout
	quit(1 if failed else 0)

func itinerary() -> void:
	if not await use("ORUN") or not await use("LYRA") or not await use("S01_S02"): return
	if not await cross("S02") or not await use("S02_ARCHIVE") or not await use("S02_S03"): return
	if not await use("S03_S04") or not await arena(): return
	if not await use("S04_S03"): return
	if not await move(430) or not await move(380,100) or not await move(310,100) or not await use("S03_S05") or not await use("S05_RECORD") or not await use("S05_S03"): return
	if not await use("S03_S04") or not await use("S04_S06") or not await use("S06_CP"): return
	if not await use("S06_SHORTCUT") or not await use("ORUN") or not await use("S01_S06"): return
	if not await use("S06_S07") or not await use("VEYA") or not await use("S07_CP") or not await use("S07_S08"): return
	if not await cross("S08") or not await use("S08_S09") or not await cross("S09") or not await use("S09_ANCHOR") or not await use("S09_S10"): return
	if not await cross("S10") or not await anchor_use("S10_BRIDGE_CONSOLE",380): return
	if not await use("S10_S11") or not await cross("S11") or not await use("S11_TESTIMONY") or not await cross("S11",true) or not await use("S11_S10"): return
	if not await use("S10_S12") or not await use("S12_CP") or not await anchor_use("S12_ANCHOR_PORT",550): return
	if not await use("S12_TO_S06_OPEN") or not await use("S06_SHORTCUT") or not await use("LYRA") or not await use("S01_S06"): return
	if not await use("S06_S07") or not await use("VEYA") or not await use("S07_S06") or not await use("S12_TO_S06_RETURN"): return
	if not await use("S12_S13") or not await use("S13_ORIGIN") or not await anchor_use("S13_DISCHARGE",390): return
	if not await use("S13_S14") or not await arena() or not await use("S14_MARA_AFTER") or not await use("S14_S15"): return
	if not await use("S15_RECAP") or not await use("S15_S16") or not await use("S16_CP"): return
	if not await use("S16_TO_S12_OPEN") or not await use("S16_TO_S12_RETURN") or not await use("S16_CP"): return
	for ending in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		if not await use("S16_S17") or not await arena(): return
		if not check(game.current_room=="S18" and game.choose_ending(ending),"Elegir "+ending): return
		if not check(game.prepare_again(),"Regresar a S16 desde "+ending): return
		controls_off()
	if not check(game.continue_game(),"Cargar después de tres finales"): return
	controls_off()
	check(game.progress.data.closure.seen.size()==3 and game.progress.data.shortcuts.size()>=5 and game.combat.settings.max_health==140,"Tres finales, mejoras y atajos conservados")
